"""Leitura/escrita de PNG sem dependencias externas (uso das ferramentas de asset).

Decoder minimalista para os formatos usados pelos packs de pixel art:
- color types 2 (RGB), 6 (RGBA), 3 (paleta com PLTE/tRNS)
- bit depth 8, sem interlace
"""

import struct
import zlib


def read_png(path) -> dict:
    data = open(str(path), "rb").read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"nao e PNG: {path}")
    pos = 8
    width = height = 0
    color_type = bit_depth = interlace = 0
    palette = []
    trns = []
    idat = b""
    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        tag = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + length]
        if tag == b"IHDR":
            width, height, bit_depth, color_type, _, _, interlace = struct.unpack(">IIBBBBB", chunk)
        elif tag == b"PLTE":
            palette = [tuple(chunk[i:i + 3]) for i in range(0, len(chunk), 3)]
        elif tag == b"tRNS":
            trns = list(chunk)
        elif tag == b"IDAT":
            idat += chunk
        elif tag == b"IEND":
            break
        pos += 12 + length

    if bit_depth != 8 or interlace != 0:
        raise ValueError(f"PNG nao suportado (depth={bit_depth}, interlace={interlace}): {path}")

    channels = {2: 3, 6: 4, 3: 1}[color_type]
    raw = zlib.decompress(idat)
    stride = width * channels
    out = bytearray(height * stride)

    prev = bytearray(stride)
    src = 0
    for y in range(height):
        ftype = raw[src]
        src += 1
        line = bytearray(raw[src:src + stride])
        src += stride
        if ftype == 1:  # Sub
            for i in range(channels, stride):
                line[i] = (line[i] + line[i - channels]) & 0xFF
        elif ftype == 2:  # Up
            for i in range(stride):
                line[i] = (line[i] + prev[i]) & 0xFF
        elif ftype == 3:  # Average
            for i in range(stride):
                left = line[i - channels] if i >= channels else 0
                line[i] = (line[i] + ((left + prev[i]) >> 1)) & 0xFF
        elif ftype == 4:  # Paeth
            for i in range(stride):
                a = line[i - channels] if i >= channels else 0
                b = prev[i]
                c = prev[i - channels] if i >= channels else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pred = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[i] = (line[i] + pred) & 0xFF
        out[y * stride:(y + 1) * stride] = line
        prev = line

    pixels: dict[tuple[int, int], tuple] = {}
    for y in range(height):
        for x in range(width):
            i = y * stride + x * channels
            if color_type == 3:
                idx = out[i]
                rgb = palette[idx]
                alpha = trns[idx] if idx < len(trns) else 255
            elif color_type == 2:
                rgb = (out[i], out[i + 1], out[i + 2])
                alpha = 255
            else:
                rgb = (out[i], out[i + 1], out[i + 2])
                alpha = out[i + 3]
            if alpha > 0:
                pixels[(x, y)] = rgb
    return {"w": width, "h": height, "pixels": pixels}


def write_png(path, w: int, h: int, pixels: dict) -> None:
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
    open(str(path), "wb").write(png)
