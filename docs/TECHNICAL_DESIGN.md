# Adventure Kitty — Technical Design

> **Projeto:** Adventure Kitty  
> **Documento:** Technical Design  
> **Versão:** 2.1 (migração 3D — ADR-012)  
> **Última atualização:** 15/11/2026  
> **Status:** Baseline técnica proposta  
> **Referências:** PRODUCT_DEFINITION.md, GDD.md, SCOPE.md, PROJECT_RULES.md

---

# 1. Objetivo

Este documento estabelece a arquitetura técnica de Adventure Kitty.

Define:
- Engine e linguagem.
- Organização do projeto.
- Estrutura de cenas.
- Responsabilidades dos sistemas.
- Comunicação entre componentes.
- Gerenciamento de dados.
- Gerenciamento de recursos.
- Persistência.
- Testes.
- Desempenho.
- Convenções de desenvolvimento.

A arquitetura deverá permitir evolução gradual sem introduzir complexidade desnecessária.

As decisões marcadas como `PROPOSED` deverão ser validadas durante a implementação.

# 2. Stack tecnológica

## 2.1. Engine

<badge color="success">Baseline proposta</badge>

**Godot 4.7.2 Stable** — **Status: CONFIRMED** (decisão do criador; binário `4.7.2.stable.official` verificado no ambiente em 04/11/2026 — ver ADR-001).

Motivos:
- Gratuita.
- Open source.
- Licença MIT.
- Adequada para jogos 2D e 3D.
- Suporte a GDScript.
- Sistema de cenas e nós.
- Recursos de animação.
- Sistema de física e colisões.
- Exportação para Windows.
- Sem dependências comerciais obrigatórias.

A versão exata deverá ser confirmada no ambiente de desenvolvimento antes da criação do projeto definitivo.

Não utilizar versões beta ou nightly como base de produção.

## 2.2. Linguagem

**GDScript com tipagem estática.**

Exemplo:

```gdscript
extends CharacterBody3D

@export var movement_speed: float = 4.6

var is_alive: bool = true

func _physics_process(_delta: float) -> void:
    if not is_alive:
        return

    move_and_slide()
```

Regras:
- Tipar variáveis sempre que possível.
- Tipar parâmetros e retornos.
- Utilizar nomes descritivos.
- Evitar `Variant` sem necessidade.
- Evitar casts desnecessários.
- Evitar dependência de tipos dinâmicos quando houver alternativa clara.

## 2.3. Ferramentas

| Ferramenta | Finalidade |
|---|---|
| Godot Engine | Desenvolvimento |
| GDScript | Programação |
| Git | Versionamento |
| GitHub | Repositório remoto |
| Blender 5.3 (instalado) | Modelagem, rigging e animação 3D — **PR19 confirmado (16/11/2026)**: props gerados por scripts Python headless (`tools/blender/` → glb → import Godot); piloto: Espada Comum |
| Audacity | Edição de áudio |
| draw.io | Diagramas técnicos |
| VS Code ou editor compatível | Edição de código |

A escolha de ferramentas auxiliares não deve gerar custos obrigatórios.

## 2.4. Plataforma alvo

**Status:** CONFIRMED — requisito pretendido (validação em hardware pendente).

- Windows x64, com **Windows 10 22H2 ou superior** como sistema operacional mínimo (decisão do criador, 04/11/2026 — ADR-011).
- Windows 7, 8 e 8.1 ficam fora do escopo oficial. Ampliações de compatibilidade dependem de aprovação (PROJECT_RULES.md, seção 5).
- A baseline ainda deve ser validada em hardware real: versão da engine, renderizador e build exportada.

# 3. Arquitetura geral

## 3.1. Princípios

A arquitetura deverá seguir:

- Separação de responsabilidades.
- Baixo acoplamento.
- Alta coesão.
- Composição antes de herança excessiva.
- Reutilização justificada.
- Dependências explícitas.
- Sistemas testáveis.
- Configurações centralizadas quando apropriado.

Não criar abstrações apenas para antecipar necessidades hipotéticas.

