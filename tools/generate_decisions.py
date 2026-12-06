#!/usr/bin/env python3
"""Gera docs/decisions/decisions.json a partir das fontes canônicas:

  - docs/decisions/DECISIONS.md       (registro central de decisões)
  - docs/PENDING_DECISIONS.md         (pendências PD-xx/DIA-xx do criador)

O markdown é a fonte da verdade — este script apenas extrai os registros em
formato estruturado para consumo por agentes de IA. Rodar após qualquer
edição nas fontes:

  python tools/generate_decisions.py

Regras de extração:
  - Linhas de tabela cuja primeira célula começa com um ID (ex.: G39,
    Q1 (O33), ~~O33~~ **CONFIRMED/ENCERRADO por Q1...**, PD-01a, DIA-02)
    viram registros; o restante da primeira célula é parte do texto.
  - Status: marcadores explícitos na célula de texto (BLOCKED > SUPERSEDED/
    DEPRECATED > CONFIRMED) têm prioridade; sem marcador, vale o status
    default da seção — "(PROPOSED)" -> PROPOSED, "(OPEN)" -> OPEN, caso
    contrário CONFIRMED. No PENDING: RESOLVIDO/RESOLVIDA -> CONFIRMED.
  - Texto riscado (~~...~~) é conteúdo morto: removido do texto, mas usado
    para derivar `superseded_by` nas linhas SUPERSEDED/DEPRECATED.
  - Tabelas de índice ("Q | Vive em") e de mapeamento ("Entrada | Função")
    NÃO são decisões — ignoradas.
  - O anexo "Substituídas (DEPRECATED)" re-lista IDs já registrados: atualiza
    o status para SUPERSEDED somente quando a linha principal não foi
    re-confirmada explicitamente (ex.: O2 foi redefinida em 3D e segue
    CONFIRMED); o motivo/anexo fornece `superseded_by`.
"""
import json
import os
import re
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DECISIONS_MD = os.path.join(ROOT, "docs", "decisions", "DECISIONS.md")
PENDING_MD = os.path.join(ROOT, "docs", "PENDING_DECISIONS.md")
RESOLVED_MD = os.path.join(ROOT, "docs", "PENDING_DECISIONS_RESOLVED.md")
OUT_JSON = os.path.join(ROOT, "docs", "decisions", "decisions.json")

# ID de decisão: 1-2 maiúsculas, hífen opcional, dígitos, sufixo letra
# opcional (PD-01a). Citações nunca grudadas em letras/dígitos (evita cores
# hex como #C99A4B → "C99", tokens "1A241" e sufixos maiúsculos de hex).
ID_RE = re.compile(r"(?<![A-Za-z0-9#-])([A-Z]{1,2}-?\d+[a-z]?)(?![A-Za-z0-9])")
ROW_ID_RE = re.compile(r"^~{0,2}([A-Z]{1,2}-?\d+[a-z]?)~{0,2}\s*(.*)$")
STRIKE_RE = re.compile(r"~~(.+?)~~")
MD_BOLD_RE = re.compile(r"\*\*(.+?)\*\*")
MD_ITAL_RE = re.compile(r"(?<!\*)\*([^*]+)\*(?!\*)")
MD_CODE_RE = re.compile(r"`([^`]+)`")
DATE_RE = re.compile(r"\d{2}/\d{2}/\d{4}")
DOC_RE = re.compile(r"\b([A-Z][A-Z_]{2,})\.md\b")
# Rótulos curtos do Bloco A/B (A1–A6) anexados ao assunto da decisão D-xx.
ALIAS_RE = re.compile(r"\((A\d+)[,)]")

# Cabeçalhos de tabelas que NÃO registram decisões.
SKIP_TABLE_HEADERS = {
    ("Entrada", "Função"),     # mapeamento de gamepad (D6)
}

VALID_STATUS = {"CONFIRMED", "PROPOSED", "OPEN", "BLOCKED", "DEPRECATED",
                "SUPERSEDED"}


def read(path: str) -> str:
    with open(path, encoding="utf-8") as f:
        return f.read()


