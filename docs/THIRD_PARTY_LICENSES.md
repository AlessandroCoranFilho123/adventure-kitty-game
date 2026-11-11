# Adventure Kitty — Third-Party Licenses

> **Projeto:** Adventure Kitty
> **Documento:** Third-Party Licenses
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Registro vivo
> **Referências:** ASSET_REGISTRY.md, RELEASE_PLAN.md

---

# 1. Objetivo

Registro das licenças de todos os componentes de terceiros utilizados no desenvolvimento e no produto distribuído. Nenhum asset com licença desconhecida ou incompatível com uso comercial pode entrar no projeto.

# 2. Engine

## 2.1. Godot Engine

| Item | Definição |
|---|---|
| Componente | Godot Engine 4.7.2 Stable (`4.7.2.stable.official`) |
| Uso | Engine de desenvolvimento e runtime do jogo |
| Licença | MIT License |
| Copyright | © 2014-presente Juan Linietsky, Ariel Manzur e a comunidade Godot; © 2007-2014 Juan Linietsky, Ariel Manzur |
| Fonte | https://godotengine.org — código-fonte disponível em https://github.com/godotengine/godot |

**Obrigação de distribuição:** incluir os avisos de copyright e a licença MIT da Godot no produto distribuído (tela de créditos e/ou arquivo LICENSE distribuído com o jogo).

# 3. Ferramentas de desenvolvimento

Ferramentas de desenvolvimento não são distribuídas com o jogo, mas estão registradas por completude.

| Ferramenta | Uso | Licença |
|---|---|---|
| Git | Versionamento | GPLv2 |
| Python 3.14 | Geração de placeholders de áudio (scripts de ferramenta) | PSF License |

# 4. Assets de terceiros no jogo

## 4.1. Fontes

| Item | Definição |
|---|---|
| Componente | **Cinzel** (Bold — títulos) |
| Uso | Tipografia de títulos, logo e cabeçalhos de interface |
| Licença | SIL Open Font License 1.1 (OFL.txt incluído em `assets/fontes/Cinzel/`) |
| Copyright | Copyright © 2011–2023 Natanael Gama (cinnamon strokes) |
| Fonte | https://fonts.google.com/specimen/Cinzel |
| Obrigação de distribuição | Incluir a licença OFL e o aviso de copyright no produto distribuído; não vender as fontes isoladamente |

| Item | Definição |
|---|---|
| Componente | **Nunito Sans** (Variable — textos) |
| Uso | Tipografia de textos corridos, botões, diálogos, HUD e descrições |
| Licença | SIL Open Font License 1.1 (OFL.txt incluído em `assets/fontes/Cinzel,Nunito_Sans/Nunito_Sans/`) |
| Copyright | Copyright © 2014–presente The Nunito Sans Project Authors |
| Fonte | https://fonts.google.com/specimen/Nunito+Sans |
| Obrigação de distribuição | Incluir a licença OFL e o aviso de copyright no produto distribuído; não vender as fontes isoladamente |

## 4.1. Bases usadas para derivação (04/11/2026)

Packs baixados pelo criador e usados **apenas como base** para versões derivadas modificadas (ASSET_REGISTRY.md §2.3). **Os packs originais não estão no repositório e não serão distribuídos.**

| Base | Uso | Licença / condição |
|---|---|---|
| **32rogues** (Seth Boyles, 2024) | Avaliado; nenhum derivado nesta rodada | Texto da licença no pack: uso comercial e não comercial permitido (exceto NFT/blockchain); **modificar permitido**; **não redistribuir nem revender**; proibido uso em IA/ML |
| **Cute Fantasy Free** (casa, árvore, cerca, baú) | Base dos derivados recoloridos da vila | Sem arquivo de licença no pack; tratada como **não-redistributiva** conforme orientação do criador |
| Pixel Crawler Free / Tiny RPG Character Pack (Soldier&Orc) / SuperRetroWorld / packs de UI (FreeUI, UiCozyFree, PastelUIFree, MediavelFree, FreeHorrorUi, FreeDemo, freefantasy) e breakable pots | Avaliados; **não utilizados** nesta rodada | Sem arquivo de licença; tratados como **não-redistributivos** |

**Regra:** antes do lançamento comercial, rever cada base derivada (RELEASE_PLAN.md) — se a licença proibir derivados distribuídos, refazer o asset de forma independente. Nenhum pack original entra no repositório.

## 4.2. Registro para assets futuros

Quando assets de terceiros forem adicionados diretamente ao jogo (sem derivação), registrar cada um aqui com:

```text
Asset:            ...
Tipo:             fonte | música | sfx | textura | plugin | outro
Autor/Origem:     ...
Licença:          ...
Uso comercial:    ...
Atribuição:       exigida | não exigida
Modificação:      permitida | não permitida
Registro:         data e responsável
```

# 5. Regras de conformidade

1. Software gratuito não implica asset livre: sempre verificar a licença do recurso utilizado.
2. Não utilizar sprites, músicas, personagens, mapas ou qualquer conteúdo protegido dos jogos de referência (Zelda, Sekiro, Nine Sols, Eastward).
3. Não utilizar assets de proveniência desconhecida.
4. Plugins da Godot exigem avaliação de licença, manutenção e compatibilidade (PROJECT_RULES.md 10).
5. Materiais gerados por IA exigem verificação dos termos de uso comercial da ferramenta.
6. Antes de cada release, rever esta lista integralmente (RELEASE_PLAN.md).


# Assets 3D — pacotes preservados (CC0 — 10/11/2026)

Os pacotes baixados para avaliação (`assets/temporario/`, agora removidos após
a extração da documentação — cópias em `docs/licenses/assets-3d-pack/`) são
**CC0 1.0 (domínio público)**, portanto sem restrições de uso mesmo no escopo
pessoal (D15). Atribuições registradas:

| Pacote | Autor | Licença | Conteúdo relevante | Fonte de re-download |
|---|---|---|---|---|
| Stylized Nature MegaKit (Standard, 68/116 modelos) | Quaternius | CC0 1.0 | Natureza FBX (árvores, pedras, plantas) — `quaternius_stylized_nature_megakit_standard_license.txt` | quaternius.com |
| Model Kit / Universal Animation Library 2 (+ manequins fêmea/masculina com rig compartilhado) | Kenney | CC0 1.0 | Modelos em 5 formatos + biblioteca de animações para retargeting — `kenney_*.txt/.url` | kenney.nl |
| Arcos/arquitetura | Nobiax (Yughues) | CC0 1.0 | Arch/HedgeArch e peças afins — `nobiax_readme_cc0.txt` | (Nobiax/asset packs) |

Observação: a pasta original misturava arquivos dos três autores (todos CC0);
as cópias em `docs/licenses/assets-3d-pack/` identificam cada atribuição.
