"""Gerador de sprites pixel art do prototipo (placeholders de qualidade).

Desenha pixel a pixel (sem dependencias externas, sem conteudo de terceiros):
- Neko (gato laranja com espada) — 8 direcoes x 13 linhas de frames
- Sabu (gato anciao cinza) — 8 direcoes x 4 linhas
- Inimigo de teste — 8 direcoes x 6 linhas
- Tiles: grama e pedra (16x16, sem emenda) + rocha (44x44)

Registrados em docs/ASSET_REGISTRY.md. Nao sao assets finais (ART_BIBLE.md 6).

Uso: python tools/asset_generation/generate_sprites.py
"""

import math
import random
import struct
import zlib
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "assets" / "sprites"

CELL = 24
COLS = 8
# Ordem das direcoes (colunas): E, SE, S, SW, W, NW, N, NE — igual ao mapeamento
# por angulo usado no GDScript (sector = round(angle / (PI/4)) % 8).
DIRS = [(1.0, 0.0), (0.7071, 0.7071), (0.0, 1.0), (-0.7071, 0.7071),
        (-1.0, 0.0), (-0.7071, -0.7071), (0.0, -1.0), (0.7071, -0.7071)]


# ---------------------------------------------------------------------------
# Canvas
# ---------------------------------------------------------------------------

class Grid:
    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.pixels: dict[tuple[int, int], tuple] = {}

    def set(self, x: float, y: float, c) -> None:
        xi, yi = int(round(x)), int(round(y))
        if 0 <= xi < self.w and 0 <= yi < self.h:
            self.pixels[(xi, yi)] = c

    def ellipse(self, cx, cy, rx, ry, c, shade=None, shade_from=0.45) -> None:
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx, dy = (x - cx) / rx, (y - cy) / ry
                if dx * dx + dy * dy <= 1.0:
                    col = c
                    if shade is not None and dy > shade_from:
                        col = shade
                    self.set(x, y, col)

    def circle(self, cx, cy, r, c, shade=None) -> None:
        self.ellipse(cx, cy, r, r, c, shade)

    def line(self, x0, y0, x1, y1, c, thickness: int = 1) -> None:
        steps = max(2, int(max(abs(x1 - x0), abs(y1 - y0)) * 2))
        for i in range(steps + 1):
            t = i / steps
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            if thickness <= 1:
                self.set(x, y, c)
            else:
                for o in range(thickness):
                    self.set(x, y + o - (thickness - 1) / 2.0, c)

    def bezier(self, p0, p1, p2, c, thickness: int = 1) -> None:
        for i in range(13):
            t = i / 12.0
            x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t ** 2 * p2[0]
            y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t ** 2 * p2[1]
            self.line(x, y, x, y, c, thickness)

    def outline(self, oc) -> None:
        extra = []
        for (x, y) in list(self.pixels.keys()):
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if (nx, ny) not in self.pixels and 0 <= nx < self.w and 0 <= ny < self.h:
                    extra.append((nx, ny))
        for p in extra:
            self.pixels[p] = oc


# ---------------------------------------------------------------------------
# Paletas
# ---------------------------------------------------------------------------

NEKO = dict(outline=(40, 26, 20), body=(232, 134, 46), light=(246, 178, 96),
            dark=(198, 96, 26), cream=(250, 226, 190), inner=(236, 150, 140),
            eye=(246, 246, 246), pupil=(38, 32, 30), nose=(222, 112, 110))
SABU = dict(outline=(35, 32, 36), body=(152, 152, 160), light=(194, 194, 202),
            dark=(108, 108, 118), cream=(238, 236, 232), inner=(210, 170, 170),
            eye=(240, 240, 240), pupil=(40, 36, 34), nose=(200, 140, 140))
IMP = dict(outline=(28, 20, 40), body=(104, 74, 150), light=(136, 102, 186),
           dark=(70, 48, 110), eye=(255, 222, 84), pupil=(60, 40, 20),
           claw=(226, 220, 210))