def clean_text(raw: str) -> str:
    """Remove ênfase markdown e conteúdo riscado (texto morto)."""
    text = STRIKE_RE.sub(" ", raw)
    text = MD_BOLD_RE.sub(r"\1", text)
    text = MD_ITAL_RE.sub(r"\1", text)
    text = MD_CODE_RE.sub(r"\1", text)
    text = re.sub(r"\s{2,}", " ", text).strip(" -–—")
    return text.strip()


def strike_free(raw: str) -> str:
    return STRIKE_RE.sub(" ", raw)


def extract_ids(text: str) -> list:
    seen = []
    for m in ID_RE.finditer(text):
        if m.group(1) not in seen:
            seen.append(m.group(1))
    return seen


STATUS_MARKER_WORDS = (
    "BLOCKED", "SUPERSEDED", "SUPERADO", "ENCERRADO por", "DEPRECATED",
    "CONFIRMED", "RESOLVIDO", "RESOLVIDA", "PROPOSTO", "PROPOSED",
)
PAREN_RE = re.compile(r"\(([^()]*)\)")
# Parêntese imediatamente após uma referência a outra decisão ("G34 (…)",
# "**G34** (…)").
ID_BEFORE_PAREN_RE = re.compile(r"\**[A-Z]{1,2}-?\d+[a-z]?\**\s*$")
# Marcador no INÍCIO do parênteses = status da própria linha.
PAREN_MARKER_RE = re.compile(
    r"^\**\s*(BLOCKED|SUPERSEDED|DEPRECATED|CONFIRMED|RESOLVIDO|RESOLVIDA"
    r"|PROPOSTO|PROPOSED)\b"
)


def status_scan_text(text_free: str) -> str:
    """Remove do scan os marcadores de status que descrevem OUTRA decisão.

    Ex.: N34 cita "G34 (distribuição: jogo pago — DEPRECATED)" — o
    DEPRECATED pertence ao G34, não ao N34 (que é CONFIRMED).
    """
    out = text_free
    for m in PAREN_RE.finditer(text_free):
        inner = m.group(1)
        if not any(w in inner for w in STATUS_MARKER_WORDS):
            continue
        if PAREN_MARKER_RE.match(inner):
            continue  # marcador no início do parênteses = status desta linha
        if not ID_BEFORE_PAREN_RE.search(text_free[:m.start()]):
            continue  # parêntese não está colado a outra decisão
        out = out.replace(m.group(0), " ")
    return out


def detect_status(text_free: str, section_default: str) -> str:
    text = status_scan_text(text_free)
    if "BLOCKED" in text:
        return "BLOCKED"
    if re.search(r"SUPERSEDED|SUPERADO|superseded|ENCERRADO por", text):
        return "SUPERSEDED"
    if "DEPRECATED" in text:
        return "DEPRECATED"
    if "CONFIRMED" in text or "RESOLVIDO" in text \
            or "RESOLVIDA" in text:
        return "CONFIRMED"
    if "PROPOSTO" in text or "PROPOSED" in text:
        return "PROPOSED"
    return section_default


def section_default_for(heading: str) -> str:
    if "PROPOSED" in heading or "PROPOSTO" in heading:
        return "PROPOSED"
    if "OPEN" in heading or "aberto" in heading.lower():
        return "OPEN"
    return "CONFIRMED"


