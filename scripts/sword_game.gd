extends "res://scripts/platinum_game.gd"
const Weapons := preload("res://scripts/weapons.gd")
const ORBS := {"VIDA": Color(1, 0.3, 0.4), "VELOCIDAD": Color(0.3, 1, 0.6), "PODER": Color(1, 0.6, 0.2), "DEFENSA": Color(0.3, 0.6, 1), "PLATINA": Color(0.9, 0.95, 1)}
var sword := "base"
var sword_pos := Vector2.ZERO
var sword_cd := 0.0
var freeze := 0.0
var stored := {}
var waves: Array = []
var storm := 0
var storm_timer := 0.0
var orbs: Array = []
var orb_timer := 8.0
var buffs := {"VELOCIDAD": 0.0, "PODER": 0.0, "DEFENSA": 0.0}
var orb_hp := 100
var banked := 0
var fx := Node2D.new()

func _ready() -> void:
	super()
	sword = Weapons.data().equipped
	var s := get_viewport_rect().size
	sword_pos = Vector2(s.x - 460, s.y - 340)
	fx.draw.connect(_draw_fx)
	player.add_child(fx)

func _damage(g, amount: int) -> void:
	if freeze > 0.0:
		stored[g] = stored.get(g, 0) + amount
	else:
		g.take(amount)

func _on_hit(damage: int, reach: float) -> void:
	var mult: float = 1.0 if sword == "base" else Weapons.LIST[sword].mult
	if buffs.PODER > 0.0:
		mult *= 1.5
	var amount := int(damage * mult)
	if freeze <= 0.0:
		super(amount, reach)
		return
	for g in ghosts:
		var d: float = g.position.x - player.position.x
		if d * player.facing > -20.0 and absf(d) < reach:
			_damage(g, amount)
			Sfx.play("click")

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and player.hp > 0 and sword != "base" and e.position.distance_to(sword_pos) < 62.0:
		if sword_cd <= 0.0:
			_skill()
		return
	super(e)

func _skill() -> void:
	sword_cd = Weapons.LIST[sword].cd
	if sword == "void":
		waves.append({"x": player.position.x, "dir": player.facing, "left": 450.0, "hit": []})
		Sfx.play("slash").pitch_scale = 0.6
	elif sword == "celestial":
		storm = 6
		storm_timer = 0.0
	else:
		freeze = 5.0
		for g in ghosts:
			g.set_process(false)
		Sfx.play("boom").pitch_scale = 0.5
		Sfx.play("reveal").pitch_scale = 1.6

func _process(delta: float) -> void:
	var held := shots
	if freeze > 0.0:
		shots = []
		spawn_timer = maxf(spawn_timer, 0.5)
	super(delta)
	if freeze > 0.0:
		shots = held
	fx.queue_redraw()
	if platina > banked:
		var d: Dictionary = Weapons.data()
		d.platina += platina - banked
		banked = platina
		Weapons.write(d)
	if player.hp <= 0:
		return
	if buffs.DEFENSA > 0.0 and player.hp < orb_hp:
		player.hp += int((orb_hp - player.hp) / 2.0)
	sword_cd -= delta
	for key in buffs:
		buffs[key] -= delta
	if buffs.VELOCIDAD > 0.0:
		player.position.x += player.vel.x * 0.4 * delta
	if sword == "celestial" and player.ATTACKS.has(player.state):
		player.st += delta * 0.3
	if freeze > 0.0:
		freeze -= delta
		self_modulate = Color(0.6, 0.6, 0.8)
		if freeze <= 0.0:
			_release()
	_update_skills(delta)
	_update_orbs(delta)
	orb_hp = player.hp

func _release() -> void:
	self_modulate = Color(0.7, 0.75, 1.5) if active_time > 0.0 else Color.WHITE
	for g in ghosts:
		g.set_process(true)
	for g in stored:
		if is_instance_valid(g):
			g.take(stored[g])
	stored.clear()
	Sfx.play("boom")

