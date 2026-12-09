"""Sert un build Flutter Web en local, comme Nginx le fera en production.

`python -m http.server` ne convient pas : sous Windows il envoie les fichiers
`.mjs` en `text/plain`, Chrome refuse alors de charger `main.dart.mjs` et
l'appli reste bloquée sur l'écran de chargement. Ce script :

- déclare les bons types MIME (`.mjs`, `.wasm`) ;
- ajoute COOP / COEP / CORP, pour activer le rendu Wasm multithread ;
- renvoie `index.html` pour les routes de l'appli (/attente, /jeux...) ;
- n'utilise que la bibliothèque standard de Python.

Usage :
    python tool/serve_web.py [dossier_du_build] [--port 8080]

Exemple avec l'artefact de la CI :
    python tool/serve_web.py "$HOME\\Downloads\\web-build"
"""

from __future__ import annotations

import argparse
import mimetypes
import sys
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


class FlutterWebHandler(SimpleHTTPRequestHandler):
    """Fichiers statiques + en-têtes Wasm + repli SPA vers index.html."""

    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, **_MIME_TYPES}

    def end_headers(self) -> None:
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        self.send_header("X-Content-Type-Options", "nosniff")
        path = self.path.split("?", 1)[0]
        self.send_header("Cache-Control", "no-cache" if path in _NO_CACHE else "public, max-age=3600")
        super().end_headers()

    # --- /api : pas de back ici -------------------------------------------
    # On répond 503 au format d'erreur de l'API (section 8.1) au lieu de
    # renvoyer index.html : l'appli affiche alors « Le serveur rencontre un
    # souci » au lieu d'essayer de lire du HTML comme du JSON.
    def _is_api(self) -> bool:
        return self.path.startswith("/api/")

    def _send_api_unavailable(self) -> None:
        body = (
            '{"error":{"code":"SERVER_ERROR","message":"Aucune API locale : '
            'ce serveur ne sert que le front.","fields":{}}}'
        ).encode("utf-8")
        self.send_response(503)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def do_GET(self) -> None:  # noqa: N802
        if self._is_api():
            self._send_api_unavailable()
        else:
            super().do_GET()

    def do_HEAD(self) -> None:  # noqa: N802
        if self._is_api():
            self._send_api_unavailable()
        else:
            super().do_HEAD()

    def do_POST(self) -> None:  # noqa: N802
        if self._is_api():
            self._send_api_unavailable()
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
    args = parser.parse_args()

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
