# Adventure Kitty — Auditoria de Prontidão para Repositório Público

> **Fase 6 do plano de reorganização de docs (05/12/2026).** SOMENTE LEITURA — nenhum arquivo foi corrigido, removido ou reescrito nesta fase; nenhuma opção de histórico foi executada; nenhuma visibilidade foi alterada.
> Cada achado está classificado: **BLOQUEIA** (impede publicar), **CORRIGIR ANTES** (barato/obrigatório antes de publicar), **ACEITÁVEL** (pode ir assim).
> Evidências reproduzíveis: os comandos estão indicados em cada seção.
>
> **⚠️ ATUALIZAÇÃO (05/12/2026, criador): o repositório JÁ ESTÁ PÚBLICO.** Os achados BLOQUEIA (classe C no disco e no histórico) estão expostos AGORA — priorizar a substituição dos assets classe C e o filter-repo (na ordem do §6.5).

---

## Resumo executivo

| # | Item | Veredito |
|---|---|---|
| 6.1 | Segredos (árvore + histórico) | **ACEITÁVEL** |
| 6.2 | Dados pessoais (caminhos, e-mail, nome) | **RESOLVIDO (05/12/2026)** — caminhos neutralizados nos docs; **identidade final dos commits = a conta real do criador** (`Alessandro Coran Filho <alessandrocoran90@gmail.com>` — N37: commits pela conta dele, não "Adventure Kitty"); nome já exposto publicamente pelo URL do GitHub |
| 6.3 | Arquivos que não devem ir / binários | **ACEITÁVEL** |
| 6.4 | Proveniência de assets (disco) | **RESOLVIDO (05/12/2026)** — os 18 classe C substituídos por equivalentes IA/procedurais (commit `213f5c6`-era, agora reescrito); gate do projeto VERDE |
| 6.5 | Histórico Git (classe C/D + órfãos) | **RESOLVIDO (05/12/2026)** — opção A executada com autorização do criador: filter-repo (mailmap + 18 classe C + 2.017 órfãos) + force-push; classe C/órfãos/e-mail = 0 no histórico público; `.git` 797→91 MB |
| 6.6 | Licenças do repo | **PARCIALMENTE RESOLVIDO (05/12/2026)** — LICENSE MIT criada (PD-41) + CC0 dos assets (PD-42); resta: aviso de créditos dos packs no README/site e AK-091 (textos no export) |
| 6.7 | Marcas e terceiros no conteúdo | **ACEITÁVEL** |
| 6.8 | Conteúdo interno (IA/bastidores) | **DECISÃO DO CRIADOR** — 16 arquivos listados |
| 6.9 | Jogo público (build/ícone/README) | **CORRIGIR ANTES** — lacunas listadas |
| 6.10 | Checklist de decisões | lista final para o criador |

---

## 6.1. Segredos — ACEITÁVEL

**Árvore atual:** `git grep -l -i -E "ghp_|github_pat_|AKIA|-----BEGIN|api[_-]?key|Bearer |password\s*[:=]|secret\s*[:=]|token\s*[:=]" -- .` → **0 arquivos**.

**Histórico completo:** `git log --all -S"<padrão>"`:

| Padrão | Commits | Avaliação |
|---|---|---|
| `ghp_`, `github_pat_`, `-----BEGIN`, `api_key`, `Bearer `, `password` | **0** | limpo |
| `secret` (−i) | 7 | falso positivo: pt-BR "áreas **secret**as" |
| `token` (−i) | 10 | falso positivo: contagem de "tokens" de contexto (G54/G55/Context7) |
| `AKIA` | 2 (ad2e189, db660f1) | falso positivo: bytes de `assets/environment/buildings/Textures/Normals Godot-Unity/T_UnevenBrick_Normal.png` (normal map do pack CC0; `git grep -c AKIA ad2e189` aponta o PNG) |

`gitleaks` não foi instalado (dependência exige aprovação — PROJECT_RULES §10); a varredura usou `git grep` + `git log -S` conforme o plano.

## 6.2. Dados pessoais — CORRIGIR ANTES (+ decisão do criador)

