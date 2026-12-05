class_name RegionMusic
extends Node

## Tema de região (G36 — criador, 16/11/2026): toca a FAIXA INTEIRA (sem
## loop contínuo), com fade in/out; ao terminar, aguarda o COOLDOWN de
## 30 s em silêncio e recomeça com fade (criador, 21/11/2026). Antes de
## trocar de cena, `fade_out()` DESCE o volume e para — sem corte seco, e
## cancela o recomeço agendado. Cada cena tem a sua; trocar de cena
## reinicia a faixa (PR9: sem gestor global de música).
## A música segue tocando com o jogo pausado (o abafamento é feito no bus
## por GameSettings), então este nó roda em PROCESS_MODE_ALWAYS.
## Uso: RegionMusic.new() → add_child → play("res://...mp3", volume_db);
## antes de change_scene: fade_out().

const FADE_IN_SECONDS: float = 0.8
const FADE_OUT_SECONDS: float = 0.7
const FADE_FLOOR_DB: float = -38.0
## Silêncio entre o fim da faixa e o recomeço (criador, 21/11/2026).
const TRACK_COOLDOWN_SECONDS: float = 30.0

var _player: AudioStreamPlayer
var _tween: Tween
var _stream_path: String = ""
var _volume_db: float = 0.0
## Geração do playback: recomeços agendados do cooldown só valem se nada
## reiniciou a faixa (play/fade_out) desde que foram agendados.
var _generation: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func play(stream_path: String, volume_db: float = 0.0) -> void:
	_stream_path = stream_path
	_volume_db = volume_db
	_generation += 1
	_start_track()


func _start_track() -> void:
	if _stream_path.is_empty():
		return
	var stream: AudioStream = load(_stream_path)
	if stream == null:
		push_warning("RegionMusic: stream ausente (%s)" % _stream_path)
		return
	if stream is AudioStreamMP3:
		stream.loop = false
	GameSettings.ensure_audio_buses()
	if _player != null and is_instance_valid(_player):
		_player.queue_free()
	_player = AudioStreamPlayer.new()
	_player.name = "RegionMusicPlayer"
	_player.stream = stream
	_player.volume_db = FADE_FLOOR_DB
	_player.bus = "Music" if AudioServer.get_bus_index("Music") != -1 else "Master"
	add_child(_player)
	_player.finished.connect(_on_track_finished)
	_player.play()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", _volume_db, FADE_IN_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Fim da faixa: desce suave, para e aguarda o cooldown antes de recomeçar.
func _on_track_finished() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", FADE_FLOOR_DB, FADE_OUT_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_player.stop)
	var generation := _generation
	get_tree().create_timer(TRACK_COOLDOWN_SECONDS).timeout.connect(func() -> void:
		if generation == _generation:
			_start_track())


## Desce o volume lentamente e para o áudio — chamar ANTES de change_scene
## (a cena espera o próprio fade visual, que dura na mesma medida). Zera o
## caminho e invalida recomeços agendados.
func fade_out() -> void:
	_generation += 1
	_stream_path = ""
	if _player == null or not is_instance_valid(_player):
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", FADE_FLOOR_DB, FADE_OUT_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_player.stop)
