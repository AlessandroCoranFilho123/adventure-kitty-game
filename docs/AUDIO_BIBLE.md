# Adventure Kitty — Audio Bible

> **Projeto:** Adventure Kitty
> **Documento:** Audio Bible
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Requisitos confirmados + direção musical em aberto
> **Referências:** GDD.md, TECHNICAL_DESIGN.md, ASSET_REGISTRY.md

---

# 1. Objetivo

Este documento define a direção sonora de Adventure Kitty. A identidade musical detalhada ainda não foi definida; este documento registra os requisitos de sistema e as prioridades confirmadas.

# 2. Requisitos confirmados

**Status: CONFIRMED**

- O áudio deve apoiar uma aventura de fantasia com personalidade própria.
- Cada reino deve possuir identidade sonora coerente com sua ambientação.
- Os efeitos de **parry** e **parry perfeito** são especialmente importantes: devem transmitir precisão e satisfação, e o parry perfeito deve possuir identidade sonora facilmente reconhecível.
- O combate deve possuir efeitos distintos para: ataque, impacto, bloqueio, parry, parry perfeito, quebra de postura, dano recebido e morte.
- O sistema de áudio deve suportar canais separados de volume: **Master, Music, SFX e Ambience**.
- O orçamento de áudio é R$ 0,00: priorizar ferramentas gratuitas e recursos com licença compatível com uso comercial.
- Não utilizar músicas ou efeitos protegidos como assets de produção.
- Manter registro de origem e licença de todo áudio de terceiros em ASSET_REGISTRY.md e THIRD_PARTY_LICENSES.md.

# 3. Estrutura de categorias

**Status: CONFIRMED — sistema; conteúdo OPEN**

| Categoria | Conteúdo previsto |
|---|---|
| Música | Tema principal, temas de reinos, exploração, combate, chefes, menus, momentos narrativos |
| Ambiência | Sons naturais e ambientais por região |
| SFX de combate | Ataques, impactos, bloqueio, parry, parry perfeito, quebra de postura, dano, morte |
| SFX de mundo | Inimigos, NPCs, ambiente interativo, coleta |
| SFX de interface | Menus, confirmação, erro, notificações |
| Áudio de chefes | Vocais/assinaturas próprias, quando aprovado |

# 4. Em aberto

**Status: OPEN**

- Direção musical (instrumentação, gêneros, referências sonoras).
- Método de produção (composição própria, ferramentas, contratação).
- Temas por reino.
- Tema principal.
- Vozes ou vocalizações de personagens.
- Regras de transição e crossfade entre trilhas.
- Concorrência de sons e prioridades de mixagem.

# 5. Sistema técnico

**Status: CONFIRMED — requisitos; implementação segue TECHNICAL_DESIGN.md**

- Buses de áudio separados com controle independente de volume (Master, Music, SFX, Ambience).
- Opção de mutar canais individualmente.
- Efeitos sonoros de combate responsivos (latência mínima entre input e som).
- Prevenção de clipping e consistência de volume entre efeitos.
- Considerar transições musicais coerentes com o estado do jogo (exploração → combate → chefe).

# 6. Placeholders do protótipo

**Status: CONFIRMED — política**

O protótipo técnico utiliza efeitos sonoros sintéticos gerados programaticamente (WAVs simples, sem origem externa). Eles servem apenas para validar feedback de combate e não representam a identidade sonora final. Todos estão registrados em ASSET_REGISTRY.md.

# 7. Ferramentas candidatas

**Status: PROPOSED — todas gratuitas**

- Audacity: edição e conversão de áudio.
- FamiStudio: trilhas em estilo chiptune, caso a direção musical siga por esse caminho.
- Ferramentas nativas da Godot para buses e mixagem.

# 8. Regras de manutenção

1. Nenhum asset de áudio entra no projeto sem registro de proveniência.
2. A identidade sonora do parry perfeito deve ser preservada em qualquer produção futura de áudio.
3. Definições musicais por reino devem acompanhar o desenvolvimento de cada reino em KINGDOMS.md.
