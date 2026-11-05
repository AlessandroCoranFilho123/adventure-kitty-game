class_name DialogueLine
extends Resource

## Uma linha de diálogo. Conteúdo vive em .tres (data/dialogue), separado da
## lógica de cutscene/NPC. Textos provisórios permanecem marcados como tais —
## não são canon (DECISIONS.md N1; PROJECT_RULES.md 3).

@export var speaker: String = ""
@export var portrait: StringName = &""
@export var text: String = ""
