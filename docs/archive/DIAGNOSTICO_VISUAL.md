# Adventure Kitty — Diagnóstico Visual (FASE 0 — pipeline de assets)

> **Projeto:** Adventure Kitty
> **Documento:** Diagnóstico visual do jogo em execução, para priorizar a produção de assets
> **Versão:** 1.0 — 17/11/2026
> **Status:** registro de diagnóstico (não altera canon); propostas marcadas PROPOSED
> **Evidência:** `build/captures/live/01_menu.png` … `16_menu_salvo.png` (live_validation 17/11/2026, 1280×720) + screenshots de sessões anteriores (`build/captures/audit/`)
> **Referências:** ART_BIBLE.md (G31/§6), GDD.md 22, TECHNICAL_DESIGN.md 16, ASSET_REGISTRY.md, DECISIONS.md

---

# 1. Método

Execução real do jogo via `tests/live_validation.tscn` (janela 1280×720, input injetado, 18 screenshots do fluxo completo: menu → slots → cutscene → casa → diálogo → Kirigakure → movimento/câmera/lock-on → HUD → menus). Inspeção visual das capturas + revisão do código que monta os cenários (`arena_3d.gd`, `house.gd`, `main_menu.gd`, `kirigakure_environment.tscn`, `player_3d.gd`, `enemy_3d.gd`, `chest.tscn`, `opening_cutscene_3d.gd`).

**Nota de execução:** a live_validation registrou **39 OK / 12 falhas** nesta rodada — todas de **âncoras da suíte desalinhadas com o mundo G38** (posição de inimigos/baú teleportes que mudaram com Kirigakure 220×220, parkour e santuário). Não é regressão de gameplay (o fluxo real passa 18/18 em `smoke_newgame_flow`), mas a suíte precisa ser re-ancorada antes de servir de gate visual. Registrado como pendência no fim.

# 2. Achados — (ii) Iluminação / materiais / ambiente / render — **o que MAIS pesa**

Compatibilidade de renderizador **não é discutida aqui** (Compatibility CONFIRMED — ADR-003/Q19; não trocar). Tudo abaixo é alcançável em `Environment`/materiais/luzes dentro do renderizador atual.

1. **Interior da casa de Sabu sub-exposto** (`04_casa.png`): teto e fundo em preto puro; a mobília Quaternius (mesa, armário, estante) quase invisível; a lanterna de mesa não gera luz perceptível; o piso texturizado (`sabu_house_floor.jpg`) desaparece. A casa é a PRIMEIRA cena do jogo — é o cartão de visita. Causas prováveis: `OmniLight3D` insuficiente/ausente, ambient light muito baixo no `Environment` da casa, materiais dos shells OBJ com albedo escuro.
2. **Menu principal escuro e chapado** (`01_menu.png`): céu quase preto, chão marrom-liso sem textura/variação, torii sem material (vermelho chapado), lanternas amarelo chapado. O menu é a tela mais vista do jogo.
3. **Grama de Kirigakure saturada com tiling visível** (`07_arena_inicio.png`): a textura `grass_kirigakure_ground.png` (albedo, `uv1_scale` 16×16) produz um padrão "glitter" amarelo-neon de alto contraste, repetição óbvia a poucos metros, e briga com o verde **dessaturado** das árvores Quaternius — a paleta do chão e da vegetação não conversam.
4. **Sombras duras e gigantes**: DirectionalLight3D com sombra chapada preta (sombra de copa cobre ¼ da tela em `07`); sem `ambient_light`/energia de céu equilibrando; áreas na sombra viram preto puro.
5. **Céu chapado sem profundidade**: horizonte duro, sem névoa efetiva na distância (a névoa descrita na sessão de céu procedural não é perceptível nas capturas); as montanhas-cone somem contra o céu pelo baixo contraste.
6. **Transição dura caminho↔grama**: o caminho de terra é BoxMesh marrom liso sobre a grama — sem blend, borda reta, material sem variação.
7. **Sem pós-processamento perceptível**: nada de tonemap suave, glow nas emissivas (lanternas), AO; tudo flat. Em Compatibility há margem para tonemap + glow limitado + ajuste de `ambient_light` — sem trocar renderizador.

**Proposta (lote separado, PROPOSED):** pacote único de correções de Environment/materiais — (a) reexposição da casa (OmniLight na mesa/lareira + ambient da casa + revisão do albedo dos shells); (b) menu (luz de key + céu noturno com gradiente + chão texturizado); (c) Kirigakure (reduzir saturação/contraste da textura da grama via `albedo_color`/novos parâmetros de tiling, `DirectionalLight3D` com energia/ângulo suavizado + sombra menos agressiva, `ambient_light` de céu, `fog` leve para fundir montanhas/horizonte, material de caminho com variação). **Não altera gameplay, colisão, nem renderizador.**

# 3. Achados — (i) Modelagem / asset

