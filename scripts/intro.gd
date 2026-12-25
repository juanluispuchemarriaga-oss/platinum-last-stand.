extends Control
const GLYPHS := {
	"J": "0040 3035261604", "U": "000516364540", "A": "062046 1333",
	"N": "06004640", "L": "000646", "I": "1030 2026 1636",
	"S": "413010010213334445361605", "M": "0600234046",
	"B": "06003041423303 3344453606", "G": "41301001051636454323",
	"E": "40000646 0333"
}
var strokes: Array[PackedVector2Array] = []
var total := 0
var progress := 0.0
var glow := 0.0
var sheen := -0.2
var time := 0.0
var leaving := false
var sounds: Array = []

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var s := get_viewport_rect().size
	var unit := s.x / 75.0
	_write("JUAN LUIS", s.y * 0.22, unit)
	_write("MB GAMES", s.y * 0.22 + unit * 9.0, unit)

	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(s.x / 2 - 220, s.y * 0.68)
	clip.size = Vector2(0, 110)
	add_child(clip)
	var sign_label := Label.new()
	sign_label.text = "Foldercurg"
	sign_label.size = Vector2(440, 110)
	sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["cursive"])
	sign_label.add_theme_font_override("font", font)
	sign_label.add_theme_font_size_override("font_size", 68)
	sign_label.add_theme_color_override("font_color", Color(0.75, 0.6, 1.0))
	clip.add_child(sign_label)

	sounds.append(Sfx.play("drone", -10.0))
	var t := create_tween()
	t.tween_interval(0.7)
	t.tween_callback(_sound.bind("pencil"))
	t.tween_property(self, "progress", float(total), 4.2).set_trans(Tween.TRANS_SINE)
	t.tween_callback(_sound.bind("spark"))
	t.tween_property(self, "glow", 1.0, 0.8)
	t.tween_callback(_sound.bind("boom"))
	t.tween_property(self, "sheen", 1.2, 0.9)
	t.tween_callback(_sound.bind("reveal"))
	t.tween_property(clip, "size:x", 440.0, 1.3).set_trans(Tween.TRANS_SINE)
	t.tween_interval(1.4)
	t.tween_callback(_leave)

func _sound(id: String) -> void:
	sounds.append(Sfx.play(id))

func _write(line: String, y: float, unit: float) -> void:
	var width := -2.0
	for c in line:
		width += 4.0 if c == " " else 6.0
	var x := (get_viewport_rect().size.x - width * unit) / 2.0
	for c in line:
		if c == " ":
			x += 4.0 * unit
			continue
		for code in GLYPHS[c].split(" "):
			var pts := PackedVector2Array()
			var last := Vector2.ZERO
			for i in range(0, code.length(), 2):
				var p := Vector2(x, y) + Vector2(int(code[i]), int(code[i + 1])) * unit
				if i > 0:
					var steps := maxi(1, int(last.distance_to(p) / 6.0))
					for n in range(1, steps + 1):
						var jitter := Vector2(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8))
						pts.append(last.lerp(p, float(n) / steps) + jitter)
				else:
					pts.append(p)
				last = p
			strokes.append(pts)
			total += pts.size()
		x += 6.0 * unit

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var s := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.015, 0.008, 0.03))
	for i in 12:
		draw_circle(s / 2, 80.0 + i * 45, Color(0.35, 0.15, 0.6, 0.012 + glow * 0.006))
	for i in 45:
		var pos := Vector2(fposmod(i * 197.0 + sin(time + i) * 20, s.x), fposmod(i * 89.0 - time * (8 + i % 5 * 4), s.y))
		draw_circle(pos, 1.0 + i % 2, Color(0.7, 0.55, 1.0, 0.35))
	var left := int(progress)
	var tip := Vector2.ZERO
	for pts in strokes:
		var count := mini(left, pts.size())
		left -= count
		if count < 2:
			continue
		var part := pts.slice(0, count)
		var shine := clampf(1.0 - absf(part[0].x / s.x - sheen) * 7.0, 0.0, 1.0)
		if glow > 0.0:
			draw_polyline(part, Color(0.55, 0.3, 1.0, 0.22 * glow), 16.0, true)
		draw_polyline(part, Color(0.78, 0.76, 0.86).lerp(Color.WHITE, maxf(shine, glow * 0.6)), 4.0 + shine * 2.0, true)
		draw_set_transform(Vector2(2, 1))
		draw_polyline(part, Color(0.7, 0.68, 0.8, 0.35), 1.5, true)
		draw_set_transform(Vector2.ZERO)
		tip = part[count - 1]
	if progress > 1.0 and progress < total:
		var dir := Vector2(0.55, -0.83)
		var side := dir.orthogonal() * 7.0
		draw_colored_polygon(PackedVector2Array([tip, tip + dir * 22 + side, tip + dir * 22 - side]), Color(0.85, 0.7, 0.55))
		draw_line(tip + dir * 22, tip + dir * 110, Color(0.45, 0.25, 0.8), 14.0, true)
		draw_circle(tip, 3.0, Color.WHITE)

func _leave() -> void:
	if leaving:
		return
	leaving = true
	for p in sounds:
		if is_instance_valid(p):
			create_tween().tween_property(p, "volume_db", -50.0, 0.9)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 1.0)
	t.tween_callback(get_tree().change_scene_to_file.bind("res://scenes/menu.tscn"))

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and time > 0.5:
		_leave()
