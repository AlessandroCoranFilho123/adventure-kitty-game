class_name GameSettings
extends RefCounted

## Configurações do jogo persistidas em user://settings.cfg (ConfigFile).
## Implementação real e mínima: sensibilidade da câmera e inversão do eixo
## Y — aplicadas pelo CameraRig. Novas opções entram por esta via central.

const SETTINGS_PATH: String = "user://settings.cfg"
const DEFAULT_SENSITIVITY: float = 1.0

static var _sensitivity: float = DEFAULT_SENSITIVITY
static var _invert_y: bool = false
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


static func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("camera", "sensitivity", _sensitivity)
	config.set_value("camera", "invert_y", _invert_y)
	config.save(SETTINGS_PATH)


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
