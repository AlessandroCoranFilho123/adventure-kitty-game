class_name RegionMusic
extends Node

## Tema de região com fade in/out (G36 — criador, 16/11/2026): toca em loop;
## ao começar, o volume SOBE devagar; antes de trocar de cena, `fade_out()`
## DESCE o volume e para — sem corte seco. Cada cena tem o seu; a troca de
## cena reinicia a faixa (PR9: sem gestor global de música).
## Uso: RegionMusic.new() → add_child → play("res://...mp3"); antes de
## change_scene: fade_out().

const FADE_IN_SECONDS: float = 0.8
const FADE_OUT_SECONDS: float = 0.7
const FADE_FLOOR_DB: float = -38.0

var _player: AudioStreamPlayer
var _tween: Tween


func play(stream_path: String) -> void:
	var stream: AudioStreamMP3 = load(stream_path)
	if stream == null:
		push_warning("RegionMusic: stream ausente (%s)" % stream_path)
		return
	stream.loop = true
	_player = AudioStreamPlayer.new()
	_player.name = "RegionMusicPlayer"
	_player.stream = stream
	_player.volume_db = FADE_FLOOR_DB
	add_child(_player)
	_player.play()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", 0.0, FADE_IN_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Desce o volume lentamente e para o áudio — chamar ANTES de change_scene
## (a cena espera o próprio fade visual, que dura na mesma medida).
func fade_out() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", FADE_FLOOR_DB, FADE_OUT_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_player.stop)
