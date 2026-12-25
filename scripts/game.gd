extends Node2D
const Player := preload("res://scripts/player.gd")
const Ghost := preload("res://scripts/ghost.gd")
var player := Player.new()
var ghosts: Array = []
var queue: Array = []
var shots: Array = []
var wave := 0
var spawn_timer := 1.0
var elapsed := 0.0
var platina := 0
var kills := 0
var combo := 0
var best_combo := 0
var combo_time := 0.0
var last_hp := 100
var dead_time := 0.0
var stick_id := -1
var guard_id := -1
var stick := Vector2.ZERO
var origin := Vector2.ZERO
var buttons := {}
var back_rect := Rect2(20, 20, 130, 60)
var retry_rect := Rect2()
var menu_rect := Rect2()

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
	retry_rect = Rect2(s.x / 2 - 310, s.y - 170, 290, 80)
	menu_rect = Rect2(s.x / 2 + 20, s.y - 170, 290, 80)
	player.floor_y = s.y - 160
	player.position = Vector2(s.x / 2, player.floor_y)
	player.hit.connect(_on_hit)
	add_child(player)
	_next_wave()

func _next_wave() -> void:
	wave += 1
	var kinds := ["basic", "fast", "heavy", "spectral", "advanced"]
	var unlocked := mini(wave, 5)
	queue = []
	for i in 2 + wave:
		queue.append(kinds[randi() % unlocked])
	queue[0] = kinds[unlocked - 1]
	player.hp = mini(100, player.hp + 15)
	last_hp = player.hp

func _spawn() -> void:
	var g := Ghost.new()
	g.setup(queue.pop_front(), wave, player)
	g.position = Vector2(50.0 if randf() < 0.5 else get_viewport_rect().size.x - 50.0, player.floor_y)
	g.died.connect(_on_died)
	g.shoot.connect(_on_shoot)
	ghosts.append(g)
	add_child(g)
	move_child(player, -1)

func _on_died(g) -> void:
	ghosts.erase(g)
	kills += 1
	platina += g.reward

func _on_shoot(from_x: float, dir: float, damage: int) -> void:
	shots.append({"x": from_x, "dir": dir, "damage": damage})

func _on_hit(damage: int, reach: float) -> void:
	for g in ghosts.duplicate():
		var d: float = g.position.x - player.position.x
		if d * player.facing > -20.0 and absf(d) < reach and player.position.y > player.floor_y - 170.0:
			combo += 1
			combo_time = 2.0
			best_combo = maxi(best_combo, combo)
			g.take(damage)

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
		var over := dead_time > 1.2
		if back_rect.has_point(e.position) or (over and menu_rect.has_point(e.position)):
			get_tree().change_scene_to_file("res://scenes/menu.tscn")
			return
		if over:
			if retry_rect.has_point(e.position):
				get_tree().reload_current_scene()
			return
		if player.hp <= 0:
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

func _process(delta: float) -> void:
	queue_redraw()
	if player.hp <= 0:
		dead_time += delta
		for g in ghosts:
			g.set_process(false)
		if dead_time > 1.2:
			player.set_process(false)
		return
	elapsed += delta
	var axis: float = stick.x / 80.0
	player.move = axis if absf(axis) > 0.15 else 0.0
	player.crouch = stick.y > 50.0 and absf(stick.x) < 45.0
	combo_time -= delta
	if combo_time <= 0.0 or player.hp < last_hp:
		combo = 0
	last_hp = player.hp
	spawn_timer -= delta
	if spawn_timer <= 0.0 and not queue.is_empty() and ghosts.size() < 5:
		spawn_timer = 1.2
		_spawn()
	if queue.is_empty() and ghosts.is_empty():
		spawn_timer = 2.0
		_next_wave()
	for shot in shots.duplicate():
		shot.x += shot.dir * 430.0 * delta
		if absf(shot.x - player.position.x) < 30.0 and player.position.y > player.floor_y - 90.0:
			if player.receive(shot.damage, shot.x - shot.dir * 40.0) != "miss":
				shots.erase(shot)
		if shot.x < -50.0 or shot.x > get_viewport_rect().size.x + 50.0:
			shots.erase(shot)

func _text(pos: Vector2, value: String, font_size := 26, color := Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _draw() -> void:
	var s := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.09, 0.04, 0.17))
	for i in 9:
		var x: float = i * s.x / 8.0 - player.position.x * 0.08
		draw_rect(Rect2(x, 180, 55, player.floor_y - 180), Color(0.15, 0.08, 0.27))
	draw_rect(Rect2(0, player.floor_y, s.x, s.y - player.floor_y), Color(0.02, 0.01, 0.04))
	for shot in shots:
		draw_circle(Vector2(shot.x, player.floor_y - 75), 14, Color(1.0, 0.8, 0.3))
	if dead_time > 1.2:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, 0.8))
		var x: float = s.x / 2 - 220
		_text(Vector2(x, 130), "HAS CAÍDO", 70, Color(0.75, 0.55, 1.0))
		_text(Vector2(x, 210), "Oleada: %d" % wave, 34)
		_text(Vector2(x, 260), "Tiempo: %d s" % int(elapsed), 34)
		_text(Vector2(x, 310), "Enemigos derrotados: %d" % kills, 34)
		_text(Vector2(x, 360), "Combo máximo: %d" % best_combo, 34)
		_text(Vector2(x, 410), "Platina obtenida: %d" % platina, 34)
		for r in [retry_rect, menu_rect]:
			draw_rect(r, Color(0.45, 0.22, 0.75))
		_text(retry_rect.position + Vector2(50, 52), "REINTENTAR", 32)
		_text(menu_rect.position + Vector2(95, 52), "MENÚ", 32)
		return
	draw_rect(back_rect, Color(0.3, 0.15, 0.5, 0.6))
	_text(Vector2(45, 60), "MENÚ")
	draw_rect(Rect2(180, 30, 300, 22), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(180, 30, maxi(player.hp, 0) * 3.0, 22), Color(0.6, 0.3, 1.0))
	_text(Vector2(180, 85), "Platina: %d" % platina, 24)
	_text(Vector2(s.x - 330, 50), "Oleada %d   %d s" % [wave, int(elapsed)])
	_text(Vector2(s.x - 330, 85), "Enemigos: %d" % (ghosts.size() + queue.size()), 24)
	if combo > 1:
		_text(Vector2(s.x - 230, 150), "Combo x%d" % combo, 36, Color(0.75, 0.6, 1.0))
	if player.counter_window > 0.0:
		_text(Vector2(s.x / 2 - 130, 140), "¡CONTRAATACA!", 40, Color(0.6, 0.85, 1.0))
	draw_circle(origin, 90, Color(1, 1, 1, 0.08))
	draw_circle(origin + stick, 40, Color(0.7, 0.5, 1.0, 0.5))
	for id in buttons:
		var center: Vector2 = buttons[id]
		draw_circle(center, 58, Color(0.55, 0.3, 0.95, 0.4))
		draw_string(ThemeDB.fallback_font, center + Vector2(-58, 7), id, HORIZONTAL_ALIGNMENT_CENTER, 116, 20)