## 3.2. Organização conceitual

O projeto será dividido em quatro grandes áreas:

| Área | Responsabilidade |
|---|---|
| Core | Sistemas fundamentais e infraestrutura |
| Gameplay | Mecânicas e entidades do jogo |
| World | Reinos, cenários e exploração |
| Presentation | Interface, animações, efeitos e áudio |

Essa separação é conceitual. Não exige que cada área seja transformada em um módulo ou framework independente.

## 3.3. Dependências

Direção de dependências recomendada:

```text
Presentation
     |
     v
Gameplay
     |
     v
Core

World ------> Gameplay
World ------> Core
```

Regras:
- Core não deverá depender de sistemas específicos de gameplay.
- A interface não deverá implementar regras centrais de combate.
- O jogador não deverá conhecer detalhes internos da interface.
- Inimigos não deverão manipular diretamente elementos de HUD.
- Sistemas de mundo deverão utilizar interfaces e sinais quando apropriado.
- Evitar dependências circulares.

# 4. Estrutura de diretórios

Estrutura atual (após a migração 3D — ADR-012):

```text
AdventureKitty/
│
├── project.godot
│
├── scenes/
│   └── prototype3d/          # protótipo 3D atual (arena, player, enemy)
│
├── scripts/
│   ├── core/                 # combate agnóstico de dimensão (resolver, componentes)
│   ├── prototype3d/          # sistemas espaciais 3D (player, câmera, lock-on, inimigo)
│   ├── dialogue/             # resources de diálogo (conteúdo narrativo)
│   └── save/                 # SaveManager (autoload)
│
├── data/
│   └── dialogue/             # roteiros provisórios em .tres
│
├── assets/
│   └── audio/sfx/            # placeholders de áudio (reutilizados do 2D)
│
├── tests/
├── tools/asset_generation/   # geração de placeholders (SFX ainda ativo)
├── docs/
└── .agents/skills/
```

Estrutura 3D futura (conforme o jogo crescer — não criar pastas vazias):

```text
scenes/actors/{player,enemies,bosses,npcs} · scenes/world/{kingdoms,environments}
scenes/ui · scenes/effects
resources/{actors,enemies,items,equipment,combat}
assets/{models,animations,materials,audio,fonts,shaders}
```

A estrutura poderá ser ajustada conforme o projeto crescer.

Não criar pastas vazias apenas para reproduzir a estrutura acima.

## 4.1. Responsabilidades

- `scenes/`: cenas Godot.
- `scripts/`: lógica de programação.
- `resources/`: Resources e configurações reutilizáveis.
- `assets/`: arquivos visuais e sonoros.
- `data/`: dados externos, quando realmente necessários.
- `tests/`: testes automatizados e auxiliares.
- `docs/`: documentação.
- `addons/`: plugins e extensões.

Manter os arquivos relacionados próximos sempre que isso melhorar a navegação e a manutenção.

# 5. Sistema de cenas

A Godot utiliza cenas como unidades de composição.

Adventure Kitty deverá aproveitar esse recurso.

## 5.1. Cena principal

Estrutura conceitual:

```text
GameRoot
├── WorldContainer
├── PlayerContainer
├── CameraContainer
├── UIContainer
└── EffectsContainer
```

Essa estrutura é uma proposta inicial. A implementação poderá ser ajustada conforme as necessidades reais de composição.

## 5.2. Cenas reutilizáveis

As seguintes entidades deverão ser candidatas a cenas independentes:

- Player.
- Inimigos.
- Chefes.
- NPCs.
- Objetos interativos.
- Baús.
- Portas.
- Projéteis.
- Efeitos.
- Elementos de interface.

Uma cena reutilizável deve possuir uma responsabilidade clara.

Não transformar cada objeto visual simples em uma cena independente sem necessidade.

# 6. Arquitetura do jogador

## 6.1. Responsabilidades

O jogador deverá concentrar os componentes necessários para controlar Neko, sem centralizar toda a lógica do jogo em um único script.

Estrutura conceitual (protótipo 3D atual — `scenes/prototype3d/player_3d.tscn`):

