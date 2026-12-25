extends Node2D
var hero
var on := false
var time := 0.0
var bits: Array = []
var bolts: Array = []
var bolt_timer := 0.0
var last_state := ""
var last_pos := Vector2.ZERO
var strength := 1.0

func start() -> void:
	on = true
	strength = randf_range(0.85, 1.25)
	last_pos = hero.global_position
	burst(hero.global_position + Vector2(0, -80), 45, 420.0)
	Sfx.play("boom")
	Sfx.play("reveal")

func stop() -> void:
	on = false
	bits.clear()
	bolts.clear()
	queue_redraw()
	Sfx.play("reveal", -14.0)

func burst(at: Vector2, amount: int, force: float) -> void:
	for i in amount:
		_emit(at, Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * force)

func _emit(at: Vector2, vel: Vector2) -> void:
	if bits.size() >= 90:
		bits.pop_front()
	var colors := [Color(0.7, 0.45, 1.0), Color(0.95, 0.97, 1.0), Color(0.35, 0.7, 1.0)]
	var life := randf_range(0.3, 0.9)
	bits.append({"pos": at, "vel": vel, "life": life, "max": life, "size": randf_range(1.5, 6.0), "color": colors[randi() % 3], "shard": randf() < 0.2})

func _process(delta: float) -> void:
	if not on:
		return
	time += delta
	var here: Vector2 = hero.global_position
	var state: String = hero.state
	var body := here + Vector2(randf_range(-28, 28), randf_range(-140, -10))
	_emit(body, Vector2(randf_range(-25, 25), randf_range(-170, -50)) * strength)
	if state == "run" or state == "dash":
		for i in 3:
			_emit(body, Vector2(-hero.facing * randf_range(200, 420), randf_range(-30, 30)))
	elif state == "jump":
		_emit(here, Vector2(randf_range(-40, 40), 260))
		_emit(here, Vector2(randf_range(-20, 20), 120))
	if state != last_state:
		if hero.ATTACKS.has(state):
			burst(here + Vector2(hero.facing * 70, -90), 22, 380.0)
		elif state == "teleport":
			burst(last_pos + Vector2(0, -80), 30, 300.0)
		if last_state == "teleport":
			burst(here + Vector2(0, -80), 30, 300.0)
		last_state = state
	last_pos = here
	for b in bits:
		b.life -= delta
		b.pos += b.vel * delta
		b.vel *= 1.0 - 1.5 * delta
	bits = bits.filter(func(b): return b.life > 0.0)
	bolt_timer -= delta
	if bolt_timer <= 0.0:
		bolt_timer = randf_range(0.05, 0.14)
		_make_bolts()
		if randf() < 0.05:
			Sfx.play("spark", -22.0)
	queue_redraw()

func _make_bolts() -> void:
	bolts.clear()
	for i in randi_range(2, 4):
		var p := Vector2(randf_range(-20, 20), randf_range(-135, -30))
		var dir := Vector2.from_angle(randf() * TAU)
		if randf() < 0.3:
			p = Vector2(randf_range(-70, 70), -260)
			dir = Vector2.DOWN
		var line := PackedVector2Array([p])
		for n in 6:
			p += dir * randf_range(10, 28) + Vector2(randf_range(-12, 12), randf_range(-12, 12))
			line.append(p)
		bolts.append(line)
		bolts.append(PackedVector2Array([line[3], line[3] + Vector2(randf_range(-40, 40), randf_range(-40, 20))]))

func _draw() -> void:
	if not on:
		return
	var pulse: float = (0.75 + sin(time * 5.0) * 0.25) * strength
	for side in [-1.0, 1.0]:
		var flame := PackedVector2Array()
		for i in 10:
			var y := -i * 18.0
			var x: float = side * (26.0 + sin(time * 9.0 + i * 1.7 + side) * 9.0 + sin(i * 0.35) * 14.0 * pulse)
			flame.append(Vector2(x, y))
		draw_polyline(flame, Color(0.55, 0.3, 1.0, 0.25 * pulse), 14.0, true)
		draw_polyline(flame, Color(0.8, 0.9, 1.0, 0.55), 2.0, true)
	for line in bolts:
		draw_polyline(line, Color(0.4, 0.55, 1.0, 0.4), 6.0)
		draw_polyline(line, Color.WHITE, 2.0)
	for b in bits:
		var p := to_local(b.pos)
		var c: Color = b.color
		c.a = b.life / b.max
		var size: float = b.size
		if b.shard:
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -size * 2), p + Vector2(size, 0), p + Vector2(0, size), p + Vector2(-size * 0.6, 0)]), c)
		else:
			draw_circle(p, size * 0.6, c)
	var drop: float = sin(hero.time * 2.5) * 2.0
	if hero.state == "crouch" or hero.state == "land":
		drop = 34.0
	var f: float = hero.facing
	var hair := PackedVector2Array()
	for v in [Vector2(17, -144), Vector2(0, -158), Vector2(-18, -148), Vector2(-34, -120), Vector2(-10, -134), Vector2(-4, -144)]:
		hair.append(Vector2(v.x * f, v.y + drop))
	draw_colored_polygon(hair, Color(0.93, 0.97, 1.0))
	draw_circle(Vector2(10 * f, -136 + drop), 7.0, Color(0.4, 0.8, 1.0, 0.45))
	draw_circle(Vector2(10 * f, -136 + drop), 2.5, Color.WHITE)