**Evidência:** `git grep -n "C:[/\]Users" -- docs/` → 5 ocorrências; `git log --all -S"C:\Users" --oneline` → 5 commits.

| Onde | O que |
|---|---|
| `docs/ENGINE_API.md:4,12,23` | `C:/Users/<usuário>/Desktop/Godot_v4.7.2-stable_win64.exe` (binário da engine no Desktop) — *neutralizado em 05/12/2026* |
| `docs/asset_production/ASSET_PIPELINE.md:331,349` | `C:\Users\<usuário>\AppData\Local\Programs\Blockbench` (instalação) — *neutralizado em 05/12/2026* |
| `docs/ARCHITECTURE_DECISIONS.md:126` | "repositório inicializado no diretório pessoal do usuário (`C:/Users/<usuário>`)" — *neutralizado em 05/12/2026* |

**Autor do Git em todo o histórico:** nome real + **e-mail pessoal** (`git log --all --format="%an <%ae>" | sort -u` — e-mail omitido deste relatório). O nome também está no URL público do GitHub. **Decisão 6.2:** caminhos neutralizados; e-mail será limpo pelo filter-repo com mailmap (§6.5).

**Decisão do criador (6.2):** (a) os 5 caminhos de documentação podem ser neutralizados (ex.: `C:/Users/<usuário>/…`) — CORRIGIR ANTES barato; (b) nome/e-mail no histórico: **escolha do criador** — o nome já é público no URL do GitHub; o e-mail pessoal só desapareceria com a opção B do 6.5 (repo novo).

## 6.3. Arquivos que não devem ir — ACEITÁVEL

- `.gitignore` cobre: `.godot/`, `export/`, `export_credentials.cfg`, `build/`, `assets/temp/` (e o padrão de staging do criador). **0 arquivos rastreados** em `build/`, `.godot/`, `assets/temp` (`git ls-files | grep …` = 0).
- **Saves (`user://`):** fora do repositório por design (`user://` nunca é commitado) — `git ls-files` não contém saves.
- **Top-20 maiores blobs de TODO o histórico** (`git rev-list --objects --all | git cat-file --batch-check`): todos são assets do jogo — maior é `T_BrushedNoise.png` (12,7 MB, pack CC0), `UAL2_Standard_RM.glb` (7,9 MB CC0), `main_menu_theme.mp3` (4,5 MB, música do criador). **Nenhum arquivo pessoal, save ou backup.**

## 6.4. Proveniência de assets — BLOQUEIA

**Evidência:** `python tools/asset_coverage.py` → "348 no disco | 120 paths no registro | proveniência a confirmar (PD-12/PD-30): 18" e `--gate` → **exit 1, 16 arquivos não-redistribuíveis**. Cruzando com ASSET_REGISTRY/THIRD_PARTY e o disco:

### Classe C — BLOQUEIA até provar autoria ou substituir (18 arquivos no disco)

| Arquivo (no disco) | Registro | Uso |
|---|---|---|
| `assets/audio/music/cutscene.mp3` | PD-30 | cutscene de abertura |
| `assets/audio/music/japanese.mp3` | PD-30 | música |
| `assets/audio/music/main_menu_theme.mp3` | PD-30 | tema do menu |
| `assets/audio/sfx/ui/ui_hover.mp3` | PD-30 | hover de botões |
| `assets/environment/kirigakure/grass_kirigakure_ground.png` | PD-30 | chão de Kirigakure |
| `assets/environment/kirigakure/sabu_house_floor.jpg` | PD-30 | piso da casa |
| `assets/environment/props/fallen_woodland_oak_log.glb` (+ albedo) | PD-30 | cenário |
| `assets/environment/props/hollow_veteran_oak_stump.glb` (+ albedo) | PD-30 | cenário |
| `assets/environment/props/treasure_chest.glb` (+ 3 texturas) | PD-30 | baú (N33: "está muito bom" — criador mantém) |
| `assets/sprites/ui_dialog_background.png` | PD-30 | pergaminho de diálogo/tutorial/árvore/descanso |
| `assets/ui/main_screen.png` | PD-30 | fundo do menu |
| `assets/sprites/sabu_portrait.png` | PD-31 | retrato dos tutoriais |
| `assets/sprites/MenuButton.png` + `Container1.png` | PD-12 | tema de botões/painéis (UiTheme global) |

