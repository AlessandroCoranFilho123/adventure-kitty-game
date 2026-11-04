# Adventure Kitty — Art Bible

> **Projeto:** Adventure Kitty
> **Documento:** Art Bible
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Direção confirmada + parâmetros técnicos em aberto
> **Referências:** PRODUCT_DEFINITION.md, GDD.md, TECHNICAL_DESIGN.md

---

# 1. Objetivo

Este documento define a direção de arte de Adventure Kitty. As decisões de direção geral estão confirmadas; os parâmetros técnicos (resoluções, tiles, escalas e paletas) permanecem em aberto até validação com testes visuais reais.

# 2. Direção visual geral

**Status: CONFIRMED**

- Perspectiva 2D top-down.
- Pixel art com **alta densidade de detalhes**.
- Referência de densidade visual: **Eastward** — não A Link to the Past.
- Referência de estrutura e linguagem de aventura: The Legend of Zelda: A Link to the Past.
- O criador pretende investir fortemente em detalhes visuais: cenários ricos, tilesets interessantes, elementos decorativos, variações de iluminação, efeitos ambientais, animações expressivas e boa composição.
- A quantidade de detalhes **não pode** prejudicar a leitura do cenário, a identificação dos inimigos ou a visibilidade dos ataques.
- A referência é de densidade, não de identidade: não copiar sprites, cenários, tilesets ou recursos protegidos de Eastward ou Zelda.

# 3. Requisitos confirmados de representação

**Status: CONFIRMED**

| Requisito | Definição |
|---|---|
| Animações | Personagens animados em **oito direções** |
| Aplicação | Movimento, ataques, defesa, parry, esquiva, dano, morte, interações; chefes e NPCs quando aplicável |
| Neko | Gato antropomórfico laranja, identidade consistente em todas as representações |
| Câmera | Enquadramento próximo o suficiente para ler ataques, parrys, parrys perfeitos, movimentos inimigos e impactos; sem revelar áreas além dos limites do cenário |

**Status: OPEN — parâmetros técnicos**

- Resolução interna e resolução de referência.
- Tamanho dos tiles.
- Escala e dimensões dos sprites.
- Contagem de quadros por animação.
- Paletas definitivas.
- Zoom definitivo da câmera.
- Regras de outline, iluminação e sombras.
- Tipografia e aparência da UI.

Esses valores devem ser escolhidos testando enquadramentos com placeholders. O critério principal é a legibilidade do combate aliada à exploração. Não escolher valores definitivos por conveniência.

# 4. Regras de pixel art

**Status: CONFIRMED — princípios**

- Renderização pixel-perfect: filtragem nearest-neighbor, sem interpolação ou blur.
- Não aplicar blur à pixel art, exceto por efeito visual aprovado especificamente.
- Alinhamento consistente ao pixel grid.
- Consistência entre sprites, cenário e animação.
- Transparência adequada e ausência de halos.
- Escalonamento inteiro quando prático; snap da câmera a ser avaliado na resolução definitiva.

# 5. Fluxo de produção de assets

**Status: CONFIRMED**

1. Gerar concept art com IA.
2. Avaliar e selecionar os conceitos.
3. Adaptar os conceitos à direção artística do jogo.
4. Edição manual somente quando necessário, especialmente para correção de detalhes.

A IA acelera a concepção visual; ela não elimina validação. Uma imagem gerada não é automaticamente um asset final.

## 5.1. Validação obrigatória de assets

Todo asset final precisa respeitar:

- Dimensões consistentes com o padrão do projeto.
- Transparência adequada.
- Paleta de cores do projeto.
- Proporções e perspectiva coerentes.
- Direções de animação (oito direções para personagens).
- Alinhamento ao pixel grid.
- Consistência entre quadros.
- Requisitos técnicos da Godot (importação, filtros, tilesets).
- Viabilidade de animação.
- Direitos de uso comercial da ferramenta geradora.

## 5.2. Registro

Todo asset deve ser registrado em ASSET_REGISTRY.md com origem, ferramenta e condições de uso. Assets de terceiros ou gerados por IA exigem registro de proveniência.

# 6. Placeholders do protótipo

**Status: CONFIRMED — política para o protótipo técnico**

O protótipo técnico utiliza **pixel art gerada programaticamente** (sprites paramétricos desenhados por script — gatos com orelhas/focinho/cauda, imp sombrio, tiles de grama/pedra), um nível acima de retângulos coloridos, para validar combate, animação direcional e enquadramento com representação real de personagens. Placeholders:

- Não são assets finais e não definem a identidade visual do produto.
- Já respeitam 8 direções, pixel grid, paleta restrita e outline — servindo de referência técnica mínima para o pipeline real.
- Devem ser substituídos conforme o pipeline de arte (IA concept → adaptação) produzir sprites definitivos.
- Devem permitir avaliar legibilidade de telegraphs, hitboxes e feedback.

# 7. Ferramentas

**Status: CONFIRMED — preferência por gratuitas**

- Aseprite (pago) ou LibreSprite / Krita (gratuitas) para pixel art.
- Inkscape para vetores auxiliares.
- Ferramentas de geração de imagem para concept art.
- Orçamento é R$ 0,00: nenhuma ferramenta paga é dependência obrigatória; ferramentas pagas podem ser citadas como alternativa opcional.

# 8. Regras de manutenção

1. Novos padrões visuais (paleta, outline, iluminação) só entram neste documento após aprovação e validação visual.
2. Toda divergência visual entre assets deve ser corrigida ou registrada.
3. A densidade visual nunca deve comprometer a leitura do combate.
