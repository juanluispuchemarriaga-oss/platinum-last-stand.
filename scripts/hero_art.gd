extends Node2D
var hero

func _process(_delta: float) -> void:
	queue_redraw()

func _shape(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func _limb(a: Vector2, b: Vector2, c: Vector2, width: float, color: Color) -> void:
	draw_line(a, b, color, width, true)
	draw_line(b, c, color, width * 0.75, true)
	draw_circle(b, width * 0.42, color)

func _draw() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var state: String = hero.state
	var st: float = hero.st
	var drop: float = sin(hero.time * 2.5) * 2.0
	var lean := 0.0
	var front := Vector2(16, 0)
	var back := Vector2(-16, 0)
	var angle := 0.7
	var trail := false
	match state:
		"walk", "run":
			var speed := 8.0 if state == "walk" else 15.0
			var stride := 18.0 if state == "walk" else 32.0
			var phase: float = hero.time * speed
			front = Vector2(sin(phase) * stride, minf(0.0, -cos(phase) * 14.0))
			back = Vector2(-front.x, minf(0.0, cos(phase) * 14.0))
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
	if hero.ATTACKS.has(state):
		var a: Array = hero.ATTACKS[state]
		var active: float = a[1]
		if st < active:
			angle = lerpf(0.7, a[4], st / active)
			lean = -0.12
		else:
			angle = lerpf(a[4], a[5], minf((st - active) / 0.09, 1.0))
			lean = 0.18
			trail = st < active + 0.16
		front = Vector2(34, 0)
	var f: float = hero.facing
	draw_set_transform(Vector2.ZERO, lean * f, Vector2(f, 1.0))

	var black := Color(0.035, 0.028, 0.065)
	var deep := Color(0.015, 0.01, 0.03)
	var steel := Color(0.36, 0.37, 0.5)
	var violet := Color(0.55, 0.25, 0.95)
	var skin := Color(0.9, 0.77, 0.73)
	var hair := Color(0.87, 0.9, 1.0)
	var run: float = absf(hero.vel.x) / 420.0
	var sway := sin(now * 5.0) * 5.0
	var tail := 34.0 + run * 40.0 + sway
	var hip := Vector2(0, -55 + drop * 0.6)
	var up := Vector2(0, drop)

	if state == "dash":
		for i in 3:
			_shape([Vector2(-40 - i * 40, -135), Vector2(-15 - i * 40, -135), Vector2(-45 - i * 40, -10), Vector2(-65 - i * 40, -10)], Color(violet, 0.3 - i * 0.08))
	_shape([Vector2(-10, -116) + up, Vector2(2, -112) + up, Vector2(-tail * 0.5, -40), Vector2(-tail - 16, -8 + sway)], deep)

	_limb(hip, (hip + back) * 0.5 + Vector2(7, 0), back, 13.0, deep)
	draw_line(back + Vector2(-4, -2), back + Vector2(13, -2), steel.darkened(0.4), 8)
	_limb(hip, (hip + front) * 0.5 + Vector2(10, 0), front, 14.0, black)
	draw_line(front + Vector2(0, -22), front, steel.darkened(0.2), 11)
	draw_line(front + Vector2(-4, -2), front + Vector2(15, -2), steel, 8)

	var coat := [Vector2(-15, -119) + up, Vector2(16, -119) + up, Vector2(10, -82) + up * 0.6, hip + Vector2(16, 8), Vector2(-tail, -16), Vector2(-19, -68) + up * 0.6]
	_shape(coat, black)
	var rim := PackedVector2Array(coat)
	rim.append(coat[0])
	draw_polyline(rim, Color(0.45, 0.35, 0.8, 0.8), 1.5, true)
	draw_line(Vector2(9, -80) + up * 0.6, hip + Vector2(14, 6), violet, 2.5, true)
	draw_line(Vector2(6, -112) + up, Vector2(3, -84) + up * 0.6, steel, 2.0, true)
	draw_line(Vector2(-14, -80) + up * 0.6, Vector2(12, -80) + up * 0.6, steel, 5)
	draw_circle(Vector2(5, -80) + up * 0.6, 4.0, violet)

	var hand := Vector2(16, -88) + up
	var dir := Vector2.from_angle(angle)
	var side := dir.orthogonal()
	if trail:
		var big := 1.4 if state == "counter" or state == "heavy" else 1.0
		var from: float = hero.ATTACKS[state][4]
		draw_arc(hand, 100.0 * big, from, angle, 24, Color(violet, 0.45), 26.0 * big, true)
		draw_arc(hand, 112.0 * big, from, angle, 24, Color(0.9, 0.9, 1.0, 0.9), 5.0, true)
	_shape([hand + side * 4, hand + dir * 82 + side * 4, hand + dir * 100, hand + dir * 82 - side * 3, hand - side * 3], Color(0.8, 0.86, 1.0))
	draw_line(hand + dir * 8, hand + dir * 88, Color.WHITE, 1.5, true)
	draw_line(hand + dir * 6 + side * 13, hand + dir * 6 - side * 13, steel, 5, true)
	draw_line(hand - dir * 16, hand, deep, 6)
	var shoulder := Vector2(6, -113) + up
	_limb(shoulder, (shoulder + hand) * 0.5 + Vector2(-9, 7), hand, 11.0, black)
	draw_circle(hand, 5.5, steel)
	_shape([Vector2(-6, -124) + up, Vector2(19, -122) + up, Vector2(24, -105) + up, Vector2(8, -110) + up], steel)
	draw_line(Vector2(-6, -124) + up, Vector2(19, -122) + up, violet, 2.0, true)

	draw_line(Vector2(2, -118) + up, Vector2(2, -128) + up, skin.darkened(0.2), 9)
	_shape([Vector2(-10, -146) + up, Vector2(8, -148) + up, Vector2(17, -138) + up, Vector2(12, -124) + up, Vector2(5, -120) + up, Vector2(-9, -128) + up], skin)
	draw_line(Vector2(6, -140) + up, Vector2(15, -139) + up, deep, 2.0)
	draw_circle(Vector2(10, -136) + up, 2.5, Color(0.5, 0.85, 1.0))
	draw_polyline(PackedVector2Array([Vector2(10, -119) + up, Vector2(-10, -115) + up, Vector2(-tail - 6, -108 + sway) + up]), violet, 8, true)
	_shape([Vector2(17, -144) + up, Vector2(0, -158) + up, Vector2(-18, -148) + up, Vector2(-34, -120) + up, Vector2(-10, -134) + up, Vector2(-4, -144) + up], hair)
	for lock in [[Vector2(-4, -154), Vector2(-30, -166), Vector2(-14, -146)], [Vector2(6, -154), Vector2(-4, -172), Vector2(-9, -152)], [Vector2(4, -153), Vector2(20, -160), Vector2(15, -146)], [Vector2(6, -149), Vector2(16, -132), Vector2(1, -143)], [Vector2(-14, -144), Vector2(-33, -142), Vector2(-17, -134)]]:
		_shape([lock[0] + up, lock[1] + up, lock[2] + up], hair)

	if state == "parry":
		for i in 8:
			var ray := Vector2.from_angle(i * TAU / 8.0)
			draw_line(Vector2(50, -100) + ray * 12, Vector2(50, -100) + ray * (25.0 + st * 160.0), Color.WHITE, 3)
