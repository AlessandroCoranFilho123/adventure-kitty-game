extends SceneTree

## Gerador das texturas de UI derivadas (AK-092/AK-105/AK-106):
## reduz os sprites do criador ao tamanho por 2x da UI e preenche o
## "entalhe" da silhueta superior (AK-106) que o nine-patch esticava em
## uma abertura visivel no topo de paineis e botoes.
## O entalhe e reconstruido por coluna: o topo da faixa central (regiao
## esticada do nine-patch) sobe ao ponto mais alto e a depressao e
## preenchida com a cor da madeira, com linha de contorno.
## Execucao: godot --headless --path . --script res://tools/generate_ui_derivatives.gd

const FILL := Color(221.0 / 255.0, 154.0 / 255.0, 121.0 / 255.0, 1.0)
const OUTLINE := Color(151.0 / 255.0, 81.0 / 255.0, 62.0 / 255.0, 1.0)
const CENTER_FRACTION := 0.14  # margem dos cantos preservados

const JOBS := [
	["res://assets/sprites/MenuButton.png", "res://assets/ui/generated/menu_button_488.png", 488, 88],
	["res://assets/sprites/MenuButton2.png", "res://assets/ui/generated/menu_button2_244.png", 244, 104],
	["res://assets/sprites/Container1.png", "res://assets/ui/generated/container1_half.png", 141, 146],
	["res://assets/sprites/Hotbar.png", "res://assets/ui/generated/hotbar_slot.png", 69, 74],
]


func _initialize() -> void:
	for job in JOBS:
		_process_job(job[0], job[1], int(job[2]), int(job[3]))
	quit(0)


func _process_job(src_path: String, dst_path: String, width: int, height: int) -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(src_path))
	if src == null:
		push_error("generate_ui_derivatives: origem ausente - %s" % src_path)
		return
	var img := src.duplicate() as Image
	img.resize(width, height, Image.INTERPOLATE_LANCZOS)
	_fill_notch(img)
	img.save_png(ProjectSettings.globalize_path(dst_path))
	print("gerada: %s (%dx%d)" % [dst_path, width, height])


func _fill_notch(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := int(w * CENTER_FRACTION)
	var x1 := w - x0
	var min_top := h
	var tops := {}
	for x in range(x0, x1):
		var y_top := h
		for y in h:
			if img.get_pixel(x, y).a >= 0.35:
				y_top = y
				break
		tops[x] = y_top
		min_top = mini(min_top, y_top)
	if min_top >= h:
		return
	var filled := 0
	for x in range(x0, x1):
		var y_top: int = tops[x]
		for y in range(min_top, y_top):
			img.set_pixel(x, y, FILL)
			filled += 1
		if y_top > min_top and min_top < h:
			img.set_pixel(x, min_top, OUTLINE)
	if filled > 0:
		print("  entalhe preenchido: %d px (topo %d)" % [filled, min_top])
