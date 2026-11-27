# Adventure Kitty — Especificação de Integração dos Sprites de Interface

> **Projeto:** Adventure Kitty
> **Documento:** Registro de integração dos sprites de UI do criador (LibreSprite, pixel art)
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
> **Status:** Integrado e validado (ver fonte: pedido do criador de 10/11/2026)

## 1. Inspeção verificada (10/11/2026)

Todos os arquivos existem em `assets/sprites/`, RGBA 8-bit, com as dimensões
da especificação e margem transparente de 1 px confirmada nas bordas
(sonda: alpha das bordas = 0; folha de contato em `build/captures/audit/sprites_spec_sheet.png`).
A meia-vida (`ui_heart_half.png`) tem a **metade esquerda preenchida**, como especificado.

## 2. Registro por sprite

| Arquivo | Dimensões | Uso | Local | Estado |
|---|---|---|---|---|
| `ui_hotbar_primary.png` | 96×96 | Moldura do equipamento principal (espada); reutilizada como moldura dos slots do inventário | HUD canto superior direito; inventário | **Integrado/validado** |
| `ui_hotbar_secondary.png` | 80×80 | Moldura do equipamento secundário (arco), à direita da principal | HUD canto superior direito | **Integrado/validado** |
| `item_sword.png` | 64×64 | Ícone independente da espada dentro da moldura principal | HUD; inventário (futuro, por item) | **Integrado** (sem sistema de troca de equipamento — o ícone é estático até lá) |
| `item_bow.png` | 64×64 | Ícone independente do arco dentro da moldura secundária | HUD | **Integrado** (idem — G20 confirma o arco como ferramenta à distância futura) |
| `ui_heart_full.png` | 32×32 | Coração cheio (2 meios de vida) | HUD canto superior esquerdo | **Integrado/validado** |
| `ui_heart_half.png` | 32×32 | Coração meio (metade esquerda preenchida, direita cinza) | HUD | **Integrado/validado** |
| `ui_heart_empty.png` | 32×32 | Coração vazio (paleta cinza) | HUD | **Integrado/validado** |
| `ui_crunchies_icon.png` | 32×32 | Ícone da moeda **Crunchies** (peixe — D14; substitui o antigo Kibble.png) | HUD canto inferior direito, ao lado do número dinâmico | **Integrado/validado** |
| `ui_dialog_background.png` | 1090×330 | Fundo pergaminho do DialogueBox e da barra de narração da cutscene — textura esticada proporcionalmente ao painel (9-slice deformava os furos do desenho), texto em tinta escura (0.24,0.12,0.06) sobre o pergaminho | Caixa de diálogo (casa/NPCs); Barra do Cronista | **Integrado** (15/11/2026 — entrega do criador; proveniência a confirmar — PD-30) |

## 2.1. `ui_map_locked.png` — integrado como minimapa (10/11/2026) **(G49: o minimapa do HUD foi removido; o asset permanece como base da carta ilustrada no inventário)**

512×512, pergaminho-base com cantos ornamentados (conteúdo bloqueado —
G28). Exibido como **minimapa** no canto inferior esquerdo da HUD em
128×128 (escala uniforme 4:1, NEAREST), alternável com M/dpad↑
(`open_map`). Os marcadores de áreas descobertas serão desenhados sobre
o pergaminho quando o sistema de mapa existir.
`Kibble.png` (48×48) — **REMOVIDO (17/11/2026 — lixo não utilizado)** (substituído por
`ui_crunchies_icon.png`); mantido como histórico do criador.

## 3. Regras de integração aplicadas

- Molduras e ícones são elementos independentes (HUD: `Frame` + `ItemIcon`;
  inventário: uma instância da moldura por slot).
- Nenhum sprite foi redesenhado, recortado ou deformado; exibição com
  **escala uniforme 0,5** (96→48, 32→16) e filtro **NEAREST** (pixel art).
- Margens transparentes de 1 px respeitadas pelo layout.
- Corações dinâmicos: cálculo a partir de vida atual/máxima reais
  (cheio/meio/vazio por coração), sem quantidade fixa.
- Crunchies: número dinâmico (Nunito Sans/Theme), nunca incorporado à
  imagem; economia inalterada (moeda = XP × 2, −5% na morte — D14/G23).
- ~~Barra de postura permanece em retângulo~~ — **SUPERSEDED (G41): barras implementadas com sprites gerados pelo agente (PD-04)**
  fornecido** (dependência registrada — §9 da especificação).

## 4. Limitações e pendências

- Troca de equipamento não existe ainda: os ícones da espada/arco são os
  dois equipamentos confirmados (G1/G20) exibidos de forma estática até o
  sistema de equipamento ser implementado.
- Ícones de inventário por item (usar `item_sword`/`item_bow` dentro dos
  slots) entraram quando houver itens concedidos pelo gameplay.