**DECIDIDO (05/12/2026, checklist 6.10): SUBSTITUIR** os 18 com IA + assets do criador (mesmo fluxo dos corações) — nenhum classe C será redistribuído; pendências por asset vivem em PD-30/PD-31/PD-12.

*(kirigakure_theme.mp3 consta no gate mas já foi removida do disco — G51; SquareMenuButton.png consta como ausente no disco sem tombstone no registro — sincronizar registro.)*

### Classe A/B — OK (amostra verificada)

- **A (CC0/OFL com licença no repo):** Quaternius Nature (68 glTF), Fantasy Props (156), Buildings/Pixel Fantasy, UAL2 + manequins, fontes Cinzel/Nunito (OFL.txt em `assets/fontes/` — verificado). Licenças em `docs/licenses/assets-3d-pack/` e `THIRD_PARTY_LICENSES.md`.
- **B (autoria do criador com registro):** corações (04/12), ícones espada/arco/Crunchies, `ui_map_locked`/carta, MP3s de eventos (`game_start/game_over/chest_open`), modelos por script (`tools/blender/`), música de região (G51).

**Regra aplicada:** "Royalty Free" escrito dentro de material de glb **não** foi aceito como licença; apenas arquivos de licença no repo ou registro do criador.

## 6.5. Histórico Git — BLOQUEIA (opções A/B SEM executar)

**Evidência:**
- Classe C atual está em **todo o histórico** desde que foi commitada (`git log --all --stat -- <caminho>`).
- **~2.106 blobs de órfãos** (467 png, 302 gltf, 302 bin, 28 glb, 14 ttf, 883 .import ≈ 305 MB) removidos em `db660f1` ("remove ~2.4k unused asset files") **continuam no histórico** — proveniência desconhecida (nomes em alemão/inglês de packs não identificados).
- **Medieval Village MegaKit: 0 commits** (`git log --all -- "*Medieval*"` = 0) — nunca entrou ✓. **Cute Fantasy: 0 commits** ✓.
- Tamanho: `.git` ≈ 797 MB (loose) / pack 250,86 MiB.

### Opção A — Reescrever histórico (filter-repo/BFG) removendo classe C + órfãos
- **Prós:** mantém os commits e o histórico público atual; o repo já tem o remoto configurado.
- **Contras:** risco de corromper refs/tags; **exige force-push e novo clone** de todos os locais; hashes mudam (o CHANGELOG/docs citam hashes antigos que deixariam de resolver); operação destrutiva executada pelo criador.

### Opção B — Publicar repositório NOVO (histórico limpo/squashed) e manter o atual privado
- **Prós:** simples e seguro; escolhe-se exatamente o que entra (sem classe C/órfãos); sem force-push; o atual continua como arquivo privado.
- **Contras:** perde o histórico público (commits/AKs); o espelho Context7/G56 e os URLs citados precisariam apontar ao novo repo; o e-mail do autor some automaticamente (só o que o novo git configurar).

**A escolha é do criador (PD-48/6.10). Nada foi executado.**

**DECIDIDO (05/12/2026, checklist 6.10): opção A — filter-repo no repositório atual, executado PELO CRIADOR** (regra do plano: agentes não reescrevem histórico). Receita para o criador:

