extends "res://scripts/ghost.gd"
const BOSSES := [
	{"name": "VORAK, SEÑOR DE LAS SOMBRAS", "hp": 500, "dmg": 14, "reward": 150, "color": Color(0.7, 0.35, 1.0), "big": 1.6, "moves": ["blink", "melee", "shots"]},
	{"name": "NYXARA, REINA DEL HIELO", "hp": 650, "dmg": 15, "reward": 250, "color": Color(0.5, 0.9, 1.0), "big": 1.5, "moves": ["shots", "spikes", "shots", "melee"]},
	{"name": "GRAVEN, GIGANTE DEL ABISMO", "hp": 900, "dmg": 22, "reward": 350, "color": Color(1.0, 0.5, 0.1), "big": 2.2, "moves": ["melee", "quake", "shots", "spikes"]},
	{"name": "EREBUS, SEGADOR DEL VACÍO", "hp": 850, "dmg": 18, "reward": 500, "color": Color(0.2, 0.9, 0.5), "big": 1.7, "moves": ["portals", "melee", "spikes", "blink"]},
	{"name": "AZRAEL, REY DE LA DESTRUCCIÓN", "hp": 1400, "dmg": 20, "reward": 900, "color": Color(1.0, 0.1, 0.2), "big": 1.9, "moves": ["combo", "blink", "portals", "combo"]}
]
var info := {}
var index := 0
var intro := 2.5
var hazards: Array = []
var move_name := "melee"
var turn := 0
var strikes := 0
var phase2 := false

func setup(_k: String, number: int, player_ref) -> void:
	index = number % BOSSES.size()
	info = BOSSES[index]
	kind = "boss"
	target = player_ref
	max_hp = info.hp
	hp = max_hp
	damage = info.dmg
	reward = info.reward
	Sfx.play("boom")

func take(amount: int) -> void:
	if hp <= 0 or intro > 0.0:
		return
	if index == 4 and state == "wait" and randf() < 0.3:
		move_name = "melee"
		_set_state("warn")
		t = 0.3
		Sfx.play("slash")
		return
	var open := state == "recover" or state == "stun"
	hp -= amount if open else maxi(1, int(amount * 0.25))
	flash = 0.12
	Sfx.play("click")
	if index == 4 and not phase2 and hp < max_hp / 2:
		phase2 = true
		Sfx.play("boom")
		_wave()
	if hp <= 0:
		died.emit(self)
		queue_free()

func _hurt(from_x: float) -> String:
	if absf(from_x - target.position.x) < 1.0:
		from_x = target.position.x + target.facing * 10.0
	return target.receive(damage, from_x)

func _add(type: String, x: float, w: float, delay: float, vx := 0.0) -> void:
	hazards.append({"type": type, "x": x, "w": w, "delay": delay, "vx": vx, "hit": false})

func _wave() -> void:
	for dir in [-1.0, 1.0]:
		_add("wave", position.x, 0.0, 0.0, dir * 450.0)

func _start_move() -> void:
	turn += 1
	strikes = 0
	var moves: Array = info.moves
	move_name = "special" if turn % 4 == 0 else moves[turn % moves.size()]
	if move_name == "blink":
		position.x = clampf(target.position.x - target.facing * 130.0, 60.0, get_viewport_rect().size.x - 60.0)
		Sfx.play("spark")
	_set_state("warn")

func _act() -> void:
	var width := get_viewport_rect().size.x
	var px: float = target.position.x
	var side: float = signf(px - position.x)
	_set_state("strike")
	Sfx.play("slash")
	match move_name:
		"melee", "blink", "combo":
			if absf(px - position.x) < 180.0 and _hurt(position.x) == "parry":
				_set_state("stun")
		"shots":
			for i in 3:
				_add("shot", position.x, 0.0, i * 0.45, side * 480.0)
		"spikes":
			_add("zone", px, 55.0, 0.7)
			for i in 6:
				_add("zone", randf_range(60.0, width - 60.0), 45.0, 0.8 + i * 0.12)
		"portals":
			for i in 4:
				_add("zone", clampf(px + randf_range(-120, 120), 60.0, width - 60.0), 55.0, 0.6 + i * 0.4)
		"quake":
			_wave()
		"special":
			if index == 2:
				for i in 3:
					for dir in [-1.0, 1.0]:
						_add("wave", position.x, 0.0, i * 0.8, dir * 500.0)
			else:
				var safe := randi_range(1, 6)
				var count := 3 if index == 4 else 2
				for round_n in count:
					for i in 8:
						if i != safe:
							_add("zone", (i + 0.5) * width / 8.0, width / 17.0, 1.0 + round_n * 1.2)
					safe = clampi(safe + (2 if safe < 4 else -2), 0, 7)

func _process(delta: float) -> void:
	t += delta
	age += delta
	flash -= delta
	intro -= delta
	if intro <= 0.0:
		_think(delta)
		_update_hazards(delta)
	queue_redraw()

func _think(delta: float) -> void:
	var haste := 1.4 if phase2 else 1.0
	var d: float = target.position.x - position.x
	if state == "wait":
		if absf(d) > 140.0:
			position.x += signf(d) * 90.0 * haste * delta
		if t > 1.0 / haste:
			_start_move()
	elif state == "warn":
		var need := 1.2 if move_name == "special" else 0.65
		if t > need / haste:
			_act()
	elif state == "strike":
		if move_name == "combo" and strikes < 2 and t > 0.3:
			strikes += 1
			_act()
		elif hazards.is_empty() and t > 0.35:
			_set_state("recover")
	elif (state == "recover" and t > 1.6) or (state == "stun" and t > 2.0):
		_set_state("wait")

