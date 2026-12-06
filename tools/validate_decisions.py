#!/usr/bin/env python3
"""Valida docs/decisions/decisions.json contra as fontes canônicas.

Checagens:
  1. Estrutura do JSON (campos obrigatórios, status válido, IDs únicos).
  2. `superseded_by` e `closes` apontam para IDs existentes.
  3. Sincronia com as fontes: IDs e status em DECISIONS.md/PENDING_DECISIONS.md
     (via generate_decisions.py) são exatamente os do JSON.
  4. Nenhuma pendência PD/DIA resolvida aparece como aberta.
  5. IDs de decisão citados nos docs existem no registro.

Uso: python tools/validate_decisions.py   (exit 1 em erro; 0 caso contrário)
"""
import json
import os
import re
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path.insert(0, TOOLS)
import generate_decisions as gen  # noqa: E402

REG_PATH = gen.OUT_JSON
DOC_DIRS = [os.path.join(ROOT, "docs")]
DOC_ROOT_FILES = ["AGENTS.md", "README.md"]

# Whitelist de namespaces de decisão citáveis (prefixos do registro):
# D/G/M/N/O/Q/R/T/V/A + PR + pendências PD/DIA. Fora da lista: achados de
# auditoria (P-xx, D-01, L0, E01, C12...), numeração AK-xxx do log técnico,
# WS-xxx do site e licenças (CC0) — não são decisões.
DECISION_CIT_RE = re.compile(r"^(DIA|PD|PR|[GNOQDRTVMA])-?\d+[a-z]?$")
# IDs com 2 dígitos zero-padded (M01, E01, D-01): itens de design/auditoria,
# nunca decisões — decisões de 1 letra não usam zero à esquerda (D1, M6).
AUDIT_FINDING_RE = re.compile(r"^[A-Z]\d{2}$|^[A-Z]-\d{2}$")


def read(path: str) -> str:
    with open(path, encoding="utf-8") as f:
        return f.read()


def doc_files() -> list:
    files = []
    for d in DOC_DIRS:
        for root, dirs, names in os.walk(d):
            dirs[:] = [x for x in dirs if x != "archive"]
            for name in names:
                if name.endswith(".md"):
                    files.append(os.path.join(root, name))
    for rel in DOC_ROOT_FILES:
        path = os.path.join(ROOT, rel)
        if os.path.isfile(path) and path not in files:
            files.append(path)
    return files


def is_decision_citation(cit: str) -> bool:
    if AUDIT_FINDING_RE.match(cit):
        return False
    return bool(DECISION_CIT_RE.match(cit))


def main() -> int:
    errors = []
    reg = json.loads(read(REG_PATH))
    decisions = reg.get("decisions", [])
    by_id = {}
    for d in decisions:
        if not all(k in d and d[k] for k in ("id", "status", "text")):
            errors.append(f"registro sem id/status/text: {d}")
            continue
        if d["id"] in by_id:
            errors.append(f"ID duplicado no JSON: {d['id']}")
        by_id[d["id"]] = d
        if d["status"] not in gen.VALID_STATUS:
            errors.append(f"{d['id']}: status inválido '{d['status']}'")

    # 2. Referências internas.
    for d in decisions:
        for ref in d.get("superseded_by", []):
            if ref not in by_id:
                errors.append(f"{d['id']}: superseded_by aponta para "
                              f"'{ref}', que não existe")
        closes = d.get("closes", "")
        if closes and closes not in by_id:
            errors.append(f"{d['id']}: closes '{closes}' não existe")

    # 3+4. Sincronia com as fontes (IDs e status) e PD resolvido ≠ aberto.
    expected = gen.parse_decisions_md(read(gen.DECISIONS_MD))[0]
    expected += gen.parse_pending_md(read(gen.PENDING_MD))
    if os.path.isfile(gen.RESOLVED_MD):
        expected += gen.parse_pending_md(read(gen.RESOLVED_MD), "PENDING_DECISIONS_RESOLVED.md")
    exp_by_id = {e["id"]: e for e in expected}
    missing = sorted(set(exp_by_id) - set(by_id))
    extra = sorted(set(by_id) - set(exp_by_id))
    if missing:
        errors.append(f"IDs nas fontes ausentes no JSON "
                      f"(reexecute generate_decisions.py): {missing}")
    if extra:
        errors.append(f"IDs no JSON que não estão nas fontes: {extra}")
    for pid, e in exp_by_id.items():
        if pid in by_id and e["status"] != by_id[pid]["status"]:
            errors.append(f"{pid}: status na fonte é {e['status']}, "
                          f"no JSON é {by_id[pid]['status']}")

    # 5. Citações em docs existem no registro.
    unknown = set()
    for path in doc_files():
        rel = os.path.relpath(path, ROOT)
        for m in gen.ID_RE.finditer(read(path)):
            cit = m.group(1)
            if not is_decision_citation(cit) or cit in by_id:
                continue
            unknown.add((cit, rel))
    for cit, rel in sorted(unknown):
        errors.append(f"citação '{cit}' em {rel} não existe no registro")

    counts = {}
    for d in decisions:
        counts[d["status"]] = counts.get(d["status"], 0) + 1
    print(f"decisions.json: {len(decisions)} registros | {counts}")
    if errors:
        print(f"FALHOU — {len(errors)} problema(s):")
        for e in errors:
            print(f"  ERRO: {e}")
        return 1
    print("OK — registro íntegro (estrutura, referências, fontes, citações)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
