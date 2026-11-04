# Adventure Kitty — Asset Registry

> **Projeto:** Adventure Kitty
> **Documento:** Asset Registry
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Registro vivo
> **Referências:** ART_BIBLE.md, THIRD_PARTY_LICENSES.md

---

# 1. Objetivo

Inventário de todos os assets do projeto, com proveniência e condições de uso. Todo asset adicionado ao repositório deve ser registrado aqui. Assets sem proveniência conhecida não devem ser utilizados.

# 2. Assets atuais

## 2.1. Áudio — placeholders do protótipo

**Origem:** gerados programaticamente por script Python (stdlib `wave`/`math`), 2026-11-04. Sem conteúdo de terceiros. Uso: apenas feedback provisório do protótipo técnico; não são a identidade sonora final.

| Arquivo | Descrição | Uso |
|---|---|---|
| `assets/audio/sfx/swing.wav` | Sopro de ataque | Ataque básico de Neko |
| `assets/audio/sfx/hit.wav` | Impacto | Acerto em inimigo |
| `assets/audio/sfx/block.wav` | Bloqueio metálico | Bloqueio bem-sucedido |
| `assets/audio/sfx/parry.wav` | Deflexão | Parry normal |
| `assets/audio/sfx/perfect_parry.wav` | Ping agudo | Parry perfeito (identidade sonora distinta) |
| `assets/audio/sfx/posture_break.wav` | Quebra | Quebra de postura |
| `assets/audio/sfx/dodge.wav` | Whoosh | Esquiva |
| `assets/audio/sfx/enemy_telegraph.wav` | Aviso ascendente | Telegraph de ataque inimigo |
| `assets/audio/sfx/enemy_hit.wav` | Impacto pesado | Acerto inimigo em Neko |

## 2.2. Visual — placeholders programáticos

O protótipo não contém arquivos de imagem: personagens, cenário e efeitos usam nós Godot programáticos (ColorRect/formas), conforme política da ART_BIBLE.md seção 6. Substituir por sprites reais conforme o pipeline de arte produzir assets.

# 3. Estrutura de registro para assets futuros

Cada asset futuro deve ser registrado com:

```text
Arquivo:          caminho no repositório
Tipo:             sprite | tileset | áudio | fonte | efeito | outro
Origem:           própria | terceiros | IA | gerado por script
Ferramenta:       Aseprite/LibreSprite/Krita/nome da ferramenta
Licença:          ...
Uso comercial:    permitido | com atribuição | não permitido
Registro:         data e responsável
```

# 4. Regras

1. Nenhum asset entra no repositório sem registro nesta tabela.
2. Assets de IA devem registrar a ferramenta e verificar os direitos de uso comercial.
3. Assets de terceiros exigem verificação de licença em THIRD_PARTY_LICENSES.md.
4. Placeholders devem ser marcados como tal e substituídos antes do lançamento.
5. Assets não utilizados devem ser removidos ou marcados como obsoletos.
