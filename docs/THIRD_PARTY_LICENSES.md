# Adventure Kitty — Third-Party Licenses

> **Projeto:** Adventure Kitty
> **Documento:** Third-Party Licenses
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Registro vivo
> **Referências:** ASSET_REGISTRY.md, RELEASE_PLAN.md

---

# 1. Objetivo

Registro das licenças de todos os componentes de terceiros utilizados no desenvolvimento e no produto distribuído. Nenhum asset com licença desconhecida ou incompatível com uso comercial pode entrar no projeto.

# 2. Engine

## 2.1. Godot Engine

| Item | Definição |
|---|---|
| Componente | Godot Engine 4.7.2 Stable (`4.7.2.stable.official`) |
| Uso | Engine de desenvolvimento e runtime do jogo |
| Licença | MIT License |
| Copyright | © 2014-presente Juan Linietsky, Ariel Manzur e a comunidade Godot; © 2007-2014 Juan Linietsky, Ariel Manzur |
| Fonte | https://godotengine.org — código-fonte disponível em https://github.com/godotengine/godot |

**Obrigação de distribuição:** incluir os avisos de copyright e a licença MIT da Godot no produto distribuído (tela de créditos e/ou arquivo LICENSE distribuído com o jogo).

# 3. Ferramentas de desenvolvimento

Ferramentas de desenvolvimento não são distribuídas com o jogo, mas estão registradas por completude.

| Ferramenta | Uso | Licença |
|---|---|---|
| Git | Versionamento | GPLv2 |
| Python 3.14 | Geração de placeholders de áudio (scripts de ferramenta) | PSF License |

# 4. Assets de terceiros no jogo

**Status: nenhum asset de terceiros no projeto até o momento.**

Todos os assets atuais são placeholders gerados programaticamente (ASSET_REGISTRY.md 2.1) ou nós Godot programáticos (ASSET_REGISTRY.md 2.2). Quando assets de terceiros forem adicionados, registrar cada um aqui com:

```text
Asset:            ...
Tipo:             fonte | música | sfx | textura | plugin | outro
Autor/Origem:     ...
Licença:          ...
Uso comercial:    ...
Atribuição:       exigida | não exigida
Modificação:      permitida | não permitida
Registro:         data e responsável
```

# 5. Regras de conformidade

1. Software gratuito não implica asset livre: sempre verificar a licença do recurso utilizado.
2. Não utilizar sprites, músicas, personagens, mapas ou qualquer conteúdo protegido dos jogos de referência (Zelda, Sekiro, Nine Sols, Eastward).
3. Não utilizar assets de proveniência desconhecida.
4. Plugins da Godot exigem avaliação de licença, manutenção e compatibilidade (PROJECT_RULES.md 10).
5. Materiais gerados por IA exigem verificação dos termos de uso comercial da ferramenta.
6. Antes de cada release, rever esta lista integralmente (RELEASE_PLAN.md).
