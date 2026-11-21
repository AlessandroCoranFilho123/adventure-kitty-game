class_name GameSettings
extends RefCounted

## Configurações do jogo persistidas em user://settings.cfg (ConfigFile):
## câmera (sensibilidade/inversão), vídeo (resolução/tela cheia) e áudio
## (volumes Master/Música/SFX). Os setters salvam e aplicam na hora;
## `apply_all()` no boot cria os buses Music/SFX e aplica vídeo/áudio.

const SETTINGS_PATH: String = "user://settings.cfg"
const DEFAULT_SENSITIVITY: float = 1.0

## Resoluções oferecidas em Vídeo (spec settings.html do criador):
## índice 0 = AUTOMÁTICA (usa a resolução atual do monitor — não força
## tamanho de janela); demais em px de janela.
const RESOLUTIONS: Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i(1920, 1080),
	Vector2i(1680, 1050),
	Vector2i(1600, 900),
	Vector2i(1366, 768),
	Vector2i(1280, 720),
]
const AUTO_RESOLUTION_INDEX: int = 0

## Abafamento da música com o jogo pausado (criador, 21/11/2026:
## "música abafada ~-30%"): dip de volume + passe-baixa no bus Music.
const MUSIC_MUFFLE_DIP_DB: float = -4.0
const MUSIC_MUFFLE_CUTOFF_HZ: float = 900.0
const MUSIC_OPEN_CUTOFF_HZ: float = 20500.0
const MUSIC_SILENT_DB: float = -80.0
## Default de Tela Cheia = LIGADO (spec settings.html: toggle checked).
const DEFAULT_FULLSCREEN: bool = true

static var _sensitivity: float = DEFAULT_SENSITIVITY
static var _invert_y: bool = false
static var _fullscreen: bool = DEFAULT_FULLSCREEN
static var _resolution: int = AUTO_RESOLUTION_INDEX
static var _master_volume: float = 1.0
static var _music_volume: float = 1.0
static var _sfx_volume: float = 1.0
static var _loaded: bool = false


static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	_sensitivity = clampf(float(config.get_value("camera", "sensitivity", DEFAULT_SENSITIVITY)), 0.2, 3.0)
	_invert_y = bool(config.get_value("camera", "invert_y", false))
	_fullscreen = bool(config.get_value("video", "fullscreen", DEFAULT_FULLSCREEN))
	_resolution = clampi(int(config.get_value("video", "resolution", 0)), 0, RESOLUTIONS.size() - 1)
	_master_volume = clampf(float(config.get_value("audio", "master", 1.0)), 0.0, 1.0)
	_music_volume = clampf(float(config.get_value("audio", "music", 1.0)), 0.0, 1.0)
	_sfx_volume = clampf(float(config.get_value("audio", "sfx", 1.0)), 0.0, 1.0)


static func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("camera", "sensitivity", _sensitivity)
	config.set_value("camera", "invert_y", _invert_y)
	config.set_value("video", "fullscreen", _fullscreen)
	config.set_value("video", "resolution", _resolution)
	config.set_value("audio", "master", _master_volume)
	config.set_value("audio", "music", _music_volume)
	config.set_value("audio", "sfx", _sfx_volume)
	config.save(SETTINGS_PATH)


static func reset_to_defaults() -> void:
	_sensitivity = DEFAULT_SENSITIVITY
	_invert_y = false
	_fullscreen = DEFAULT_FULLSCREEN
	_resolution = AUTO_RESOLUTION_INDEX
	_master_volume = 1.0
	_music_volume = 1.0
	_sfx_volume = 1.0
	save_settings()
	apply_all()


## Cria os buses Music/SFX (idempotente) e aplica volumes + vídeo.
static func apply_all() -> void:
	ensure_audio_buses()
	_apply_volumes()
	_apply_video()


## Buses de áudio do jogo: Music (com passe-baixa para o abafamento da
## pausa) e SFX, ambos para o Master. Idempotente — chamar antes de rotear
## um player para "Music"/"SFX" (cenas podem iniciar sem passar pelo menu).
static func ensure_audio_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		var music_idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(music_idx, "Music")
		AudioServer.set_bus_send(music_idx, "Master")
		var lowpass := AudioEffectLowPassFilter.new()
		lowpass.cutoff_hz = MUSIC_OPEN_CUTOFF_HZ
		AudioServer.add_bus_effect(music_idx, lowpass)
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		var sfx_idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(sfx_idx, "SFX")
		AudioServer.set_bus_send(sfx_idx, "Master")


## Abafamento da música com o jogo pausado: dip de volume + corte do
## passe-baixa no bus Music (SFX e menu seguem normais).
static func set_music_muffled(muffled: bool) -> void:
	ensure_audio_buses()
	var music_idx := AudioServer.get_bus_index("Music")
	if music_idx == -1:
		return
	var base_db := MUSIC_SILENT_DB if _music_volume <= 0.0 \
			else linear_to_db(_music_volume)
	AudioServer.set_bus_volume_db(music_idx,
			base_db + (MUSIC_MUFFLE_DIP_DB if muffled else 0.0))
	var lowpass := AudioServer.get_bus_effect(music_idx, 0) as AudioEffectLowPassFilter
	if lowpass != null:
		lowpass.cutoff_hz = MUSIC_MUFFLE_CUTOFF_HZ if muffled \
				else MUSIC_OPEN_CUTOFF_HZ


static func _volume_db(value: float) -> float:
	return MUSIC_SILENT_DB if value <= 0.0 else linear_to_db(value)


static func _apply_volumes() -> void:
	ensure_audio_buses()
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),
			_volume_db(_master_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"),
			_volume_db(_music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"),
			_volume_db(_sfx_volume))


static func _apply_video() -> void:
	if _fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	# Automática não força tamanho — a janela mantém a resolução atual.
	if _resolution != AUTO_RESOLUTION_INDEX:
		DisplayServer.window_set_size(RESOLUTIONS[_resolution])


static func get_sensitivity() -> float:
	load_settings()
	return _sensitivity


static func set_sensitivity(value: float) -> void:
	_sensitivity = clampf(value, 0.2, 3.0)
	save_settings()


static func get_invert_y() -> bool:
	load_settings()
	return _invert_y


static func set_invert_y(value: bool) -> void:
	_invert_y = value
	save_settings()


static func get_fullscreen() -> bool:
	load_settings()
	return _fullscreen


static func set_fullscreen(value: bool) -> void:
	_fullscreen = value
	save_settings()
	_apply_video()


static func get_resolution() -> int:
	load_settings()
	return _resolution


static func set_resolution(value: int) -> void:
	_resolution = clampi(value, 0, RESOLUTIONS.size() - 1)
	save_settings()
	if not _fullscreen:
		_apply_video()


static func get_master_volume() -> float:
	load_settings()
	return _master_volume


static func set_master_volume(value: float) -> void:
	_master_volume = clampf(value, 0.0, 1.0)
	save_settings()
	_apply_volumes()


static func get_music_volume() -> float:
	load_settings()
	return _music_volume


static func set_music_volume(value: float) -> void:
	_music_volume = clampf(value, 0.0, 1.0)
	save_settings()
	_apply_volumes()


static func get_sfx_volume() -> float:
	load_settings()
	return _sfx_volume


static func set_sfx_volume(value: float) -> void:
	_sfx_volume = clampf(value, 0.0, 1.0)
	save_settings()
	_apply_volumes()