```text
Player3D (CharacterBody3D)
├── Visual
│   ├── Body (MeshInstance3D — placeholder)
│   └── WeaponPivot (Swing procedural até pipeline de animação)
│
├── CollisionShape3D
├── Hurtbox (Area3D)
├── Hitbox (Area3D — Hitbox3D)
├── CameraRig (Node3D, top_level)
│   └── SpringArm3D → Camera3D (colisão de câmera nativa)
├── LockOn (LockOnComponent)
├── Sfx (SfxPlayer)
└── Components
    ├── Health (HealthComponent)
    └── Posture (PostureComponent)
```

Os nomes são ilustrativos. A árvore definitiva dependerá da implementação.

## 6.2. Responsabilidades dos componentes

| Componente | Responsabilidade |
|---|---|
| Movement | Movimento e direção |
| Combat | Execução de ataques |
| Posture | Postura e recuperação |
| Health | Vida e recebimento de dano |
| StateMachine | Estados e transições |
| Visual | Animações e apresentação |
| Hitbox | Detecção de ataques |
| Hurtbox | Recebimento de ataques |

A separação não deve resultar em comunicação excessivamente complexa.

Componentes simples poderão permanecer integrados quando não houver benefício real em separá-los.

# 7. Máquina de estados

## 7.1. Objetivo

Controlar os estados de personagens e impedir combinações inválidas de ações.

Estados iniciais propostos para Neko:

```text
IDLE
MOVING
ATTACKING
CHARGING_ATTACK
BLOCKING
PARRYING
DODGING
HIT
STAGGERED
DEAD
```

A lista é uma baseline, não uma especificação definitiva.

## 7.2. Regras

- Estados devem possuir condições de entrada.
- Estados devem possuir condições de saída.
- Transições inválidas devem ser bloqueadas.
- Ações incompatíveis não devem ocorrer simultaneamente.
- Interrupções devem ser definidas explicitamente.
- A apresentação visual deve acompanhar o estado mecânico.

Exemplo:

Neko não deverá iniciar um ataque normal enquanto estiver em um estado que impeça ações ofensivas.

O sistema de estados deverá considerar as regras específicas de parry, esquiva, stagger e morte.

## 7.3. Animação e lógica

Não utilizar animações como única fonte da verdade para as regras de combate.

A lógica deverá determinar quando uma ação é válida.

As animações poderão informar eventos relevantes, como:
- Início de uma janela de ataque.
- Ativação de uma hitbox.
- Fim de uma janela de parry.
- Finalização de uma ação.

A sincronização deverá ser testada para evitar discrepâncias entre animação e colisão.

# 8. Sistema de combate

## 8.1. Separação de responsabilidades

O sistema de combate deverá possuir responsabilidades bem definidas:

- Execução de ataques.
- Validação de ações.
- Detecção de acertos.
- Aplicação de dano.
- Defesa.
- Parry.
- Parry perfeito.
- Esquiva.
- Postura.
- Recuperação.
- Stagger.

## 8.2. Fluxo de ataque

Fluxo conceitual:

```text
Input
  |
  v
Validate Action
  |
  v
Start Attack
  |
  v
Attack Animation
  |
  v
Enable Hitbox
  |
  v
Detect Target
  |
  v
Resolve Combat Interaction
  |
  v
Apply Result
  |
  v
End Attack
```

## 8.3. Resolução de combate

O resultado de uma interação deverá considerar:

- Estado do atacante.
- Estado do defensor.
- Tipo de ataque.
- Direção.
- Hitbox.
- Hurtbox.
- Bloqueio.
- Parry.
- Parry perfeito.
- Esquiva.
- I-frames.
- Postura.

Evitar lógica duplicada em cada inimigo.

Uma regra compartilhada de combate deverá ser reutilizada quando as entidades participarem do mesmo tipo de interação.

## 8.4. Sistema de postura

A postura deverá ser independente da vida.

Responsabilidades:
- Valor atual.
- Valor máximo.
- Aplicação de dano de postura.
- Recuperação.
- Quebra.
- Estado de stagger.

