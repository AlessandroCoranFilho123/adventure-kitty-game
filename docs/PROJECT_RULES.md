# Adventure Kitty — Project Rules

> **Projeto:** Adventure Kitty  
> **Documento:** Project Rules  
> **Versão:** 1.1  
> **Última atualização:** 15/11/2026  
> **Status:** Regras de desenvolvimento

---

# 1. Objetivo

Este documento estabelece as regras que devem ser respeitadas durante todo o desenvolvimento de Adventure Kitty.

Aplica-se a:
- Desenvolvedor principal.
- Agentes de programação baseados em IA.
- Ferramentas automatizadas.
- Colaboradores futuros.

Seu objetivo é preservar a qualidade técnica, a consistência do design e a integridade do projeto.

As regras deste documento são obrigatórias, salvo autorização explícita do responsável pelo projeto.

# 2. Hierarquia da documentação

Em caso de divergência entre documentos, utilizar a seguinte ordem:

1. Decisões explícitas e recentes do responsável pelo projeto.
2. `docs/decisions/DECISIONS.md`.
3. `GDD.md` — o que o produto é, limites/prioridades (§36) e funcionamento do jogo (absorve PRODUCT_DEFINITION e SCOPE — Fase 4 do plano de docs, 04/12/2026).
4. `PROJECT_RULES.md`.
5. `TECHNICAL_DESIGN.md`.
6. Documentos específicos de sistemas e conteúdos (mapa completo com "ler quando": `docs/INDEX.md`).
7. Implementação atual do código.

Conteúdo morto e referência histórica vivem em `docs/archive/` (não reanimar) e não são lidos por agentes por padrão (`.agentignore` na raiz). O registro de decisões tem espelho estruturado gerado: `docs/decisions/decisions.json` + `docs/decisions/CANON_SUMMARY.md` — edita-se SEMPRE o markdown; o JSON/canon regeneram com `python tools/generate_decisions.py` + `python tools/generate_canon_summary.py`, e `python tools/validate_decisions.py` valida integridade.

Uma decisão só é considerada propagada quando todos os documentos que a mencionam foram atualizados. Banners de supersession (`SUPERSEDED POR <ID>`) NÃO são mais usados em documentos de design (Fase 5): o antes/depois vive exclusivamente em DECISIONS e no git log.

## 2.1. Regras permanentes de documentação (Fase 5 do plano de docs, 04/12/2026)

1. **Um fato, um dono.** Cada fato canônico tem um único documento responsável; os demais apontam para ele e não o repetem.
2. **Documentos de estado descrevem só o presente.** Nada de texto riscado, banners de supersession ou notas de versão no meio de documentos de design; o que foi deprecado sai do documento (o histórico fica em DECISIONS e no git log).
3. **DECISIONS é append-only** e é o único lugar com "antes/depois" — nunca reescrever decisões antigas; emendas entram como novas linhas com data.
4. **Não documentar o que não existe.** Nada de requisitos, specs ou valores de sistemas não aprovados pelo criador.
5. **Gerar o que der para gerar.** Tabelas de controles, saves e valores podem ser PROPOR geradas a partir do código (ferramentas); geração só entra com aprovação — nunca implementar por conta própria.


A implementação existente não é automaticamente considerada correta apenas porque já existe.

Caso o código contradiga a documentação, investigar antes de modificar qualquer um dos lados.

Não resolver conflitos silenciosamente.

# 3. Regras de comportamento dos agentes de IA

## 3.1. Antes de implementar

Todo agente deverá:

1. Identificar a tarefa solicitada.
2. Ler os documentos relevantes.
3. Inspecionar a estrutura atual do projeto.
4. Identificar sistemas existentes relacionados.
5. Verificar dependências.
6. Identificar possíveis impactos.
7. Apresentar dúvidas relevantes antes de tomar decisões irreversíveis.

Não presumir que uma funcionalidade ainda não implementada está esquecida ou foi autorizada.

## 3.1.1. Economia de contexto

- Buscar ANTES de ler arquivos inteiros: `rg` (ripgrep) para conteúdo,
  `fd` para arquivos, `jq` para JSON; ler por intervalo de linhas quando
  o alvo é conhecido (G55).
- Diffs e trechos no lugar de arquivos completos na comunicação.
- Consultar o canon resumido (`docs/decisions/CANON_SUMMARY.md`) antes de
  abrir o DECISIONS.md completo quando só precisar de decisões CONFIRMED.

## 3.2. Não inventar requisitos

