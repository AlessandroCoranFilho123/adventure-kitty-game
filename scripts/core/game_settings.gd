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

## Ações remapeáveis (G46 — criador, 21/11/2026: "todos os atalhos devem
## poder ser alterados"). Override por classe de dispositivo: "key" =
## teclado/mouse; "joy" = gamepad. Persistido no settings.cfg.
const REMAPPABLE_ACTIONS: Array[StringName] = [
	&"move_up", &"move_down", &"move_left", &"move_right",
	&"attack", &"block", &"dodge", &"jump", &"interact", &"run_modifier",
	&"lock_on", &"target_next", &"target_prev", &"use_cure", &"use_bow",
	&"equip_sword", &"equip_bow",
	&"open_inventory", &"open_summary", &"pause",
	&"map_toggle_scope",   # G59: alterna mapa do reino <-> Zephyros (tecla C)
]

static var _sensitivity: float = DEFAULT_SENSITIVITY
static var _invert_y: bool = false
static var _fullscreen: bool = DEFAULT_FULLSCREEN
static var _resolution: int = AUTO_RESOLUTION_INDEX
static var _master_volume: float = 1.0
static var _music_volume: float = 1.0
static var _sfx_volume: float = 1.0
static var _ambience_volume: float = 1.0
static var _reduce_shake: bool = false
static var _reduce_flash: bool = false
static var _ui_scale: float = 1.0
static var _subtitles: bool = true
static var _loaded: bool = false
## Overrides de binding por ação: {StringName: {"key": Dictionary, "joy": Dictionary}}
## (Dictionary vazio/ausente = usa os defaults do project.godot).
static var _bindings: Dictionary = {}
## Eventos padrão capturados do project.godot ANTES dos overrides —
## base do "Configuração Padrão" das ligações.
static var _default_events: Dictionary = {}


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
	_ambience_volume = clampf(float(config.get_value("audio", "ambience", 1.0)), 0.0, 1.0)
	_reduce_shake = bool(config.get_value("accessibility", "reduce_shake", false))
	_reduce_flash = bool(config.get_value("accessibility", "reduce_flash", false))
	_ui_scale = clampf(float(config.get_value("accessibility", "ui_scale", 1.0)), 0.8, 1.2)
	_subtitles = bool(config.get_value("accessibility", "subtitles", true))
	var raw: Dictionary = config.get_value("bindings", "overrides", {})
	for action: StringName in raw:
		if action in REMAPPABLE_ACTIONS:
			_bindings[action] = raw[action]


static func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("camera", "sensitivity", _sensitivity)
	config.set_value("camera", "invert_y", _invert_y)
	config.set_value("video", "fullscreen", _fullscreen)
	config.set_value("video", "resolution", _resolution)
	config.set_value("audio", "master", _master_volume)
	config.set_value("audio", "music", _music_volume)
	config.set_value("audio", "sfx", _sfx_volume)
	config.set_value("audio", "ambience", _ambience_volume)
	config.set_value("accessibility", "reduce_shake", _reduce_shake)
	config.set_value("accessibility", "reduce_flash", _reduce_flash)
	config.set_value("accessibility", "ui_scale", _ui_scale)
	config.set_value("accessibility", "subtitles", _subtitles)
	config.set_value("bindings", "overrides", _bindings)
	config.save(SETTINGS_PATH)


static func reset_to_defaults() -> void:
	_sensitivity = DEFAULT_SENSITIVITY
	_invert_y = false
	_fullscreen = DEFAULT_FULLSCREEN
	_resolution = AUTO_RESOLUTION_INDEX
	_master_volume = 1.0
	_music_volume = 1.0
	_sfx_volume = 1.0
	_ambience_volume = 1.0
	_reduce_shake = false
	_reduce_flash = false
	_ui_scale = 1.0
	_subtitles = true
	_bindings = {}
	save_settings()
	apply_all()


## Cria os buses Music/SFX (idempotente), aplica volumes/vídeo e as
## ligações personalizadas do InputMap.
static func apply_all() -> void:
	ensure_audio_buses()
	_apply_volumes()
	_apply_video()
	apply_bindings()
	_apply_ui_scale()


## Escala da interface (G51 — Q25): aplica content_scale_factor no viewport.
static func _apply_ui_scale() -> void:
	var scene := Engine.get_main_loop() as SceneTree
	if scene == null or scene.root == null:
		return
	scene.root.content_scale_factor = _ui_scale


# --------------------------------------------------- ligações (G46, PD-21)
## Captura os eventos padrão do InputMap ANTES de aplicar overrides.
## Idempotente — chamar antes de qualquer override ser aplicado.
static func _snapshot_default_events() -> void:
	if not _default_events.is_empty():
		return
	for action: StringName in REMAPPABLE_ACTIONS:
		if InputMap.has_action(action):
			_default_events[action] = InputMap.action_get_events(action).duplicate()