```bash
pip install git-filter-repo
# 0) mailmap (DECIDIDO 05/12/2026: limpar o e-mail pessoal do histórico) — descobrir o e-mail e criar o
#    arquivo FORA do repositório (não commitar; descubra com: git log --format="%ae" | sort -u):
#    conteúdo do arquivo (uma linha): Novo Nome <novo@email> Nome Antigo <e-mail-antigo>
git log --format="%ae" | sort -u
git filter-repo --mailmap %TEMP%\mailmap.txt
# 1) remover do histórico os 18 arquivos classe C (lista do §6.4):
git filter-repo --invert-paths --path assets/audio/music/cutscene.mp3 --path assets/audio/music/japanese.mp3 --path assets/audio/music/main_menu_theme.mp3 --path assets/audio/sfx/ui/ui_hover.mp3 --path assets/environment/kirigakure/grass_kirigakure_ground.png --path assets/environment/kirigakure/sabu_house_floor.jpg --path assets/environment/props/fallen_woodland_oak_log.glb --path assets/environment/props/fallen_woodland_oak_log_FGA-119-albedo-256.png --path assets/environment/props/hollow_veteran_oak_stump.glb --path assets/environment/props/hollow_veteran_oak_stump_FGA-117-albedo-128.png --path assets/environment/props/treasure_chest.glb --path assets/environment/props/treasure_chest_Fresh_pixel_basecolor.png --path assets/environment/props/treasure_chest_Fresh_pixel_normal.png --path assets/environment/props/treasure_chest_Fresh_pixel_orm.png --path assets/sprites/ui_dialog_background.png --path assets/ui/main_screen.png --path assets/sprites/sabu_portrait.png --path assets/sprites/SquareMenuButton.png
# 2) remover do histórico os ~2.1k órfãos removidos em db660f1 (gerar a lista e aplicar):
git diff-tree --no-commit-id --name-only -r db660f1 > %TEMP%\orphans.txt
git filter-repo --invert-paths --paths-from-file %TEMP%\orphans.txt
# 3) re-adicionar o remote e force-push (o filter-repo remove o origin):
git remote add origin https://github.com/AlessandroCoranFilho123/Adventure_Kitty_Game.git
git push --force --all origin && git push --force --tags origin
```

**Atenção (responsabilidade do criador):** filter-repo reescreve TODOS os hashes; refs/tags/branches precisam de force-push; clones locais ficam inválidos; o espelho do site (G56/Context7) deve ser republicado depois. Fazer backup do `.git` antes (`xcopy /E /I .git %TEMP%\git-backup`).

**⚠️ ORDEM CORRETA (o filter-repo remove os arquivos também da PASTA atual):** os 18 classe C incluem assets **em uso** (pergaminho, main_screen, MenuButton/Container1, MP3s, baú). Rodar o filter-repo ANTES de substituí-los quebraria o jogo. Sequência recomendada:
1. **Substituir** os 18 assets classe C por novos (IA + assets do criador) na pasta, com commit;
2. **Então** rodar o filter-repo (só sobrará no histórico o que é para sumir de fato);
3. Force-push + republicar o espelho (G56).

*(Alternativa: rodar o filter-repo primeiro e re-adicionar os arquivos em uso a partir de um backup num commit novo — mas a substituição primeiro é mais limpa e evita histórico novo com classe C.)*

## 6.6. Licenças do repo — CORRIGIR ANTES

- **LICENSE na raiz: NÃO EXISTE** (`Get-ChildItem LICENSE*` → nada). **PD-41** respondeu "MIT" — registrar o texto (CORRIGIR ANTES: criar `LICENSE`).
- **Aviso de assets:** separar licença de código (MIT) da de assets (**PD-42** — resposta CC0 a registrar; aviso em `ASSET_REGISTRY`/`THIRD_PARTY_LICENSES`).
- **THIRD_PARTY_LICENSES:** completo para os packs em uso (Quaternius ×3, UAL2, fontes com OFL **distribuído** em `assets/fontes/` — verificado). Godot MIT citado.
- **AK-091:** o build exportado deve incluir os textos de licença — a Godot não exporta .txt por padrão (verificar no primeiro export; `export_presets.cfg` ainda não existe).
- **README:** existe e descreve o jogo, mas está **desatualizado**: cita "vitrine pessoal — D15/P28" (stale — N34), "Eastward" como referência visual (G31: referência só do 2D) e "save v5" (atual: v6) — CORRIGIR ANTES.

## 6.7. Marcas e terceiros no conteúdo — ACEITÁVEL

