# Adventure Kitty — Test Plan

> **Projeto:** Adventure Kitty
> **Documento:** Test Plan
> **Versão:** 1.0
> **Última atualização:** 10/11/2026
> **Status:** Estratégia definida + casos em expansão
> **Referências:** PROJECT_RULES.md, TECHNICAL_DESIGN.md, GDD.md, SCOPE.md

---

# 1. Objetivo

Este documento define a estratégia de testes de Adventure Kitty. Toda alteração relevante deve ser testada; nunca afirmar que um teste passou sem tê-lo executado.

# 2. Estratégia de ferramentas

**Status: CONFIRMED — baseline para o protótipo**

- Harness de testes nativo: script GDScript executado pela Godot em modo headless (`tests/run_tests.gd`), sem dependências externas.
- Motivo: orçamento R$ 0,00 e regra de evitar dependências sem avaliação de manutenção (PROJECT_RULES.md 10).
- Frameworks externos (GUT, gdUnit4) podem ser avaliados no futuro, mas não são dependências do projeto atual.

## 2.1. Camadas de validação

1. **Parsing/import:** `godot --headless --import` — projeto importa sem erros.
2. **Testes unitários:** `godot --headless --script res://tests/run_tests.gd` — regras isoladas.
3. **Smoke 3D (arena):** `godot --headless --path . --script res://tests/smoke_proto3d.gd` — executa a arena 3D real e valida movimento relativo à câmera, câmera (follow/orientação), lock-on (adquirir/trocar/soltar), detecção espacial, regra do parry perfeito (G3), i-frames, quebra de postura e a cadeia IA→telegraph→ataque→dano.
4. **Execução headless da cena principal (arena 3D):** `godot --headless --path . --quit-after N` — rodar sem nenhum erro de runtime (verificar ausência de `SCRIPT ERROR` no log).
5. **Playtest manual:** sensação de combate, leitura visual e áudio — não substituível por automação.

# 3. Casos críticos

## 3.1. Movimento

- Movimento funciona de forma relativa à câmera (3D).
- Diagonal normalizada (velocidade diagonal ≤ velocidade cardinal).
- Colisões impedem atravessar paredes.
- Posição permanece válida após colisões contínuas.
- Movimento cessa corretamente quando a entrada cessa.

## 3.2. Combate

- Ataques disparam o comportamento correto e aplicam dano apenas na janela ativa.
- Um ataque não aplica dano múltiplas vezes no mesmo alvo.
- Hitboxes correspondem ao comportamento visual.
- Janela de parry respeitada; janela perfeita distinguível da normal.
- Parry perfeito: sem dano de vida, sem custo de postura de Neko, dano de postura ao inimigo.
- Parry normal: sem dano de vida, pequeno custo de postura.
- Bloqueio: sem dano de vida, pressão de postura transferida.
- Esquiva: i-frames apenas no intervalo definido; fora dele, dano normal.
- Quebra de postura dispara stagger e recupera corretamente.

## 3.3. IA de inimigos

- Detecção funciona no alcance definido.
- Transições de estado válidas apenas.
- Inimigo não ataca de estados inválidos.
- Inimigo pode ser interrompido (parry perfeito → flinch).
- Recompensa de morte concedida exatamente uma vez.

## 3.4. Inventário e economia (fases futuras)

- Adição, remoção e empilhamento corretos.
- Quantidades com tratamento seguro.
- Crunchies concedido/deduzido corretamente.
- Compra sem fundos tratada; venda respeita permissão por item.
- Recompensas duplicadas prevenidas.

## 3.5. Salvamento (fases futuras)

- Save criado e recarregado com posição, inventário, progresso de reinos, chefes e missões preservados.
- Arquivos corrompidos tratados sem descartar silenciosamente dados.
- Versão de save validada; migração definida quando houver mudança de schema.

## 3.6. Regressão

- Mudanças em postura/parry devem reexecutar os testes de combate completos.
- Mudanças em economia devem reexecutar testes de inventário/loja.

# 4. Playtest do protótipo

