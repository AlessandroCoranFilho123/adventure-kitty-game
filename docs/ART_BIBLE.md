# Adventure Kitty — Art Bible

> **Projeto:** Adventure Kitty
> **Documento:** Art Bible
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
> **Status:** Direção confirmada + parâmetros técnicos em aberto
> **Referências:** PRODUCT_DEFINITION.md, GDD.md, TECHNICAL_DESIGN.md

---

# 1. Objetivo

Este documento define a direção de arte de Adventure Kitty. As decisões de direção geral estão confirmadas; os parâmetros técnicos (resoluções, tiles, escalas e paletas) permanecem em aberto até validação com testes visuais reais.

# 2. Direção visual geral

**Status: CONFIRMED — migração 3D (ADR-012, 05/11/2026), estilo/pipeline (G31, 07/11/2026) e **técnica de estilo (G39, 17/11/2026)**; OPEN — parâmetros finos do guia (Fase 2 do pipeline de assets)**

- Jogo **3D** com câmera em terceira pessoa atrás de Neko.
- ~~O estilo 3D definitivo não foi decidido~~ **CONFIRMED (G31, 07/11/2026): estilizado, geometria simples e legível, escala humana, assets gratuitos adaptados com padronização; sem realismo excessivo.**
- **CONFIRMED (G39, 17/11/2026): a técnica de estilo oficial é CEL SHADING inspirado em The Legend of Zelda: The Wind Waker** — toon shading em bandas + outline (contorno de tinta), cores saturadas e quentes, silhuetas legíveis; **proporções estilizadas sem chibi** (escala humana — G14). Referência de leitura de combate e exploração a partir da câmera third-person. Implementação via shader toon próprio no renderizador Compatibility (sem migração — Q19). O26 (estilo) ENCERRADO.
- Referência de experiência de câmera e combate: **Sekiro: Shadows Die Twice** — terceira pessoa com lock-on, preservando identidade própria.
- ~~Referência conceitual de densidade: Eastward~~ **V3 DEPRECATED (G31)** — Eastward era referência do 2D; identidade visual 3D própria.
- Referência de estrutura e linguagem de aventura: The Legend of Zelda: A Link to the Past.
- O criador pretende investir fortemente em detalhes visuais: cenários ricos, elementos decorativos, variações de iluminação, efeitos ambientais, animações expressivas e boa composição.
- A quantidade de detalhes **não pode** prejudicar a leitura do cenário, a identificação dos inimigos ou a visibilidade dos ataques a partir da câmera third-person.
- A identidade de Neko (gato antropomórfico laranja) e do mundo deve ser preservada na transição para 3D.

# 3. Requisitos confirmados de representação

| Requisito | Definição |
|---|---|
| Animações | Personagens 3D animados por esqueleto (`Skeleton3D` + `AnimationPlayer`/`AnimationTree`), com facing contínuo |
| Aplicação | Movimento, ataques, defesa, parry, esquiva, dano, morte, interações; chefes e NPCs quando aplicável |
| Neko | Gato antropomórfico laranja, identidade consistente em todas as representações |
| Câmera | Third-person: atrás de Neko, controle livre na exploração, lock-on no combate; o inimigo travado permanece legível e enquadrado; colisão com geometria |

**Status: OPEN — parâmetros técnicos (3D)**

- Parâmetros finos do guia de estilo (paleta em hex, orçamento de triângulos, outline) — PROPOSTO no `docs/asset_production/ASSET_PIPELINE.md` (Parte I), aguardando aprovação do criador.
- Proporções e escala dos personagens 3D.
- Rig e conjunto de animações por personagem.
- Paletas e materiais definitivos.
- Distância/FOV definitivos da câmera; sensibilidade padrão (O28).
- Regras de iluminação, sombras e pós-processamento.
- Tipografia e aparência da UI.

Esses valores devem ser escolhidos testando enquadramentos com placeholders 3D. O critério principal é a legibilidade do combate aliada à exploração. Não escolher valores definitivos por conveniência.

# 4. Requisitos técnicos de renderização

