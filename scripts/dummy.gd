extends Node2D
var target
var hp := 200
var state := "wait"
var t := 0.0
var flash := 0.0

func take(damage: int) -> void:
	hp -= damage
	flash = 0.15
	Sfx.play("click")
	if damage >= 30:
		_set_state("stun")
	if hp <= 0:
		hp = 200
		position.x = 100.0 if target.position.x > get_viewport_rect().size.x / 2 else get_viewport_rect().size.x - 100.0

func _set_state(next: String) -> void:
	state = next
	t = 0.0

func _process(delta: float) -> void:
	t += delta
	flash -= delta
	var d: float = target.position.x - position.x
	if state == "wait":
		if absf(d) > 120.0:
			position.x += signf(d) * 90.0 * delta
		if t > 1.6 and absf(d) < 170.0:
			_set_state("warn")
	elif state == "warn" and t > 0.7:
		_set_state("strike")
		var result: String = target.receive(15, position.x)
		if absf(d) < 180.0 and result == "parry":
			_set_state("stun")
	elif state == "strike" and t > 0.3:
		_set_state("wait")
	elif state == "stun" and t > 1.2:
		_set_state("wait")
	queue_redraw()

func _draw() -> void:
	var side: float = signf(target.position.x - position.x)
	var body := Color(0.6, 0.5, 0.9) if flash > 0.0 else Color(0.01, 0.0, 0.02)
	var sway: float = sin(t * 4.0) * 4.0
	draw_colored_polygon(PackedVector2Array([Vector2(-35, 0), Vector2(-18, -110), Vector2(sway, -130), Vector2(18, -110), Vector2(35, 0), Vector2(12, -18), Vector2(-8, 0), Vector2(-20, -15)]), body)
	draw_circle(Vector2(sway, -138), 20, body)
	for x in [-6, 9]:
		draw_circle(Vector2(sway + x + side * 4, -140), 3.5, Color(0.8, 0.4, 1.0))
	var arm := Vector2(side * 30, -70)
	if state == "warn":
		arm = Vector2(-side * 25, -175)
		draw_string(ThemeDB.fallback_font, Vector2(-8, -205), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color(1, 0.2, 0.3))
	elif state == "strike":
		arm = Vector2(side * 110, -80)
	draw_line(Vector2(0, -100), arm, body, 14)
	draw_rect(Rect2(-50, -180, hp * 0.5, 8), Color(0.9, 0.2, 0.35))
