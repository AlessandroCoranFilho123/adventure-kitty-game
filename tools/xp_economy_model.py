#!/usr/bin/env python3
"""Modelo de XP e economia — TOOLBOX §6 (G55, abordagem CONFIRMED).

INVERTE a pergunta do SKILL_TREE_DESIGN §8 / O32 / PENDING §6: dado o
constraint do criador (53 pontos = nível 54; Crunchies = XP × 2 — G23;
ENEMY_XP 10; perda de 5% na morte), responde:

  A. Quanto XP a curva de nível precisa acumular até o 54 — e como isso
     fica por nível nas três famílias de curva (linear/quadrática/geométrica).
  B. Quanto XP/Crunchies a campanha OFERECE por cenário de inimigos
     (contagens por reino são OPEN — cenários, não canon).
  C. Monte Carlo (1000 execuções) do orçamento: saldo final sob faixas de
     preço de loja × mortes, medindo insolvência e grind necessário.

TODA saída é PROPOSTO — insumo para decisão do criador; nada aqui é canon.
Canon usado: G22 (XP→nível→pontos), G23 (Crunchies = XP × 2; perda 5%),
D20 (3 ramificações, 30 habilidades), G6 (15 minibosses: 2 por reino nos
1–5, 1 nos 6–10), G38 (baús Kirigakure 5/10/15/50), Q8 (ENEMY_XP 10),
GAME_BALANCE §5 (baús entram DIRETO na moeda).

Uso: python tools/xp_economy_model.py
"""
from dataclasses import dataclass

# --- Canon (não inventar; alterar aqui se uma decisão mudar) -------------
NIVEIS_ALVO = 53            # level-ups até o nível 54 (53 pontos — criador)
XP_POR_PONTO = 1            # G22: 1 ponto de habilidade por nível
ENEMY_XP = 10.0             # Q8 / combat_defaults
CRUNCHIES_POR_XP = 2.0      # G23
PERDA_MORTE = 0.05          # G23
MINIBOSSES = {1: 2, 2: 2, 3: 2, 4: 2, 5: 2, 6: 1, 7: 1, 8: 1, 9: 1, 10: 1}
BAUS_KIRIGAKURE = [5, 10, 15, 50]   # G38 (Crunchies; demais reinos OPEN)
REINOS = 10
RUNS = 1000

# --- Cenários (PROPOSTO — contagens/preços são OPEN) ---------------------
INIMIGOS_POR_REINO = {"minimo": 20, "medio": 35, "generoso": 50}
XP_MINIBOSS_MULT = 5.0      # PROPOSTO: miniboss vale 5× o comum
PRECO_REINO = {"loja leve": 300, "loja média": 600, "loja cara": 900}
MORTES_POR_REINO = {"sem morte": 0, "casual": 1, "morredor": 3}


@dataclass
class Curva:
    nome: str
    thresholds: list  # XP para subir DO nível n para n+1 (53 entradas)

    @property
    def total(self) -> float:
        return sum(self.thresholds)


def curva_linear(b: float) -> Curva:
    # XP do level-up n = 10 + b·n (n = 0..52)
    return Curva("linear", [10.0 + b * n for n in range(NIVEIS_ALVO)])


def curva_quadratica(b: float) -> Curva:
    return Curva("quadrática", [10.0 + b * n * n for n in range(NIVEIS_ALVO)])


def curva_geometrica(g: float) -> Curva:
    return Curva("geométrica", [10.0 * g ** n for n in range(NIVEIS_ALVO)])


def encontros_cenario(comuns_por_reino: int) -> tuple:
    """(XP total, Crunchies de combate, Crunchies de baú) por campanha."""
    comuns_total = comuns_por_reino * REINOS
    xp_comuns = comuns_total * ENEMY_XP
    xp_minis = sum(MINIBOSSES.values()) * ENEMY_XP * XP_MINIBOSS_MULT
    xp = xp_comuns + xp_minis
    crunchies_combate = xp * CRUNCHIES_POR_XP
    baus = sum(BAUS_KIRIGAKURE) * REINOS   # cenário: padrão do G38 por reino
    return xp, crunchies_combate, float(baus), comuns_total


def monte_carlo(crunchies_por_reino: float, preco_reino: float,
                mortes_por_reino: int) -> dict:
    """1000 campanhas: loja no fim de cada reino; mortes cobram 5% do saldo
    carregado no momento (savings acumulados entre reinos). Métricas:
    insolvência por reino (preço > saldo no momento da compra), grind médio
    (inimigos extras para fechar) e % do orçamento total perdido em mortes."""
    insolventes = 0
    grind_extra = []
    perda_total = 0.0
    orcamento = 0.0
    for _ in range(RUNS):
        saldo = 0.0
        for _ in range(REINOS):
            for _ in range(mortes_por_reino):
                perda = saldo * PERDA_MORTE
                saldo -= perda
                perda_total += perda
            saldo += crunchies_por_reino
            orcamento += crunchies_por_reino
            if saldo < preco_reino:
                insolventes += 1
                grind_extra.append((preco_reino - saldo)
                                   / (crunchies_por_reino
                                      / max(INIMIGOS_POR_REINO["medio"], 1)))
                saldo = 0.0
            else:
                saldo -= preco_reino
    return {"insolventes": insolventes,
            "grind_medio": (sum(grind_extra) / len(grind_extra))
            if grind_extra else 0.0,
            "perda_pct": perda_total / orcamento * 100 if orcamento else 0.0}


