extends Control
const Settings := preload("res://scripts/settings.gd")
var opts: Dictionary
var spots: Dictionary
var panel := VBoxContainer.new()
var done := Button.new()
var editing := false
var drag_id := ""

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	opts = Settings.data()
	var s := get_viewport_rect().size
	spots = Settings.layout(s, opts)
	panel.position = Vector2(s.x / 2 - 300, 30)
	panel.custom_minimum_size = Vector2(600, 0)
	add_child(panel)
	_slider("Música", "music", 0.0, 1.0)
	_slider("Efectos de sonido", "sfx", 0.0, 1.0)
	_slider("Tamaño de botones", "size", 0.7, 1.35)
	_slider("Opacidad de botones", "alpha", 0.15, 0.9)
	_slider("Partículas", "particles", 0.2, 1.0)
	var eco := CheckButton.new()
	eco.text = "Modo rendimiento (30 FPS)"
	eco.button_pressed = opts.eco
	eco.toggled.connect(_change.bind("eco"))
	panel.add_child(eco)
	_button("MOVER BOTONES", _edit.bind(true))
	_button("RESTABLECER", _reset)
	_button("VOLVER", _back)
	done.text = "LISTO"
	done.position = Vector2(s.x / 2 - 100, 40)
	done.size = Vector2(200, 70)
	done.visible = false
	done.pressed.connect(_edit.bind(false))
	add_child(done)

func _slider(title: String, key: String, low: float, high: float) -> void:
	var l := Label.new()
	l.text = title
	panel.add_child(l)
	var h := HSlider.new()
	h.min_value = low
	h.max_value = high
	h.step = 0.05
	h.value = opts[key]
	h.custom_minimum_size = Vector2(600, 40)
	h.value_changed.connect(_change.bind(key))
	panel.add_child(h)

func _button(title: String, action: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(600, 55)
	b.pressed.connect(action)
	panel.add_child(b)

func _change(value, key: String) -> void:
	opts[key] = value
	Settings.apply(opts)
	Settings.write(opts)

func _edit(on: bool) -> void:
	editing = on
	panel.visible = not on
	done.visible = on
	if not on:
		opts.layout = spots.duplicate()
		Settings.write(opts)
	Sfx.play("click")
	queue_redraw()

func _reset() -> void:
	Settings.write(Settings.DEFAULTS.duplicate(true))
	Settings.apply(Settings.data())
	get_tree().reload_current_scene()

func _back() -> void:
	Sfx.play("click")
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _input(e: InputEvent) -> void:
	if not editing:
		return
	if e is InputEventScreenTouch:
		drag_id = ""
		if e.pressed:
			for id in spots:
				if e.position.distance_to(spots[id]) < 65.0:
					drag_id = id
	elif e is InputEventScreenDrag and drag_id != "":
		spots[drag_id] = e.position
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.04, 0.02, 0.09))
	if not editing:
		return
	for id in spots:
		var center: Vector2 = spots[id]
		draw_circle(center, 58.0 * opts.size, Color(0.55, 0.3, 0.95, opts.alpha))
		draw_string(ThemeDB.fallback_font, center + Vector2(-58, 7), id, HORIZONTAL_ALIGNMENT_CENTER, 116, 20)
