extends Node2D
const Player := preload("res://scripts/player.gd")
const Dummy := preload("res://scripts/dummy.gd")
var player := Player.new()
var dummy := Dummy.new()
var stick_id := -1
var guard_id := -1
var stick := Vector2.ZERO
var origin := Vector2.ZERO
var buttons := {}
var back_rect := Rect2(20, 20, 150, 60)

func _ready() -> void:
	var s := get_viewport_rect().size
	origin = Vector2(170, s.y - 150)
	buttons = {
		"ATQ": Vector2(s.x - 190, s.y - 115),
		"SALTO": Vector2(s.x - 65, s.y - 220),
		"FUERTE": Vector2(s.x - 280, s.y - 240),
		"DASH": Vector2(s.x - 340, s.y - 85),
		"TP": Vector2(s.x - 150, s.y - 320),
		"GUARDIA": Vector2(s.x - 460, s.y - 200)
	}
	player.floor_y = s.y - 160
	player.position = Vector2(s.x * 0.35, player.floor_y)
	dummy.position = Vector2(s.x * 0.7, player.floor_y)
	dummy.target = player
	player.hit.connect(_on_hit)
	add_child(dummy)
	add_child(player)

func _on_hit(damage: int, reach: float) -> void:
	var d: float = dummy.position.x - player.position.x
	if d * player.facing > -20.0 and absf(d) < reach and player.position.y > player.floor_y - 170.0:
		dummy.take(damage)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if not e.pressed:
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
			if e.index == guard_id:
				guard_id = -1
				player.guard = false
			return
		if back_rect.has_point(e.position):
			get_tree().change_scene_to_file("res://scenes/menu.tscn")
			return
		for id in buttons:
			var center: Vector2 = buttons[id]
			if e.position.distance_to(center) < 65.0:
				_press(id, e.index)
				return
		if e.position.distance_to(origin) < 190.0:
			stick_id = e.index
			_drag(e.position)
	elif e is InputEventScreenDrag and e.index == stick_id:
		_drag(e.position)

func _press(id: String, finger: int) -> void:
	match id:
		"ATQ": player.attack()
		"SALTO": player.jump()
		"FUERTE": player.heavy()
		"DASH": player.dash()
		"TP": player.teleport()
		"GUARDIA":
			guard_id = finger
			player.guard = true

func _drag(pos: Vector2) -> void:
	stick = (pos - origin).limit_length(80)

func _process(_delta: float) -> void:
	var axis: float = stick.x / 80.0
	player.move = axis if absf(axis) > 0.15 else 0.0
	player.crouch = stick.y > 50.0 and absf(stick.x) < 45.0
	queue_redraw()

func _draw() -> void:
	var s := get_viewport_rect().size
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.09, 0.04, 0.17))
	for i in 9:
		var x: float = i * s.x / 8.0 - player.position.x * 0.08
		draw_rect(Rect2(x, 180, 55, player.floor_y - 180), Color(0.15, 0.08, 0.27))
	draw_rect(Rect2(0, player.floor_y, s.x, s.y - player.floor_y), Color(0.02, 0.01, 0.04))
	draw_rect(back_rect, Color(0.3, 0.15, 0.5, 0.6))
	draw_string(font, Vector2(55, 60), "MENÚ", HORIZONTAL_ALIGNMENT_LEFT, -1, 26)
	draw_rect(Rect2(200, 35, 300, 22), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(200, 35, player.hp * 3.0, 22), Color(0.6, 0.3, 1.0))
	if player.counter_window > 0.0:
		draw_string(font, Vector2(s.x / 2 - 130, 130), "¡CONTRAATACA!", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(0.6, 0.85, 1.0))
	draw_circle(origin, 90, Color(1, 1, 1, 0.08))
	draw_circle(origin + stick, 40, Color(0.7, 0.5, 1.0, 0.5))
	for id in buttons:
		var center: Vector2 = buttons[id]
		draw_circle(center, 58, Color(0.55, 0.3, 0.95, 0.4))
		draw_string(font, center + Vector2(-58, 7), id, HORIZONTAL_ALIGNMENT_CENTER, 116, 20)
