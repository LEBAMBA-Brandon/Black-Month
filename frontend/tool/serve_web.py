"""Sert un build Flutter Web en local, comme Nginx le fera en production.

`python -m http.server` ne convient pas : sous Windows il envoie les fichiers
`.mjs` en `text/plain`, Chrome refuse alors de charger `main.dart.mjs` et
l'appli reste bloquée sur l'écran de chargement. Ce script :

- déclare les bons types MIME (`.mjs`, `.wasm`) ;
- ajoute COOP / COEP / CORP, pour activer le rendu Wasm multithread ;
- renvoie `index.html` pour les routes de l'appli (/attente, /jeux...) ;
- n'utilise que la bibliothèque standard de Python.

Usage :
    python tool/serve_web.py [dossier_du_build] [--port 8080] [--api URL]

Avec --api, les appels /api/* sont transmis à l'API Laravel (cookies
compris), comme le fera Nginx en production :
    python tool/serve_web.py "$HOME\\Downloads\\web-build" --api http://127.0.0.1:8000

Exemple avec l'artefact de la CI :
    python tool/serve_web.py "$HOME\\Downloads\\web-build"
"""

from __future__ import annotations

import argparse
import mimetypes
import sys
import urllib.error
import urllib.request
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

# Le registre Windows peut fausser ces types : on les impose.
_MIME_TYPES = {
    ".mjs": "text/javascript",
    ".js": "text/javascript",
    ".wasm": "application/wasm",
    ".json": "application/json",
    ".css": "text/css",
    ".html": "text/html; charset=utf-8",
    ".otf": "font/otf",
    ".ttf": "font/ttf",
    ".png": "image/png",
    ".frag": "application/octet-stream",
    ".bin": "application/octet-stream",
}

# Fichiers d'entrée jamais mis en cache, comme dans deploy/nginx.
_NO_CACHE = {
    "/",
    "/index.html",
    "/flutter_bootstrap.js",
    "/sw.js",
    "/pwa.js",
    "/manifest.json",
    "/precache_manifest.json",
    "/version.json",
}


# En-têtes relayés entre le navigateur et l'API (dans les deux sens).
_API_REQUEST_HEADERS = ("Content-Type", "Accept", "Authorization", "Cookie", "Accept-Language")
_API_RESPONSE_HEADERS = ("Content-Type", "Set-Cookie", "Retry-After", "Cache-Control")


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):  # type: ignore[no-untyped-def]
        return None


_API_OPENER = urllib.request.build_opener(_NoRedirect())


