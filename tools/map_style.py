#!/usr/bin/env python3
"""Estiliza a captura ortográfica bruta na paleta da carta ilustrada
(G59 — Fase 2). Reprodutível: mesma entrada → mesma saída.

Pipeline: contraste/saturação (remove o véu do render) → mapeamento por
nearest-color para a paleta da carta (grama/rocha/neve/água/trilha/contorno
com variantes de sombra) → contornos escuros preservados.

Entrada: build/captures/map_raw_kirigakure.png (2048², captura Godot)
Saída:   assets/ui/map_kirigakure_terrain.png

Uso: python tools/map_style.py
"""
from PIL import Image, ImageEnhance
import os

RAW = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   "build", "captures", "map_raw_kirigakure.png")
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   "assets", "ui", "map_kirigakure_terrain.png")

# Paleta da carta ilustrada (criador, G47/G59): cor base + variantes de
# sombra (as bandas do toon viram tons da paleta, preservando relevo).
PALETTE = [
    (0x46, 0x54, 0x48),  # contorno (escuro preservado)
    (0x91, 0xAA, 0x6E), (0x7A, 0x92, 0x57), (0xA5, 0xBD, 0x7F),  # grama
    (0x7B, 0x8C, 0x79), (0x5F, 0x72, 0x68), (0x93, 0xA4, 0x8F),  # rocha
    (0xF0, 0xEA, 0xD1), (0xE2, 0xD9, 0xBC),                      # neve
    (0x6E, 0xB9, 0xB5), (0x5A, 0xA3, 0xA0),                      # água
    (0xD7, 0xD4, 0x9B), (0xC4, 0xC1, 0x86),                      # trilha/terra
    (0x8A, 0x6F, 0x52), (0x6B, 0x58, 0x43),                      # madeira
    (0xE6, 0xD6, 0xAE), (0xD9, 0xD4, 0x9D),                      # pedra clara
]


def build_palette_image() -> Image.Image:
    """Paleta estendida para 256 entradas (quantize exige imagem-P)."""
    colors = list(PALETTE)
    while len(colors) < 256:
        colors.append(colors[len(colors) % len(PALETTE)])
    img = Image.new("P", (256, 1))
    img.putpalette([c for rgb in colors[:256] for c in rgb])
    return img


def main() -> int:
    raw = Image.open(RAW).convert("RGB")

    # 1) Remove o véu: contraste e saturação sobem antes do mapeamento.
    styled = ImageEnhance.Contrast(raw).enhance(1.35)
    styled = ImageEnhance.Color(styled).enhance(1.45)
    styled = ImageEnhance.Brightness(styled).enhance(0.94)

    # 2) Nearest-color para a paleta da carta (quantize em modo dither off —
    # bandas chapadas, estilo ilustrado).
    styled = styled.quantize(palette=build_palette_image(), dither=Image.NONE)
    styled = styled.convert("RGB")

    # 3) Contornos: pixels escuros do bruto continuam contorno na paleta —
    # o mapeamento já cuida (contorno é a entrada mais escura).
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    styled.save(OUT, optimize=True)
    print(f"mapa estilizado: {OUT} ({styled.size[0]}×{styled.size[1]}, "
          f"{os.path.getsize(OUT) / 1024:.0f} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