func _update_hazards(delta: float) -> void:
	var px: float = target.position.x
	var height: float = target.floor_y - target.position.y
	for h in hazards.duplicate():
		if h.delay > 0.0:
			h.delay -= delta
			continue
		if h.type == "zone":
			if not h.hit and absf(px - h.x) < h.w:
				_hurt(px)
			h.hit = true
			h.delay -= delta
			if h.delay < -0.25:
				hazards.erase(h)
		else:
			h.x += h.vx * delta
			var low: float = 40.0 if h.type == "wave" else 90.0
			if absf(px - h.x) < 28.0 and height < low and _hurt(px - signf(h.vx) * 40.0) != "miss":
				hazards.erase(h)
			elif h.x < -50.0 or h.x > get_viewport_rect().size.x + 50.0:
				hazards.erase(h)

func _draw() -> void:
	var s := get_viewport_rect().size
	var y: float = target.floor_y
	var color: Color = info.color
	var big: float = info.big
	var side: float = signf(target.position.x - position.x)
	draw_set_transform(-position)
	draw_rect(Rect2(Vector2.ZERO, s), Color(color, 0.09))
	for h in hazards:
		if h.type == "zone":
			if h.delay > 0.0:
				draw_rect(Rect2(h.x - h.w, y - 8, h.w * 2, 8), Color(color, 0.9))
				draw_line(Vector2(h.x, y - 8), Vector2(h.x, y - 60), Color(color, 0.4), 3)
			else:
				draw_rect(Rect2(h.x - h.w, 0, h.w * 2, y), Color(color, 0.55))
		elif h.delay <= 0.0:
			var tall: float = 40.0 if h.type == "wave" else 24.0
			var mid: float = y - (20.0 if h.type == "wave" else 70.0)
			draw_colored_polygon(PackedVector2Array([Vector2(h.x - 20, mid), Vector2(h.x, mid - tall), Vector2(h.x + 20, mid), Vector2(h.x, mid + 14)]), color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(big, big))
	var body := Color(0.02, 0.01, 0.03) if flash <= 0.0 else color.lightened(0.5)
	if index == 0 and state == "warn":
		for off in [-110.0, 110.0]:
			draw_rect(Rect2(off - 22, -105, 44, 105), Color(0.02, 0.01, 0.03, 0.6))
	draw_colored_polygon(PackedVector2Array([Vector2(-38, 0), Vector2(-30, -100), Vector2(-48, -118), Vector2(-14, -112), Vector2(0, -135), Vector2(14, -112), Vector2(48, -118), Vector2(30, -100), Vector2(38, 0), Vector2(0, -25)]), body)
	draw_circle(Vector2(0, -130), 17, body)
	for x in [-7, 7]:
		draw_circle(Vector2(x + side * 3, -132), 3.0, color)
	if index == 1:
		draw_polyline(PackedVector2Array([Vector2(-30, -95), Vector2(-20, -145), Vector2(0, -155), Vector2(20, -145), Vector2(30, -95)]), Color(0.9, 0.97, 1.0), 9)
	elif index == 2:
		draw_polyline(PackedVector2Array([Vector2(-6, -115), Vector2(8, -80), Vector2(-7, -55), Vector2(4, -28)]), color, 6)
	elif index == 3:
		draw_colored_polygon(PackedVector2Array([Vector2(-26, -122), Vector2(0, -168), Vector2(26, -122), Vector2(0, -150)]), body)
		draw_arc(Vector2(side * 30, -150), 55, PI, PI * 1.8, 20, color, 6)
	else:
		for x in [-1, 1]:
			draw_line(Vector2(x * 8, -142), Vector2(x * 30, -172), color, 5)
	var arm := Vector2(side * 55, -55)
	if state == "warn":
		arm = Vector2(-side * 45, -170)
	elif state == "strike":
		arm = Vector2(side * 85, -70)
	draw_line(Vector2(0, -95), arm, body, 13)
	draw_line(arm, arm + Vector2(side * 45, -35 if state == "warn" else 25), color, 5)
	draw_set_transform(-position)
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(s.x / 2 - 250, 180, 500, 14), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(s.x / 2 - 250, 180, 500.0 * maxi(hp, 0) / max_hp, 14), color)
	draw_string(font, Vector2(s.x / 2 - 300, 170), info.name, HORIZONTAL_ALIGNMENT_CENTER, 600, 22)
	if intro > 0.0:
		draw_string(font, Vector2(0, s.y * 0.45), info.name, HORIZONTAL_ALIGNMENT_CENTER, s.x, 48, color)
	elif state == "warn":
		draw_string(font, Vector2(position.x - 10, y - 185 * big), "!!" if move_name == "special" else "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 50, Color(1, 0.3, 0.3))
	elif state == "recover" or state == "stun":
		draw_string(font, Vector2(position.x - 80, y - 185 * big), "¡VULNERABLE!", HORIZONTAL_ALIGNMENT_CENTER, 160, 24, Color.WHITE)
