class_name EventSfx
extends Node

## Reproduz eventos de áudio one-shot (início de jogo, fim de jogo,
## baú — spec 10/11/2026). Cria um AudioStreamPlayer por evento e o
## libera ao terminar: sons de evento não são interrompidos nem
## acoplados a entidades, e sobrevivem a mudanças de estado do jogador.

func play(stream: AudioStream, volume_db: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