class FlutterWebHandler(SimpleHTTPRequestHandler):
    """Fichiers statiques + en-têtes Wasm + repli SPA vers index.html."""

    # Adresse de l'API Laravel (option --api). None : réponse 503.
    api_base: str | None = None

    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, **_MIME_TYPES}

    def end_headers(self) -> None:
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        self.send_header("X-Content-Type-Options", "nosniff")
        path = self.path.split("?", 1)[0]
        if not self._is_api():
            self.send_header("Cache-Control", "no-cache" if path in _NO_CACHE else "public, max-age=3600")
        super().end_headers()

    # --- /api : pas de back ici -------------------------------------------
    # On répond 503 au format d'erreur de l'API (section 8.1) au lieu de
    # renvoyer index.html : l'appli affiche alors « Le serveur rencontre un
    # souci » au lieu d'essayer de lire du HTML comme du JSON.
    def _is_api(self) -> bool:
        return self.path.startswith("/api/")

    def _handle_api(self) -> None:
        if self.api_base is None:
            self._send_api_unavailable("Aucune API locale : ce serveur ne sert que le front.")
        else:
            self._proxy_api()

    def _proxy_api(self) -> None:
        """Transmet la requête à l'API et renvoie sa réponse telle quelle."""
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length > 0 else None
        request = urllib.request.Request(
            f"{self.api_base}{self.path}",
            data=body,
            method=self.command,
            headers={k: v for k in _API_REQUEST_HEADERS if (v := self.headers.get(k))},
        )
        # IP réelle pour les limites de requêtes, comme Nginx (X-Forwarded-For).
        request.add_header("X-Forwarded-For", self.client_address[0])
        try:
            response = _API_OPENER.open(request, timeout=30)
        except urllib.error.HTTPError as error:
            response = error  # 4xx / 5xx : réponse normale de l'API
        except (urllib.error.URLError, TimeoutError, ConnectionError):
            self._send_api_unavailable(
                f"API injoignable sur {self.api_base} : lancez « php artisan serve » dans backend/."
            )
            return
        with response:
            payload = response.read()
            self.send_response(response.status)
            for name in _API_RESPONSE_HEADERS:
                for value in response.headers.get_all(name) or []:
                    self.send_header(name, value)
            self.send_header("Content-Length", str(len(payload)))
            self.end_headers()
            if self.command != "HEAD":
                self.wfile.write(payload)

    def _send_api_unavailable(self, message: str) -> None:
        body = (
            '{"error":{"code":"SERVER_ERROR","message":"' + message.replace('"', "'") + '","fields":{}}}'
        ).encode("utf-8")
        self.send_response(503)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def do_GET(self) -> None:  # noqa: N802
        if self._is_api():
            self._handle_api()
        else:
            super().do_GET()

    def do_HEAD(self) -> None:  # noqa: N802
        if self._is_api():
            self._handle_api()
        else:
            super().do_HEAD()

    def do_POST(self) -> None:  # noqa: N802
        if self._is_api():
            self._handle_api()
        else:
            self.send_error(405, "Méthode non autorisée")

    do_PUT = do_PATCH = do_DELETE = do_POST

    def send_head(self):  # type: ignore[override]
        # Route de l'appli (pas de point dans le dernier segment) -> index.html.
        path = self.path.split("?", 1)[0]
        last_segment = path.rstrip("/").rsplit("/", 1)[-1]
        if path not in ("/", "") and "." not in last_segment:
            target = Path(self.translate_path(path))
            if not target.exists():
                self.path = "/index.html"
        return super().send_head()

    def log_message(self, format: str, *args: object) -> None:  # noqa: A002
        sys.stderr.write(f"{self.log_date_time_string()}  {format % args}\n")


def main() -> int:
    parser = argparse.ArgumentParser(description="Sert un build Flutter Web en local.")
    parser.add_argument("directory", nargs="?", default="build/web", help="dossier du build (défaut : build/web)")
    parser.add_argument("--port", type=int, default=8080, help="port d'écoute (défaut : 8080)")
    parser.add_argument("--api", default=None, help="API Laravel à utiliser (ex. http://127.0.0.1:8000)")
    args = parser.parse_args()
    if args.api:
        FlutterWebHandler.api_base = args.api.rstrip("/")

    root = Path(args.directory).expanduser().resolve()
    if not (root / "index.html").is_file():
        print(f"Aucun index.html dans {root}. Indiquez le dossier dézippé de l'artefact web-build.", file=sys.stderr)
        return 1

    for extension, mime in _MIME_TYPES.items():
        mimetypes.add_type(mime.split(";")[0], extension)

    handler = partial(FlutterWebHandler, directory=str(root))
    # 127.0.0.1 uniquement : rien n'est exposé au réseau local.
    try:
        server = ThreadingHTTPServer(("127.0.0.1", args.port), handler)
    except OSError as error:
        # WinError 10013 / 10048 : port déjà utilisé ou réservé par Windows.
        print(
            f"Impossible d'utiliser le port {args.port} ({error.strerror}).\n"
            "Un autre serveur l'utilise peut-être déjà (fermez-le avec Ctrl+C), "
            f"ou choisissez un autre port : python tool/serve_web.py \"{args.directory}\" --port 8090",
            file=sys.stderr,
        )
        return 1
    print(f"Black Month Science : http://127.0.0.1:{args.port}  (dossier {root})")
    print(f"API : {FlutterWebHandler.api_base or 'aucune (réponses 503)'}")
    print("Ctrl+C pour arrêter.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nServeur arrêté.")
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
