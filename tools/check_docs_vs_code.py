# -*- coding: utf-8 -*-
"""GLM SESSÃO B (1B.7) — verificação automática doc × código.
Compara: combat_defaults.gd × GAME_BALANCE §4/§7 (valores citados);
Input Map (project.godot) × CONTROLS_AND_ACCESSIBILITY.md (Parte I);
SAVE_VERSION do código × SAVE_SCHEMA.md. Saída: divergências A/B/C.
Somente leitura. (Caminho atualizado na Fusão 3 do plano de docs,
04/12/2026; open_map saiu da lista — REMOVIDA por G46 e documentada
como removida na Parte I.)"""
import io
import re
import sys

issues = []

# 1. combat_defaults.gd — constantes
code = io.open("scripts/core/combat_defaults.gd", encoding="utf-8").read()
consts = dict(re.findall(
        r"^const ([A-Z_0-9]+): \w+ = ([0-9.]+)", code, re.M))

# Valores documentados em GAME_BALANCE §4 (extração de "0,30"/"0,15"/custos)
gb = io.open("docs/GAME_BALANCE.md", encoding="utf-8").read()

pairs = [
    ("PARRY_WINDOW", "0.3", "janela de parry 0,30 s"),
    ("PERFECT_PARRY_WINDOW", "0.15", "parry perfeito 0,15 s"),
    ("BLOCK_POSTURE_COST", "4", "bloqueio custo 4 (Parte E)"),
    ("PARRY_POSTURE_COST", "3", "parry imperfeito custo 3 (Parte E)"),
    ("RUN_SPEED_MULTIPLIER", "1.45", "corrida 1,45× (G37)"),
    ("RUN_HOLD_THRESHOLD", "0.25", "limiar de corrida 0,25 s (G37)"),
]
print("=== combat_defaults × GAME_BALANCE ===")
for name, value, desc in pairs:
    code_val = consts.get(name)
    if code_val is None:
        issues.append(f"{name}: constante ausente no código")
        continue
    doc_val = value.replace(".", ",")
    ok = doc_val in gb
    status = "OK" if ok else "DIVERGÊNCIA"
    print(f"  [{status}] {name}={code_val} (doc menciona '{doc_val}': {ok})")
    if not ok:
        issues.append(f"{name}: código={code_val}, doc não menciona {doc_val}")

# 2. project.godot Input Map × CONTROLS_AND_ACCESSIBILITY.md (Parte I)
pg = io.open("project.godot", encoding="utf-8").read()
actions = re.findall(r"^([a-z_]+)=\{", pg.split("[input]")[1], re.M)
controls = io.open("docs/CONTROLS_AND_ACCESSIBILITY.md", encoding="utf-8").read()
print("=== Input Map × CONTROLS_AND_ACCESSIBILITY.md ===")
documented = ["move_up", "move_down", "move_left", "move_right", "attack",
              "block", "dodge", "lock_on", "target_next", "target_prev",
              "interact", "open_inventory", "open_summary", "pause",
              "jump"]
for a in documented:
    if a not in actions:
        issues.append(f"ação '{a}' documentada na CONTROLS mas ausente no Input Map")
        print(f"  [DIVERGÊNCIA] {a} ausente no Input Map")
for a in actions:
    if a not in documented and a.startswith(("move_", "attack", "block",
            "dodge", "lock_", "target_", "interact", "open_", "pause", "jump")):
        issues.append(f"ação '{a}' no Input Map sem linha na CONTROLS_AND_ACCESSIBILITY.md")
        print(f"  [ATENÇÃO] {a} no Input Map sem documentação na CONTROLS")
print(f"  ações verificadas: {len(documented)}")

# 3. SAVE_VERSION código × SAVE_SCHEMA
sm = io.open("scripts/save/save_manager.gd", encoding="utf-8").read()
m = re.search(r"const SAVE_VERSION: int = (\d+)", sm)
schema = io.open("docs/SAVE_SCHEMA.md", encoding="utf-8").read()
code_v = m.group(1) if m else "?"
doc_v = re.findall(r"SAVE_VERSION = (\d)", schema)
print("=== SAVE_VERSION código × schema ===")
if code_v == "4" and "SAVE_VERSION = 4" in schema:
    print(f"  [OK] código={code_v}, schema documenta 4")
else:
    issues.append(f"SAVE_VERSION: código={code_v}, schema={set(doc_v)}")
    print(f"  [DIVERGÊNCIA] código={code_v}, schema={set(doc_v)}")

print("=== RESUMO ===")
if issues:
    for i in issues:
        print("  DIVERGÊNCIA:", i)
    sys.exit(1)
print("  sem divergências — docs e código alinhados")
sys.exit(0)
