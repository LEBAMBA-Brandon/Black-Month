"""Génère le logo de Black Month Science (SVG + icônes PNG de la PWA).

Même dessin que `lib/core/branding/brand_logo.dart` : médaillon bleu marine
cerclé de blanc et noyau rouge (Royaume-Uni), trois orbites vert, or et bleu
(Gabon). Python pur (zlib), sans dépendance :

    python tool/make_icons.py
"""

from __future__ import annotations

import math
import pathlib
import struct
import zlib

NAVY = (0x01, 0x21, 0x69)
WHITE = (0xFF, 0xFF, 0xFF)
RED = (0xC8, 0x10, 0x2E)
GREEN = (0x00, 0x9E, 0x60)
GOLD = (0xFC, 0xD1, 0x16)
BLUE = (0x3A, 0x75, 0xC4)

WEB = pathlib.Path(__file__).resolve().parent.parent / "web"


def svg() -> str:
    """Logo vectoriel (100 x 100), pour le favicon SVG et la documentation."""
    orbits = "".join(
        f'<ellipse cx="50" cy="50" rx="37.5" ry="14" fill="none" stroke="{_hex(c)}" '
        f'stroke-width="4.5" transform="rotate({a} 50 50)"/>'
        for c, a in ((GREEN, 0), (GOLD, 60), (BLUE, 120))
    )
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" role="img" '
        'aria-label="Black Month Science">'
        f'<circle cx="50" cy="50" r="50" fill="{_hex(NAVY)}"/>'
        f'<circle cx="50" cy="50" r="47" fill="none" stroke="#FFFFFF" stroke-width="2.5"/>'
        f"{orbits}"
        '<circle cx="50" cy="50" r="10" fill="#FFFFFF"/>'
        f'<circle cx="50" cy="50" r="7" fill="{_hex(RED)}"/>'
        "</svg>\n"
    )


def _hex(c: tuple[int, int, int]) -> str:
    return "#%02X%02X%02X" % c


def render(size: int, *, maskable: bool) -> bytes:
    """Rendu PNG anticrénelé (4 x 4 échantillons par pixel).

    En « maskable », le logo tient dans la zone sûre (80 %) sur un fond
    bleu marine plein, comme l'exige Android pour les icônes adaptatives.
    """
    ss = 4
    scale = 0.8 if maskable else 1.0
    r = size / 2 * scale
    cx = cy = size / 2
    rows = []
    for y in range(size):
        row = bytearray([0])  # filtre PNG « aucun »
        for x in range(size):
            acc = [0.0, 0.0, 0.0, 0.0]
            for sy in range(ss):
                for sx in range(ss):
                    px = (x + (sx + 0.5) / ss - cx) / r
                    py = (y + (sy + 0.5) / ss - cy) / r
                    color = _sample(px, py, maskable)
                    if color is not None:
                        acc[0] += color[0]
                        acc[1] += color[1]
                        acc[2] += color[2]
                        acc[3] += 1
            n = ss * ss
            alpha = acc[3] / n
            if acc[3]:
                row += bytes(int(acc[i] / acc[3] + 0.5) for i in range(3))
            else:
                row += b"\0\0\0"
            row.append(int(alpha * 255 + 0.5))
        rows.append(bytes(row))
    return _png(size, b"".join(rows))


def _sample(px: float, py: float, maskable: bool) -> tuple[int, int, int] | None:
    """Couleur du logo au point (px, py), en unités du rayon (−1..1)."""
    d = math.hypot(px, py)
    if d > 1:
        return NAVY if maskable else None
    color = NAVY
    if abs(d - 0.94) < 0.025:
        color = WHITE
    # Orbites (demi-axes 0,75 et 0,28 ; trait 0,09), la dernière par-dessus.
    for c, angle in ((GREEN, 0), (GOLD, 60), (BLUE, 120)):
        a = math.radians(angle)
        u = px * math.cos(a) + py * math.sin(a)
        v = -px * math.sin(a) + py * math.cos(a)
        if _near_ellipse(u, v, 0.75, 0.28, 0.045):
            color = c
    if d < 0.2:
        color = WHITE
    if d < 0.14:
        color = RED
    return color


def _near_ellipse(u: float, v: float, a: float, b: float, half_width: float) -> bool:
    """Distance approchée au contour de l'ellipse (gradient de l'équation implicite)."""
    f = (u / a) ** 2 + (v / b) ** 2 - 1
    gx, gy = 2 * u / a**2, 2 * v / b**2
    g = math.hypot(gx, gy)
    return g > 0 and abs(f) / g < half_width


def _png(size: int, raw: bytes) -> bytes:
    def chunk(kind: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)

    header = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)  # RGBA 8 bits
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")


def main() -> None:
    (WEB / "logo.svg").write_text(svg(), encoding="utf-8")
    targets = {
        "favicon.png": (32, False),
        "icons/Icon-192.png": (192, False),
        "icons/Icon-512.png": (512, False),
        "icons/Icon-maskable-192.png": (192, True),
        "icons/Icon-maskable-512.png": (512, True),
    }
    for name, (size, maskable) in targets.items():
        (WEB / name).write_bytes(render(size, maskable=maskable))
        print("écrit :", name)
    print("écrit : logo.svg")


if __name__ == "__main__":
    main()
