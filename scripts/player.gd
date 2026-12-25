extends Node2D
signal hit(damage: int, reach: float)
const GRAVITY := 2100.0
# duración, impacto, daño, alcance, ángulo inicial, ángulo final
const ATTACKS := {
	"light1": [0.28, 0.10, 8, 135.0, -2.2, 0.9],
	"light2": [0.30, 0.11, 10, 140.0, 1.3, -1.6],
	"light3": [0.45, 0.22, 18, 165.0, -3.0, 1.2],
	"heavy": [0.70, 0.40, 30, 175.0, -3.4, 1.4],
	"air": [0.38, 0.14, 14, 145.0, -1.8, 2.0],
	"counter": [0.55, 0.20, 55, 210.0, 2.8, -1.0]
}
var vel := Vector2.ZERO
var floor_y := 560.0
var move := 0.0
var crouch := false
var guard := false
var facing := 1.0
var hp := 100
var state := "idle"
var st := 0.0
var time := 0.0
var done_hit := false
var queued := false
var counter_window := 0.0
var dash_cd := 0.0
var tp_cd := 0.0
var guard_cd := 0.0

func _set_state(next: String) -> void:
	if state == "guard":
		guard_cd = 0.35
	state = next
	st = 0.0
	done_hit = false
	queued = false

func _free() -> bool:
	return state in ["idle", "walk", "run", "brake", "crouch", "guard", "jump", "fall"]

func _grounded() -> bool:
	return position.y >= floor_y

func jump() -> void:
	if _free() and _grounded():
		vel.y = -780.0
		_set_state("jump")
		Sfx.play("jump")

func attack() -> void:
	if state == "light1" or state == "light2":
		queued = true
	elif _free() or state == "parry":
		if counter_window > 0.0:
			counter_window = 0.0
			_set_state("counter")
		elif state == "parry":
			return
		else:
			_set_state("light1" if _grounded() else "air")
		Sfx.play("slash")

func heavy() -> void:
	if _free() and _grounded():
		_set_state("heavy")
		Sfx.play("slash")

func dash() -> void:
	if dash_cd <= 0.0 and state != "dead" and state != "hurt":
		dash_cd = 0.7
		_set_state("dash")
		Sfx.play("jump")

func teleport() -> void:
	if tp_cd <= 0.0 and _free():
		tp_cd = 2.0
		_set_state("teleport")
		Sfx.play("spark")

func receive(damage: int, from_x: float) -> String:
	if state in ["dead", "dash", "teleport", "counter"] or absf(from_x - position.x) > 180.0 or position.y < floor_y - 120.0:
		return "miss"
	var away: float = signf(position.x - from_x)
	if state == "guard":
		facing = -away
		if st < 0.2:
			_set_state("parry")
			counter_window = 0.8
			Sfx.play("reveal")
			return "parry"
		hp -= int(damage / 5.0)
		vel.x = away * 180.0
		Sfx.play("click")
	else:
		hp -= damage
		vel.x = away * 380.0
		_set_state("hurt")
		Sfx.play("boom")
	if hp <= 0:
		hp = 0
		_set_state("dead")
	return "hit"

func _process(delta: float) -> void:
	time += delta
	st += delta
	counter_window -= delta
	dash_cd -= delta
	tp_cd -= delta
	guard_cd -= delta
	var target_speed := 0.0
	if _free() and state != "guard" and state != "crouch":
		target_speed = move * 420.0
		if move != 0.0:
			facing = signf(move)
	vel.x = move_toward(vel.x, target_speed, 2400.0 * delta)
	vel.y += GRAVITY * delta
	if state == "dash":
		vel = Vector2(facing * 1100.0, 0.0)
		if st > 0.18:
			vel.x = facing * 300.0
			_set_state("idle")
	position += vel * delta
	if state == "teleport":
		if st >= 0.12 and not done_hit:
			done_hit = true
			position.x += facing * 280.0
		if st > 0.26:
			_set_state("idle")
	position.x = clampf(position.x, 40.0, get_viewport_rect().size.x - 40.0)
	var was_air := state == "jump" or state == "fall"
	if position.y >= floor_y:
		position.y = floor_y
		vel.y = 0.0
	if ATTACKS.has(state):
		var data: Array = ATTACKS[state]
		if not done_hit and st >= data[1]:
			done_hit = true
			hit.emit(data[2], data[3])
		if st >= data[0]:
			if queued:
				_set_state("light2" if state == "light1" else "light3")
				Sfx.play("slash")
			else:
				_set_state("idle")
	elif (state == "hurt" and st > 0.3) or (state == "parry" and st > 0.35) or (state == "land" and st > 0.1):
		_set_state("idle")
	elif state == "dead" and st > 2.0:
		hp = 100
		_set_state("idle")
	if _free():
		var next := "idle"
		if not _grounded():
			next = "jump" if vel.y < 0.0 else "fall"
		elif was_air:
			next = "land"
		elif guard and (state == "guard" or guard_cd <= 0.0):
			next = "guard"
		elif crouch:
			next = "crouch"
		elif move != 0.0:
			next = "run" if absf(move) > 0.65 else "walk"
		elif absf(vel.x) > 60.0:
			next = "brake"
		if next != state:
			_set_state(next)
	queue_redraw()

