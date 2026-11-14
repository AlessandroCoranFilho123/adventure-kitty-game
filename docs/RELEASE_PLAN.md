# Adventure Kitty — Release Plan

> **Projeto:** Adventure Kitty
> **Documento:** Release Plan
> **Versão:** 1.0
> **Última atualização:** 13/11/2026
> **Status:** Planejamento inicial — **SUPERSEDED por D15 (10/11/2026): escopo alterado para uso pessoal, sem comercialização; este documento permanece como histórico.**
> **Referências:** PRODUCT_DEFINITION.md, SCOPE.md, ROADMAP.md, ASSET_REGISTRY.md, THIRD_PARTY_LICENSES.md

---

# 1. Objetivo

Este documento planeja a distribuição comercial de Adventure Kitty. Nenhum material de lançamento definitivo existe ainda.

# 2. Modelo de distribuição

**[SUPERSEDED por D15/A4 — sem distribuição.]**

**Status: CONFIRMED**

| Item | Definição |
|---|---|
| Plataforma principal | Steam |
| Plataforma alternativa | itch.io (builds iniciais e distribuição alternativa) |
| Modelo | Premium, sem microtransações |
| Plataforma de build | Windows x64 |
| SO mínimo pretendido | Windows 10 22H2 ou superior (validação em hardware pendente — ADR-011) |
| Conectividade | Offline, sem serviços online obrigatórios |
| Idioma inicial | Português brasileiro |

**OPEN:** preço definitivo (~R$ 10 como referência inicial), classificação indicativa, data de lançamento (não existe prazo definido).

# 3. Pesquisa de preço

**[SUPERSEDED por D15/A4 — sem venda.]**

**Status: OPEN — exigida antes do lançamento**

Antes de definir o preço, pesquisar:

- Jogos indie comparáveis (escopo, duração, qualidade visual).
- Faixas de preço praticadas.
- Precificação regional (Brasil).
- Taxas das plataformas (Steam fee de publicação, comissão).
- Receita líquida esperada.
- Expectativa de mercado para o público-alvo.

# 4. Requisitos de hardware

**[SUPERSEDED por D15/A4/Q19 — requisitos: Win10 22H2+ (ADR-011), renderizador Compatibility; hardware de validação = máquina do criador (R8).]**

**Status: OPEN — estabelecer por testes**

- **Decisão do criador (04/11/2026): Windows 10 22H2 ou superior é o sistema operacional mínimo pretendido.** Windows 7, 8 e 8.1 não são suportados oficialmente (ADR-011).
- **Inconsistência documentada:** o site atual ainda lista Windows 7 como mínimo — a página deve ser atualizada para refletir esta decisão.
- Mínimos de GPU/CPU/RAM anunciados no site (Intel HD 4000, RX Vega 5 etc.) continuam sendo referências de apresentação, **não** requisitos validados.
- A compatibilidade real (versão da engine + renderizador + build exportada) deve ser validada em hardware representativo antes da publicação.
- Não inventar requisitos mínimos: estabelecê-los por testes em hardware real.

# 5. Materiais de loja

**[SUPERSEDED por D15/A4 — sem loja.]**

**Status: CONFIRMED — necessidade; produção futura**

| Material | Observação |
|---|---|
| Capsule art | Seguir ART_BIBLE.md |
| Screenshots | Gameplay real; não usar concept art como substituto |
| Trailer | Deve comunicar qualidade real via gameplay |
| Descrição curta e longa | pt-BR inicial |
| Press kit | Para divulgação |
| Créditos | Completos, incluindo licenças |

Regra: materiais de marketing devem representar a qualidade real do jogo; não anunciar funcionalidades que não existem no produto lançado.

# 6. Build e versionamento

**Fonte da numeração de fases: ROADMAP.md (C8).**

**Status: PROPOSED**

- Versionamento semântico simples (major.minor.patch) registrado em CHANGELOG.md.
- Build final candidata validada em ambiente limpo (instalação/execução).
- Exportação Windows x64 pelos templates oficiais da Godot.
- Não incluir saves de desenvolvimento, arquivos temporários ou assets não utilizados na build final.
- Atualização pós-lançamento: correções críticas, compatibilidade e feedback de jogadores; sem compromisso de conteúdo adicional antes de avaliar o resultado.

# 7. Conformidade

**[SUPERSEDED por D15/A4 — sem distribuição; licenças/proveniência permanecem registrados (R4).]**

**Status: CONFIRMED**

- Incluir avisos de licença da Godot (MIT) no produto distribuído (THIRD_PARTY_LICENSES.md).
- Verificar licenças de todos os assets antes da publicação.
- Classificação indicativa avaliada antes da venda.

# 8. Checklist de lançamento

**[SUPERSEDED por D15/A4 — sem lançamento público.]**

```text
[ ] Campanha completa e validada (ROADMAP.md fases 5–9)
[ ] Sem bugs críticos ou bloqueadores
[ ] Requisitos mínimos validados em hardware real
[ ] Preço definido após pesquisa
[ ] Classificação indicativa avaliada
[ ] Materiais de loja produzidos com gameplay real
[ ] Licenças e créditos verificados
[ ] Build candidata validada em ambiente limpo
[ ] Página de loja preparada
[ ] Plano de correção pós-lançamento definido
```

# 9. Regras de manutenção

1. Este documento é atualizado conforme decisões comerciais forem tomadas.
2. Nenhuma data de lançamento artificial deve ser assumida (decisão do criador).
