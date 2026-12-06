# Adventure Kitty — Site Oficial (backlog)

> **Documento:** backlog de oportunidades de melhoria do site oficial (movido de `WEBSITE_FUTURE_IMPROVEMENTS.md` na Fase 4 do plano de docs, 04/12/2026 — o Git guarda o original na tag `docs-pre-cleanup`)
> **Versão:** 1.3
> **Última atualização:** 06/12/2026
> **Status:** backlog de ideias — nada aqui é requisito implementado nem decisão confirmada

## Regras deste backlog

1. Qualquer IA trabalhando no projeto registra aqui oportunidades de melhoria
   do site observadas durante outras tarefas (sem interrompê-las).
2. Estados possíveis: **Ideia registrada → Aguardando análise → Planejada →
   Em implementação → Concluída → Descartada**.
3. Diferenciar melhorias importantes de sugestões estéticas (coluna Prioridade).
4. Não duplicar itens: atualizar o existente. Histórico de decisões importantes
   sobre cada melhoria fica no item.
5. Este backlog NÃO se mistura com o backlog de desenvolvimento do jogo
   (ROADMAP.md) nem vira requisito sem decisão do criador.
6. **Site próprio CONFIRMADO (N34, 03/12/2026):** o site existe (Vercel) e o
   repositório GitHub é público. Stack/hospedagem/domínio permanecem em definição
   (**PD-43**) — itens marcados "pendente de WS-000" passam a depender de PD-43.

## Backlog

### WS-000 · Stack, hospedagem e propósito do site
- **Status:** Aguardando análise · **Prioridade:** importante · **Complexidade:** pendente de análise
- **Atualização (04/12/2026):** a existência do site e do repositório público é fato (N34 — canais de distribuição, `DISTRIBUTION.md`); em aberto: **stack/hospedagem/domínio (PD-43)** e o propósito editorial (vitrine? devlog? página de download?).
- **Dependências:** decisão do criador (PD-43).
- **Origem:** GLM, 11/11/2026 (registro criado a pedido do criador); atualizado pela Fusão/Fase 4.

### WS-001 · Identidade visual derivada da UI do jogo
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** média
- **Descrição:** componentes e paleta do site reutilizando a identidade do jogo — Cinzel (títulos), Nunito Sans (textos), paleta madeira/dourado, sprites de UI (hearts, hotbars, Crunchies) como elementos gráficos.
- **Benefício:** consistência imediata entre jogo e site, sem designer dedicado.
- **Referências:** `scripts/ui3d/ui_theme.gd`, `docs/UI_UX.md`, sprites de `assets/sprites/`.
- **Origem:** GLM, 11/11/2026.

### WS-002 · Galeria de imagens com pipeline das capturas existentes
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** baixa
- **Descrição:** o projeto já gera screenshots por execução (`build/captures/live/`, `audit/` — live_validation); criar uma etapa de curadoria (escolher/renomear as melhores) e alimentar a galeria do site.
- **Dependências:** playtest manual para capturas de qualidade; stack (PD-43).
- **Origem:** GLM, 11/11/2026.

### WS-003 · Páginas dos 10 reinos
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** média
- **Descrição:** uma página por reino (nome oficial + país de inspiração — M6), com arte/ambientes quando produzidos. Conteúdo detalhado dos reinos permanece OPEN (não inventar).
- **Dependências:** produção dos reinos; decisão de spoiler (WS-005).
- **Origem:** GLM, 11/11/2026.

### WS-004 · Seção de personagens
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** média
- **Descrição:** fichas de Neko, Sabu e Ryco (e futuros sábios — N23/O31); models 3D quando existirem.
- **Dependências:** O31 (definições dos personagens); assets definitivos (PR19/G31).
- **Origem:** GLM, 11/11/2026.

### WS-005 · Política de spoilers para história
- **Status:** Aguardando análise · **Prioridade:** importante · **Complexidade:** baixa
- **Oportunidade:** a história completa (N1–N30, final oficial N18, morte de Sabu N29) é material sensível a spoiler; seção "Organização da história" precisa de uma política (o que é público antes do lançamento — o jogo é **público e gratuito, N34**).
- **Dependências:** decisão do criador.
- **Origem:** GLM, 11/11/2026.

### WS-006 · Trailers e vídeos de gameplay
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** média
- **Descrição:** o pipeline de vídeo já existe (Movie Maker — vídeos de tour e cutscene em `build/captures/audit/`); capturar gameplay pós-playtest para trailer. Áudio dos vídeos pendente de buses/music (AK-080).
- **Dependências:** playtest; AK-080 (buses); decisão de narrador/legendas (CONTROLS_AND_ACCESSIBILITY, Parte II).
- **Origem:** GLM, 11/11/2026.

### WS-007 · Acessibilidade do site
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** baixa
- **Descrição:** contraste ≥4,5:1 (mesma régua aplicada na UI do jogo — AK-115), navegação por teclado, `prefers-reduced-motion` (eco do requisito de reduzir shake/flash do jogo), textos alternativos.
- **Referências:** `docs/CONTROLS_AND_ACCESSIBILITY.md` (direção alinhada).
- **Origem:** GLM, 11/11/2026.