**Status: aposentado junto com a pixel art (ADR-012) — substituído por TECHNICAL_DESIGN.md 16**

As regras de pixel art (nearest-neighbor, pixel grid, escalonamento inteiro) eram específicas da direção 2D e foram removidas com ela. Novos requisitos técnicos de renderização 3D serão definidos com a decisão de estilo (O26).

# 5. Fluxo de produção de assets

**Status: CONFIRMED**

1. ~~Gerar concept art com IA.~~ **Q20 (12/11/2026): pipeline de assets 3D atual = fontes CC0/CC-BY verificadas (ver ASSET_REGISTRY §2.6) + modelagem própria para personagens; o fluxo de concept por IA está deprecado pelo G31.**
2. Avaliar e selecionar os conceitos.
3. Adaptar os conceitos à direção artística do jogo (modelos 3D, materiais, animação).
4. Edição manual somente quando necessário, especialmente para correção de detalhes.

A IA acelera a concepção visual; ela não elimina validação. Uma imagem ou modelo gerado não é automaticamente um asset final.

## 5.1. Validação obrigatória de assets

Todo asset final precisa respeitar:

- Proporções e escala coerentes com o padrão do projeto.
- Materiais e paleta consistentes com a direção visual.
- Direções de animação coerentes (esqueleto compartilhável quando aplicável).
- Consistência entre quadros/frames de animação.
- Requisitos técnicos da Godot (importação de modelos, materiais, sombras).
- Viabilidade de animação e desempenho (polycount/triângulos conforme o estilo definido).
- Direitos de uso comercial da ferramenta geradora.

## 5.2. Registro

Todo asset deve ser registrado em ASSET_REGISTRY.md com origem, ferramenta e condições de uso. Assets de terceiros ou gerados por IA exigem registro de proveniência.

# 6. Placeholders do protótipo

**Status: CONFIRMED — política do protótipo 3D**

O protótipo 3D utiliza **primitivas legíveis** (cápsulas com orelhas cone para Neko, cápsula inimiga, espada em caixa com arco de golpe procedural, telegraph "!" em Label3D, barras de vida/postura em billboards) para validar movimento, câmera, lock-on, combate, proporções e colisão. Placeholders:

- Não são assets finais e não definem a identidade visual do produto.
- Devem ser suficientemente legíveis para validar leitura de telegraphs, facing, lock-on e feedback (requisito da migração).
- Devem ser substituídos conforme os packs 3D integrados (Quaternius/Kenney CC0 — ver ASSET_REGISTRY §2.5) e os personagens com modelagem própria (Q20) forem produzidos (O26).
- Os placeholders 2D do protótipo anterior foram removidos junto com a implementação 2D (histórico Git).

# 7. Ferramentas

**Status: CONFIRMED — preferência por gratuitas; pipeline 3D definitivo depende de O26**

- **Blender (CONFIRMED — PR19): modelagem por script** (`tools/blender/`, `docs/asset_production/ASSET_PIPELINE.md`, Parte III).
- **Blockbench (CONFIRMED — 17/11/2026): texturização pixel/low-poly e acabamento 2D** sobre os modelos (GPL-3.0; fluxo em `docs/asset_production/ASSET_PIPELINE.md`, Parte IV). Divisão: Blender forma, Blockbench pinta, Godot ilumina (toon/outline — G39).
- ~~Ferramentas de geração de imagem para concept art.~~ (Q20/G31: fluxo deprecado; assets 3D = fontes CC0/CC-BY verificadas + modelagem própria para personagens — ver ASSET_REGISTRY §2.6)
- Orçamento é R$ 0,00: nenhuma ferramenta paga é dependência obrigatória; ferramentas pagas podem ser citadas como alternativa opcional.

# 8. Regras de manutenção

1. Novos padrões visuais (paleta, outline, iluminação) só entram neste documento após aprovação e validação visual.
2. Toda divergência visual entre assets deve ser corrigida ou registrada.
3. A densidade visual nunca deve comprometer a leitura do combate.