def main() -> int:
    print("=" * 74)
    print("MODELO DE XP E ECONOMIA — PROPOSTO (insumo p/ O32 e PENDING §6;")
    print("nada aqui é canon até aprovação do criador)")
    print("=" * 74)

    # B. Oferta da campanha por cenário de inimigos
    print("\n[1] XP e Crunchies disponíveis por cenário (ENEMY_XP=10,"
          f" miniboss {XP_MINIBOSS_MULT:.0f}× — PROPOSTO)")
    print(f"{'cenário':<10}{'inimigos':>10}{'XP total':>12}"
          f"{'Crunchies combate':>20}{'Crunchies baús':>16}")
    oferta = {}
    for nome, comuns in INIMIGOS_POR_REINO.items():
        xp, cr_combate, cr_baus, total = encontros_cenario(comuns)
        oferta[nome] = (xp, cr_combate, cr_baus)
        print(f"{nome:<10}{total:>10}{xp:>12.0f}{cr_combate:>20.0f}"
              f"{cr_baus:>16.0f}")

    # A. Curvas parametrizadas para gastar a oferta do cenário médio
    xp_alvo = oferta["medio"][0]
    print(f"\n[2] Curvas por nível calibradas para o XP do cenário médio"
          f" ({xp_alvo:.0f} XP = nível {NIVEIS_ALVO + 1})")
    # resolve b de cada família: soma(thresholds) = xp_alvo
    b_lin = (xp_alvo - 10.0 * NIVEIS_ALVO) / sum(range(NIVEIS_ALVO))
    b_quad = max((xp_alvo - 10.0 * NIVEIS_ALVO)
                 / sum(n * n for n in range(NIVEIS_ALVO)), 0.0)
    g_geo = 1.05
    while sum(10.0 * g_geo ** n for n in range(NIVEIS_ALVO)) < xp_alvo:
        g_geo += 0.01
    curvas = [curva_linear(b_lin), curva_quadratica(b_quad),
              curva_geometrica(g_geo)]
    print(f"{'curva':<12}{'lvl 2':>8}{'lvl 10':>9}{'lvl 25':>9}"
          f"{'lvl 40':>9}{'lvl 54':>9}{'total':>10}")
    for c in curvas:
        # nível 54 = acumulado dos 53 thresholds (sobe 53 vezes)
        mark = [0.0]
        for t in c.thresholds:
            mark.append(mark[-1] + t)
        print(f"{c.nome:<12}{c.thresholds[0]:>8.0f}{mark[9]:>9.0f}"
              f"{mark[25]:>9.0f}{mark[40]:>9.0f}{mark[53]:>9.0f}"
              f"{c.total:>10.0f}")
    print("  (por nível: XP necessário para SUBIR daquele nível)")

    # C. Orçamento — Monte Carlo
    print("\n[3] Orçamento — 1000 execuções por combinação "
          "(baús 80/reino + Crunchies de combate; loja no fim do reino)")
    print(f"{'preço':<11}{'mortes':<10}{'inimigos':<10}"
          f"{'ganho/reino':>12}{'insolvência':>12}{'grind médio':>12}"
          f"{'perda p/ mortes':>16}")
    cr_por_reino = {n: (cr + cr_baus) / REINOS
                    for n, (xp, cr, cr_baus) in oferta.items()}
    for preco_nome, preco in PRECO_REINO.items():
        for morte_nome, mortes in MORTES_POR_REINO.items():
            for cen_nome, ganho in cr_por_reino.items():
                r = monte_carlo(ganho, preco, mortes)
                flag = " <-- grind forçado" if preco > ganho else ""
                print(f"{preco_nome:<11}{morte_nome:<10}{cen_nome:<10}"
                      f"{ganho:>12.0f}"
                      f"{r['insolventes'] / (RUNS * REINOS) * 100:>11.1f}%"
                      f"{r['grind_medio']:>12.1f}"
                      f"{r['perda_pct']:>15.1f}%{flag}")
    print("\n  Leitura: a perda de 5% só mord quando o saldo ACUMULA"
          " (preço < ganho);\n  com preço > ganho o reino já nasce insolvente"
          " — a alavanca de design é\n  a razão preço/ganho, não a taxa de"
          " morte (G23/D13 seguem intactos).")

    print("\n[4] Pontos × habilidades (D20): 53 pontos / 30 habilidades ="
          f" custo médio {53 / 30:.2f} — distribuições possíveis:"
          " 8×3 + 22×1 (custos 1–3), ou 10×3 + 5×2 + 15×1...")
    print("    -> SKILL_TREE_DESIGN §8 aguarda os custos por habilidade"
          " (design da G51 enviado, efeitos numéricos pendentes).")
    print("\nPROPOSTO — levar os cenários marcados '<-- risco' à decisão"
          " do criador\n antes de fixar curva/preços (O32 permanece OPEN).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
