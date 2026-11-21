class_name SfxPlayer
extends Node

## Reprodução one-shot de SFX configurável por cena (TECHNICAL_DESIGN.md 12.1).
## O mapeamento nome → AudioStream vive na cena/instância, não no código:
## trocar um áudio provisório é editar a cena, sem tocar em lógica.
## Nome ausente ou stream nulo é ignorado em silêncio — assets provisórios
## não podem gerar erro em runtime.

@export var sounds: Dictionary[StringName, AudioStream] = {}


func play(sfx_name: StringName) -> void:
	if not sounds.has(sfx_name):
		return
	var stream: AudioStream = sounds[sfx_name]
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