É proibido transformar automaticamente:
- Sugestões em requisitos.
- Exemplos em funcionalidades obrigatórias.
- Ideias futuras em funcionalidades atuais.
- Hipóteses em decisões aprovadas.
- Preferências técnicas em requisitos absolutos sem validação.

Utilizar os seguintes estados:

| Estado | Significado |
|---|---|
| CONFIRMED | Decisão aprovada pelo responsável |
| PROPOSED | Proposta aguardando aprovação |
| OPEN | Decisão ainda não tomada |
| BLOCKED | Decisão necessária para avançar em determinada implementação, com bloqueio ativo |
| IMPLEMENTED | Implementação concluída e validada |
| DEPRECATED | Decisão ou funcionalidade substituída |
| OUT OF SCOPE | Fora do escopo atual |

Uma funcionalidade só poderá ser considerada `CONFIRMED` mediante decisão explícita.

`IMPLEMENTED` não significa automaticamente `CONFIRMED`: uma implementação pode existir e ainda precisar de validação.

## 3.3. Não tomar decisões criativas definitivas

A IA pode:
- Sugerir personagens.
- Sugerir mecânicas.
- Apresentar alternativas.
- Elaborar propostas narrativas.
- Criar protótipos.
- Avaliar soluções.

Entretanto, não poderá estabelecer unilateralmente:
- A história definitiva.
- O destino de personagens.
- Novas mecânicas importantes.
- Novas armas obrigatórias.
- Novos reinos.
- Mudanças na identidade visual.
- Novos sistemas que alterem significativamente a experiência.

Decisões criativas importantes dependem de aprovação.

# 4. Regras de arquitetura e código

## 4.1. Simplicidade

Priorizar a solução mais simples que atenda aos requisitos.

Evitar:
- Overengineering.
- Abstrações prematuras.
- Design patterns sem necessidade.
- Sistemas genéricos sem caso de uso real.
- Dependências desnecessárias.
- Código duplicado.
- Scripts excessivamente grandes.
- Singletons utilizados indiscriminadamente.
- Hierarquias de herança profundas.
- Acoplamento desnecessário.

Não criar uma arquitetura complexa para resolver um problema que pode ser resolvido de forma simples.

## 4.2. Responsabilidade única

Cada sistema deverá possuir responsabilidades claras.

Exemplos:
- Movimento não deverá controlar a economia.
- Inventário não deverá implementar diretamente a interface de loja.
- Interface não deverá possuir a lógica principal de combate.
- Inimigos não deverão depender de referências diretas a elementos específicos da interface.
- Persistência não deverá ficar espalhada por diversos scripts.

A separação deve ser proporcional à complexidade real.

## 4.3. Tipagem e legibilidade

Utilizar GDScript com tipagem estática sempre que viável.

Exemplo:

```gdscript
var health: float = 100.0
var current_stamina: float = 50.0
var is_alive: bool = true
```

Regras:
- Nomes claros e consistentes.
- Funções com responsabilidades específicas.
- Evitar funções excessivamente longas.
- Evitar números mágicos.
- Evitar comentários redundantes.
- Documentar comportamentos não óbvios.
- Remover código morto.
- Evitar variáveis globais sem necessidade.

## 4.4. Constantes e configurações

Valores utilizados repetidamente deverão ser centralizados quando isso melhorar a manutenção.

Não espalhar valores de balanceamento por diversos scripts.

Exemplos:
- Dano.
- Tempo de recuperação.
- Duração de parry.
- Duração de i-frames.
- Taxa de recuperação de postura.
- Velocidade de movimento.

Valores de balanceamento deverão ser fáceis de localizar e ajustar.

# 5. Regras para a Godot

- Utilizar a versão de engine definida em `TECHNICAL_DESIGN.md`.
- Não atualizar a engine automaticamente.
- Não utilizar funcionalidades experimentais em produção sem aprovação.
- Evitar plugins sem necessidade.
- Verificar compatibilidade de dependências.
- Preservar os recursos e metadados da Godot.
- Não editar arquivos internos da engine.
- Não alterar configurações globais sem necessidade.
- Validar cenas e recursos após modificações.
- Evitar referências frágeis entre cenas.

**Plataforma mínima:** não implementar compatibilidade com sistemas operacionais antigos por iniciativa própria. A plataforma mínima oficialmente suportada é **Windows 10 22H2 ou superior** (decisão do criador, 04/11/2026 — ADR-011). Qualquer ampliação de compatibilidade deverá ser aprovada pelo responsável pelo projeto. Não confundir compatibilidade do jogo com suporte de segurança do sistema operacional (fim do suporte geral do Windows 10: 14/10/2025).