**Status: CONFIRMED — critérios manuais**

Checklist manual do protótipo técnico (SCOPE.md 4.4):

- [ ] Neko se movimenta corretamente de forma relativa à câmera (3D).
- [ ] Câmera mantém enquadramento adequado.
- [ ] Ataques atingem somente com hitbox ativa.
- [ ] Inimigo apresenta telegraph compreensível.
- [ ] Bloqueio funciona consistentemente.
- [ ] Parry e parry perfeito são distinguíveis (visual e sonoro).
- [ ] Parry perfeito não consome postura de Neko.
- [ ] Parry perfeito reduz postura do inimigo.
- [ ] Esquiva evita ataques durante i-frames.
- [ ] Quebra de postura testável nos dois lados.
- [ ] Feedback de combate suficiente para entender cada ação.
- [ ] Sem erros críticos que impeçam o teste.

# 5. Processo

1. Antes de finalizar uma alteração: executar camadas 1–3 e registrar resultado.
2. Falhas conhecidas não podem ser ocultadas nem ter testes removidos para passar.
3. Tarefas só são concluídas sem falhas críticas não resolvidas (PROJECT_RULES.md 14).
4. Registrar em ASSET_REGISTRY.md/CHANGELOG.md quando testes não puderem ser executados e o risco remanescente.

# 6. Cobertura atual

**Status: implementação acompanhando o protótipo**

- Harness nativo implementado (`tests/`): suíte unitária de postura/vida (dano, quebra única, recuperação com atraso, reset por fração) e suíte de regras de combate (janelas de parry/perfeito, bloqueio, i-frames, não bloqueável/não parryável, aplicação via componentes — incluindo a regra G3 do parry perfeito).
- Smoke 3D (`tests/smoke_proto3d.gd`, headless): movimento relativo à câmera, câmera (follow/orientação), lock-on, detecção espacial, regra G3, i-frames, quebra de postura e cadeia completa de IA na arena 3D. (O smoke 2D anterior e o smoke da vila foram aposentados com a migração; roundtrip de save/respawn em cena real serão recriados junto com o fluxo de jogo 3D.)
- **Feedback de playtest do criador (04/11/2026) — registrado e tratado:** respawn inexistente → implementado; falta de tela de saves → 3 slots + Continuar no menu; falta de pausa → menu de pausa; quebra de postura fraca → stagger mais longo/punitivo + feedback visual; parry com timing esquisito → janelas ampliadas + windup antecipável (2 fases + "!" + direção travada); sprites → refinados + derivados de packs.
- Playtest manual contínuo do criador (checklist da seção 4).
- Casos de inventário/economia/progresão serão adicionados conforme as fases avançem (ROADMAP.md).


# Suítes automatizadas (10/11/2026 — AK-197)

Execução (a partir do diretório do projeto; Godot 4.7.2):

1. `godot --headless --path . --script res://tests/run_tests.gd` — unitários: postura, regras de combate (D1–D4) e SaveManager (escrita atômica/corrupção).
2. `godot --headless --path . --script res://tests/smoke_proto3d.gd` — fundação 3D: movimento, câmera, lock-on, combate, esquiva (G19) e suíte L3 (AK-002..004/008/009/120, D1/D3/D4).
3. `godot --headless --path . --script res://tests/smoke_cutscene3d.gd` — os 8 atos da cutscene.
4. `godot --headless --path . res://tests/smoke_flow3d.tscn` — menu, saves v2, casa/diálogo, morte de inimigo, inventário, O5.
5. `godot --headless --path . res://tests/smoke_newgame_flow.tscn` — aceitação do fluxo de Novo Jogo (menu → slots → cutscene → casa → arena → Continuar restaura).
6. `godot --headless --path . --quit-after 300` — menu headless; verificar AUSÊNCIA de `SCRIPT ERROR`.
7. `godot --path . res://tests/live_validation.tscn` — janela real, input injetado, 50 verificações + screenshots em `build/captures/live/`.

As suítes usam `user://test_saves` (`SaveManager.save_dir` injetável) — o save real fica intacto.