SWORD = dict(blade=(202, 212, 222), light=(238, 244, 248), dark=(148, 158, 172),
             grip=(122, 84, 52))


# ---------------------------------------------------------------------------
# Neko / Sabu (gato parametrico)
# ---------------------------------------------------------------------------

def draw_sword(g: Grid, gx, gy, dx, dy, length: int) -> None:
    norm = math.hypot(dx, dy) or 1.0
    dx, dy = dx / norm, dy / norm
    px, py = -dy, dx
    for i in range(-1, length + 1):
        x, y = gx + dx * i, gy + dy * i
        if i < 0:
            g.set(x, y, SWORD["grip"])
            continue
        if i == 0:
            g.set(x + px, y + py, SWORD["dark"])
            g.set(x - px, y - py, SWORD["dark"])
        g.set(x, y, SWORD["blade"])
        g.set(x + px, y + py, SWORD["light"])


def draw_cat(g: Grid, f, kind: str, idx: int, pal: dict, elder: bool = False) -> None:
    fx, fy = f
    px_, py_ = -fy, fx  # perpendicular
    bob = 0.5 if (kind == "idle" and idx == 1) else (0.5 if (kind == "walk" and idx in (1, 2)) else 0.0)
    shift = (-1.0, 0.5) if kind == "hit" else (0.0, 0.0)
    if kind == "dodge":
        _draw_cat_ball(g, f, pal)
        return
    if kind == "death":
        _draw_cat_dead(g, pal, elder)
        return

    cx, cy = 12 + shift[0], 12 + bob + shift[1]
    hx, hy = cx + fx * 2.2, cy - 4.0 + fy * 2.2
    bx, by = cx - fx * 1.5, cy + 1.0 - fy * 1.0

    # cauda (atrás)
    wag = (0.0, 1.0, 0.0, -1.0)[idx % 4] if kind in ("idle", "walk") else 0.0
    t0 = (bx - fx * 4.2, by + fy * 3.0)
    t1 = (t0[0] + px_ * (2.6 + wag), t0[1] + py_ * (2.6 + wag) - 1.0)
    t2 = (t1[0] + px_ * 2.0, t1[1] + py_ * 2.0 - 2.5)
    g.bezier(t0, t1, t2, pal["dark"], 2)

    # corpo
    g.ellipse(bx, by, 5.0, 6.0, pal["body"], pal["dark"])
    # listas
    if abs(fx) >= 0.9:
        for oy in (-1, 1):
            g.line(bx - fx * 3.0, by + oy, bx - fx * 1.0, by + oy, pal["dark"])
    else:
        for ox in (-2, 2):
            g.line(bx + ox, by - 2.5, bx + ox, by - 0.5, pal["dark"])
    # patas
    step = (0, 1, 2, 1)[idx % 4] if kind == "walk" else 0
    foot_y = by + 6.0
    if abs(fx) >= 0.9:
        g.set(bx - fx * 1.0 + (-1 if step in (0, 1) else 1), foot_y - (1 if step == 0 else 0), pal["dark"])
        g.set(bx + fx * 3.0, foot_y - (1 if step == 2 else 0), pal["dark"])
    else:
        g.set(bx - 2.0, foot_y - (1 if step == 0 else 0), pal["dark"])
        g.set(bx + 2.0, foot_y - (1 if step == 2 else 0), pal["dark"])

    # peito (visto de frente/diagonal)
    if fy > 0.5:
        g.ellipse(bx + fx * 2.4, by - 1.0, 2.0, 2.6, pal["cream"])

    # cabeça
    g.circle(hx, hy, 5.0, pal["body"], pal["dark"])

    # orelhas (topo da cabeça em tela)
    for side in (-1, 1):
        ex, ey = hx + side * 2.2 + fx * 0.5, hy - 3.6
        g.set(ex, ey, pal["body"])
        for o in (-1, 0, 1):
            g.set(ex + o, ey + 1, pal["body"])
        for o in (-1, 0, 1):
            g.set(ex + o, ey + 2, pal["body"])
        g.set(ex, ey + 2, pal["inner"])
        g.set(ex, ey + 1, pal["inner"])
        g.set(ex + side, ey, pal["body"])

    face_visible = fy > -0.3
    if face_visible:
        if abs(fx) >= 0.9:
            g.set(hx + fx * 2.8, hy - 1, pal["eye"])
            g.set(hx + fx * 2.8, hy, pal["eye"])
            g.set(hx + fx * 2.8, hy, pal["pupil"])
        else:
            for side in (-1, 1):
                exx, eyy = hx + fx * 1.4 + px_ * side * 2.2, hy + 0.4
                g.set(exx, eyy, pal["eye"])
                g.set(exx, eyy + 1, pal["eye"])
                g.set(exx, eyy + 1, pal["pupil"])
                g.set(exx, eyy, pal["eye"])  # brilho no olho
        if elder:
            for side in (-1, 1):
                g.set(hx + fx * 1.4 + px_ * side * 2.2, hy - 1.4, pal["cream"])
        if fy > 0.4:
            g.ellipse(hx + fx * 1.8, hy + 1.8, 2.0, 1.6, pal["cream"])
            if fy > 0.8:
                g.set(hx + fx * 1.2, hy + 2.4, pal["nose"])
            if elder:
                g.ellipse(hx + fx * 2.2, hy + 3.6, 1.8, 2.2, pal["cream"])
                if kind == "talk" and idx == 1:
                    g.set(hx + fx * 1.8, hy + 4.6, pal["pupil"])
                    g.set(hx + fx * 2.4, hy + 4.6, pal["pupil"])

    # espada embutida (ataque/bloqueio)
    if kind == "atk":
        if idx == 0:
            draw_sword(g, bx + px_ * 2.5 - fx * 2.0, by - 2.0, -fx * 0.5 - px_ * 0.2, -1.0, 8)
        elif idx == 1:
            draw_sword(g, bx + fx * 3.5, by - 1.0, fx, fy, 10)
            for a, r in ((-0.55, 11.0), (0.0, 12.5), (0.55, 11.0)):
                g.set(bx + fx * r + px_ * a * 5.0, by - 1.0 + fy * r + py_ * a * 5.0, SWORD["light"])
        else:
            draw_sword(g, bx + fx * 3.0, by, fx * 0.85, fy * 0.85 + 0.45, 8)
    elif kind == "block":
        draw_sword(g, bx + fx * 3.0, by - 1.0, 0.0, -1.0, 9)


