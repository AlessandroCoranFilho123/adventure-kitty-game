extends SceneTree

func _initialize() -> void:
	for path in ["res://assets/temporario/sons/abrir bau.mp3",
			"res://assets/temporario/sons/gameover.mp3",
			"res://assets/temporario/sons/iniciar jogo.mp3"]:
		var stream := AudioStreamMP3.load_from_file(ProjectSettings.globalize_path(path))
		if stream == null:
			print(path, " FALHOU"); continue
		print("%s | %.2f s" % [path.get_file(), stream.get_length()])
	quit(0)
