extends "res://scripts/boss_game.gd"
const Settings := preload("res://scripts/settings.gd")
const Music := preload("res://scripts/music.gd")
var opts: Dictionary
var spots: Dictionary
var music := Music.new()

func _ready() -> void:
	super()
	opts = Settings.data()
	Settings.apply(opts)
	spots = Settings.layout(get_viewport_rect().size, opts)
	origin = spots.JOY
	for id in buttons:
		buttons[id] = spots[id]
	plat_pos = spots.PLATINA
	sword_pos = spots.ESPADA
	add_child(music)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and dead_time <= 0.0:
		var best := ""
		var near: float = 62.0 * opts.size
		for id in spots:
			if id != "JOY" and e.position.distance_to(spots[id]) < near:
				near = e.position.distance_to(spots[id])
				best = id
		if best != "":
			var fixed: InputEventScreenTouch = e.duplicate()
			fixed.position = spots[best]
			super(fixed)
			return
	super(e)

func _process(delta: float) -> void:
	super(delta)
	var limit := int(90 * opts.particles)
	if aura.bits.size() > limit:
		aura.bits.resize(limit)
	var track := "survival"
	for g in ghosts:
		if g.kind == "boss":
			track = "boss"
	if active_time > 0.0:
		track = "platinum"
	music.play_track(track)

func _circle(id: String, label: String, color: Color) -> void:
	var center: Vector2 = spots[id]
	draw_circle(center, 58.0 * opts.size, Color(color, opts.alpha))
	draw_string(ThemeDB.fallback_font, center + Vector2(-58, 7), label, HORIZONTAL_ALIGNMENT_CENTER, 116, 19)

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
		_text(Vector2(x, 110), "HAS CAÍDO", 70, Color(0.75, 0.55, 1.0))
		var lines := ["Oleada: %d" % wave, "Tiempo: %d s" % int(elapsed), "Enemigos derrotados: %d" % kills, "Jefes vencidos: %d" % bosses_beaten, "Combo máximo: %d" % best_combo, "Platina obtenida: %d" % platina]
		for i in lines.size():
			_text(Vector2(x, 190 + i * 48), lines[i], 32)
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
	var fill: float = active_time / 60.0 if active_time > 0.0 else energy / 100.0
	draw_rect(Rect2(180, 96, 300, 12), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(180, 96, 300 * fill, 12), Color(0.75, 0.9, 1.0))
	_text(Vector2(s.x - 330, 50), "Oleada %d   %d s" % [wave, int(elapsed)])
	_text(Vector2(s.x - 330, 85), "Enemigos: %d" % (ghosts.size() + queue.size()), 24)
	if combo > 1:
		_text(Vector2(s.x - 230, 135), "Combo x%d" % combo, 36, Color(0.75, 0.6, 1.0))
	if player.counter_window > 0.0:
		_text(Vector2(s.x / 2 - 130, 140), "¡CONTRAATACA!", 40, Color(0.6, 0.85, 1.0))
	var y := 165
	for key in buffs:
		if buffs[key] > 0.0:
			_text(Vector2(180, y), "%s %d s" % [key, int(ceil(buffs[key]))], 22, ORBS[key])
			y += 28
	draw_circle(origin, 90.0 * opts.size, Color(1, 1, 1, opts.alpha * 0.2))
	draw_circle(origin + stick, 40.0 * opts.size, Color(0.7, 0.5, 1.0, opts.alpha))
	for id in buttons:
		_circle(id, id, Color(0.55, 0.3, 0.95))
	var label := "%d%%" % int(energy)
	if active_time > 0.0:
		label = "DESCARGA" if blast_cd <= 0.0 else "%d s" % int(ceil(blast_cd))
	elif energy >= 100.0:
		label = "PLATINA"
	_circle("PLATINA", label, Color(0.5, 0.7, 1.0))
	if sword != "base":
		_circle("ESPADA", "HABILIDAD" if sword_cd <= 0.0 else "%d s" % int(ceil(sword_cd)), Weapons.LIST[sword].color)