def _draw_cat_ball(g: Grid, f, pal: dict) -> None:
    fx, fy = f
    g.ellipse(12, 13, 5.5, 5.2, pal["body"], pal["dark"])
    for side in (-1, 1):
        g.set(12 + side * 1.5, 8.6, pal["body"])
        g.set(12 + side * 2.2, 9.4, pal["body"])
    g.bezier((12 - fx * 4.0, 13 + fy * 4.0), (12 + px(f) * 6.0, 13 + py(f) * 6.0),
             (12 + px(f) * 3.0, 13 + py(f) * 7.5), pal["dark"], 2)
    for i in range(3):
        g.set(12 - fx * (8.0 + i * 2.0), 12 + fy * (6.0 + i * 2.0), pal["light"])


def _draw_cat_dead(g: Grid, pal: dict, elder: bool) -> None:
    g.ellipse(13, 15, 6.5, 3.5, pal["body"], pal["dark"])
    g.circle(6.5, 13.5, 3.8, pal["body"], pal["dark"])
    for ex in (5.0, 8.0):
        g.set(ex, 10.6, pal["body"])
        g.set(ex, 11.6, pal["body"])
    g.line(5.6, 13.6, 7.4, 13.6, pal["pupil"])
    g.line(19.5, 15.0, 23.0, 14.0, pal["dark"], 2)
    g.set(9.0, 15.8, pal["dark"])
    g.set(13.0, 16.4, pal["dark"])