1. **Neko placeholder** (cápsula laranja + orelhas-cone + braços-esfera + cauda-cone — `player_visual_3d`): é o asset mais visto do jogo e **não carrega a identidade confirmada** (gato antropomórfico — N9/CHARACTERS 2.1). Modelagem própria obrigatória (Q20); retargeting UAL2 pendente. **Fase 5 do prompt — gated por aprovação das fases anteriores.**
2. **Sabu placeholder** (cilindro roxo + esfera preta + torus verde + cilindro-cajado — `house.gd`): o segundo personagem mais visto; canon visual CONFIRMED (N11 — gato preto, manto roxo, cinta verde com frascos, cajado-bengala) — modelável como asset próprio quando a Fase 5 abrir.
3. **Montanhas = cones cinza chapados** (`kirigakure_environment.tscn`, `mountainmesh`): silhueta ok, mas material sem atenção deixa o horizonte "papelão". Barato de melhorar (material + variação de escala/rotação + fog).
4. **Inimigo = cápsula cinza** (protótipo): catálogo de inimigos é OPEN — só blockout neutro (regra do canon; nada além disso).
5. **Torii e lanternas do menu em BoxMesh/CylinderMesh**: legíveis; candidatas naturais aos primeiros props A do pipeline (o torii já existe como forma; refinar com o guia de estilo).
6. **Santuário e casca da casa** (OBJ por script): cumprem o papel de placeholder legível; refinamentos (bevel, variação de material) entram via guia de estilo quando aprovado.
7. **Cutscene de abertura sem staging visual** (`03_cutscene.png` — frame capturado é fade preto; a implementação atual é narração sobre preto/pergaminho): as cenas descritas em OPENING_CUTSCENE.md (afrescos, templo, pedestres) não existem visualmente. **Item grande e futuro — exige aprovação do criador (a revisão do roteiro visual do doc está pendente nele mesmo).**

# 4. Achados — (iii) Composição / escala

1. **Menu:** o torii — o elemento 3D mais interessante — fica **atrás do painel de botões**; Neko placeholder fica parcialmente atrás da UI e o poste da lanterna **atravessa** o corpo dele (interpenetração). Reposicionar câmera/elementos resolve sem modelar nada.
2. **HUD:** barra de postura cinza sem identidade visual (sprites de postura são **reservados ao criador — PD-04; não criar**); rótulo de Crunchies com fundo verde-oliva chapado que colide com a paleta do mundo; minimapa bloqueado é um pergaminho em branco sem indicador de "bloqueado" (G28/PD-06 — marcadores em aberto).
3. **Escala geral correta**: árvores Quaternius (~7 m) vs Neko (~1,8 m) coerentes; mobília e casas na escala certa; sem erros de proporção identificados nos assets integrados.
4. **Diálogo:** pergaminho + chip do falante legíveis e conforme a referência OoT aprovada (PD-02 pendente de aprovação formal, foto re-gerada).

# 5. Prioridade consolidada (o que mais pesa, em ordem)

| # | Item | Classe | Esforço estimado | Fase do prompt |
|---|---|---|---|---|
| 1 | Iluminação/materiais: casa de Sabu escura | (ii) | pequeno | lote de Environment (novo, PROPOSED) |
| 2 | Iluminação/materiais: grama saturada + tiling, sombras duras, céu/fog em Kirigakure | (ii) | médio | lote de Environment |
| 3 | Iluminação/materiais: menu escuro/chapado + composição do torii/Neko | (ii)+(iii) | pequeno | lote de Environment |
| 4 | Neko — modelagem própria (identidade) | (i) | grande | Fase 5 (gated) |
| 5 | Sabu — modelagem própria | (i) | grande | Fase 5 (gated) |
| 6 | Props A por pipeline (torii/lanterna refinados, cajado/cinta de Sabu) | (i) | médio | Fases 2–4 |
| 7 | Montanhas/céu — material + fog | (ii) | pequeno | lote de Environment |
| 8 | Cutscene — staging visual | (i) | grande | futuro, gated pelo criador |

**Conclusão:** (ii) **pesa mais que (i)** — antes de modelar qualquer asset, um lote de correções de Environment/materiais muda a percepção do jogo inteiro com esforço pequeno/médio. A modelagem de impacto (Neko/Sabu) está corretamente gated na Fase 5 e depende do guia de estilo (Fase 2).

# 6. Pendências registradas fora do escopo visual

- **Re-ancorar `live_validation`** ao mundo G38 (12 checks de âncora falham: inimigo/baú/pausa por posições antigas) — tarefa de teste, separada.
- `SKILL.md` §2/§6.1 ainda registra "Compatibility PROPOSED" e "modelagem 3D decisão PENDENTE (PR19)" — **desatualizado** (Q19 CONFIRMED; PR19 CONFIRMED com Blender). Divergência documental registrada aqui; correção é uma linha, fica para o próximo lote documental.
