"""Deriva versoes proprias a partir de packs de assets fornecidos pelo criador.

Os packs originais possuem licenca nao-redistributiva: NUNCA sao commitados.
Este script usa os PNGs como BASE e produz derivados modificados (recoloracao
de paleta) gravados em assets/sprites/village/. Proveniencia registrada em
docs/ASSET_REGISTRY.md e docs/THIRD_PARTY_LICENSES.md.

Uso: python tools/asset_generation/derive_from_packs.py
"""

import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from png_io import read_png, write_png  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
PACKS = ROOT / "assets"
OUT = ROOT / "assets" / "sprites" / "village"


def recolor(img: dict, table: dict) -> dict:
    out = {}
    for (x, y), c in img["pixels"].items():
        out[(x, y)] = table.get(c, c)
    return {"w": img["w"], "h": img["h"], "pixels": out}


WOOD_MAP = {
    (145, 83, 59): (78, 54, 42),    # madeira media -> madeira escura (machiya)
    (184, 111, 80): (102, 72, 54),  # madeira clara
    (116, 63, 57): (56, 38, 30),    # sombra da madeira
    (228, 166, 114): (126, 92, 66), # madeira muito clara
}

ROOF_MAP = {
    (37, 94, 95): (74, 84, 104),    # telhado teal -> telha slate
    (30, 57, 72): (50, 58, 76),     # azul escuro
    (21, 33, 50): (32, 38, 54),     # azul mais escuro
    (0, 152, 220): (196, 62, 54),   # acento azul vivo -> vermelho (cortina/lanterna)
    (43, 110, 93): (88, 112, 76),   # musgo
}

SAKURA_MAP = {
    (90, 197, 79): (240, 172, 194), # folhas claras -> flor de cerejeira
    (51, 152, 75): (214, 134, 166), # folhas medias
    (30, 111, 80): (186, 104, 142), # folhas sombra
    (19, 76, 76): (152, 80, 118),   # folhas profundas
    (9, 27, 21): (118, 62, 100),    # nucleo escuro
    (145, 83, 59): (74, 50, 38),    # tronco
    (184, 111, 80): (96, 66, 48),   # tronco claro
    (116, 63, 57): (54, 36, 28),    # tronco sombra
}

CHEST_MAP = {
    **WOOD_MAP,
    (90, 105, 136): (176, 144, 72),   # metal -> latao
    (139, 155, 180): (214, 182, 106), # metal claro -> latao claro
    (58, 68, 102): (128, 100, 54),    # metal escuro
    (94, 44, 38): (178, 58, 50),      # selo vermelho
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    preview_dir = Path(tempfile.gettempdir()) / "ak_sprite_previews"
    preview_dir.mkdir(exist_ok=True)
    print("Derivando assets proprios a partir dos packs (base nao-redistributiva)...")

    jobs = [
        ("Cute_Fantasy_Free/Outdoor decoration/House_1_Wood_Base_Blue.png",
         {**WOOD_MAP, **ROOF_MAP}, "house_machiya.png"),
        ("Cute_Fantasy_Free/Outdoor decoration/Oak_Tree.png",
         SAKURA_MAP, "tree_sakura.png"),
        ("Cute_Fantasy_Free/Outdoor decoration/Fences.png",
         WOOD_MAP, "fence.png"),
        ("Cute_Fantasy_Free/Outdoor decoration/Chest.png",
         CHEST_MAP, "chest.png"),
    ]
    for src, table, dst in jobs:
        img = read_png(PACKS / src)
        derived = recolor(img, table)
        write_png(OUT / dst, derived["w"], derived["h"], derived["pixels"])
        # preview 3x
        scaled = {}
        for (x, y), c in derived["pixels"].items():
            for oy in range(3):
                for ox in range(3):
                    scaled[(x * 3 + ox, y * 3 + oy)] = c
        write_png(preview_dir / dst, derived["w"] * 3, derived["h"] * 3, scaled)

    # Células individuais da cerca (16x16): poste vertical e trilho horizontal.
    fence = read_png(PACKS / "Cute_Fantasy_Free/Outdoor decoration/Fences.png")
    write_png(OUT / "fence_post.png", 16, 16, recolor(_cell(fence, 0, 0), WOOD_MAP))
    write_png(OUT / "fence_rail.png", 16, 16, recolor(_cell(fence, 2, 0), WOOD_MAP))
    print("Previews em", preview_dir)
    print("Concluido — packs originais permanecem fora do repositorio.")


def _cell(img: dict, col: int, row: int, cell: int = 16) -> dict:
    out = {}
    for y in range(cell):
        for x in range(cell):
            c = img["pixels"].get((col * cell + x, row * cell + y))
            if c is not None:
                out[(x, y)] = c
    return {"w": cell, "h": cell, "pixels": out}


if __name__ == "__main__":
    main()