### WS-008 · Desempenho e SEO básicos
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** baixa
- **Descrição:** imagens modernas e lazy loading (galeria), metadados Open Graph usando screenshots oficiais, estrutura semântica. Detalhes pendentes de análise (stack — PD-43).
- **Origem:** GLM, 11/11/2026.

### WS-009 · Diário de desenvolvimento (devlog)
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** média
- **Descrição:** o projeto mantém CHANGELOG, ROADMAP e auditoria técnica com histórico rico — curadoria desses materiais em posts/devlog. Atenção a segredos de design que o criador não queira revelar (ligado a WS-005). **Nota N34:** considerar também o que dos docs internos fica visível (decisão do criador — Fase 6 do plano de docs).
- **Origem:** GLM, 11/11/2026.

### WS-010 · Ícone do Crunchies como elemento de marca secundário
- **Status:** Ideia registrada · **Prioridade:** estética · **Complexidade:** baixa
- **Descrição:** o peixe (`ui_crunchies_icon.png`, D14) como acento visual em listas/rodapé — uso restrito a acentos, sem competir com o logotipo (Cinzel).
- **Origem:** GLM, 11/11/2026.

### WS-013 · Requisitos públicos do site (Q19 — prioritário)
- **Status:** Aguardando análise · **Prioridade:** importante · **Complexidade:** baixa
- **Oportunidade:** segundo o registro anterior, o site anunciava Intel HD 4000 e Windows 7 — incompatível com o jogo 3D e o ADR-011 (Win10 22H2+). Publicar: requisitos **definidos** (Win10 22H2+), **estimados** (GPU compatível com GL 3.3) e **testados** (vazio até validação real — O24). Diferenciar as três categorias. Tabela canônica em `DISTRIBUTION.md` §3.
- **Origem:** Q19/GLM, 12/11/2026; atualizado 04/12/2026 (o site é canal de distribuição oficial — N34).

### WS-011 · Compatibilidade entre navegadores
- **Status:** Aguardando análise · **Prioridade:** média · **Complexidade:** pendente de análise
- **Descrição:** critérios de navegadores/dispositivos — pendente de PD-43 (stack e público).
- **Origem:** GLM, 11/11/2026.

### WS-012 · Interações derivadas dos sistemas do jogo
- **Status:** Ideia registrada · **Prioridade:** estética · **Complexidade:** média
- **Descrição:** microinterações inspiradas nos sistemas do jogo (ex.: contador de Crunchies animado, corações de carregamento da página) — só após identidade e stack definidos (PD-43/WS-001).
- **Origem:** GLM, 11/11/2026.

### WS-014 · Página de controles/acessibilidade derivada de CONTROLS_AND_ACCESSIBILITY.md
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** baixa
- **Descrição:** `docs/CONTROLS_AND_ACCESSIBILITY.md` (tabela ação × teclado/mouse × gamepad × estado na Parte I; requisitos de acessibilidade na Parte II) são fontes prontas para uma página de controles/acessibilidade do site, omitindo os itens OPEN até decisão (**PD-21 RESOLVIDA em G46 — cura = R, arco/troca remapeáveis**).
- **Dependências:** stack (PD-43); ~~PD-21~~ resolvida (G46 — a página pode usar os defaults + remapeamento).
- **Origem:** GLM, 15/11/2026 (lote documental).

### WS-015 · Metadados do repositório público + badge de CI
- **Status:** Em implementação (06/12/2026) · **Prioridade:** média · **Complexidade:** baixa
- **Oportunidade:** (1) atualizar a **descrição/topics do repositório no GitHub** — a descrição ainda dizia "acao-aventura 2D top-down em pixel art ... Repositorio privado de desenvolvimento", desatualizada desde a migração 2D→3D (05/11/2026) e a abertura do repositório (05/12/2026); (2) exibir o **badge do workflow `validate`** (4 jobs: headless, registro de decisões, links, lint) no site e no README.
- **Andamento (06/12/2026):** descrição do repositório atualizada via API — "Adventure Kitty - ação-aventura 3D (Godot 4.7.2). Repositório de desenvolvimento."; badge do CI adicionado ao `README.md` do jogo. **Pendente:** topics do repositório (vazio; exige token/UI do GitHub, sem `gh` CLI no ambiente) e badge no site (o CSP do `vercel.json` restringe `img-src` a `'self'` — exigiria hospedar o badge localmente ou ajustar a política).
- **Origem:** verificação do repositório público, 05/12/2026 (rodada do CI verde — `release/PUBLIC_READINESS.md` §6.11); andamento em 06/12/2026.

### WS-016 · Conteúdo do site ainda descreve o jogo 2D
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** média
- **Oportunidade:** o site oficial ainda apresenta o Adventure Kitty como "jogo de ação e aventura 2D (top-down) em pixel art" (`index.html`, meta description) e o README do repo do site fala em "jogo de aventura em plataforma". Desde a ADR-012 (05/11/2026) o jogo é **3D em terceira pessoa** com câmera atrás do personagem e lock-on; os textos, capturas e requisitos precisam ser atualizados junto com WS-013. As capturas do site também são da versão 2D.
- **Dependências:** WS-000/PD-43 (propósito editorial), WS-013 (requisitos) e novas capturas 3D.
- **Origem:** observação na rodada de publicação do repositório, 06/12/2026.
