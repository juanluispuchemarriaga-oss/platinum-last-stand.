extends Control
const Player := preload("res://scripts/player.gd")
var time := 0.0
var info: Label

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var s := get_viewport_rect().size
	var hero := Player.new()
	hero.position = Vector2(s.x * 0.74, s.y - 50)
	hero.scale = Vector2(3.0, 3.0)
	add_child(hero)
	hero.set_process(false)
	var box := VBoxContainer.new()
	box.position = Vector2(90, 220)
	box.add_theme_constant_override("separation", 18)
	add_child(box)
	for option in ["SUPERVIVENCIA", "TIENDA", "CONFIGURACIÓN", "SALIR"]:
		var b := Button.new()
		b.text = option
		b.custom_minimum_size = Vector2(380, 76)
		b.add_theme_font_size_override("font_size", 30)
		b.button_down.connect(_press.bind(b, 0.93))
		b.button_up.connect(_press.bind(b, 1.0))
		b.pressed.connect(_select.bind(option))
		box.add_child(b)
	_text("PLATINUM: LAST STAND", Vector2(90, 90), 58)
	info = _text("", Vector2(90, 620), 24)

func _text(value: String, pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.text = value
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	add_child(l)
	return l

func _press(b: Button, s: float) -> void:
	b.pivot_offset = b.size / 2
	create_tween().tween_property(b, "scale", Vector2(s, s), 0.08)

func _select(option: String) -> void:
	Sfx.play("click")
	match option:
		"SUPERVIVENCIA":
			get_tree().change_scene_to_file("res://scenes/game.tscn")
		"SALIR":
			get_tree().quit()
		_:
			info.text = option + ": llega en una fase posterior"

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var s := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.03, 0.01, 0.07))
	var moon := Vector2(s.x * 0.74, s.y * 0.32)
	for i in 4:
		draw_circle(moon, 130.0 + i * 30 + sin(time) * 6, Color(0.5, 0.3, 0.9, 0.07))
	draw_circle(moon, 120, Color(0.75, 0.68, 1.0))
	for i in 14:
		var x: float = i * s.x / 13.0
		var h: float = 190.0 + (i * 73 % 170)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 45, s.y), Vector2(x - 45, s.y - h), Vector2(x, s.y - h - 90), Vector2(x + 45, s.y - h), Vector2(x + 45, s.y)]), Color(0.1, 0.05, 0.18))
	for i in 40:
		var y: float = fposmod(s.y - time * (15 + i % 7 * 6) - i * 57, s.y)
		draw_circle(Vector2(fposmod(i * 211.0, s.x), y), 1.5 + i % 3, Color(0.7, 0.5, 1.0, 0.6))