func _draw() -> void:
	var breath: float = sin(time * 2.5) * 2.0
	var lean := 0.0
	var drop: float = breath
	var front := Vector2(14, 0)
	var back := Vector2(-14, 0)
	var angle := 0.7
	match state:
		"walk", "run":
			var speed := 8.0 if state == "walk" else 15.0
			var stride := 18.0 if state == "walk" else 32.0
			front = Vector2(sin(time * speed) * stride, minf(0.0, -cos(time * speed) * 14.0))
			back = Vector2(-front.x, minf(0.0, cos(time * speed) * 14.0))
			if state == "run":
				lean = 0.22
				angle = 2.6
		"brake":
			lean = -0.2
			front = Vector2(35, 0)
		"jump":
			front = Vector2(20, -28)
			back = Vector2(-22, -8)
			angle = 2.2
		"fall":
			front = Vector2(16, -8)
			back = Vector2(-20, -30)
			angle = -0.4
		"land", "crouch":
			drop = 34.0
			front = Vector2(30, 0)
			back = Vector2(-30, 0)
		"guard":
			drop = 12.0
			angle = -1.7
		"parry":
			lean = -0.12
			angle = -0.7
		"dash":
			lean = 0.55
			angle = 3.0
		"hurt":
			lean = -0.4
			angle = 1.8
		"dead":
			lean = -PI / 2.0 * minf(st * 3.0, 1.0)
			angle = 1.4
	var trail := false
	if ATTACKS.has(state):
		var data: Array = ATTACKS[state]
		var start: float = data[4]
		var end: float = data[5]
		var active: float = data[1]
		if st < active:
			angle = lerpf(0.7, start, st / active)
			lean = -0.12
		else:
			angle = lerpf(start, end, minf((st - active) / 0.09, 1.0))
			lean = 0.18
			trail = st < active + 0.16
		front = Vector2(34, 0)
	modulate.a = clampf(absf(st - 0.12) / 0.12, 0.05, 1.0) if state == "teleport" else 1.0
	draw_set_transform(Vector2.ZERO, lean * facing, Vector2(facing, 1.0))
	var black := Color(0.02, 0.01, 0.04)
	var violet := Color(0.55, 0.25, 0.95)
	if state == "dash":
		for i in 3:
			draw_rect(Rect2(-60 - i * 40, -130, 30, 110), Color(0.55, 0.3, 1.0, 0.3 - i * 0.08))
	var hip := Vector2(0, -55 + drop * 0.6)
	draw_line(hip, front, black, 13)
	draw_line(hip, back, black, 13)
	var tail: float = 25.0 + absf(vel.x) * 0.1 + sin(time * 5.0) * 5.0
	draw_colored_polygon(PackedVector2Array([Vector2(-17, -118 + drop), Vector2(17, -118 + drop), hip + Vector2(14, 0), Vector2(-tail, -18), Vector2(-20, -60 + drop)]), black)
	draw_polyline(PackedVector2Array([Vector2(8, -116 + drop), Vector2(-12, -112 + drop), Vector2(-tail - 20, -100 + drop)]), violet, 7)
	draw_circle(Vector2(2, -135 + drop), 15, Color(0.86, 0.74, 0.7))
	draw_colored_polygon(PackedVector2Array([Vector2(17, -144 + drop), Vector2(0, -158 + drop), Vector2(-18, -148 + drop), Vector2(-34, -120 + drop), Vector2(-10, -134 + drop), Vector2(-4, -144 + drop)]), Color(0.87, 0.9, 1.0))
	draw_circle(Vector2(10, -136 + drop), 2.5, Color(0.5, 0.85, 1.0))
	var hand := Vector2(16, -88 + drop)
	if trail:
		var big := 1.4 if state == "counter" or state == "heavy" else 1.0
		var from: float = ATTACKS[state][4]
		draw_arc(hand, 100.0 * big, from, angle, 24, Color(0.75, 0.6, 1.0, 0.8), 16.0 * big)
	draw_line(hand, hand + Vector2.from_angle(angle) * 95.0, Color(0.85, 0.9, 1.0), 6)
	if state == "parry":
		for i in 8:
			var ray := Vector2.from_angle(i * TAU / 8.0)
			draw_line(Vector2(50, -100) + ray * 12, Vector2(50, -100) + ray * (25.0 + st * 160.0), Color.WHITE, 3)