def parse_decisions_md(content: str) -> tuple:
    """Retorna (entries, dups_ignorados) — primeira ocorrência de um ID vence."""
    entries = []
    dups = []
    annex = {}            # id -> IDs que substituíram (anexo "Substituídas")
    annex_intro = []      # parágrafo introdutório do anexo
    in_annex = False
    section_default = "CONFIRMED"
    skip_table = False
    seen = set()

    for line in content.splitlines():
        heading = re.match(r"#\s+(\d+\..*)", line)
        if heading:
            section_default = section_default_for(heading.group(1))
            in_annex = "Substituíd" in heading.group(1)
            skip_table = False
            continue
        if in_annex and not line.lstrip().startswith("|") and line.strip():
            annex_intro.append(line.strip())
            continue

        if not line.lstrip().startswith("|"):
            skip_table = False
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 2 or set(cells[0]) <= set("-"):
            continue

        # Tabelas de mapeamento (gamepad): pular cabeçalho e linhas.
        if (cells[0], cells[1]) in SKIP_TABLE_HEADERS:
            skip_table = True
            continue
        if skip_table:
            continue

        id_m = ROW_ID_RE.match(cells[0])
        if not id_m:
            continue
        dec_id = id_m.group(1)
        rest_of_cell = id_m.group(2)
        closes = ""
        rest_match = re.match(r"^\s*\(([^)]+)\)\s*$", rest_of_cell)
        if rest_match:
            closes = rest_match.group(1)
            rest_of_cell = ""
        raw_text = (rest_of_cell + " " + cells[1]).strip() if rest_of_cell \
            else cells[1]

        if in_annex:
            # Anexo: motivo da substituição para o ID já registrado
            # (células "decisão original" + "motivo").
            annex.setdefault(dec_id, []).extend(
                extract_ids(strike_free(" ".join(cells[1:]))))
            continue

        if dec_id in seen:
            dups.append(f"{dec_id} (linha '{raw_text[:60]}...')")
            continue
        # Linha-remissão do índice ("Q26 | Linha Q26 acima...").
        if re.match(r"^Linha\s+[A-Z]{1,2}-?\d+\s+acima", raw_text):
            continue
        seen.add(dec_id)

        source = cells[-1] if len(cells) >= 3 and cells[-1] != cells[1] else ""
        free = strike_free(raw_text)
        status = detect_status(free, section_default)
        # Rótulo curto (Bloco A/B): "**(A4)**" no início do texto da D-xx.
        # Detectado aqui para (a) não confundir o próprio rótulo com um
        # "superseded_by" e (b) registrar o alias no pós-processamento.
        alias_id = ""
        if dec_id.startswith("D"):
            alias_m = ALIAS_RE.search(free[:80])
            if alias_m:
                alias_id = alias_m.group(1)
        superseded_by = []
        if status in ("SUPERSEDED", "DEPRECATED"):
            superseded_by = [i for i in extract_ids(free)
                             if i != dec_id and i != alias_id][:3]
        closes_m = re.match(r"^([A-Z]{1,2}-?\d+[a-z]?)\s*\(([^)]+)\)\s*$",
                            cells[0].replace("~~", "").strip())
        closes = closes_m.group(2) if closes_m else closes
        entries.append({
            "id": dec_id,
            "status": status,
            "date": (DATE_RE.findall(free) or [""])[-1],
            "source": clean_text(source),
            "text": clean_text(raw_text),
            "closes": closes,
            "alias_of": "",
            "superseded_by": superseded_by,
            "docs_affected": list(dict.fromkeys(DOC_RE.findall(raw_text)))[:5],
        })

    # Anexo "Substituídas": re-lista IDs já registrados. A linha principal
    # sem re-confirmação explícita vira SUPERSEDED (ex.: G4/V4, migração 3D);
    # com re-confirmação (ex.: O2 redefinida em 3D), permanece como está.
    intro = " ".join(annex_intro)
    annex_members = set(annex)
    for entry in entries:
        if entry["id"] not in annex:
            continue
        annex_ids = annex[entry["id"]]
        if "CONFIRMED" in strike_free(entry["text"]) or \
                entry["status"] in ("DEPRECATED", "SUPERSEDED"):
            extra = [i for i in annex_ids if i != entry["id"]
                     and i not in entry["superseded_by"]]
            entry["superseded_by"] = (entry["superseded_by"] + extra)[:3]
            continue
        fragment_ids = []
        for fragment in intro.split(";"):
            if entry["id"] in fragment:
                # Sucessor = IDs do fragmento que não são siblings do anexo.
                fragment_ids = [i for i in extract_ids(fragment)
                                if i not in annex_members]
                break
        entry["status"] = "SUPERSEDED"
        entry["superseded_by"] = [i for i in dict.fromkeys(
            annex_ids + fragment_ids) if i != entry["id"]][:3]

    # Rótulos curtos A1–A6 (Bloco A/B): respostas citadas em todo o projeto
    # como atalho da decisão D-xx que as contém no assunto.
    for entry in list(entries):
        if not entry["id"].startswith("D"):
            continue
        alias_m = ALIAS_RE.search(strike_free(entry["text"])[:80])
        if not alias_m:
            continue
        entries.append({
            "id": alias_m.group(1),
            "status": entry["status"],
            "date": entry["date"],
            "source": entry["source"],
            "text": f"Rótulo curto (Bloco A/B) da decisão {entry['id']} — "
                    f"{entry['text']}",
            "closes": "",
            "alias_of": entry["id"],
            "superseded_by": entry["superseded_by"],
            "docs_affected": entry["docs_affected"],
        })
    return entries, dups