def draw_dirt_tile(g: Grid) -> None:
    rng = random.Random(123)
    for y in range(16):
        for x in range(16):
            g.set(x, y, (152, 126, 88))
    for _ in range(24):
        x, y = rng.randrange(16), rng.randrange(16)
        g.set(x, y, (134, 108, 74))
    for _ in range(16):
        x, y = rng.randrange(16), rng.randrange(16)
        g.set(x, y, (166, 140, 100))
    for _ in range(5):
        x, y = rng.randrange(16), rng.randrange(16)
        g.set(x, y, (122, 112, 106))
        g.set(x + 1, y, (110, 100, 96))


def draw_lantern(g: Grid) -> None:
    # poste
    for y in range(10, 26):
        g.set(7, y, (66, 48, 36))
        g.set(8, y, (52, 36, 28))
    g.set(6, 25, (52, 36, 28))
    g.set(9, 25, (52, 36, 28))
    # lanterna de papel
    for x in range(4, 13):
        for y in range(2, 11):
            g.set(x, y, (242, 178, 102))
    for y in (4, 7):
        for x in range(4, 13):
            g.set(x, y, (212, 146, 74))
    for x in range(3, 14):
        g.set(x, 1, (44, 36, 32))
        g.set(x, 11, (44, 36, 32))
    g.set(6, 5, (252, 208, 140))
    g.set(7, 5, (252, 208, 140))
    g.set(9, 8, (252, 208, 140))


def draw_torii(g: Grid) -> None:
    verm = (198, 62, 50)
    verm_shade = (150, 44, 40)
    dark_wood = (58, 42, 38)
    stone = (70, 68, 76)
    # pilares
    for x0 in (20, 54):
        for y in range(20, 68):
            for x in range(x0, x0 + 7):
                g.set(x, y, verm if x < x0 + 5 else verm_shade)
        for x in range(x0 - 1, x0 + 8):
            g.set(x, 68, stone)
            g.set(x, 69, stone)
    # kasagi (viga superior) + shimaki
    for x in range(6, 74):
        g.set(x, 8, dark_wood)
        g.set(x, 9, dark_wood)
        g.set(x, 10, verm)
        g.set(x, 11, verm)
        g.set(x, 12, verm_shade)
    for x in (6, 7, 72, 73):
        g.set(x, 7, dark_wood)
    # nuki (viga secundária)
    for y in (24, 25, 26):
        for x in range(14, 66):
            g.set(x, y, verm if y < 26 else verm_shade)
    # gakuzuka (pilar central entre vigas)
    for y in range(26, 40):
        for x in range(38, 42):
            g.set(x, y, verm_shade if x > 39 else verm)
    for y in range(13, 20):
        for x in range(38, 42):
            g.set(x, y, verm_shade if x > 39 else verm)


def px(f):
    return -f[1]


def py(f):
    return f[0]


# ---------------------------------------------------------------------------
# Inimigo (imp sombrio)
# ---------------------------------------------------------------------------

