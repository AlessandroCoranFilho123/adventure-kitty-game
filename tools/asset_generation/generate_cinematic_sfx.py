"""Gera SFX sintéticos de apoio à cutscene de abertura (placeholders — ADR-008).

Execução: python tools/asset_generation/generate_cinematic_sfx.py
Saída:    assets/audio/sfx/cinematic/*.wav

Mesma política de generate_sfx.py: apenas stdlib (wave/math/random), sem
conteúdo de terceiros, placeholders provisórios registrados em
ASSET_REGISTRY.md. Nada aqui define a identidade sonora final (O18 aberto).
"""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio" / "sfx" / "cinematic"


def write_wav(name: str, samples: list[float]) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / f"{name}.wav"
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        frames = b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples
        )
        f.writeframes(frames)
    print(f"OK {path.relative_to(OUT.parents[2])}")


def bell(freq: float, seconds: float, decay: float = 3.0) -> list[float]:
    n = int(RATE * seconds)
    return [
        (
            math.sin(2 * math.pi * freq * t / RATE) * math.exp(-decay * t / RATE)
            + 0.4 * math.sin(2 * math.pi * freq * 2.01 * t / RATE) * math.exp(-decay * 1.8 * t / RATE)
            + 0.2 * math.sin(2 * math.pi * freq * 2.99 * t / RATE) * math.exp(-decay * 2.6 * t / RATE)
        ) * 0.5
        for t in range(n)
    ]


def drone(seconds: float, freq_a: float = 55.0, freq_b: float = 57.3) -> list[float]:
    n = int(RATE * seconds)
    out = []
    for t in range(n):
        env = min(1.0, t / (RATE * 0.8)) * min(1.0, (n - t) / (RATE * 0.8))
        s = (
            math.sin(2 * math.pi * freq_a * t / RATE)
            + math.sin(2 * math.pi * freq_b * t / RATE)
            + 0.3 * math.sin(2 * math.pi * freq_a * 2 * t / RATE)
        )
        out.append(s * 0.18 * env)
    return out


def whoosh(seconds: float) -> list[float]:
    n = int(RATE * seconds)
    random.seed(7)
    state = 0.0
    out = []
    for t in range(n):
        k = t / n
        # ruído com "filtro" rudimentar de média móvel e envolvente em arco
        cutoff = 0.02 + 0.30 * math.sin(math.pi * k)
        state += (random.uniform(-1, 1) - state) * cutoff
        env = math.sin(math.pi * k) ** 1.5
        out.append(state * env * 0.9)
    return out


def chime(freq: float = 1320.0, seconds: float = 0.5) -> list[float]:
    n = int(RATE * seconds)
    return [
        (
            math.sin(2 * math.pi * freq * t / RATE)
            + 0.5 * math.sin(2 * math.pi * freq * 1.5 * t / RATE)
        )
        * math.exp(-7.0 * t / RATE)
        * 0.45
        for t in range(n)
    ]


def thud(seconds: float = 0.22) -> list[float]:
    n = int(RATE * seconds)
    random.seed(3)
    state = 0.0
    out = []
    for t in range(n):
        k = t / n
        state += (random.uniform(-1, 1) - state) * 0.08
        env = math.exp(-9.0 * k) * (1.0 - k)
        s = state * env * 0.9 + math.sin(2 * math.pi * 70 * t / RATE) * env * 0.5
        out.append(s)
    return out


def main() -> None:
    write_wav("bell", bell(660.0, 1.6))
    write_wav("bell_deep", bell(220.0, 2.6, decay=1.8))
    write_wav("drone_dark", drone(3.5))
    write_wav("whoosh_long", whoosh(1.8))
    write_wav("chime", chime())
    write_wav("thud", thud())


if __name__ == "__main__":
    main()