Regra confirmada:

**O parry perfeito não consome postura de Neko e reduz a postura do inimigo.**

Não implementar essa regra de maneira diferente em cada inimigo.

# 9. Sistema de inimigos

Inimigos deverão utilizar componentes e comportamentos reutilizáveis.

Estrutura conceitual:

```text
Enemy
├── Visual
├── Collision
├── Hurtbox
├── Hitbox
├── Health
├── Posture
├── Combat
└── AIController
```

O `AIController` será responsável por decisões comportamentais.

Exemplos de comportamento:
- Patrulha.
- Perseguição.
- Aproximação.
- Preparação de ataque.
- Ataque.
- Recuperação.
- Defesa.
- Stagger.
- Morte.

Não implementar um framework genérico de inteligência artificial antes de existir necessidade concreta.

# 10. Comunicação entre sistemas

## 10.1. Signals

Utilizar signals da Godot para eventos desacoplados.

Exemplos:

```gdscript
signal health_changed(current: float, maximum: float)
signal posture_broken
signal enemy_defeated
signal interaction_requested
```

Os nomes e parâmetros deverão acompanhar os sistemas efetivamente implementados.

## 10.2. Referências diretas

Referências diretas são aceitáveis quando:
- A dependência é clara.
- O ciclo de vida é conhecido.
- Não existe acoplamento problemático.
- A relação é local e previsível.

Não utilizar signals para absolutamente tudo.

O objetivo é reduzir acoplamento, não tornar a comunicação desnecessariamente indireta.

# 11. Autoloads e serviços globais

Autoloads são recursos globais da Godot e deverão ser utilizados com moderação.

Candidatos possíveis:

| Serviço | Responsabilidade |
|---|---|
| GameManager | Estado global da sessão |
| SaveManager | Persistência |
| AudioManager | Gerenciamento de áudio |
| SceneManager | Transições entre cenas |

Esses serviços são propostas, não uma obrigação de implementar quatro autoloads.

Antes de criar um singleton, avaliar se a funcionalidade pode permanecer local.

Não utilizar um `GameManager` para armazenar toda a lógica do jogo.

# 12. Dados e Resources

## 12.1. Dados separados da lógica

Sempre que apropriado, utilizar Resources personalizados da Godot para armazenar configurações reutilizáveis.

Exemplos:
- Definições de inimigos.
- Definições de itens.
- Equipamentos.
- Armas.
- Habilidades.
- Configurações de ataques.
- Parâmetros de balanceamento.

Exemplo conceitual:

```gdscript
class_name WeaponData
extends Resource

@export var weapon_name: String
@export var base_damage: float
@export var posture_damage: float
@export var attack_duration: float
```

Os dados não devem ser duplicados em múltiplos scripts.

## 12.2. Identificadores

Itens, equipamentos, inimigos e outros conteúdos persistentes deverão possuir identificadores estáveis.

Evitar depender exclusivamente de nomes exibidos ao jogador.

Exemplo:

```text
weapon_iron_sword
item_crunchies  (exemplo na nomenclatura atual — D14/A3; a chave de save é `crunchies` desde a v4 (a "kibble" foi REMOVIDA — P3/G48 revoga a compatibilidade da D18) e IDs legados reais recebem nota de legado, sem renomear — D18)
enemy_basic_guard
kingdom_01_map
```

IDs não devem mudar simplesmente porque um nome foi traduzido ou alterado.

# 13. Sistema de salvamento

## 13.1. Requisitos

O sistema deverá suportar:
- Salvamento local.
- Carregamento.
- Múltiplos slots.
- Persistência de progresso.
- Persistência de inventário.
- Persistência de equipamentos.
- Persistência de melhorias.
- Persistência de missões.
- Persistência dos sachês.
- Persistência de exploração.
- Versionamento dos dados.

## 13.2. Estrutura

Formato JSON é uma possibilidade inicial para dados de save, desde que a estrutura seja validada e adequada ao volume de informações.

Exemplo conceitual:

