extends Control
var leaving := false
var sparks := CPUParticles2D.new()

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)
	sparks.position = get_viewport_rect().size / 2
	sparks.amount = 90
	sparks.spread = 180.0
	sparks.gravity = Vector2.ZERO
	sparks.initial_velocity_min = 20.0
	sparks.initial_velocity_max = 260.0
	sparks.scale_amount_max = 5.0
	sparks.color = Color(0.6, 0.3, 1.0)
	sparks.emitting = false
	add_child(sparks)
	var title := _label("JUAN LUIS MB GAMES", 72, -70)
	var sign_label := _label("Foldercurg", 52, 40)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["cursive"])
	font.font_italic = true
	sign_label.add_theme_font_override("font", font)
	Sfx.play("boom")
	var t := create_tween()
	t.tween_interval(0.8)
	t.tween_callback(_spark)
	t.tween_interval(0.8)
	t.tween_callback(Sfx.play.bind("reveal"))
	t.tween_property(title, "modulate:a", 1.0, 0.9)
	t.tween_property(title, "modulate", Color(2, 2, 2), 0.1)
	t.tween_property(title, "modulate", Color.WHITE, 0.3)
	t.tween_callback(Sfx.play.bind("boom"))
	t.tween_property(sign_label, "modulate:a", 1.0, 0.7)
	t.tween_interval(1.2)
	t.tween_callback(_leave)

func _spark() -> void:
	sparks.emitting = true
	Sfx.play("spark")

func _label(value: String, font_size: int, y: float) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", font_size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(get_viewport_rect().size.x, 90)
	l.position.y = get_viewport_rect().size.y / 2 + y
	l.modulate.a = 0.0
	l.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _leave() -> void:
	if leaving:
		return
	leaving = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(get_tree().change_scene_to_file.bind("res://scenes/menu.tscn"))

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed:
		_leave()
