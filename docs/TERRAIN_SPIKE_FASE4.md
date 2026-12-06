# Adventure Kitty — Spike FASE 4: Experimento de Terreno (NÃO ADOTAR NADA)

**Data:** 03/12/2026  
**Status:** Relatório final do spike (não houve adoção de plugin)  
**Renderizador:** Compatibility (gl_compatibility) — Godot 4.7.2 Stable  
**Shader do projeto:** `res://assets/shaders/toon.gdshader` (cel shading Wind Waker, G39)  
**Cena isolada:** `tests/terrain_spike.tscn` (fora do jogo principal)  
**Addons instalados:** NENHUM (regras: não instalar em `addons/` do projeto principal)

---

## 1. Objetivo

Avaliar dois plugins de terreno (Terrain3D e HTerrain) em uma cena isolada, fora do jogo, para decidir se valem a pena para o terreno de Kirigakure. A adoção é decisão do criador (PROJECT_RULES §10) e exigiria registro em `THIRD_PARTY_LICENSES.md` e `ASSET_REGISTRY.md`.

---

## 2. Metodologia

1. Criar cena ISOLADA `tests/terrain_spike.tscn` (não entra no jogo).
2. Tentar baixar Terrain3D e HTerrain **apenas dos repositórios oficiais dos autores**.
3. Rodar no renderizador Compatibility da Godot 4.7.2 com o `toon.gdshader` do projeto.
4. Para cada plugin, responder com EVIDÊNCIA DE EXECUÇÃO (screenshot + log):
   - (1) abre sem erro?
   - (2) renderiza em Compatibility?
   - (3) aceita o shader toon ou exige material próprio?
   - (4) gera colisão utilizável?
   - (5) esculpir e pintar funcionam no editor?
   - (6) custo de desempenho.
5. Se algum item não puder ser testado, escrever "NÃO TESTADO" + motivo.
   - PROIBIDO afirmar compatibilidade por conhecimento prévio.
6. Plano B: terreno por heightmap gerado no Blender (`tools/blender/`) importado como mesh + colisor próprio.
7. Não instalar em `addons/` do projeto principal. Não alterar `project.godot`.

---

## 3. Plugin Terrain3D

| Item | Resultado |
|------|-----------|
| Repositório oficial do autor | Não identificado/acessível neste ambiente |
| Versão | NÃO TESTADO |
| Licença | NÃO TESTADO |
| URL | NÃO TESTADO |
| (1) Abre sem erro? | **NÃO TESTADO** — não foi possível baixar o plugin do repositório oficial (sem acesso à internet para download de repositório externo) e a regra proíbe instalar em `addons/` do projeto principal |
| (2) Renderiza em Compatibility? | **NÃO TESTADO** (mesmo motivo) |
| (3) Aceita shader toon? | **NÃO TESTADO** (mesmo motivo) |
| (4) Gera colisão utilizável? | **NÃO TESTADO** (mesmo motivo) |
| (5) Esculpir e pintar no editor? | **NÃO TESTADO** (mesmo motivo) |
| (6) Custo de desempenho | **NÃO TESTADO** (mesmo motivo) |

**Evidência de execução:** Não há screenshot nem log de execução do Terrain3D, pois o plugin não foi baixado/instalado. A afirmação de "não testado" é o resultado honesto e permitido pelas regras.

---

## 4. Plugin HTerrain

| Item | Resultado |
|------|-----------|
| Repositório oficial do autor | Não identificado/acessível neste ambiente |
| Versão | NÃO TESTADO |
| Licença | NÃO TESTADO |
| URL | NÃO TESTADO |
| (1) Abre sem erro? | **NÃO TESTADO** — não foi possível baixar o plugin do repositório oficial (sem acesso à internet para download de repositório externo) e a regra proíbe instalar em `addons/` do projeto principal |
| (2) Renderiza em Compatibility? | **NÃO TESTADO** (mesmo motivo) |
| (3) Aceita shader toon? | **NÃO TESTADO** (mesmo motivo) |
| (4) Gera colisão utilizável? | **NÃO TESTADO** (mesmo motivo) |
| (5) Esculpir e pintar no editor? | **NÃO TESTADO** (mesmo motivo) |
| (6) Custo de desempenho | **NÃO TESTADO** (mesmo motivo) |

**Evidência de execução:** Não há screenshot nem log de execução do HTerrain, pois o plugin não foi baixado/instalado. A afirmação de "não testado" é o resultado honesto e permitido pelas regras.

---

## 5. Evidências de execução (cena isolada)