```json
{
  "save_version": 1,
  "player": {
    "health": 100,
    "position": {
      "x": 100,
      "y": 200
    }
  },
  "progress": {
    "collected_sachets": [],
    "unlocked_kingdoms": [],
    "completed_quests": []
  },
  "inventory": {
    "items": []
  }
}
```

Esse exemplo é ilustrativo e não define o schema definitivo.

## 13.3. Integridade

O sistema deverá considerar:
- Dados incompletos.
- Arquivos corrompidos.
- Versões antigas.
- Migração de saves.
- Backups.
- Falhas durante a gravação.

Não sobrescrever um save válido sem garantir que a operação foi concluída corretamente.

Não armazenar caminhos frágeis de arquivos de desenvolvimento nos saves.

# 14. Gerenciamento de cenas e mundo

Os reinos deverão ser organizados de forma modular.

Cada reino deverá possuir:
- Cenas próprias.
- Dados próprios.
- Recursos próprios.
- Referências de NPCs.
- Referências de inimigos.
- Elementos de exploração.
- Entradas e saídas.
- Dados de progressão.

Evitar uma única cena gigantesca contendo os dez reinos.

## 14.1. Transições

As transições deverão:
- Controlar carregamento.
- Evitar perda de estado.
- Preservar o progresso.
- Gerenciar referências de cena.
- Tratar falhas de carregamento.

Fast travel deverá utilizar o sistema de transição de mundo, sem implementar uma segunda infraestrutura paralela.

# 15. Sistema de entrada

Utilizar o Input Map nativo da Godot.

Ações propostas:

```text
move_up
move_down
move_left
move_right

attack
charge_attack
ranged_attack
block
parry
dodge
interact

open_inventory
open_map
pause
```

Os nomes são sugestões iniciais.

O sistema deverá permitir:
- Teclado.
- Controle.
- Remapeamento, caso aprovado no escopo de acessibilidade.
- Leitura consistente de inputs.
- Tratamento de inputs durante transições de estado.

Não espalhar verificações de teclas físicas por toda a lógica do jogo.

# 16. Renderização 3D

**Migração 2D→3D (ADR-012):** os requisitos de pixel art (nearest-neighbor, escalonamento inteiro, grid de pixels) eram específicos do protótipo 2D e foram aposentados junto com ele. A direção visual 3D está confirmada (G31 — estilizado, escala humana, assets gratuitos adaptados); as especificações detalhadas permanecem OPEN (O26 parcial) e definirão requisitos de renderização finos.

Princípios atuais:
- Renderizador **Compatibility (ADR-003 — CONFIRMED por Q19)** suporta 3D; validação em hardware intermediário permanece (O24).
- Câmera third-person com colisão nativa via `SpringArm3D`.
- Iluminação e sombras configuradas na arena de protótipo (DirectionalLight3D + Environment).
- Validar desempenho: draw calls, sombras e densidade de geometria conforme o estilo for definido.
- UI permanece em camadas 2D (`CanvasLayer`) sobre a cena 3D.

Parâmetros finais de câmera (distância, FOV, sensibilidade, inversão) dependem de playtest.

# 17. Áudio

O sistema de áudio deverá separar categorias quando isso facilitar o controle.

Categorias possíveis:
- Master.
- Music.
- SFX.
- Ambience.

O sistema deverá permitir:
- Controle de volume.
- Alteração de trilha.
- Efeitos de combate.
- Ambiência por região.
- Sons de interface.

Não criar uma infraestrutura complexa de áudio antes de existir necessidade.

# 18. Desempenho

## 18.1. Objetivo

Meta inicial: 60 FPS no Windows.

Essa meta deverá ser validada com builds reais, não apenas no editor.

## 18.2. Cuidados

- Evitar processamento desnecessário em `_process`.
- Evitar `_physics_process` em objetos que não precisam dele.
- Evitar alocações desnecessárias em loops frequentes.
- Controlar quantidade de efeitos simultâneos.
- Utilizar recursos reutilizáveis.
- Evitar busca repetida de nós quando referências estáveis forem adequadas.
- Monitorar colisões e consultas físicas.
- Controlar quantidade de elementos animados.
- Avaliar carregamento de recursos.

