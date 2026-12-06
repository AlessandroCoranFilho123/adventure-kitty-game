class_name CineAudioPool
extends Node

## Pool fixo de vozes de SFX para cinemáticas (AK-061): N players em
## round-robin, sem cortar um som ao disparar outro. A v2 da abertura mantém
## o pool pronto porém sem SFX (G51/GATE 0, Q5); a futura trilha/SFX usa
## `play_sfx()` sem alterar o controlador de tempo.

const VOICE_COUNT: int = 6
const BUS_NAME: StringName = &"SFX"

var _voices: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _next: int = 0


func _ready() -> void:
	for i in VOICE_COUNT:
		var player := AudioStreamPlayer.new()
		player.name = "Voice%d" % i
		player.bus = BUS_NAME
		add_child(player)
		_voices.append(player)


func play_sfx(stream_path: String, volume_db: float = 0.0) -> void:
	if _voices.is_empty():
		return
	var stream: AudioStream = _cache.get(stream_path, null) as AudioStream
	if stream == null:
		if not ResourceLoader.exists(stream_path):
			return
		stream = load(stream_path) as AudioStream
		if stream == null:
			return
		_cache[stream_path] = stream
	var player := _voices[_next]
	_next = (_next + 1) % _voices.size()
	player.stream = stream
	player.volume_db = volume_db
	player.play()


func stop_all() -> void:
	for player in _voices:
		player.stop()


func get_voice_count() -> int:
	return _voices.size()
