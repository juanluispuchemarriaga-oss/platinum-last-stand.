extends Node2D
const SPEED := 420.0
const JUMP := -780.0
const GRAVITY := 2100.0
var vel := Vector2.ZERO
var floor_y := 560.0
var move := 0.0
var facing := 1.0
var attack_time := 0.0
var time := 0.0

func jump() -> void:
	if position.y >= floor_y:
		vel.y = JUMP
		Sfx.play("jump")

func attack() -> void:
	if attack_time <= 0.0:
		attack_time = 0.32
		Sfx.play("slash")

func _process(delta: float) -> void:
	time += delta
	attack_time -= delta
	vel.x = move_toward(vel.x, move * SPEED, 2600.0 * delta)
	vel.y += GRAVITY * delta
	position += vel * delta
	position.x = clampf(position.x, 40.0, get_viewport_rect().size.x - 40.0)
	if position.y >= floor_y:
		position.y = floor_y
		vel.y = 0.0
	if move != 0.0:
		facing = signf(move)
	queue_redraw()

func _draw() -> void:
	var run: float = absf(vel.x) / SPEED
	var air: bool = vel.y != 0.0
	var bob: float = sin(time * 2.5) * 2.0
	var step: float = sin(time * 14.0) * 24.0 * run
	if air:
		step = 18.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	var black := Color(0.02, 0.01, 0.04)
	var violet := Color(0.55, 0.25, 0.95)
	draw_line(Vector2(0, -55), Vector2(step, 0), black, 13)
	draw_line(Vector2(0, -55), Vector2(-step, -20 if air else 0), black, 13)
	var tail: float = 25.0 + run * 40.0 + sin(time * 5) * 5
	draw_colored_polygon(PackedVector2Array([Vector2(-17, -118 + bob), Vector2(17, -118 + bob), Vector2(14, -55), Vector2(-tail, -18), Vector2(-20, -60)]), black)
	draw_polyline(PackedVector2Array([Vector2(8, -116 + bob), Vector2(-12, -112 + bob), Vector2(-tail - 20, -100 + bob)]), violet, 7)
	draw_circle(Vector2(2, -135 + bob), 15, Color(0.86, 0.74, 0.7))
	draw_colored_polygon(PackedVector2Array([Vector2(17, -144 + bob), Vector2(0, -158 + bob), Vector2(-18, -148 + bob), Vector2(-34, -120 + bob), Vector2(-10, -134 + bob), Vector2(-4, -144 + bob)]), Color(0.87, 0.9, 1.0))
	draw_circle(Vector2(10, -136 + bob), 2.5, Color(0.5, 0.85, 1.0))
	var angle := 0.7
	if attack_time > 0.0:
		var k: float = 1.0 - attack_time / 0.32
		if k < 0.25:
			angle = lerpf(0.7, -2.2, k / 0.25)
		else:
			angle = lerpf(-2.2, 1.0, minf((k - 0.25) / 0.35, 1.0))
			if k < 0.75:
				draw_arc(Vector2(8, -95), 105, -2.0, angle, 24, Color(0.75, 0.6, 1.0, 0.8), 16)
	var hand := Vector2(16, -88 + bob)
	draw_line(hand, hand + Vector2.from_angle(angle) * 95, Color(0.85, 0.9, 1.0), 6)