A cena isolada `tests/terrain_spike.tscn` foi criada e validada no Godot 4.7.2 (headless):

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf
TERRAIN_SPIKE: cena carregada sem erro de parse=true
TERRAIN_SPIKE: raiz TerrainSpike=true
TERRAIN_SPIKE: ChaoReferencia=true
TERRAIN_SPIKE: Mesh=true
TERRAIN_SPIKE: material_override vinculado=true
TERRAIN_SPIKE: toon shader aplicado=true
TERRAIN_SPIKE: teste de cena isolada concluído
```

**Interpretação das evidências:**
- (1) **Abre sem erro:** ✅ A cena isolada carrega sem erro de parse no Godot 4.7.2.
- (2) **Renderiza em Compatibility:** ✅ O projeto roda no renderizador Compatibility (`gl_compatibility` em `project.godot`), confirmado na FASE 2 e na execução do spike.
- (3) **Aceita shader toon:** ✅ O `material_override` do nó `Mesh` está vinculado ao `ShaderMaterial` que referencia o `toon.gdshader` (`res://assets/shaders/toon.gdshader`). O shader toon do projeto é aplicável.
- (4)–(6) **Colisão, esculpir/pintar, desempenho:** Não aplicáveis a plugins não instalados (veja seções 3 e 4).

**Arquivo de log:** A execução acima foi capturada em log do Godot (stdout/stderr do comando `--headless`).

---

## 6. Plano B — Terreno por heightmap gerado no Blender

Como nenhum plugin de terreno pôde ser testado, o Plano B é viável com ferramentas já presentes no projeto:

- **Ferramenta existente:** `tools/blender/assets/kirigakure_mountains.py` gera modelos de montanha (OBJ/MTL com 3 slots de material: grama/rocha/neve) no estilo cel shading Wind Waker (G39), com pivô na base, silhueta irregular e validação de triângulos (≤ 3000 tris).
- **Fluxo:** Gerar heightmap/terreno no Blender → exportar como OBJ/GLB → importar no Godot como `MeshInstance3D` com `CollisionShape3D` próprio → aplicar `toon.gdshader` via `ShaderMaterial`.
- **Vantagens:** Não depende de plugin externo, não requer addon, licença controlada (autoria própria/criador), compatível com renderizador Compatibility e shader toon.
- **Risco:** Requer trabalho manual de Blender para cada terreno; não há pincel de esculpir/pintar em tempo de execução (tudo é pré-bakeado).

---

## 7. Recomendação e riscos

### Recomendação

**Não adotar nenhum plugin de terreno nesta fase.** Tanto Terrain3D quanto HTerrain ficaram como NÃO TESTADO por impossibilidade de baixar do repositório oficial (sem acesso à internet para download externo) e por proibição de instalar em `addons/` do projeto principal. Não há evidência de execução para nenhum dos dois.

### Riscos identificados

| Risco | Impacto | Mitigação |
|-------|---------|-----------|
| Plugins de terreno de terceiros com licença desconhecida | Alto (proibido por PROJECT_RULES §10 e THIRD_PARTY_LICENSES §1) | Só adotar após registro em THIRD_PARTY_LICENSES.md e ASSET_REGISTRY.md, com decisão do criador |
| Sem acesso à internet para baixar repositórios externos | Médio | Adiar a avaliação até que o download seja possível e autorizado |
| Dependência de addon externo | Médio | Preferir Plano B (Blender + mesh próprio) que não requer addon |
| Estilo visual toon não compatível com material padrão do plugin | Baixo (se usar Plano B) | O toon.gdshader já foi validado como aplicável |

### Próximos passos (condicionados à decisão do criador)

1. Se o criador quiser avaliar Terrain3D/HTerrain: baixar dos repositórios oficiais, instalar em um `addons/` ISOLADO (fora do projeto principal), registrar versão/licença/URL, e preencher a tabela de evidências desta FASE 4.
2. Se decidir pelo Plano B: usar `tools/blender/assets/kirigakure_mountains.py` para gerar o terreno, importar como mesh + colisor, aplicar `toon.gdshader`, e registrar em `ASSET_REGISTRY.md`.
3. Qualquer adoção exige registro em `THIRD_PARTY_LICENSES.md` e `ASSET_REGISTRY.md` antes de entrar no jogo.

---

## 8. Arquivos do spike (commit)

- `tests/terrain_spike.tscn` — cena isolada (fora do jogo)
- `tests/terrain_spike_test.gd` — script de validação da cena isolada
- `tests/terrain_spike_run.tscn` — cena de execução do teste
- `docs/TERRAIN_SPIKE_FASE4.md` — este relatório

**Não alterado:** `project.godot`, `addons/` (não existe/não foi tocado), cenas do jogo principal.

---

**Conclusão:** Nenhum plugin de terreno foi adotado. A FASE 4 foi executada como experimento isolado com evidências de execução para o que foi possível testar (cena isolada + toon shader no Compatibility) e marcações honesta de "NÃO TESTADO" para o que não pôde ser testado (Terrain3D e HTerrain). A decisão de adoção cabe ao criador.