def draw_imp(g: Grid, f, kind: str, idx: int) -> None:
    fx, fy = f
    pxx, pyy = -fy, fx
    bob = 0.0 if (kind == "idle" and idx == 0) else (-0.8 if kind == "idle" else 0.0)
    cx, cy = 12.0, 12.0 + bob
    squash = 5.2
    windup_deep = kind == "windup" and idx >= 1
    if kind == "windup":
        squash = 4.4 if windup_deep else 4.8
        cy += 1.0 if windup_deep else 0.5
    if kind == "hit":
        squash = 4.2
    if kind == "attack":
        cx, cy = 12 + fx * 2.0, 12 + fy * 2.0
    if kind == "death":
        g.ellipse(12, 16.5, 6.8, 2.6, IMP["dark"], IMP["outline"])
        g.line(9.0, 16.2, 10.6, 16.2, IMP["pupil"])
        g.line(13.4, 16.2, 15.0, 16.2, IMP["pupil"])
        g.set(9.0, 14.8, IMP["dark"])
        g.set(15.0, 14.8, IMP["dark"])
        return

    body_col = IMP["light"] if windup_deep else IMP["body"]
    g.ellipse(cx, cy, 5.2, squash, body_col, IMP["dark"])

    # chifres
    for side in (-1, 1):
        hx_, hy_ = cx + side * 2.6, cy - squash + 0.6
        g.set(hx_, hy_ - 1.0, IMP["dark"])
        g.set(hx_ + side * 0.6, hy_ - 2.0, IMP["dark"])
        g.set(hx_, hy_, IMP["dark"])

    # olhos
    if kind == "hit":
        for side in (-1, 1):
            g.set(cx + side * 2.0 + fx, cy - 1.0, IMP["pupil"])
    else:
        big = kind == "windup"
        for side in (-1, 1):
            exx, eyy = cx + side * 2.1 + fx * 1.2, cy - 1.2 + fy * 1.0
            g.set(exx, eyy, IMP["eye"])
            g.set(exx, eyy + (1 if big else 0), IMP["eye"])
            g.set(exx + side * 0.6, eyy - 0.6, IMP["eye"] if big else IMP["pupil"])
            g.set(exx - side * 0.8, eyy - 1.2, IMP["dark"])  # sobrancelha braba

    # boca
    if kind == "attack":
        g.set(cx + fx * 2.0 - 1, cy + 2.6, IMP["pupil"])
        g.set(cx + fx * 2.0, cy + 2.8, IMP["pupil"])
        g.set(cx + fx * 2.0 + 1, cy + 2.6, IMP["pupil"])
    else:
        g.set(cx + fx * 1.6 - 1, cy + 2.6, IMP["dark"])
        g.set(cx + fx * 1.6, cy + 2.8, IMP["dark"])
        g.set(cx + fx * 1.6 + 1, cy + 2.6, IMP["dark"])

    # garras
    if kind == "windup":
        for side in (-1, 1):
            bx_, by_ = cx + side * 5.0, cy - 3.0
            for o in range(3):
                g.set(bx_, by_ - o, IMP["claw"])
                g.set(bx_ + side * o * 0.5, by_ - o, IMP["claw"])
    elif kind == "attack":
        for side in (-1, 1):
            bx_, by_ = cx + fx * 6.0 + pxx * side * 1.5, cy + fy * 5.0 + pyy * side * 1.5
            g.set(bx_, by_, IMP["claw"])
            g.set(bx_ + fx, by_ + fy, IMP["claw"])
        for i in range(2):
            g.set(cx - fx * (8.0 + i * 2.0), cy - fy * (8.0 + i * 2.0), IMP["light"])
    else:
        for side in (-1, 1):
            g.set(cx + side * 5.6, cy + 1.5, IMP["claw"])
            g.set(cx + side * 6.2, cy + 2.5, IMP["claw"])


# ---------------------------------------------------------------------------
# Tiles
# ---------------------------------------------------------------------------

def draw_grass_tile(g: Grid) -> None:
    rng = random.Random(77)
    for y in range(16):
        for x in range(16):
            g.set(x, y, (58, 106, 58))
    for _ in range(30):
        x, y = rng.randrange(16), rng.randrange(16)
        g.set(x, y, (48, 88, 48))
    for _ in range(20):
        x, y = rng.randrange(16), rng.randrange(16)
        g.set(x, y, (70, 124, 66))
    for _ in range(7):
        x, y = rng.randrange(16), rng.randrange(16)
        g.set(x, y, (88, 150, 80))
        g.set(x, y + 1, (76, 136, 72))


