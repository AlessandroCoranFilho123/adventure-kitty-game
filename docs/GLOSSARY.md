# Adventure Kitty — Glossary

> **Projeto:** Adventure Kitty  
> **Documento:** Glossário de termos canônicos  
> **Versão:** 1.0  
> **Última atualização:** 15/11/2026  
> **Status:** somente termos já canônicos (CONFIRMED em DECISIONS.md); nada aqui introduz definição nova  
> **Referências:** DECISIONS.md, NARRATIVE.md, KINGDOMS.md, GAME_BALANCE.md

---

# 1. Regra

Este glossário **define apenas termos já confirmados**. Termos em uso sem definição
canônica completa são registrados com a pendência correspondente — nunca preenchidos
aqui. A fonte de verdade de cada termo é `docs/decisions/DECISIONS.md`.

# 2. Termos

| Termo | Definição canônica | Fonte |
|---|---|---|
| **Posição** | Lugar permanente na instituição dos sábios; o destino escolhe quem ocupa cada posição quando a geração anterior termina | N30 |
| **Poder** | Cada posição possui um poder próprio e permanente; o novo sábio recebe o poder da posição correspondente (não do indivíduo) | N14/N30 |
| **Sachê (místico)** | Objeto físico que armazena o poder de uma posição; posse física ≠ posição/poder; dez no total (7 do grupo de Neko + 3 do grupo de Ryco); reunidos, concedem um desejo | N25/N30 |
| **Geração** | Conjunto dos dez sábios vivos; só existe uma por vez; o ciclo reinicia quando todos os integrantes morrem | N16 |
| **Sábio** | Ocupante de uma posição; protegido pelo destino; guarda um sachê (durante a geração ativa, o sachê permanece com o portador mesmo após a morte — N15/N17) | N12/N15 |
| **Anciões** | Designa a **geração atual** (Sabu, Kaj, Bipo, Coby, Auri, Equi, Fabu, Geti, Hiku, Joup — nove mortos); "sábios" designa a instituição e suas gerações | N13 |
| **Reino** | Uma das dez nações de Zephyros com nome e ordem oficiais (Kirigakure → Skalheim); país real é apenas referência cultural | M6/O25 |
| **Ponto de descanso** | **= checkpoint = ponto de fast travel** (mesmo sistema — G25): primeira interação com tecla de interação (F — G46) desbloqueia; descansar restaura vida e cargas da cura e salva automaticamente; inimigos comuns reaparecem, especiais/chefes permanecem derrotados | G25/G27 |
| **Pílula Curativa** | Item principal de cura: 4 cargas fixas, cada uma cura ~40% da vida máxima; obtida no reino 1, no tutorial, via Sabu; categoria Acessórios | G18/Q5 |
| **Miniboss** | Encontro leve: arena compartilhada/reaproveitada, rig base reutilizado, 1 fase, 2–3 ataques próprios; **15 no total** (reinos 1–5: dois por reino; 6–10: um); concede +1 coração; não obrigatório | G6/Q18 |
| **Chefe de reino** | Confronto obrigatório associado à progressão do reino (ex.: Ignis, a Chama Profanada, em Kirigakure); produção só após o gate do combate (BOSSES §6) | A6/D21, BOSSES |
| **Crunchies** | Moeda do jogo (ícone: o peixe — D14/A3); Crunchies recebido = XP × 2 (G23); na morte perde-se exatamente 5% do carregado; chave de save **`crunchies`** desde a v4 (a `kibble` foi REMOVIDA — P3/G48) | G23/D14/A3 |
| **XP** | Experiência concedida ao derrotar inimigos/chefes e por desafios/segredos, contabilizada diretamente no jogador (sem item físico); aumenta o nível, que concede pontos de habilidade; inimigo fraco: 10 XP (referência — Q8) | N24/G22/Q8 |

# 3. Notas de terminologia

- **"Defesa"** = **botão/ação** (bloqueio/parry). **Nunca é atributo** — não existe atributo de defesa nem armaduras (O5).
- **"Miniboss" × "chefe opcional":** os dois termos estão em uso nos documentos no mesmo sentido de encontro opcional que concede corações (G6/G13 × BOSSES §4.3/GDD 8.3). **Não unificar sem decisão** — pendência registrada (PD-23). Q18 definiu o *miniboss*; o alcance do termo "chefe opcional" sobre esses encontros permanece por confirmar.
- **"Chefe opcional" × "chefe de reino":** o chefe de reino é obrigatório; os encontros opcionais são os minibosses (ver nota acima).
