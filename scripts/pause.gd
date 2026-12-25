extends CanvasLayer
var shade := ColorRect.new()
var box := VBoxContainer.new()
var toggle := Button.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().quit_on_go_back = false
	var s := get_viewport().get_visible_rect().size
	shade.color = Color(0, 0, 0, 0.75)
	shade.size = s
	shade.visible = false
	add_child(shade)
	toggle.text = "II"
	toggle.position = Vector2(s.x / 2 - 40, 15)
	toggle.size = Vector2(80, 60)
	toggle.pressed.connect(_set_pause.bind(true))
	add_child(toggle)
	box.position = Vector2(s.x / 2 - 180, s.y / 2 - 100)
	box.add_theme_constant_override("separation", 24)
	box.visible = false
	add_child(box)
	_button("CONTINUAR", _set_pause.bind(false))
	_button("MENÚ PRINCIPAL", _menu)

func _button(title: String, action: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(360, 85)
	b.add_theme_font_size_override("font_size", 30)
	b.pressed.connect(action)
	box.add_child(b)

func _set_pause(on: bool) -> void:
	get_tree().paused = on
	shade.visible = on
	box.visible = on
	toggle.visible = not on
	var game := get_parent()
	game.stick_id = -1
	game.stick = Vector2.ZERO
	game.guard_id = -1
	game.player.guard = false

func _menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_node_ready():
			_set_pause(true)

func _exit_tree() -> void:
	get_tree().paused = false
	get_tree().quit_on_go_back = true 