Não otimizar prematuramente com base em suposições.

Medir antes de alterar a arquitetura por motivos de desempenho.

# 19. Testes

## 19.1. Tipos

### Unitários
Validar regras isoladas:
- Cálculo de dano.
- Cálculo de postura.
- Recuperação.
- Economia.
- Progressão.

### Integração
Validar comunicação:
- Jogador e inimigos.
- Combate e animação.
- Inventário e loja.
- Save e progresso.
- Mundo e fast travel.

### Gameplay
Validar experiência real:
- Movimento.
- Combate.
- Exploração.
- Puzzles.
- Chefes.
- Progressão.

### Regressão
Garantir que mudanças não quebrem funcionalidades existentes.

## 19.2. Critérios

Uma funcionalidade crítica não deverá ser considerada concluída sem validação.

Testes automatizados são recomendados sempre que proporcionarem cobertura útil.

Testes manuais continuam necessários para validar sensação de combate, leitura visual e experiência de jogo.

# 20. Segurança e distribuição

- Não incluir credenciais no projeto.
- Não armazenar tokens no repositório.
- Validar recursos externos.
- Verificar licenças.
- Evitar plugins de origem duvidosa.
- Testar builds em ambientes limpos.
- Separar arquivos de desenvolvimento dos arquivos distribuídos.
- Não incluir saves pessoais ou dados de teste desnecessários na distribuição.

# 21. Decisões técnicas pendentes

As seguintes decisões deverão ser tomadas conforme o desenvolvimento avançar:

| Decisão | Estado |
|---|---|
| Versão definitiva da Godot | CONFIRMED (ADR-001: 4.7.2 Stable, verificada no ambiente) |
| Migração 2D→3D | CONFIRMED (ADR-012) |
| Renderizador do projeto | CONFIRMED (Q19, 12/11/2026 — ADR-003: Compatibility, incluindo o 3D; sem migração preventiva para Forward+; gate de medição em hardware intermediário — O24) |
| Direção visual 3D (estilo, pipeline de modelos/animação) | CONFIRMED — estilo/pipeline (G31); especificações detalhadas OPEN (O26 parcial) |
| Parâmetros finais da câmera (distância, FOV, sensibilidade) | OPEN (O28 + playtest) |
| Navegação 3D (NavigationAgent3D/navmesh) | OPEN — entra com geometria de mundo real |
| Animação definitiva (AnimationTree, estados) | OPEN — entra com modelos reais (O26) |
| Validação do requisito Windows 10 22H2+ em hardware real | OPEN (requisito pretendido — ADR-011) |
| Implementação definitiva da máquina de estados | OPEN |
| Framework de testes | CONFIRMED — harness nativo headless (ADR-007/PR8), 7 suítes |
| Schema definitivo de save | Implementação em evolução — schema v2 documentado em `docs/SAVE_SCHEMA.md` (política G30/Q26/D11) |
| Estratégia de carregamento dos reinos | CONFIRMED — Q17/M4 (hub como cena própria; reinos carregados sob demanda) |
| Quantidade de autoloads | CONFIRMED — PR9: apenas `SaveManager` (verificado no `project.godot` em 15/11/2026; `GameSettings` é classe estática, `EventSfx` é nó por cena) |
| Formato definitivo dos dados de conteúdo | OPEN |

Não antecipar decisões que dependam de protótipos.

# 22. Evolução da arquitetura

A arquitetura deverá evoluir conforme as necessidades reais do projeto.

Uma mudança estrutural deverá:
1. Identificar o problema.
2. Avaliar alternativas.
3. Considerar o impacto nos sistemas existentes.
4. Escolher a solução proporcional.
5. Implementar gradualmente.
6. Testar regressões.
7. Atualizar a documentação.

Não reescrever sistemas funcionais apenas para adotar uma arquitetura teoricamente mais elegante.

# 23. Regra final

A arquitetura de Adventure Kitty deve permitir que o jogo cresça sem transformar cada nova funcionalidade em uma fonte de problemas.