`git grep -i -E "zelda|sekiro|nine sols|wind waker|link to the past|eastward" -- "*.gd" "*.tscn" "*.tres" "*.godot"` → apenas **8 comentários de código** citando inspiração (`ref. Sekiro`, `fluxo inspirado em Zelda`, `estilo Zelda`) — permitido pelo plano. **Nenhum** diálogo (.tres), cena ou dado deriva de marca de terceiros. Músicas/nomes de itens são autorais (Crunchies, Pílula Curativa, sachês — N14/D14/Q5).

## 6.8. Conteúdo interno não destinado a visitantes — DECISÃO DO CRIADOR

`git grep -l -i -E "\bGLM\b|Codex|Claude|\bagente(s)?\b" -- "*.md"` → **16 arquivos**:

- **Processo puro (candidatos a privado):** `GLM_HANDOFF.md`, `archive/GLM_REPORT_2026-11-20.md`, `PENDING_DECISIONS.md` (andamento de PDs), `TOOLBOX.md` (avaliações de ferramentas), `PROJECT_RULES.md` §3/§9 (instruções a agentes), `AGENTS.md` (raiz, instruções a IA), `.agentignore`.
- **Design com menções de bastidor (podem ficar com pequenos ajustes):** `GDD.md` (§37 regras citam "agente"), `CANON_SUMMARY.md` (gerado; linhas citam auditorias), `DECISIONS.md` (fontes citam "auditoria externa"/"Solicitação do criador"), `UI_UX.md`/`ASSET_PIPELINE.md`/`release/WEBSITE.md`/`ENGINE_API.md`/`INDEX.md`/`archive/TECHNICAL_AUDIT_partes_arquivadas.md`/`archive/README.md` (menções pontuais).

**Sem decidir:** o criador escolhe o que fica visível (portfólio costuma expor README + design; bastidores de IA são escolha dele). Opções típicas: (i) publicar tudo, (ii) excluir docs de processo no repo novo (opção B do 6.5), (iii) mover para pasta privada.

**DECIDIDO (05/12/2026, checklist 6.10): PUBLICAR TUDO** — os 16 arquivos com menções de bastidor ficam visíveis no repo público; nenhuma exclusão de conteúdo interno.

## 6.9. Jogo público — CORRIGIR ANTES (lacunas)

| Lacuna | Evidência | Ref |
|---|---|---|
| `export_presets.cfg` ausente | `.gitignore` nota + AK-083 | AK-083 |
| Ícone do jogo ausente | `project.godot` sem `config/icon`; `icon.svg` não existe | AK-083 |
| Requisitos **testados** vazios | WS-013/`DISTRIBUTION.md` §3 (O24 pendente em hardware real) | O24 |
| README desatualizado | D15/P28, Eastward, save v5 | 6.6 |
| Página de download no site | depende de stack/domínio | PD-43/45 |
| Textos de licença no build | AK-091 (verificar no primeiro export) | AK-091 |
| Descrição honesta | README descreve só o que existe (protótipo Kirigakure) ✓ — manter ao evoluir | — |

## 6.10. Checklist final de decisões do criador

| # | Decisão | Ref |
|---|---|---|
| 1 | Licença do **código** (MIT respondido — registrar LICENSE) | PD-41 |
| 2 | Licença dos **assets** (CC0 respondido — registrar aviso) | PD-42 |
| 3 | **Histórico:** opção A (reescrever) ou B (repo novo limpo) | 6.5 |
| 4 | O que dos **docs internos** fica visível (6.8 — 16 arquivos) | 6.8 |
| 5 | **Substituição/prova** dos 18 assets classe C (6.4) | PD-12/30/31 |
| 6 | **Quando publicar** e o que a página do site expõe | PD-45/WS-013 |
| 7 | Nome/e-mail no Git (6.2) e caminhos com nome de usuário nos docs | 6.2 |
| 8 | Melhorias de cura em loja × Pílula de 4 cargas | PD-49 |

---

*Fim da auditoria. A publicação é decisão e ação do criador — nada foi executado além da leitura e deste relatório.*
