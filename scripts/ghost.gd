extends Node2D
signal died(ghost)
signal shoot(from_x: float, dir: float, damage: int)
# vida, velocidad, daño, espera, aviso, platina, tamaño, color de ojos
const STATS := {
	"basic": [20, 90.0, 10, 1.6, 0.7, 5, 1.0, Color(0.8, 0.4, 1.0)],
	"fast": [14, 220.0, 8, 1.3, 0.45, 8, 0.85, Color(0.4, 0.9, 1.0)],
	"heavy": [80, 55.0, 22, 2.4, 1.1, 20, 1.45, Color(1.0, 0.25, 0.3)],
	"spectral": [35, 80.0, 14, 1.8, 0.65, 15, 1.05, Color(0.4, 1.0, 0.7)],
	"advanced": [60, 100.0, 16, 1.8, 0.75, 30, 1.15, Color(1.0, 0.8, 0.3)]
}
var target
var kind := "basic"
var hp := 20
var max_hp := 20
var speed := 90.0
var damage := 10
var reward := 5
var cooldown := 1.6
var windup := 0.7
var eyes := Color.WHITE
var state := "wait"
var t := 0.0
var age := 0.0
var flash := 0.0

func setup(k: String, wave: int, player_ref) -> void:
	kind = k
	target = player_ref
	var data: Array = STATS[k]
	var extra := wave - 1
	max_hp = int(data[0] * (1.0 + 0.12 * extra))
	hp = max_hp
	speed = data[1] * minf(1.5, 1.0 + 0.03 * extra)
	damage = int(data[2] * (1.0 + 0.07 * extra))
	cooldown = data[3]
	windup = data[4]
	reward = data[5]
	scale = Vector2(data[6], data[6])
	eyes = data[7]

func take(amount: int) -> void:
	if hp <= 0:
		return
	hp -= amount
	flash = 0.15
	Sfx.play("click")
	if hp <= 0:
		died.emit(self)
		queue_free()
	elif amount >= 30 or kind == "basic" or kind == "fast" or kind == "spectral":
		_set_state("stun")

func _set_state(next: String) -> void:
	state = next
	t = 0.0

func _process(delta: float) -> void:
	t += delta
	age += delta
	flash -= delta
	var d: float = target.position.x - position.x
	var reach: float = 175.0 if kind == "heavy" else 125.0
	if state == "wait":
		var goal: float = target.position.x
		if kind == "fast":
			goal -= target.facing * 100.0
		if absf(d) > 100.0 or kind == "fast":
			position.x = move_toward(position.x, goal, speed * delta)
		if t > cooldown:
			if kind == "spectral":
				position.x = clampf(target.position.x - target.facing * 105.0, 40.0, get_viewport_rect().size.x - 40.0)
				Sfx.play("spark", -14.0)
				_set_state("warn")
			elif absf(d) < reach or (kind == "advanced" and absf(d) > 250.0):
				_set_state("warn")
	elif state == "warn" and t > windup:
		_set_state("strike")
		if kind == "advanced" and absf(d) > 220.0:
			shoot.emit(position.x, signf(d), damage)
		elif absf(d) < reach and (kind != "heavy" or target.position.y > target.floor_y - 30.0):
			var result: String = target.receive(damage, position.x)
			if result == "parry":
				_set_state("stun")
	elif state == "strike" and t > 0.3:
		_set_state("wait")
		if kind == "advanced" and randf() < 0.5:
			t = cooldown - 0.2
	elif state == "stun" and t > (1.2 if target.state == "parry" else 0.3):
		_set_state("wait")
	queue_redraw()

func _draw() -> void:
	var side: float = signf(target.position.x - position.x)
	var body := Color(0.6, 0.5, 0.9) if flash > 0.0 else Color(0.01, 0.0, 0.02)
	var sway: float = sin(age * 4.0) * 5.0
	draw_colored_polygon(PackedVector2Array([Vector2(-32, 0), Vector2(-18, -105), Vector2(sway, -125), Vector2(18, -105), Vector2(32, 0), Vector2(12, -18), Vector2(-8, 0), Vector2(-18, -15)]), body)
	draw_circle(Vector2(sway, -132), 19, body)
	for x in [-6, 9]:
		draw_circle(Vector2(sway + x + side * 4, -134), 3.5, eyes)
	var arm := Vector2(side * 30, -68)
	if state == "warn":
		arm = Vector2(-side * 25, -168)
		draw_string(ThemeDB.fallback_font, Vector2(-8, -195), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(1, 0.2, 0.3))
	elif state == "strike":
		arm = Vector2(side * 100, -75)
		if kind == "heavy":
			draw_arc(Vector2.ZERO, t * 400.0, PI, TAU, 24, Color(1.0, 0.3, 0.3, 0.8), 8.0)
	draw_line(Vector2(0, -95), arm, body, 14)
	draw_rect(Rect2(-30, -168, 60.0 * hp / max_hp, 6), Color(0.9, 0.2, 0.35))
