extends "res://scripts/sword_game.gd"
const Boss := preload("res://scripts/boss.gd")
const BOSS_EVERY := 3
var bosses_beaten := 0

func _next_wave() -> void:
	super()
	if wave % BOSS_EVERY != 0:
		return
	queue = []
	var boss := Boss.new()
	boss.setup("boss", int(float(wave) / BOSS_EVERY) - 1, player)
	boss.position = Vector2(get_viewport_rect().size.x - 180.0, player.floor_y)
	boss.died.connect(_on_died)
	ghosts.append(boss)
	add_child(boss)
	move_child(player, -1)

func _on_died(g) -> void:
	super(g)
	if g.kind == "boss":
		bosses_beaten += 1

func _draw() -> void:
	super()
	if dead_time > 1.2:
		var s := get_viewport_rect().size
		_text(Vector2(s.x / 2 - 220, 460), "Jefes vencidos: %d" % bosses_beaten, 34)
