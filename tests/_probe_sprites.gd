extends SceneTree

## Probe temporário: folha de contato dos 8 sprites da spec + verificação
## das margens de 1 px (alpha das bordas). Deletado após a inspeção.

const FILES := [
	"ui_hotbar_primary", "ui_hotbar_secondary", "item_sword", "item_bow",
	"ui_heart_full", "ui_heart_half", "ui_heart_empty", "ui_crunchies_icon",
]


func _initialize() -> void:
	var sheet := Image.create(8 * 100, 120, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.15, 0.15, 0.18))
	var x := 0
	for name in FILES:
		var img := Image.load_from_file(ProjectSettings.globalize_path(
				"res://assets/sprites/%s.png" % name))
		var border := _border_alpha(img)
		print("%-22s %dx%d  alpha_bordas(min/med)=%d/%d  transp_borda=%d" % [
			name, img.get_width(), img.get_height(),
			border[0], border[1], border[2]])
		var scaled := img.duplicate() as Image
		scaled.resize(96, 96, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(scaled, Rect2i(0, 0, 96, 96), Vector2i(x * 100 + 2, 12))
		x += 1
	sheet.save_png(ProjectSettings.globalize_path("build/captures/audit/sprites_spec_sheet.png"))
	print("[sheet] build/captures/audit/sprites_spec_sheet.png")
	quit(0)


func _border_alpha(img: Image) -> Array:
	var w := img.get_width()
	var h := img.get_height()
	var alphas: Array[int] = []
	var transparent := 0
	for x in w:
		for y in [0, h - 1]:
			var a := img.get_pixel(x, y).a
			alphas.append(int(a * 255))
			if a < 0.05:
				transparent += 1
	for y in h:
		for x in [0, w - 1]:
			var a := img.get_pixel(x, y).a
			alphas.append(int(a * 255))
			if a < 0.05:
				transparent += 1
	alphas.sort()
	return [alphas[0], alphas[alphas.size() / 2], transparent]
