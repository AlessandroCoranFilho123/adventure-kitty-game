# Adventure Kitty — Melhorias Futuras do Site Oficial

> **Documento:** backlog permanente de oportunidades de melhoria para o site oficial do jogo
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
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
6. A existência e o propósito do site oficial seguem em aberto (WS-000) — tudo aqui é
   futuro, relativo a um site que venha a existir; nada é requisito implementado nem decisão
   confirmada. Escopo de distribuição: **público e gratuito (N34, 03/12/2026) — site já existente na Vercel e repositório GitHub público.** **sem presumir que o site será
   mantido, removido ou criado;** nota reforçada por B8 (12/11/2026).

## Backlog

### WS-000 · Existência e propósito do site
- **Status:** Aguardando análise · **Prioridade:** importante · **Complexidade:** pendente de análise
- **Oportunidade:** o site oficial ainda não foi definido (público? vitrine pessoal? devlog privado?).
- **Dependências:** decisão do criador sobre público e conteúdo.
- **Origem:** GLM, 11/11/2026 (registro criado a pedido do criador).

### WS-001 · Identidade visual derivada da UI do jogo
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** média
- **Descrição:** componentes e paleta do site reutilizando a identidade do jogo — Cinzel (títulos), Nunito Sans (textos), paleta madeira/dourado, sprites de UI (hearts, hotbars, Crunchies) como elementos gráficos.
- **Benefício:** consistência imediata entre jogo e site, sem designer dedicado.
- **Referências:** `scripts/ui3d/ui_theme.gd`, `docs/UI_UX.md`, sprites de `assets/sprites/`.
- **Origem:** GLM, 11/11/2026.

### WS-002 · Galeria de imagens com pipeline das capturas existentes
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** baixa
- **Descrição:** o projeto já gera screenshots por execução (`build/captures/live/`, `audit/` — live_validation); criar uma etapa de curadoria (escolher/renomear as melhores) e alimentar a galeria do site.
- **Dependências:** WS-000 (site existir); playtest manual para capturas de qualidade.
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
- **Oportunidade:** a história completa (N1–N30, final oficial N18, morte de Sabu N29) é material sensível a spoiler; seção "Organização da história" precisa de uma política (o que é público antes do lançamento — que agora é **público e gratuito, N34**).
- **Dependências:** decisão do criador.
- **Origem:** GLM, 11/11/2026.

### WS-006 · Trailers e vídeos de gameplay
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** média
- **Descrição:** o pipeline de vídeo já existe (Movie Maker — vídeos de tour e cutscene em `build/captures/audit/`); capturar gameplay pós-playtest para trailer. Áudio dos vídeos pendente de buses/music (AK-080).
- **Dependências:** playtest; AK-080 (buses); decisão de narrador/legendas (ACCESSIBILITY).
- **Origem:** GLM, 11/11/2026.

### WS-007 · Acessibilidade do site
- **Status:** Ideia registrada · **Prioridade:** importante · **Complexidade:** baixa
- **Descrição:** contraste ≥4,5:1 (mesma régua aplicada na UI do jogo — AK-115), navegação por teclado, `prefers-reduced-motion` (eco do requisito de reduzir shake/flash do jogo), textos alternativos.
- **Referências:** `docs/CONTROLS_AND_ACCESSIBILITY.md` (direção alinhada).
- **Origem:** GLM, 11/11/2026.

### WS-008 · Desempenho e SEO básicos
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** baixa
- **Descrição:** imagens modernas e lazy loading (galeria), metadados Open Graph usando screenshots oficiais, estrutura semântica. Detalhes pendentes de análise (stack do site não definido — WS-000).
- **Origem:** GLM, 11/11/2026.

### WS-009 · Diário de desenvolvimento (devlog)
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** média
- **Descrição:** o projeto mantém CHANGELOG, ROADMAP e auditoria técnica com histórico rico — curadoria desses materiais em posts/devlog. Atenção a segredos de design que o criador não queira revelar (ligado a WS-005).
- **Origem:** GLM, 11/11/2026.

### WS-010 · Ícone do Crunchies como elemento de marca secundário
- **Status:** Ideia registrada · **Prioridade:** estética · **Complexidade:** baixa
- **Descrição:** o peixe (`ui_crunchies_icon.png`, D14) como acento visual em listas/rodapé — uso restrito a acentos, sem competir com o logotipo (Cinzel).
- **Origem:** GLM, 11/11/2026.

### WS-013 · Corrigir requisitos públicos (Q19 — prioritário quando o site existir)
- **Status:** Aguardando análise · **Prioridade:** importante · **Complexidade:** baixa
- **Oportunidade:** segundo o registro anterior, o site anunciava Intel HD 4000 e Windows 7 — incompatível com o jogo 3D e o ADR-011 (Win10 22H2+); existência/estado atual do site: WS-000. Se vier a existir, publicar: requisitos **definidos** (Win10 22H2+), **estimados** (GPU compatível com GL 3.3) e **testados** (vazio até validação real). Diferenciar as três categorias.
- **Origem:** Q19/GLM, 12/11/2026. **Nota B8: a correção só se aplica se o site vier a existir (já é público, N34).**

### WS-011 · Compatibilidade entre navegadores
- **Status:** Aguardando análise · **Prioridade:** média · **Complexidade:** pendente de análise
- **Descrição:** critérios de navegadores/dispositivos — pendente de WS-000 (stack e público).
- **Origem:** GLM, 11/11/2026.

### WS-012 · Interações derivadas dos sistemas do jogo
- **Status:** Ideia registrada · **Prioridade:** estética · **Complexidade:** média
- **Descrição:** microinterações inspiradas nos sistemas do jogo (ex.: contador de Crunchies animado, corações de carregamento da página) — só após identidade e stack definidos (WS-000/WS-001).
- **Origem:** GLM, 11/11/2026.

### WS-014 · Página de controles/acessibilidade derivada de CONTROLS_AND_ACCESSIBILITY.md
- **Status:** Ideia registrada · **Prioridade:** média · **Complexidade:** baixa
- **Descrição:** `docs/CONTROLS_AND_ACCESSIBILITY.md` (tabela ação × teclado/mouse × gamepad × estado na Parte I; requisitos de acessibilidade na Parte II) são fontes prontas para uma página de controles/acessibilidade do site, omitindo os itens OPEN até decisão (**PD-21 RESOLVIDA em G46 — cura = R, arco/troca remapeáveis**).
- **Dependências:** WS-000 (site existir); ~~PD-21~~ resolvida (G46 — a página pode usar os defaults + remapeamento).
- **Origem:** GLM, 15/11/2026 (lote documental).