## (Re)aplica os overrides salvos ao InputMap em tempo real. Substitui SOMENTE
## os eventos da classe remapeada (teclado/mouse ou gamepad) — os demais
## (ex.: setas extras, gamepad) permanecem.
static func apply_bindings() -> void:
	_snapshot_default_events()
	for action: StringName in _bindings:
		if not InputMap.has_action(action):
			continue
		var overrides: Dictionary = _bindings[action]
		for device_class: String in ["key", "joy"]:
			var data: Dictionary = overrides.get(device_class, {})
			if data.is_empty():
				continue
			var event := event_from_data(data)
			if event == null:
				continue
			_remove_events_of_class(action, device_class)
			InputMap.action_add_event(action, event)


static func _remove_events_of_class(action: StringName, device_class: String) -> void:
	for event: InputEvent in InputMap.action_get_events(action):
		var is_key_class: bool = event is InputEventKey \
				or event is InputEventMouseButton
		var is_joy_class: bool = event is InputEventJoypadButton \
				or event is InputEventJoypadMotion
		if (device_class == "key" and is_key_class) \
				or (device_class == "joy" and is_joy_class):
			InputMap.action_erase_event(action, event)


## Define a ligação de uma ação para a classe de dispositivo e aplica na
## hora (mensagens de dica no jogo atualizam em tempo real).
static func set_binding_override(action: StringName, event: InputEvent,
		controller: bool) -> void:
	var device_class := "joy" if controller else "key"
	if not action in REMAPPABLE_ACTIONS:
		return
	var overrides: Dictionary = _bindings.get(action, {})
	overrides[device_class] = data_from_event(event)
	_bindings[action] = overrides
	save_settings()
	apply_bindings()


## Restaura os eventos PADRÃO de uma classe de dispositivo para a ação.
static func _restore_class_defaults(action: StringName, device_class: String) -> void:
	if not InputMap.has_action(action):
		return
	_remove_events_of_class(action, device_class)
	var remaining: Dictionary = _bindings.get(action, {})
	var data: Dictionary = remaining.get(device_class, {})
	if not data.is_empty():
		var event := event_from_data(data)
		if event != null:
			InputMap.action_add_event(action, event)
			return
	for event: InputEvent in _default_events.get(action, []):
		var is_key_class: bool = event is InputEventKey \
				or event is InputEventMouseButton
		var is_joy_class: bool = event is InputEventJoypadButton \
				or event is InputEventJoypadMotion
		if (device_class == "key" and is_key_class) \
				or (device_class == "joy" and is_joy_class):
			InputMap.action_add_event(action, event)


## Limpa o override de uma ação — restaura os eventos padrão da classe
## (do project.godot) no InputMap; overrides da OUTRA classe permanecem.
static func clear_binding_override(action: StringName, controller: bool) -> void:
	var device_class := "joy" if controller else "key"
	if not _bindings.has(action):
		return
	var overrides: Dictionary = _bindings[action]
	overrides.erase(device_class)
	if overrides.is_empty():
		_bindings.erase(action)
	save_settings()
	_restore_class_defaults(action, device_class)


## "Configuração Padrão" das ligações de UM dispositivo: limpa todos os
## overrides da classe e restaura os defaults do project.godot.
static func reset_bindings_for_device(controller: bool) -> void:
	var device_class := "joy" if controller else "key"
	var changed := false
	for action: StringName in _bindings.keys():
		var overrides: Dictionary = _bindings[action]
		if overrides.has(device_class):
			overrides.erase(device_class)
			changed = true
			if overrides.is_empty():
				_bindings.erase(action)
	if changed:
		save_settings()
	for action: StringName in REMAPPABLE_ACTIONS:
		_restore_class_defaults(action, device_class)


## Restaura TODAS as ligações ao padrão do project.godot.
static func reset_bindings() -> void:
	_bindings = {}
	save_settings()
	for action: StringName in REMAPPABLE_ACTIONS:
		if not InputMap.has_action(action):
			continue
		InputMap.action_erase_events(action)
		for event: InputEvent in _default_events.get(action, []):
			InputMap.action_add_event(action, event.duplicate())


## True quando a ação tem override de usuário (chip de destaque na UI).
static func has_binding_override(action: StringName, controller: bool) -> bool:
	var device_class := "joy" if controller else "key"
	return not _bindings.get(action, {}).get(device_class, {}).is_empty()