**Priorizar clareza, previsibilidade, modularidade e simplicidade.**

A melhor arquitetura para o projeto não é a mais sofisticada: é aquela que permite desenvolver, testar, corrigir e expandir o jogo com segurança e sem complexidade desnecessária.

# Diálogos — avaliação Yarn Spinner (11/11/2026, PD-01)

**Estado:** BLOCKED. Sistema atual: `DialogueSequence`/`DialogueLine` (Resources em
`data/dialogue/*.tres`) + `DialogueBox` (visual conforme referência OoT Remake —
spec de 10/11/2026) + `EventSfx`. Necessidades narrativas **definidas** hoje são
lineares (casa, narração, baús); ramificação/variáveis são **possibilidades
futuras**, não requisitos atuais.

| Critério | Sistema atual | Yarn Spinner |
|---|---|---|
| Facilidade de criação | .tres simples, sem ferramenta de escrita | .yarn com editor; curva nova |
| Ramificação/variáveis | Não implementado (seria preciso construir) | Nativo (storylets, comandos, funções) |
| Integração com gameplay | Sinais diretos, controle total | Comandos/funções Yarn |
| Cutscenes | Narration própria da cutscene | Presenters (requer adaptação) |
| Persistência | SaveManager (schema próprio) | Save de estado de diálogo próprio (a integrar) |
| Localização | Sistema de tradução da Godot (disponível) | Via tradução da Godot ✓ |
| Manutenção/dependência | Zero dependências | Dependência externa ativa |
| Disponibilidade | — | **C#: MIT ✓ mas exige build .NET; GDScript: fonte/licença não localizáveis (bloqueio)** |

**Conclusão:** permanecer no sistema atual; reavaliar por PD-01 (gatilhos, merge G61).


# Automações de produção (avaliação — 11/11/2026, §7)

Critérios aplicados: problema real, não duplicar o que a Godot já faz,
custo de manutenção, benefício mensurável, uso por IAs, validação.

| Automação candidata | Avaliação | Decisão |
|---|---|---|
| Testes de regressão | Já existem 7 suítes (TEST_PLAN) cobrindo regras, fluxo, aceitação e UI ao vivo | **Já existente — usar** |
| Referências quebradas/ausentes | O import da Godot já reporta referências inválidas e a suíte headless captura SCRIPT ERROR | **Já coberto pela Godot — não duplicar** |
| Padronização de sprites (dimensões/margens) | Sonda temporária já usada na integração; casos futuros viram checks pontuais em testes | Sob demanda |
| Licenças pendentes | Checagem via THIRD_PARTY_LICENSES/ASSET_REGISTRY/PENDING_DECISIONS durante revisões (histórico da auditoria técnica na tag `docs-pre-cleanup` e em `docs/archive/`) | Manual, documentado |
| Áudio fora dos padrões | Regras em AUDIO_BIBLE; validação pontual por probe quando integrar novos arquivos | Sob demanda |

Conclusão: nenhuma automação nova neste momento — as existentes cobrem o
essencial; candidatos futuros entram com a produção dos reinos.


# Conexão do mundo — hub e reinos (Q17, 12/11/2026)

Hub como cena própria; cada reino como cena carregada sob demanda
(`change_scene`), conectados por rotas; fast travel = abstração de jogo sem
lore (estilo ídolos de Sekiro). Confirma M4. Por quê: portais de Sabu colidem
com N20 (cada portal o mata). AttackData: `chip_damage_ratio` e
`block_posture_cost_override` são propriedades **independentes** (dano à vida
que atravessa o bloqueio ≠ consumo de postura ao bloquear).

# Árvore de habilidades — resumo (D20/A6, 12/11/2026)

Três ramificações (Espada/Postura/Movimentação), 30 habilidades; Espada desbloqueada ao derrotar Ignis; Postura/Movimentação em Ourobor; acesso somente em pontos de descanso (R1). **Especificação completa: `docs/SKILL_TREE_DESIGN.md`** (não duplicada aqui).