func _update_skills(delta: float) -> void:
	for wave_fx in waves:
		var step := 800.0 * delta
		wave_fx.x += wave_fx.dir * step
		wave_fx.left -= step
		for g in ghosts.duplicate():
			if not g in wave_fx.hit and absf(g.position.x - wave_fx.x) < 45.0:
				wave_fx.hit.append(g)
				_damage(g, 35)
	waves = waves.filter(func(w): return w.left > 0.0)
	storm_timer -= delta
	if storm > 0 and storm_timer <= 0.0:
		storm -= 1
		storm_timer = 0.18
		Sfx.play("spark" if storm > 0 else "boom")
		for g in ghosts.duplicate():
			if absf(g.position.x - player.position.x) < (260.0 if storm > 0 else 370.0):
				_damage(g, 12 if storm > 0 else 45)

func _update_orbs(delta: float) -> void:
	orb_timer -= delta
	if orb_timer <= 0.0:
		orb_timer = randf_range(9.0, 14.0)
		var x := randf_range(150.0, get_viewport_rect().size.x - 150.0)
		orbs.append({"kind": ORBS.keys()[randi() % ORBS.size()], "x": x, "age": 0.0})
	for orb in orbs.duplicate():
		orb.age += delta
		if orb.age > 12.0:
			orbs.erase(orb)
		elif absf(orb.x - player.position.x) < 45.0 and player.position.y > player.floor_y - 90.0:
			orbs.erase(orb)
			Sfx.play("reveal", -10.0).pitch_scale = 1.0 + ORBS.keys().find(orb.kind) * 0.15
			if orb.kind == "VIDA":
				player.hp = mini(100, player.hp + 30)
			elif orb.kind == "PLATINA":
				energy = minf(100.0, energy + 30.0)
			else:
				buffs[orb.kind] = 10.0

func _draw_fx() -> void:
	if player.hp <= 0:
		return
	var state: String = player.state
	if sword != "base" and (state in ["idle", "walk", "brake"] or player.ATTACKS.has(state)):
		var angle := 0.7
		var lean := 0.0
		if player.ATTACKS.has(state):
			var a: Array = player.ATTACKS[state]
			var active: float = a[1]
			if player.st < active:
				angle = lerpf(0.7, a[4], player.st / active)
				lean = -0.12
			else:
				angle = lerpf(a[4], a[5], minf((player.st - active) / 0.09, 1.0))
				lean = 0.18
		var drop: float = sin(player.time * 2.5) * 2.0
		fx.draw_set_transform(Vector2.ZERO, lean * player.facing, Vector2(player.facing, 1))
		Weapons.draw_blade(fx, sword, Vector2(16, -88 + drop), angle, 105.0)
	fx.draw_set_transform(-player.position)
	var y: float = player.floor_y
	for w in waves:
		var start: float = -1.2 if w.dir > 0 else PI - 1.2
		fx.draw_arc(Vector2(w.x - w.dir * 50, y - 75), 75, start, start + 2.4, 20, Color(0.65, 0.3, 1.0), 14)
	if storm > 0:
		for i in 7:
			var x: float = player.position.x + randf_range(-260, 260)
			fx.draw_polyline(PackedVector2Array([Vector2(x, 0), Vector2(x + randf_range(-40, 40), y * 0.5), Vector2(x, y)]), Color(0.5, 0.85, 1.0), 4)
	for orb in orbs:
		var center := Vector2(orb.x, y - 40 + sin(orb.age * 4.0) * 7)
		var color: Color = ORBS[orb.kind]
		fx.draw_circle(center, 24 * minf(1.0, orb.age * 3.0), Color(color, 0.35))
		fx.draw_circle(center, 11, color)
		fx.draw_string(ThemeDB.fallback_font, center + Vector2(-60, -32), orb.kind, HORIZONTAL_ALIGNMENT_CENTER, 120, 16)

func _draw() -> void:
	super()
	if dead_time > 1.2:
		return
	var y := 165
	for key in buffs:
		if buffs[key] > 0.0:
			_text(Vector2(180, y), "%s %d s" % [key, int(ceil(buffs[key]))], 22, ORBS[key])
			y += 28
	if sword == "base":
		return
	var w: Dictionary = Weapons.LIST[sword]
	draw_circle(sword_pos, 55, Color(w.color, 0.6 if sword_cd <= 0.0 else 0.2))
	var label: String = "HABILIDAD" if sword_cd <= 0.0 else "%d s" % int(ceil(sword_cd))
	draw_string(ThemeDB.fallback_font, sword_pos + Vector2(-55, 7), label, HORIZONTAL_ALIGNMENT_CENTER, 110, 18)