static func data_from_event(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		var key := event as InputEventKey
		return {"type": "key", "physical": key.physical_keycode,
				"keycode": key.keycode}
	if event is InputEventMouseButton:
		return {"type": "mouse", "button": (event as InputEventMouseButton).button_index}
	if event is InputEventJoypadButton:
		return {"type": "joy_button", "index": (event as InputEventJoypadButton).button_index}
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		return {"type": "joy_axis", "axis": motion.axis, "value": motion.axis_value}
	return {}


static func event_from_data(data: Dictionary) -> InputEvent:
	match data.get("type", ""):
		"key":
			var key := InputEventKey.new()
			key.physical_keycode = data.get("physical", KEY_NONE) as Key
			key.keycode = data.get("keycode", KEY_NONE) as Key
			return key
		"mouse":
			var mouse := InputEventMouseButton.new()
			mouse.button_index = data.get("button", 0) as MouseButton
			return mouse
		"joy_button":
			var joy := InputEventJoypadButton.new()
			joy.button_index = data.get("index", 0) as JoyButton
			return joy
		"joy_axis":
			var motion := InputEventJoypadMotion.new()
			motion.axis = data.get("axis", 0) as JoyAxis
			motion.axis_value = data.get("value", 1.0)
			return motion
	return null


## Texto de exibição da ligação de TECLADO/mouse de uma ação (tecla tem
## prioridade). Usado pelas dicas do jogo — "F para interagir" vira
## "J para interagir" em tempo real quando remapeado (G46).
static func binding_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "—"
	var mouse := ""
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return key_text(event as InputEventKey)
		if mouse.is_empty() and event is InputEventMouseButton:
			mouse = mouse_short((event as InputEventMouseButton).button_index)
	return mouse if not mouse.is_empty() else "—"


## Texto de exibição da ligação de GAMEPAD de uma ação.
static func gamepad_binding_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "—"
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			return joy_button_short((event as InputEventJoypadButton).button_index)
		if event is InputEventJoypadMotion:
			return joy_axis_short((event as InputEventJoypadMotion).axis)
	return "—"


static func key_text(key: InputEventKey) -> String:
	var code := key.keycode if key.keycode != KEY_NONE else key.physical_keycode
	match code:
		KEY_UP:
			return "↑"
		KEY_DOWN:
			return "↓"
		KEY_LEFT:
			return "←"
		KEY_RIGHT:
			return "→"
		KEY_SPACE:
			return "Espaço"
		KEY_ESCAPE:
			return "Esc"
		KEY_TAB:
			return "Tab"
		KEY_SHIFT:
			return "Shift"
		KEY_CTRL:
			return "Ctrl"
		KEY_ENTER:
			return "Enter"
		_:
			return OS.get_keycode_string(code)


static func mouse_short(button_index: int) -> String:
	match button_index:
		MOUSE_BUTTON_LEFT:
			return "Mouse Esq."
		MOUSE_BUTTON_RIGHT:
			return "Mouse Dir."
		MOUSE_BUTTON_MIDDLE:
			return "Mouse Meio"
		MOUSE_BUTTON_WHEEL_UP:
			return "Roda ↑"
		MOUSE_BUTTON_WHEEL_DOWN:
			return "Roda ↓"
		_:
			return "Mouse %d" % button_index


static func joy_button_short(button_index: int) -> String:
	match button_index:
		JOY_BUTTON_A:
			return "A"
		JOY_BUTTON_B:
			return "B"
		JOY_BUTTON_X:
			return "X"
		JOY_BUTTON_Y:
			return "Y"
		JOY_BUTTON_BACK:
			return "Back"
		JOY_BUTTON_START:
			return "Start"
		JOY_BUTTON_LEFT_SHOULDER:
			return "LB"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "RB"
		JOY_BUTTON_LEFT_STICK:
			return "L3"
		JOY_BUTTON_RIGHT_STICK:
			return "R3"
		JOY_BUTTON_DPAD_UP:
			return "Direcional ↑"
		JOY_BUTTON_DPAD_DOWN:
			return "Direcional ↓"
		JOY_BUTTON_DPAD_LEFT:
			return "Direcional ←"
		JOY_BUTTON_DPAD_RIGHT:
			return "Direcional →"
		_:
			return "Botão %d" % button_index


static func joy_axis_short(axis: JoyAxis) -> String:
	match axis:
		JOY_AXIS_LEFT_X:
			return "Analógico Esq. ←/→"
		JOY_AXIS_LEFT_Y:
			return "Analógico Esq. ↑/↓"
		JOY_AXIS_RIGHT_X:
			return "Analógico Dir. ←/→"
		JOY_AXIS_RIGHT_Y:
			return "Analógico Dir. ↑/↓"
		JOY_AXIS_TRIGGER_LEFT:
			return "LT"
		JOY_AXIS_TRIGGER_RIGHT:
			return "RT"
		_:
			return "Eixo %d" % axis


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

# ---------------------------------------------------- acessibilidade (G51)
static func get_ambience_volume() -> float:
	load_settings()
	return _ambience_volume

static func set_ambience_volume(value: float) -> void:
	_ambience_volume = clampf(value, 0.0, 1.0)
	save_settings()
	_apply_volumes()

static func get_reduce_shake() -> bool:
	load_settings()
	return _reduce_shake

static func set_reduce_shake(value: bool) -> void:
	_reduce_shake = value
	save_settings()

static func get_reduce_flash() -> bool:
	load_settings()
	return _reduce_flash

static func set_reduce_flash(value: bool) -> void:
	_reduce_flash = value
	save_settings()

static func get_ui_scale() -> float:
	load_settings()
	return _ui_scale

static func set_ui_scale(value: float) -> void:
	_ui_scale = clampf(value, 0.8, 1.2)
	save_settings()
	_apply_ui_scale()

static func get_subtitles() -> bool:
	load_settings()
	return _subtitles

static func set_subtitles(value: bool) -> void:
	_subtitles = value
	save_settings()
