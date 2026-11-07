# Adventure Kitty — UI/UX

> **Projeto:** Adventure Kitty
> **Documento:** UI/UX
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Requisitos confirmados + layouts indefinidos
> **Referências:** GDD.md, LEVEL_DESIGN.md, ACCESSIBILITY.md, ART_BIBLE.md

---

# 1. Objetivo

Este documento define os requisitos de interface de Adventure Kitty. Os layouts definitivos e a identidade visual da UI ainda não foram definidos.

# 2. Princípios

**Status: CONFIRMED**

- A interface deve possuir a mesma identidade visual do jogo.
- Legibilidade e hierarquia clara de informação.
- A interface não deve ocupar espaço desnecessário nem prejudicar a leitura dos combates.
- Feedback claro para ações importantes; confirmação para ações irreversíveis (ex.: compras, sobrescrever save).
- Suporte a teclado e controles com navegação consistente.
- Evitar poluição visual desnecessária.

# 3. Telas previstas

**Status: CONFIRMED — necessidade; layouts OPEN**

| Tela | Função |
|---|---|
| Splash | Identidade do jogo / estúdio |
| Menu principal | Novo jogo, continuar, configurações |
| Tutorial de abertura | Carrossel de pop-ups com as mecânicas básicas; pulável; substitui dicas fixas de comandos na tela (implementado no protótipo 2D; a recriar na fundação 3D com os controles novos) |
| Seleção de save | Slots de salvamento |
| HUD | Informação em jogo |
| Inventário | Itens e quantidades |
| Equipamentos | Gerenciamento de equipamentos |
| Mapa | Visualização de áreas, exploração, fast travel |
| Log de missões | Objetivos e progresso |
| Diálogo | Conversas com NPCs e eventos |
| Pausa | Acesso rápido a opções — inclui **Salvar e Sair** (G30) e Resumo (G29: Tab) |
| Resumo do jogador | Vida, XP, tempo de jogo, progresso, itens e abates — aberto via Tab/pausa (G29) |
| Inventário | Grade por categorias (G21), aberto via R/I (G29) |
| Configurações | Áudio, vídeo, controles, acessibilidade |
| Game over | Retorno ao checkpoint |
| Créditos | Créditos e licenças |

# 4. HUD

**Status: CONFIRMED — elementos; layout OPEN**

Elementos principais:

- Vida de Neko representada em **corações com metades** (O5) — representação visual detalhada OPEN.
- Barra de postura de Neko.
- Indicador de Kibble.
- Barra de postura de inimigos/chefes durante confrontos (formato a definir).
- Informações contextuais de combate (ex.: feedback de parry perfeito).
- Dicas de interação (interagir, comprar, conversar).

O parry perfeito deve ter reconhecimento visual imediato, coerente com o feedback sonoro.

# 5. Interface do mapa

**Status: CONFIRMED — regras; layout OPEN**

Regras confirmadas (LEVEL_DESIGN.md):

1. Áreas sem mapa comprado não são exibidas.
2. A compra do mapa libera a visualização da área correspondente.
3. O mapa exibe porcentagem de exploração, quando solicitado.
4. Deve permitir identificar: áreas conhecidas, áreas exploradas, pontos de interesse e pontos de fast travel.

**PROPOSED:** diferenciação visual entre área conhecida, área explorada, área desconhecida, pontos de interesse, pontos de viagem rápida e objetivos relevantes.

# 6. Interface de inventário e equipamentos

**Status: CONFIRMED — requisitos; layout OPEN**

- Uma entrada por tipo de item, com quantidade acumulada.
- Organização por categorias ou sistema equivalente com navegação eficiente.
- Gerenciamento de equipamentos com efeitos visíveis.
- Descrição dos itens acessível.

# 7. Interface de lojas

**Status: CONFIRMED — requisitos**

- Consulta de produtos e preços.
- Kibble disponível sempre visível.
- Compra com feedback claro; evitar compras acidentais.
- Itens vendáveis podem ser vendidos ao mercador (permissão definida por item).

# 8. Diálogos

**Status: CONFIRMED — requisitos**

- Apresentação clara de falantes e texto.
- Avanço controlado pelo jogador; opção de acelerar/saltar onde apropriado.
- Legendas conforme ACCESSIBILITY.md.
- Não interromper o controle de Neko além do necessário para a cena.

# 9. Configurações

**Status: CONFIRMED — requisitos**

- Volumes independentes: Master, Music, SFX, Ambience (AUDIO_BIBLE.md).
- Opções de tela: janela/tela cheia.
- Remapeamento de controles, quando viável (ACCESSIBILITY.md).
- Opções de acessibilidade listadas em ACCESSIBILITY.md.

# 10. Em aberto

**Status: OPEN**

- Layouts e wireframes de todas as telas.
- Identidade visual da UI (fontes, molduras, cores).
- Formato da barra de postura de chefes.
- Fluxo de game over → checkpoint.
- Animações de transição entre telas.

# 11. Regras de manutenção

1. Protótipos de tela devem ser validados contra os princípios da seção 2.
2. A UI do protótipo técnico é funcional/placeholder e não define o layout final.
3. Nenhum layout definitivo deve ser implementado sem validação visual.
