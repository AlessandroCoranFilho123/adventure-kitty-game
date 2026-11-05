class_name TutorialCarousel
extends CanvasLayer

## Tutorial de abertura em pop-ups carrossel (decisão do criador, 05/11/2026 —
## DECISIONS.md G11). Ensina as mecânicas básicas do protótipo; pausa o jogo
## enquanto aberto e pode ser pulado a qualquer momento (ESC ou botão).
## Substitui a antiga barra de comandos fixa do HUD (removida).
## Os comandos citados derivam do InputMap — remapear atualiza o texto.

const PAGES: Array = [
	["Movimento",
		"Explore em 8 direções com WASD/Setas (ou analógico). A câmera acompanha Neko pela vila e além."],
	["Ataque",
		"Comando de ataque: {attack}.\nO golpe segue a direção em que Neko está virado — o combate funciona nas 8 direções."],
	["Bloqueio e parry",
		"Segure a tecla de defesa ({block}) para proteger-se. O INÍCIO da defesa é a janela de PARRY: deflecte o golpe inimigo na hora certa e você não sofre dano. Inimigos avisam o golpe com o \"!\" e o brilho vermelho."],
	["Parry perfeito",
		"O parry no comecinho da janela é PERFEITO: zero dano, zero custo de postura para Neko — e ainda reduz a postura do inimigo, deixando-o vulnerável. É o coração do combate."],
	["Esquiva",
		"Comando de esquiva: {dodge}.\nRola com breve invencibilidade — use para atravessar golpes e reposicionar."],
	["Postura",
		"Acertos e parries pressionam a POSTURA inimiga (barra azul). Postura quebrada = inimigo atordoado, vulnerável a dano ampliado. A postura de Neko também quebra: pare de bloquear e recupere o fôlego."],
]

var _page: int = 0

@onready var page_title: Label = $Panel/Margin/Content/PageTitle
@onready var page_body: Label = $Panel/Margin/Content/PageBody
@onready var page_indicator: Label = $Panel/Margin/Content/Nav/PageIndicator
@onready var back_button: Button = $Panel/Margin/Content/Nav/BackButton
@onready var next_button: Button = $Panel/Margin/Content/Nav/NextButton
@onready var skip_button: Button = $Panel/Margin/Content/SkipButton


func _ready() -> void:
	back_button.pressed.connect(_go_back)
	next_button.pressed.connect(_go_next)
	skip_button.pressed.connect(close)
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Abre o carrossel pausando o jogo (padrão do menu de pausa).
func open() -> void:
	_page = 0
	_show_page()
	visible = true
	get_tree().paused = true
	next_button.grab_focus()


## Fecha o carrossel (conclusão ou pulo) e retoma o jogo.
func close() -> void:
	visible = false
	get_tree().paused = false


func _go_next() -> void:
	if _page + 1 >= PAGES.size():
		close()
		return
	_page += 1
	_show_page()


func _go_back() -> void:
	if _page > 0:
		_page -= 1
		_show_page()


func _show_page() -> void:
	var page: Array = PAGES[_page]
	page_title.text = String(page[0])
	page_body.text = String(page[1]).format({
		"attack": _action_label(&"attack"),
		"block": _action_label(&"block"),
		"dodge": _action_label(&"dodge"),
	})
	page_indicator.text = "%d / %d" % [_page + 1, PAGES.size()]
	back_button.disabled = _page == 0
	next_button.text = "Começar!" if _page == PAGES.size() - 1 else "Avançar"


## Rótulo legível do primeiro comando ligado à action (teclado ou mouse).
func _action_label(action: StringName) -> String:
	if not InputMap.has_action(action):
		return String(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			if key_event.physical_keycode != KEY_NONE:
				return OS.get_keycode_string(key_event.physical_keycode)
		elif event is InputEventMouseButton:
			return _mouse_button_label((event as InputEventMouseButton).button_index)
	return String(action)


func _mouse_button_label(button_index: MouseButton) -> String:
	match button_index:
		MOUSE_BUTTON_LEFT:
			return "botão esquerdo do mouse"
		MOUSE_BUTTON_RIGHT:
			return "botão direito do mouse"
		MOUSE_BUTTON_MIDDLE:
			return "botão do meio do mouse"
		_:
			return "botão %d do mouse" % button_index