Não recriar sistemas nativos da Godot sem justificativa técnica.

# 6. Regras de combate

O combate é um dos pilares centrais de Adventure Kitty.

Qualquer alteração deverá preservar a consistência entre:
- Movimento.
- Animação.
- Hitboxes.
- Hurtboxes.
- Frames de ataque.
- Bloqueio.
- Parry.
- Parry perfeito.
- Esquiva.
- I-frames.
- Postura.
- Recuperação.
- Stagger.

Não implementar combate apenas com verificações genéricas de colisão sem considerar o estado atual do personagem.

O comportamento visual deverá corresponder ao comportamento mecânico.

Uma animação de parry não poderá indicar sucesso quando a lógica de combate registrou uma defesa normal.

# 7. Regras de produção de assets

Todos os assets deverão respeitar a identidade visual documentada em `ART_BIBLE.md`.

Para assets gerados por IA:
- Utilizar referências visuais consistentes.
- Validar dimensões.
- Validar transparência.
- Validar proporções e escala.
- Validar paleta.
- Validar orientação.
- Validar legibilidade.
- Verificar artefatos.
- Verificar licenças e condições de uso da ferramenta.

Imagens geradas por IA não deverão ser inseridas automaticamente no jogo sem validação.

Concept art não é necessariamente asset final.

Não utilizar assets protegidos por direitos autorais sem autorização adequada.

# 8. Testes obrigatórios

Toda alteração relevante deverá ser testada.

Tipos de teste aplicáveis:
- Testes unitários.
- Testes de integração.
- Testes de gameplay.
- Testes de cenas.
- Testes de interface.
- Testes de persistência.
- Testes de regressão.
- Testes de desempenho.

Não afirmar que algo foi testado sem executar o teste correspondente.

Se um teste não puder ser executado, registrar:
- Qual teste não foi executado.
- Por que não foi executado.
- Qual risco permanece.

## 8.1. Regressões

Antes de finalizar uma alteração, verificar se ela afetou funcionalidades relacionadas.

Exemplo:

Uma mudança no sistema de postura pode afetar:
- Bloqueio.
- Parry.
- Parry perfeito.
- Ataques inimigos.
- Recuperação.
- Quebra de postura.
- Chefes.

Não validar apenas o comportamento diretamente solicitado.

# 9. Gerenciamento de Git

## 9.1. Commits

Realizar commits quando houver alterações coerentes e significativas.

Evitar:
- Commits artificiais.
- Commits sem mudanças relevantes.
- Commits gigantes contendo alterações sem relação.
- Mensagens vagas.
- Commits que escondam mudanças importantes.

Preferir mensagens objetivas e descritivas.

Exemplos:

```text
feat: implement player movement
feat: add posture and perfect parry
fix: prevent posture loss during perfect parry
refactor: separate combat state management
docs: update combat system documentation
test: add posture recovery tests
```

## 9.2. Integridade do histórico

- Não reescrever histórico compartilhado sem autorização.
- Não executar operações destrutivas de Git sem necessidade.
- Não remover alterações do responsável pelo projeto.
- Não descartar arquivos não rastreados sem verificar sua origem.
- Não sobrescrever trabalho existente.
- Não fazer push remoto sem autorização explícita.

Antes de operações potencialmente destrutivas, inspecionar o estado do repositório.

## 9.3. Trabalho em paralelo com `git worktree` (agentes)

Para mais de um agente/sessão trabalhando ao mesmo tempo, cada um usa seu
próprio worktree — nunca compartilhar o diretório do editor nem a pasta
`.godot/` entre sessões:

```bash
# um worktree por sessão, FORA do repositório (mesma máquina)
git worktree add ../AK-wt-<tarefa> -b glm/<data>-<tarefa>
cd ../AK-wt-<tarefa>
# cada worktree precisa do próprio import (cache .godot é local ao diretório)
godot --headless --path . --import
```

- Branch por tarefa com o prefixo `glm/`; merge via PR ou merge explícito no
  `master` pelo responsável — nunca commitar no `master` de outro worktree.
- `build/` e `user://` são por diretório; saves de teste continuam em
  `user://test_saves` (§8) — o `user://` é compartilhado entre worktrees,
  então a isolação de saves segue obrigatória.
- Encerrada a tarefa: `git worktree remove ../AK-wt-<tarefa>` e apagar o
  branch mesclado.

