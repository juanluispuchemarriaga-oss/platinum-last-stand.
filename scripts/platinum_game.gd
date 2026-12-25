extends "res://scripts/game.gd"
const Aura := preload("res://scripts/aura.gd")
var aura := Aura.new()
var energy := 0.0
var active_time := 0.0
var blast_cd := 0.0
var seen_hp := 100
var plat_pos := Vector2.ZERO

func _ready() -> void:
	super()
	var s := get_viewport_rect().size
	plat_pos = Vector2(s.x - 310, s.y - 365)
	aura.hero = player
	player.add_child(aura)

func _on_hit(damage: int, reach: float) -> void:
	var before := combo
	if active_time > 0.0:
		super(int(damage * 1.8), reach * 1.3)
	else:
		super(damage, reach)
		energy = minf(100.0, energy + (combo - before) * damage * 0.6)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and player.hp > 0 and e.position.distance_to(plat_pos) < 65.0:
		if active_time > 0.0 and blast_cd <= 0.0:
			blast_cd = 8.0
			aura.burst(player.global_position + Vector2(0, -80), 60, 700.0)
			Sfx.play("boom")
			for g in ghosts.duplicate():
				if absf(g.position.x - player.position.x) < 320.0:
					g.take(40)
		elif active_time <= 0.0 and energy >= 100.0:
			active_time = 60.0
			energy = 0.0
			blast_cd = 0.0
			self_modulate = Color(0.7, 0.75, 1.5)
			aura.start()
		return
	super(e)

func _end() -> void:
	active_time = 0.0
	self_modulate = Color.WHITE
	aura.stop()

func _process(delta: float) -> void:
	super(delta)
	if active_time <= 0.0 and player.hp < seen_hp:
		energy = minf(100.0, energy + (seen_hp - player.hp) * 1.2)
	seen_hp = player.hp
	blast_cd -= delta
	if active_time > 0.0:
		active_time -= delta
		if active_time <= 0.0 or player.hp <= 0:
			_end()

func _draw() -> void:
	super()
	if dead_time > 1.2:
		return
	var fill: float = active_time / 60.0 if active_time > 0.0 else energy / 100.0
	draw_rect(Rect2(180, 96, 300, 12), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(180, 96, 300 * fill, 12), Color(0.75, 0.9, 1.0))
	var label := "%d%%" % int(energy)
	var color := Color(0.4, 0.3, 0.6, 0.4)
	if active_time > 0.0:
		_text(Vector2(180, 135), "BATALLAS DE PLATINA  %d s" % int(ceil(active_time)), 24, Color(0.8, 0.9, 1.0))
		label = "DESCARGA" if blast_cd <= 0.0 else "%d s" % int(ceil(blast_cd))
		color = Color(0.5, 0.7, 1.0, 0.6)
	elif energy >= 100.0:
		label = "PLATINA"
		color = Color(0.85, 0.9, 1.0, 0.75)
	draw_circle(plat_pos, 58, color)
	draw_string(ThemeDB.fallback_font, plat_pos + Vector2(-58, 7), label, HORIZONTAL_ALIGNMENT_CENTER, 116, 20, Color.BLACK if label == "PLATINA" else Color.WHITE)
