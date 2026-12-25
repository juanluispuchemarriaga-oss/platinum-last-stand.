extends Node2D
const Player := preload("res://scripts/player.gd")
var player := Player.new()
var stick_id := -1
var stick := Vector2.ZERO
var origin := Vector2.ZERO
var attack_pos := Vector2.ZERO
var jump_pos := Vector2.ZERO
var back_rect := Rect2(20, 20, 150, 60)

func _ready() -> void:
	var s := get_viewport_rect().size
	attack_pos = Vector2(s.x - 210, s.y - 130)
	jump_pos = Vector2(s.x - 90, s.y - 230)
	origin = Vector2(170, s.y - 150)
	player.floor_y = s.y - 160
	player.position = Vector2(s.x / 2, player.floor_y)
	add_child(player)
	var l := Label.new()
	l.text = "MENÚ            ARENA DE PRÁCTICA"
	l.position = Vector2(55, 35)
	add_child(l)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if not e.pressed:
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
		elif back_rect.has_point(e.position):
			Sfx.play("click")
			get_tree().change_scene_to_file("res://scenes/menu.tscn")
		elif e.position.distance_to(attack_pos) < 75:
			player.attack()
		elif e.position.distance_to(jump_pos) < 65:
			player.jump()
		elif e.position.distance_to(origin) < 180:
			stick_id = e.index
			_drag(e.position)
	elif e is InputEventScreenDrag and e.index == stick_id:
		_drag(e.position)

func _drag(pos: Vector2) -> void:
	stick = (pos - origin).limit_length(80)

func _process(_delta: float) -> void:
	var axis: float = stick.x / 80.0
	player.move = axis if absf(axis) > 0.15 else 0.0
	queue_redraw()

func _draw() -> void:
	var s := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.09, 0.04, 0.17))
	for i in 9:
		var x: float = i * s.x / 8.0 - player.position.x * 0.08
		draw_rect(Rect2(x, 180, 55, player.floor_y - 180), Color(0.15, 0.08, 0.27))
	draw_rect(Rect2(0, player.floor_y, s.x, s.y - player.floor_y), Color(0.02, 0.01, 0.04))
	draw_rect(back_rect, Color(0.3, 0.15, 0.5, 0.6))
	draw_circle(origin, 90, Color(1, 1, 1, 0.08))
	draw_circle(origin + stick, 40, Color(0.7, 0.5, 1.0, 0.5))
	draw_circle(attack_pos, 70, Color(0.6, 0.3, 1.0, 0.45))
	draw_circle(jump_pos, 58, Color(0.5, 0.7, 1.0, 0.35))
	draw_line(attack_pos + Vector2(-25, 25), attack_pos + Vector2(25, -25), Color.WHITE, 7)
	draw_polyline(PackedVector2Array([jump_pos + Vector2(-22, 8), jump_pos + Vector2(0, -20), jump_pos + Vector2(22, 8)]), Color.WHITE, 7)
