# Adventure Kitty — Pendências do Criador

> **Documento:** decisões e conteúdo que dependem do criador
> **Última atualização:** 11/11/2026
> **Regra:** nada daqui é implementado sem resposta; recomendações técnicas ficam marcadas como PROPOSED.

## 1. Linhas de diálogo (autoria do criador)

| ID | Onde | Estado | O que se precisa |
|---|---|---|---|
| DIA-01 | `data/dialogue/house_intro.tres` (10 falas Sabu/Neko) | **PROVISÓRIO** | Roteiro definitivo do primeiro diálogo (a conversa da casa). N25: a fala sobre sachês já foi corrigida; o resto continua placeholder |
| DIA-02 | `data/dialogue/opening_narration.tres` (8 blocos de narração) | **PROVISÓRIO** | Narração definitiva da abertura (roteiro v1.1 em `docs/narrative/OPENING_CUTSCENE.md` — aguarda seu acerto fino, incluindo a Parte III que pediu revisão) |
| DIA-03 | Baú (recompensa) | **PLACEHOLDER** | Nome/descrição do item de baú ("Recompensa do Baú" é genérico) e qual conteúdo os baús guardam |
| DIA-04 | Tutoriais (G11 — carrossel pulável) | NÃO INICIADO | Textos dos pop-ups de tutorial, quando essa fase começar |
| DIA-05 | Diálogos dos nove futuros sábios (N23/N28) | FUTURO | Um personagem por reino; sem nomes/definições ainda (O31) |

## 2. Perguntas sobre o jogo (decisões)

| ID | Assunto | Pergunta | Recomendação técnica |
|---|---|---|---|
| PD-01 | Yarn Spinner | **BLOCKED (11/11/2026)** — protótipo não realizável: a versão GDScript (a compatível) não tem repositório localizável nem licença declarada (página de instalação 404); a versão C# é MIT verificada, mas exige o build .NET da Godot (incompatível com nosso projeto GDScript-only). Tabela comparativa em TECHNICAL_DESIGN §Diálogos. **Reavaliar** quando a versão GDScript publicar fonte/licença — ou se ramificação virar necessidade narrativa definida antes disso |
| PD-01a | Yarn Spinner | Gatilhos de reavaliação: (a) runtime GDScript publicado com licença e fonte; (b) necessidade definida de ramificação/variáveis nos diálogos (hoje as necessidades definidas — casa, narração — são lineares) | Reavaliar PR20 |
| PD-02 | Diálogo visual | Aprovar a composição atual contra a referência OoT Remake? (foto `05_dialogo.png`) | Sim — estrutura pronta para ajustes finos |
| PD-03 | Recompensa do baú | Que item/conteúdo os baús concedem? | Placeholder até decisão |
| PD-04 | Sprites de postura | Nenhum sprite de barra de postura foi fornecido (HUD usa retângulo) | Criar `ui_posture_*` no mesmo estilo |
| ~~PD-05~~ | ~~N25~~ **RESOLVIDO (Q13, 12/11/2026):** Kirigakure (1º) e Oásis de Zuleida (4º) ficam sem sachê; seus chefes protegem uma habilidade e um equipamento |
| PD-06 | Minimapa | Marcadores do jogador/objetivos sobre o pergaminho: estilo e dados? | Desenhar pontos sobre o `ui_map_locked` quando G28 avançar |
| PD-07 | Combate | AK-006/D3: duração do cooldown do parry (0,5 s PROPOSTO — O33) | Playtest decide |

## 3. Assets pendentes de você

| PD-09 | Q13: qual chefe (Kirigakure/Zuleida) protege a **habilidade** e qual o **equipamento** | Não inventado pelo GLM; aguarda definição |

| PD-08 | Re-download manual dos packs 3D CC0 | Os downloads do Quaternius são por modal/itch.io (não automatizáveis); `assets/temporario/` foi removido após preservação das licenças (`docs/licenses/assets-3d-pack/`) | Baixar de quaternius.com: `packs/universalanimationlibrary2.html` e `packs/stylizednaturemegakit.html` |

- Sprites de postura (PD-04).
- Qualquer revisão da referência OoT aplicada ao diálogo (PD-02).


## 4. Classificação dos parâmetros atuais (12/11/2026)

Os valores abaixo são **adotados como referência atual** pelo criador — não são
pendências nem "aguardando playtest obrigatório"; podem ser ajustados apenas por
decisão dele em etapas de polimento (sem alegar validação experimental até que
ocorra): postura de inimigo fraco 30–40 (protótipo: 40) · Pílula Curativa 4
cargas ~40% da vida máxima · XP de inimigo fraco 8–15 (protótipo: 10) · ataque
carregado ~0,7 s (2× dano / 1,5× postura) · arco ~50% dano, recarga 4–6 s ·
debounce da roda ~150 ms · cooldown do parry 0,5 s do início da tentativa (Q1).

## 5. Próxima entrega do criador (não é pendência a inventar)

A especificação completa de **árvore de habilidades** (habilidades, custo por
tier, ordem de desbloqueio), **pontos por nível/teto** e **lojas (incl. a da
primeira ilha)** será fornecida pelo criador — XP, Crunchies e preços serão
integrados em conjunto nessa entrega. Enquanto isso, preservar as decisões
G22–G24 e não preencher lacunas por conta própria.
