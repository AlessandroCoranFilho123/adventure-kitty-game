# Adventure Kitty — API da Engine (referência para agentes)

> **Verificado na máquina do projeto:** Godot **4.7.2.stable.official**
> (`C:/Users/Alessandro/Desktop/Godot_v4.7.2-stable_win64.exe`). Nada aqui é
> presumido — tudo abaixo foi executado e confirmado (PROJECT_RULES 11).
> Fontes: `tools/probe_godot_api.gd` (sonda) e `--dump-extension-api`.

## 1. Dump da API completa (on demand — não versionar)

```bash
mkdir -p build/engine_api && cd build/engine_api
"C:/Users/Alessandro/Desktop/Godot_v4.7.2-stable_win64.exe" --headless --dump-extension-api
```

- Gera `extension_api.json` (~7 MB, **1036 classes, 41 singletons** em
  4.7.2) — `build/` é gitignored; consultar com grep/jq antes de usar
  qualquer propriedade/método nativo que os docs não cubram.
- Variante com tipos exatos: `--dump-extension-api-with-precise-types`.

## 2. Sonda de capacidades (`tools/probe_godot_api.gd`)

```bash
"C:/Users/Alessandro/Desktop/Godot_v4.7.2-stable_win64.exe" --headless --path . \
    --script res://tools/probe_godot_api.gd
```

Resultado verificado em 27/11/2026 (4.7.2):

| Classe | Existe | Instanciável | Uso previsto no projeto |
|---|---|---|---|
| `AudioStreamInteractive` | ✓ | ✓ | Música dinâmica: clipes com transições (exploração ↔ combate ↔ stinger) — ver `AUDIO_BIBLE.md` (G33) |
| `AudioStreamSynchronized` | ✓ | ✓ | Camadas simultâneas sincronizadas por loop (percussão/intensidade) |
| `AudioStreamPolyphonic` | ✓ | ✓ | Vozes múltiplas em um único player (SFX agrupados) |
| `BoneMap` | ✓ | ✓ | Retarget: mapear nomes de ossos do esqueleto de Neko/UAL2 |
| `SkeletonProfile` / `SkeletonProfileHumanoid` | ✓ | ✓ | Perfis de retarget humanoide (manequins Kenney — Fase 5, variante A G42) |
| `AnimationLibrary` | ✓ | ✓ | Bibliotecas de animação por entidade |

## 3. Notas de integração (quando a produção chegar lá)

- **Música dinâmica (G33 — produção ainda não começou):** o `RegionMusic`
  atual toca faixa completa com cooldown/fade. A migração natural é
  `AudioStreamInteractive` (troca por transição sem recomeço) com
  `AudioStreamSynchronized` para camadas de intensidade — avaliar na
  composição, não antes (nada implementado sem decisão do criador).
- **Retarget Fase 5:** `BoneMap` resolve o mapeamento esqueleto→esqueleto;
  Neko é felino antropomórfico — o perfil `SkeletonProfileHumanoid` serve
  como base de NOMES de ossos, não de proporções; proporções ficam no mesh.
- **Warnings como erro:** `project.godot` `[debug]` tem
  `gdscript/warnings/treat_warnings_as_errors=true` — qualquer warning de
  compilação GDScript quebra o script. `push_warning()` é RUNTIME e não é
  afetado (usado de propósito, ex.: falha de fonte em `UiTheme`).
