# Fontes da interface

> **Nota (09/11/2026 — D12):** este diretório **não é mais o destino das
> fontes**; o stub antigo (`main.ttf`/`title.ttf`) foi substituído pelas
> fontes reais do projeto, instaladas em `assets/fontes/`.

## Tipografia aprovada (D12)

- **Cinzel** (`assets/fontes/Cinzel/`): logotipo Adventure Kitty, títulos
  e cabeçalhos de telas. O `UiTheme` carrega o peso **Bold** estático
  (`static/Cinzel-Bold.ttf`) para títulos.
- **Nunito Sans** (`assets/fontes/Cinzel,Nunito_Sans/Nunito_Sans/`):
  menus, botões, diálogos, HUD, descrições e demais textos funcionais.
  O `UiTheme` carrega a fonte **variável**
  (`NunitoSans-VariableFont_YTLC,opsz,wdth,wght.ttf`) via `FontVariation`
  com pesos explícitos (corpo 500, botões 600).

## Configuração

Toda a tipografia é centralizada no **Theme** do Godot
(`scripts/ui3d/ui_theme.gd` — constantes `FONT_MAIN`/`FONT_TITLE`,
`BODY_WEIGHT`/`BUTTON_WEIGHT`). Nenhum controle deve carregar fontes
próprias. Licenças (OFL) junto de cada família, registradas em
`docs/THIRD_PARTY_LICENSES.md` e `docs/ASSET_REGISTRY.md`.

Texturas/ícones de interface: originais do criador em `assets/sprites/`;
derivados gerados em `assets/ui/generated/`.
