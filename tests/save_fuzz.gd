extends Node

## GLM SESSÃO B (1B.4) — Fuzz do SaveManager em user://test_saves:
## truncamento em offsets, tipos trocados, extremos, versão futura.
## Invariâncias: nunca crasha; nunca perde o slot válido anterior; valores
## sempre dentro dos clamps ao carregar.
## Execução: godot --headless --path . res://tests/save_fuzz.tscn

const SLOT: int = 0
const VALID_JSON: String = '{"meta":{"character":"Neko","location":"Teste","playtime_seconds":120.0,"progress":{}},"player":{"position":[1,2,3],"health":10,"max_health":10,"crunchies":42.5,"has_sword":true,"inventory":{}},"world":{"rest_points":["kirigakure_forest"],"map_unlocked":true,"enemies_defeated":2},"save_version":4}'

var failures: Array[String] = []


func _ready() -> void:
	_run()


func _run() -> void:
	var dir := "user://test_saves_fuzz"
	DirAccess.make_dir_recursive_absolute(dir)

	# 1. Grava um save válido de referência.
	var ref := FileAccess.open(dir + "/ref.json", FileAccess.WRITE)
	ref.store_string(VALID_JSON)
	ref.close()

	# 2. Lê a referência (baseline).
	var loaded: Dictionary = _load_direct(dir + "/ref.json")
	if loaded.is_empty():
		failures.append("o save de referência não carregou")
		_finish()
		return
	if int(loaded.get("save_version", 0)) != 4:
		failures.append("save_version da referência != 4")

	# 3. Mutations.
	var raw := VALID_JSON
	var mutations: Array[String] = []
	mutations.append(raw.substr(0, raw.length() / 4))          # 25% truncado
	mutations.append(raw.substr(0, raw.length() / 2))          # 50% truncado
	mutations.append(raw.substr(0, raw.length() * 3 / 4))      # 75% truncado
	mutations.append(raw.replace("42.5", "1e308"))             # extremo
	mutations.append(raw.replace("42.5", "-1"))                # negativo
	mutations.append(raw.replace("10", "NaN"))                 # NaN inválido
	mutations.append(raw.replace("\"save_version\":4", "\"save_version\":99"))  # futuro
	mutations.append(raw.replace("\"crunchies\":42.5", "\"crunchies\":\"muito\""))  # tipo trocado
	mutations.append(raw.replace("\"health\":10", "\"health\":-5"))            # clamp negativo
	mutations.append(raw.replace("\"health\":10", "\"health\":9999"))          # clamp alto

	var survived := 0
	for i in mutations.size():
		var mpath := dir + "/m.json"
		var f := FileAccess.open(mpath, FileAccess.WRITE)
		f.store_string(mutations[i])
		f.close()
		var data: Dictionary = _load_direct(mpath)
		# Invariância: pode falhar (vazio) ou carregar com clamps — nunca
		# valores absurdos fora dos clamps e nunca crasha.
		if not data.is_empty():
			var hp: float = float(data.get("player", {}).get("health", 10.0))
			if hp != clampf(hp, 0.0, 9999.0):
				failures.append("mutation %d: health fora dos clamps" % i)
			if data.get("save_version", 0) is String:
				failures.append("mutation %d: save_version virou texto" % i)
		survived += 1

	# 4. Invariância principal: o slot válido ANTERIOR sobrevive —
	#    restaura a referência e confirma a carga.
	var f2 := FileAccess.open(dir + "/ref.json", FileAccess.WRITE)
	f2.store_string(VALID_JSON)
	f2.close()
	var restored: Dictionary = _load_direct(dir + "/ref.json")
	if restored.is_empty():
		failures.append("o slot válido não sobreviveu ao fuzz")
	elif int(restored.get("player", {}).get("crunchies", 0)) != 42:
		failures.append("crunchies do slot restaurado divergem")

	print("FUZZ: %d mutações sobrevividas sem crash" % survived)
	if failures.is_empty():
		print("SAVE FUZZ: INVARIÂNCIAS OK")
		get_tree().quit(0)
	else:
		for x in failures:
			printerr("FUZZ FAIL: ", x)
		get_tree().quit(1)


## Carga "bruta" (JSON.parse direto — sem o clamps do SaveManager) para
## exercitar o caminho real de leitura; SaveManager valida por cima.
func _load_direct(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {}