`Git LFS` NÃO é usado: exigiria reescrever histórico (§9.2) e o repositório
é público (N34, 03/12/2026). `.gitattributes` na raiz marca os binários para
evitar diffs poluídos; revisitar apenas se o repositório passar de ~500 MB.

# 10. Dependências

Toda dependência externa deverá possuir justificativa.

Antes de adicionar uma dependência, verificar:
- Necessidade real.
- Licença.
- Compatibilidade.
- Manutenção.
- Segurança.
- Impacto no tamanho do projeto.
- Possibilidade de resolver o problema com recursos nativos.

Evitar dependências pagas ou que criem custos recorrentes.

O orçamento do projeto é R$ 0,00.

# 11. Documentação

A documentação deverá acompanhar a implementação.

Quando uma mudança afetar:
- Requisitos.
- Mecânicas.
- Arquitetura.
- Balanceamento.
- Narrativa.
- Conteúdo.
- Fluxo de desenvolvimento.

Atualizar o documento correspondente.

Não modificar documentos apenas para registrar alterações triviais de código.

Não apagar decisões anteriores sem registrar sua substituição quando isso for relevante.

## 11.1. Verificação automática de documentação

- `python tools/validate_decisions.py` — integridade do registro de decisões
  (roda em toda validação; CI espelha em `.github/workflows/validate.yml`).
- `python tools/generate_decisions.py` + `python tools/generate_canon_summary.py`
  — REGERAR o espelho estruturado após editar DECISIONS.md/PENDING_DECISIONS.md
  (o JSON/canon versionado precisa casar com as fontes).
- `npx markdownlint-cli2 '**/*.md' '!docs/archive/**'` — estilo markdown
  (config: `.markdownlint.json`).
- `npx cspell 'docs/**/*.md'` — ortografia pt-BR/en (config: `cspell.json`;
  requer `npm i -g @cspell/dict-pt-br`).
- `lychee --offline 'docs/**/*.md'` — links internos quebrados.
- `python tools/asset_coverage.py` — todo arquivo em `assets/` registrado no
  ASSET_REGISTRY (exit 1 se houver órfão). Com `--gate`, exit 1 se qualquer
  asset de proveniência a confirmar (PD-12/PD-30) estiver presente — rodar
  ANTES de qualquer distribuição/publicação.

A verificação não substitui a revisão de conteúdo — erros factuais passam
pelas ferramentas.

# 12. Segurança e integridade

- Não incluir credenciais no repositório.
- Não armazenar tokens de API em arquivos versionados.
- Não executar comandos destrutivos sem necessidade.
- Não instalar ferramentas de origem duvidosa.
- Não modificar arquivos pessoais fora do projeto.
- Não apagar dados de save durante testes sem utilizar cópias de teste.
- Não incluir informações pessoais em logs distribuídos.

# 13. Proibição de código de baixa qualidade

Não considerar uma tarefa concluída apenas porque o código compila.

Uma implementação deve:
- Atender aos requisitos.
- Respeitar a arquitetura.
- Possuir comportamento previsível.
- Tratar situações relevantes de erro.
- Ser legível.
- Não duplicar funcionalidades.
- Não criar regressões conhecidas.
- Possuir testes proporcionais ao risco.

Não utilizar soluções temporárias como implementação definitiva sem registrar explicitamente sua limitação.

# 14. Relatório de conclusão

Ao finalizar uma tarefa relevante, o agente deverá apresentar:

1. Resumo das alterações.
2. Arquivos criados.
3. Arquivos modificados.
4. Decisões técnicas tomadas.
5. Testes executados.
6. Resultado dos testes.
7. Problemas conhecidos.
8. Pendências.
9. Impactos na documentação.
10. Hash do commit, caso tenha sido criado.

## 14.1. Relatório curto (tarefas pequenas)

Para tarefas pequenas (ajuste pontual, correção de um item, edição
documental de rotina), basta um relatório com: resumo em 1-3 frases,
testes executados, pendências (se houver) e hash do commit. A versão
completa acima continua obrigatória para features, refatorações e
entregas relevantes (G55).

Não declarar a tarefa concluída se existirem falhas críticas não resolvidas.

# 15. Regra final

A prioridade de Adventure Kitty é construir um produto consistente, não produzir código rapidamente.

O agente deverá atuar como desenvolvedor responsável, não como gerador indiscriminado de funcionalidades.

**Na dúvida, inspecionar, documentar e perguntar antes de alterar decisões importantes.**
