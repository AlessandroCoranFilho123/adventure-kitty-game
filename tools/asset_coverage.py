#!/usr/bin/env python3
"""Cobertura de assets: tudo em assets/ está registrado no ASSET_REGISTRY?

Checagens:
  1. Arquivo no disco sem referência no registro  -> ERRO (nada sai do repo
     sem registro — PROJECT_RULES/ASSET_REGISTRY).
  2. Referência no registro sem arquivo no disco  -> AVISO (removidos
     intencionais ficam como histórico riscado no registro).
  3. Arquivos com proveniência a confirmar (PD-30/PD-12) — NÃO REDISTRIBUIR:
     `--gate` faz exit 1 se algum existir (usar antes de publicar/distribuir).

.arquivos .import/.uid são metadados derivados da Godot e não precisam de
registro. Caminhos com espaço são extraídos primeiro de códigos
`` `backtick` `` (convenção do próprio registro).

Uso: python tools/asset_coverage.py [--gate]
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS_DIR = os.path.join(ROOT, "assets")
REGISTRY_MD = os.path.join(ROOT, "docs", "ASSET_REGISTRY.md")

BACKTICK_RE = re.compile(r"`([^`]+)`")
PATH_RE = re.compile(r"assets/[A-Za-z0-9_./-]+")
EXT_RE = re.compile(r"\.[A-Za-z0-9]{1,8}$")  # .gdshader tem 8 chars
RESTRICTED_RE = re.compile(r"PD-12|PD-30")
UNCONFIRMED_RE = re.compile(r"a confirmar|DESCONHECIDA")


def disk_files() -> set:
    files = set()
    for root, dirs, names in os.walk(ASSETS_DIR):
        for name in names:
            if name.endswith((".import", ".uid")) or name == ".gitkeep":
                continue
            files.add(os.path.relpath(os.path.join(root, name), ROOT)
                      .replace("\\", "/"))
    return files


def registry_refs() -> tuple:
    """(refs, restricted) — paths citados e os de proveniência a confirmar.

    Um caminho que aponta para DIRETÓRIO (ex.: raiz de um pack) cobre tudo
    que está abaixo dele — o registro registra packs como unidade.
    """
    refs = set()
    restricted = set()
    with open(REGISTRY_MD, encoding="utf-8") as f:
        for line in f:
            tokens = BACKTICK_RE.findall(line) + PATH_RE.findall(line)
            for token in tokens:
                # Arquivo (com extensão) ou diretório-pack (terminando em /).
                if not token.startswith("assets/"):
                    continue
                has_ext = bool(EXT_RE.search(token.rstrip("./")))
                if not has_ext and not token.endswith("/"):
                    continue
                path = token.rstrip("/")
                refs.add(path)
                if RESTRICTED_RE.search(line) and UNCONFIRMED_RE.search(line):
                    restricted.add(path)
    return refs, restricted


def is_covered(path: str, refs: set) -> bool:
    if path in refs:
        return True
    return any(path.startswith(ref + "/") for ref in refs)


def main() -> int:
    gate = "--gate" in sys.argv
    disk = disk_files()
    refs, restricted = registry_refs()

    unregistered = sorted(p for p in disk if not is_covered(p, refs))
    stale = sorted(r for r in refs
                   if r not in disk and not any(
                       p.startswith(r + "/") for p in disk))

    print(f"assets/ no disco: {len(disk)} | paths no registro: {len(refs)} "
          f"(arquivo ou pack) | proveniência a confirmar (PD-12/PD-30): "
          f"{len(restricted)}")

    if unregistered:
        print(f"\nERRO — {len(unregistered)} arquivo(s) SEM registro "
              f"(nem por pack):")
        for path in unregistered:
            print(f"  {path}")
    else:
        print("\nOK — todo arquivo em assets/ está no ASSET_REGISTRY "
              "(individualmente ou via pack)")

    if stale:
        print(f"\nAVISO — {len(stale)} referência(s) sem arquivo no disco "
              f"(removidos históricos são esperados):")
        for path in stale[:15]:
            print(f"  {path}")
        if len(stale) > 15:
            print(f"  … +{len(stale) - 15}")

    if gate:
        present = sorted(p for p in restricted if p in disk)
        if present:
            print(f"\nGATE FALHOU — {len(present)} arquivo(s) com proveniência "
                  f"a confirmar NÃO PODEM ser redistribuídos:")
            for path in present:
                print(f"  {path}")
            return 1
        print("\nGATE OK — nenhum asset de proveniência desconhecida "
              "presente (distribuição permitida quanto a PD-12/PD-30)")

    return 1 if unregistered else 0


if __name__ == "__main__":
    sys.exit(main())