def parse_pending_md(content: str, source: str = "PENDING_DECISIONS.md") -> list:
    """PD-xx / DIA-xx de PENDING_DECISIONS.md. RESOLVIDO -> CONFIRMED."""
    entries = []
    for line in content.splitlines():
        # Prosa "Resolvidos recentemente: PD-05 (texto) · PD-08 (texto)..."
        if line.lstrip().startswith("**Resolvidos recentemente:**"):
            for seg_m in re.finditer(r"(PD-\d+[a-z]?)\s*\(([^)]+)\)", line):
                segment = seg_m.group(2)
                entries.append({
                    "id": seg_m.group(1),
                    "status": "CONFIRMED",
                    "date": (DATE_RE.findall(segment) or [""])[-1],
                    "source": source,
                    "text": f"Resolvido recentemente — {clean_text(segment)}",
                    "closes": "",
                    "alias_of": "",
                    "superseded_by": [],
                    "docs_affected": list(dict.fromkeys(
                        DOC_RE.findall(segment)))[:5],
                })
            continue
        if not line.lstrip().startswith("|"):
            continue
        if not line.lstrip().startswith("|"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 3:
            continue
        if not re.match(r"^(PD|DIA)-\d+[a-z]?$", cells[0]):
            continue
        # Resolvida SOMENTE quando o estado começa com RESOLVIDO/RESOLVIDA
        # (PD-30 resolve sub-itens no meio do texto e permanece OPEN).
        estado_free = strike_free(cells[2])
        if re.match(r"^~~[^~]*~~\s*\**\s*RESOLVID[OA]", cells[2]) or \
                re.match(r"^\**\s*RESOLVID[OA]", estado_free):
            status = "CONFIRMED"
        elif "BLOCKED" in estado_free:
            status = "BLOCKED"
        else:
            status = "OPEN"
        free = estado_free
        entries.append({
            "id": cells[0],
            "status": status,
            "date": (DATE_RE.findall(free) or [""])[-1],
            "source": source,
            "text": clean_text(" — ".join(cells[1:3])),
            "closes": "",
            "alias_of": "",
            "superseded_by": [],
            "docs_affected": list(dict.fromkeys(
                DOC_RE.findall("|".join(cells[1:3]))))[:5],
        })
    return entries


def sort_key(entry: dict) -> tuple:
    m = re.match(r"^([A-Z]+)-?(\d+)([a-z]?)$", entry["id"])
    return (m.group(1), int(m.group(2)), m.group(3))


def main() -> int:
    decisions, dups = parse_decisions_md(read(DECISIONS_MD))
    decisions += parse_pending_md(read(PENDING_MD))
    if os.path.isfile(RESOLVED_MD):
        decisions += parse_pending_md(read(RESOLVED_MD), "PENDING_DECISIONS_RESOLVED.md")
    decisions.sort(key=sort_key)

    counts = Counter(d["status"] for d in decisions)
    registry = {
        "version": "3.0",
        "updated": "06/12/2026",
        "source": ["docs/decisions/DECISIONS.md", "docs/PENDING_DECISIONS.md", "docs/PENDING_DECISIONS_RESOLVED.md"],
        "counts": dict(counts),
        "decisions": decisions,
    }
    with open(OUT_JSON, "w", encoding="utf-8", newline="\n") as f:
        json.dump(registry, f, ensure_ascii=False, indent=1)
        f.write("\n")

    ids = [d["id"] for d in decisions]
    dupes = [i for i, c in Counter(ids).items() if c > 1]
    print(f"decisions.json: {len(decisions)} registros ({dict(counts)})")
    if dups:
        print("AVISO: linhas de ID repetido ignoradas (primeira vence):")
        for dup in dups:
            print(f"  {dup}")
    if dupes:
        print(f"AVISO: IDs duplicados no resultado: {dupes}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
