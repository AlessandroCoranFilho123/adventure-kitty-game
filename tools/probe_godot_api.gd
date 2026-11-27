extends SceneTree

## Sonda de capacidades nativas da engine (G54 bloco 4) — confirma via
## ClassDB o que os docs podem afirmar sobre Godot 4.7.2. Não inventar API:
## rodar antes de documentar integrações (PROJECT_RULES 11).
## Uso: godot --headless --path . --script res://tools/probe_godot_api.gd

const CLASSES := [
	"AudioStreamInteractive",
	"AudioStreamSynchronized",
	"AudioStreamPolyphonic",
	"AudioStreamPlaybackInteractive",
	"BoneMap",
	"SkeletonProfile",
	"SkeletonProfileHumanoid",
	"AnimationLibrary",
	"SceneReplicationConfig",
	"GDScriptSyntaxHighlighter",
]


func _init() -> void:
	print("Godot: ", Engine.get_version_info()["string"])
	for cls: String in CLASSES:
		var exists := ClassDB.class_exists(cls)
		var can_instantiate := exists and ClassDB.can_instantiate(cls)
		print("%-32s existe=%s instanciavel=%s" % [
				cls, exists, can_instantiate])
	quit(0)
