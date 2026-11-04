"""Gerador de placeholders de audio do prototipo (ADR-008).

Produz WAVs sinteticos (sem conteudo de terceiros) para feedback de combate.
Registrados em docs/ASSET_REGISTRY.md secao 2.1.

Uso: python tools/asset_generation/generate_sfx.py
"""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUTPUT_DIR = Path(__file__).resolve().parents[2] / "assets" / "audio" / "sfx"


def write_wav(name: str, samples: list[float]) -> None:
    peak = max(1e-9, max(abs(s) for s in samples))
    scale = 0.85 / peak
    path = OUTPUT_DIR / name
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        frames = b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, s * scale)) * 32767))
            for s in samples
        )
        wav.writeframes(frames)
    print(f"  {path.name} ({len(samples) / RATE:.2f}s)")


def envelope(index: int, count: int, attack: float, decay_power: float) -> float:
    t = index / RATE
    total = count / RATE
    a = min(1.0, t / attack) if attack > 0 else 1.0
    r = max(0.0, 1.0 - t / total) ** decay_power
    return a * r


def synth(duration: float, amp: float, attack: float, decay_power: float,
          voices, noise: float = 0.0, seed: int = 1) -> list[float]:
    """voices: lista de (freq_inicio, freq_fim) — senoides com varredura."""
    rng = random.Random(seed)
    count = int(RATE * duration)
    out = []
    for i in range(count):
        progress = i / count
        sample = 0.0
        for start, end in voices:
            freq = start + (end - start) * progress
            sample += math.sin(2.0 * math.pi * freq * i / RATE)
        sample = sample / max(1, len(voices))
        if noise > 0.0:
            sample = sample * (1.0 - noise) + (rng.random() * 2.0 - 1.0) * noise
        out.append(sample * amp * envelope(i, count, attack, decay_power))
    return out


def mix(*parts: list[float]) -> list[float]:
    length = max(len(p) for p in parts)
    out = [0.0] * length
    for part in parts:
        for i, value in enumerate(part):
            out[i] += value
    return out


def generate() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    print("Gerando placeholders de audio em", OUTPUT_DIR)

    write_wav("swing.wav", synth(0.12, 0.5, 0.004, 4.0, [], noise=1.0, seed=11))
    write_wav("hit.wav", mix(
        synth(0.15, 0.8, 0.002, 3.0, [(150, 90)]),
        synth(0.10, 0.35, 0.001, 5.0, [], noise=1.0, seed=21),
    ))
    write_wav("block.wav", mix(
        synth(0.14, 0.6, 0.002, 3.0, [(320, 300)]),
        synth(0.14, 0.45, 0.002, 3.5, [(480, 440)]),
        synth(0.06, 0.2, 0.001, 5.0, [], noise=1.0, seed=31),
    ))
    write_wav("parry.wav", mix(
        synth(0.18, 0.6, 0.002, 2.5, [(700, 660)]),
        synth(0.18, 0.35, 0.002, 2.5, [(1050, 990)]),
    ))
    write_wav("perfect_parry.wav", mix(
        synth(0.30, 0.65, 0.002, 1.6, [(1200, 1180)]),
        synth(0.30, 0.40, 0.002, 1.6, [(1800, 1770)]),
        synth(0.04, 0.4, 0.001, 6.0, [], noise=1.0, seed=41),
    ))
    write_wav("posture_break.wav", mix(
        synth(0.35, 0.7, 0.003, 2.0, [(500, 100)]),
        synth(0.15, 0.3, 0.001, 5.0, [], noise=1.0, seed=51),
    ))
    write_wav("dodge.wav", synth(0.18, 0.55, 0.06, 2.5, [], noise=1.0, seed=61))
    write_wav("enemy_telegraph.wav", synth(0.35, 0.45, 0.01, 1.8, [(300, 900)]))
    write_wav("enemy_hit.wav", mix(
        synth(0.20, 0.8, 0.002, 2.5, [(110, 70)]),
        synth(0.12, 0.3, 0.001, 5.0, [], noise=1.0, seed=71),
    ))
    print("Concluido.")


if __name__ == "__main__":
    generate()