def draw_wall_tile(g: Grid) -> None:
    mortar = (58, 62, 72)
    base = (104, 110, 122)
    hi = (128, 134, 148)
    lo = (82, 88, 98)
    for y in range(16):
        for x in range(16):
            g.set(x, y, base)
    for x in range(16):
        g.set(x, 0, mortar)
        g.set(x, 8, mortar)
    for y in range(1, 8):
        g.set(4, y, mortar)
        g.set(12, y, mortar)
    for y in range(9, 16):
        g.set(0, y, mortar)
        g.set(8, y, mortar)
    for x in range(1, 16):
        if x not in (4, 12):
            g.set(x, 1, hi)
        if x not in (0, 8):
            g.set(x, 9, hi)
    for x in range(16):
        if x not in (4, 12):
            g.set(x, 7, lo)
        if x not in (0, 8):
            g.set(x, 15, lo)


def draw_rock(g: Grid) -> None:
    rng = random.Random(99)
    cx, cy, rx, ry = 22.0, 24.0, 16.0, 13.5
    for y in range(44):
        for x in range(44):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            d = dx * dx + dy * dy + rng.uniform(-0.08, 0.08)
            if d <= 1.0:
                col = (110, 112, 120)
                if dx < -0.25 and dy < -0.2:
                    col = (142, 146, 156)
                elif dx > 0.3 and dy > 0.25:
                    col = (82, 86, 94)
                g.set(x, y, col)
    for i in range(3):
        x0, y0 = rng.randrange(14, 30), rng.randrange(18, 30)
        g.line(x0, y0, x0 + rng.randrange(-4, 5), y0 + rng.randrange(3, 6), (60, 62, 70))
    for _ in range(6):
        x, y = rng.randrange(10, 32), rng.randrange(12, 22)
        g.set(x, y, (74, 116, 74))


# ---------------------------------------------------------------------------
# Composição e PNG
# ---------------------------------------------------------------------------

def compose(rows_spec, cell_fn, outline_color) -> dict:
    total_rows = sum(count for _, count in rows_spec)
    out: dict[tuple[int, int], tuple] = {}
    row_index = 0
    for kind, count in rows_spec:
        for r in range(count):
            for col, f in enumerate(DIRS):
                g = Grid(CELL, CELL)
                cell_fn(g, f, kind, r)
                g.outline(outline_color)
                for (x, y), c in g.pixels.items():
                    out[(col * CELL + x, row_index * CELL + y)] = c
            row_index += 1
    return out, total_rows


def write_png(path: Path, w: int, h: int, pixels: dict) -> None:
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            c = pixels.get((x, y))
            raw += bytes((c[0], c[1], c[2], 255)) if c else bytes((0, 0, 0, 0))
    def chunk(tag: bytes, data: bytes) -> bytes:
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
           + chunk(b"IDAT", zlib.compress(bytes(raw))) + chunk(b"IEND", b""))
    path.write_bytes(png)
    print(f"  {path.name} ({w}x{h})")


