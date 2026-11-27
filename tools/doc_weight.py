#!/usr/bin/env python3
"""Mede o peso de contexto (estimativa de tokens) dos documentos lidos por
agentes: docs/*.md (exceto archive/), AGENTS.md e a skill do projeto.

Estimativa: tokens ≈ palavras × 1,35 (pt-BR custa mais que o 1,0 do inglês
por palavra; a ordem de grandeza e o RANKING não dependem do fator exato).

Uso: python tools/doc_weight.py [--all]
  --all inclui docs/archive/ (por padrão ignorado, como em .agentignore).
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOKENS_PER_WORD = 1.35


def iter_docs(include_archive: bool):
    docs_root = os.path.join(ROOT, "docs")
    for root, dirs, names in os.walk(docs_root):
        if not include_archive and "archive" in root:
            dirs[:] = []
            continue
        for name in names:
            if name.endswith(".md"):
                yield os.path.join(root, name)
    for rel in ("AGENTS.md", ".agents/skills/adventure-kitty/SKILL.md"):
        path = os.path.join(ROOT, rel)
        if os.path.isfile(path):
            yield path


def main() -> int:
    include_archive = "--all" in sys.argv
    rows = []
    total_words = 0
    for path in iter_docs(include_archive):
        text = open(path, encoding="utf-8").read()
        words = len(re.findall(r"\S+", text))
        total_words += words
        rel = os.path.relpath(path, ROOT)
        rows.append((words, os.path.getsize(path), rel))

    rows.sort(reverse=True)
    width = max(len(r[2]) for r in rows) + 2
    print(f"{'documento':<{width}}{'palavras':>10}{'~tokens':>10}{'KB':>8}")
    for words, size, rel in rows:
        tokens = int(words * TOKENS_PER_WORD)
        print(f"{rel:<{width}}{words:>10}{tokens:>10}{size / 1024:>8.1f}")
    print("-" * (width + 28))
    print(f"{'TOTAL':<{width}}{total_words:>10}"
          f"{int(total_words * TOKENS_PER_WORD):>10}")
    print(f"\nTOP 5 mais pesados:")
    for words, _, rel in rows[:5]:
        print(f"  {rel} (~{int(words * TOKENS_PER_WORD)} tokens)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
