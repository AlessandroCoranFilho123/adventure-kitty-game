#!/usr/bin/env python3
"""Gera docs/decisions/CANON_SUMMARY.md — somente decisões CONFIRMED.

Consumo leve para agentes: o canon sem o debate (PROPOSED/OPEN/DEPRECATED).
Reexecutar após qualquer mudança nas fontes:

  python tools/generate_decisions.py && python tools/generate_canon_summary.py

Entradas CONFIRMED de todos os namespaces, agrupadas; rótulos curtos A1–A6
aparecem como remissão à decisão que os define.
"""
import json
import os
import re
import sys
from collections import Counter, OrderedDict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REG_PATH = os.path.join(ROOT, "docs", "decisions", "decisions.json")
OUT_MD = os.path.join(ROOT, "docs", "decisions", "CANON_SUMMARY.md")

GROUP_TITLES = OrderedDict([
    ("D", "Decisões de combate e produto (D)"),
    ("G", "Rodadas do criador (G)"),
    ("N", "Narrativa e lore (N)"),
    ("O", "Questões encerradas (O)"),
    ("Q", "Perguntas respondidas (Q)"),
    ("R", "Anotações e reafirmações (R)"),
    ("M", "Milestones e habilidades (M)"),
    ("P", "Decisões de produção e projeto (P)"),
    ("T", "Decisões técnicas (T)"),
    ("V", "Direção visual (V)"),
    ("A", "Rótulos curtos do Bloco A/B (A)"),
    ("PR", "Propostas aprovadas (PR)"),
    ("PD", "Pendências resolvidas (PD)"),
    ("DIA", "Conteúdo de diálogo entregue (DIA)"),
])

ALIAS_PREFIX_RE = re.compile(r"^Rótulo curto \(Bloco A/B\) da decisão "
                             r"(\S+) — (.*)$")


def sort_key(entry: dict) -> tuple:
    m = re.match(r"^([A-Z]+)-?(\d+)([a-z]?)$", entry["id"])
    return (m.group(1), int(m.group(2)), m.group(3))


def main() -> int:
    with open(REG_PATH, encoding="utf-8") as f:
        reg = json.load(f)
    canon = [d for d in reg["decisions"] if d["status"] == "CONFIRMED"]
    canon.sort(key=sort_key)

    lines = [
        "# Adventure Kitty — Resumo Canônico (CONFIRMED)",
        "",
        f"> **GERADO** por `tools/generate_canon_summary.py` a partir de "
        f"`decisions.json` (fontes: DECISIONS.md + PENDING_DECISIONS.md) — "
        f"**não editar à mão**.",
        f"> {len(canon)} de {len(reg['decisions'])} decisões são canon "
        f"(CONFIRMED). Validação: `python tools/validate_decisions.py`.",
        f"> Atualizado em: {reg['updated']}",
        "",
    ]
    for prefix, title in GROUP_TITLES.items():
        group = [d for d in canon
                 if re.match(rf"^{prefix}-?\d+[a-z]?$", d["id"])]
        if not group:
            continue
        lines += [f"## {title}", ""]
        for d in group:
            if d.get("alias_of"):
                alias_m = ALIAS_PREFIX_RE.match(d["text"])
                body = alias_m.group(2) if alias_m else d["text"]
                lines.append(f"- **{d['id']}** → **{d['alias_of']}** — {body}")
            else:
                lines.append(f"- **{d['id']}** — {d['text']}")
        lines.append("")

    with open(OUT_MD, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))

    size = os.path.getsize(OUT_MD)
    print(f"CANON_SUMMARY.md: {len(canon)} decisões canon, "
          f"{size / 1024:.1f} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