def write_preview(path: Path, w: int, h: int, pixels: dict, scale: int) -> None:
    out = {}
    for (x, y), c in pixels.items():
        for oy in range(scale):
            for ox in range(scale):
                out[(x * scale + ox, y * scale + oy)] = c
    write_png(path, w * scale, h * scale, out)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    preview_dir = Path(tempfile.gettempdir()) / "ak_sprite_previews"
    preview_dir.mkdir(exist_ok=True)

    print("Gerando sprites em", OUT_DIR)

    # Neko: idle 2, walk 4, atk 3, block, dodge, hit, death = 13 linhas
    neko_spec = [("idle", 2), ("walk", 4), ("atk", 3), ("block", 1),
                 ("dodge", 1), ("hit", 1), ("death", 1)]
    neko_px, neko_rows = compose(neko_spec, lambda g, f, k, i: draw_cat(g, f, k, i, NEKO), NEKO["outline"])
    write_png(OUT_DIR / "neko_sheet.png", CELL * COLS, CELL * neko_rows, neko_px)
    write_preview(preview_dir / "neko_preview.png", CELL * COLS, CELL * neko_rows, neko_px, 4)

    # Sabu: idle 2, talk 2 = 4 linhas
    sabu_spec = [("idle", 2), ("talk", 2)]
    sabu_px, sabu_rows = compose(sabu_spec, lambda g, f, k, i: draw_cat(g, f, k, i, SABU, elder=True), SABU["outline"])
    write_png(OUT_DIR / "sabu_sheet.png", CELL * COLS, CELL * sabu_rows, sabu_px)
    write_preview(preview_dir / "sabu_preview.png", CELL * COLS, CELL * sabu_rows, sabu_px, 4)

    # Inimigo: idle 2, windup 2, attack, hit, death = 7 linhas
    imp_spec = [("idle", 2), ("windup", 2), ("attack", 1), ("hit", 1), ("death", 1)]
    imp_px, imp_rows = compose(imp_spec, lambda g, f, k, i: draw_imp(g, f, k, i), IMP["outline"])
    write_png(OUT_DIR / "enemy_sheet.png", CELL * COLS, CELL * imp_rows, imp_px)
    write_preview(preview_dir / "enemy_preview.png", CELL * COLS, CELL * imp_rows, imp_px, 4)

    # Gatos NPC (aldeãos) — idle 2 + walk 4 = 6 linhas
    npc_specs = [("idle", 2), ("walk", 4)]
    NPC_WHITE = dict(NEKO, body=(233, 228, 222), light=(247, 244, 240),
                     dark=(198, 190, 182), inner=(224, 168, 160))
    NPC_BROWN = dict(NEKO, body=(158, 112, 78), light=(192, 146, 106),
                     dark=(120, 84, 56), inner=(214, 158, 140))
    for npc_name, npc_pal in (("npc_cat_white", NPC_WHITE), ("npc_cat_brown", NPC_BROWN)):
        npc_px, npc_rows = compose(npc_specs,
                                   lambda g, f, k, i, p=npc_pal: draw_cat(g, f, k, i, p),
                                   npc_pal["outline"])
        write_png(OUT_DIR / f"{npc_name}_sheet.png", CELL * COLS, CELL * npc_rows, npc_px)

    # Tiles e props da vila
    dt = Grid(16, 16)
    draw_dirt_tile(dt)
    write_png(OUT_DIR / "tile_dirt.png", 16, 16, dt.pixels)
    lt = Grid(16, 26)
    draw_lantern(lt)
    lt.outline((44, 36, 32))
    write_png(OUT_DIR / "lantern.png", 16, 26, lt.pixels)
    tr = Grid(80, 72)
    draw_torii(tr)
    tr.outline((34, 26, 24))
    write_png(OUT_DIR / "torii.png", 80, 72, tr.pixels)
    write_preview(preview_dir / "props_preview.png", 80, 72, tr.pixels, 4)

    # Tiles
    gt = Grid(16, 16)
    draw_grass_tile(gt)
    write_png(OUT_DIR / "tile_grass.png", 16, 16, gt.pixels)
    wt = Grid(16, 16)
    draw_wall_tile(wt)
    write_png(OUT_DIR / "tile_wall.png", 16, 16, wt.pixels)
    rk = Grid(44, 44)
    draw_rock(rk)
    rk.outline((40, 40, 48))
    write_png(OUT_DIR / "rock.png", 44, 44, rk.pixels)
    write_preview(preview_dir / "tiles_preview.png", 44, 44, {**rk.pixels}, 6)

    print("Previews em", preview_dir)
    print("Concluido.")


if __name__ == "__main__":
    main()
