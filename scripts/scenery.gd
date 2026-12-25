extends Node2D
const HeroArt := preload("res://scripts/hero_art.gd")
var game
var time := 0.0

func _ready() -> void:
	game = get_node("../..")
	_dress.call_deferred()

func _dress() -> void:
	var art := HeroArt.new()
	art.hero = game.player
	game.player.add_child(art)
	game.player.move_child(art, 0)
	game.player.self_modulate.a = 0.0

func _process(delta: float) -> void:
	time += delta
	modulate = game.self_modulate
	queue_redraw()

func _spire(x: float, base: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x - w / 2, base - h, w, h), color)
	draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.6, base - h), Vector2(x, base - h - w * 1.6), Vector2(x + w * 0.6, base - h)]), color)
	draw_line(Vector2(x, base - h - w * 1.6), Vector2(x, base - h - w * 2.1), color, 3)

func _draw() -> void:
	var s := get_viewport_rect().size
	var floor_y: float = s.y - 160
	var tint := Color(0.55, 0.3, 1.0)
	for g in game.ghosts:
		if g.kind == "boss":
			tint = g.info.color
	var top := Color(0.012, 0.006, 0.03)
	var low := tint.darkened(0.65)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), Vector2(s.x, floor_y), Vector2(0, floor_y)]), PackedColorArray([top, top, low, low]))
	var moon := Vector2(s.x * 0.66, 190)
	for i in 6:
		draw_circle(moon, 100.0 + i * 22, Color(tint, 0.05))
	draw_circle(moon, 92, tint.lightened(0.7))
	draw_circle(moon + Vector2(-25, -18), 18, tint.lightened(0.5))
	var shift: float = game.player.position.x - s.x / 2
	for layer in 2:
		var color := tint.darkened(0.75 + layer * 0.14)
		var move := shift * (0.04 + layer * 0.08)
		for i in 10:
			var x := i * s.x / 8.0 - move - 40 + layer * 70
			var h := 110.0 + (i * 97 + layer * 53) % 160 - layer * 35
			var w := 46.0 + (i * 31) % 34
			_spire(x, floor_y, w, h, color)
			_spire(x + w * 0.8, floor_y, w * 0.45, h * 0.65, color)
			draw_circle(Vector2(x, floor_y - h + 30), 7, Color(tint.lightened(0.4), 0.35))
			draw_line(Vector2(x, floor_y - h + 30), Vector2(x, floor_y - h + 58), Color(tint.lightened(0.4), 0.3), 9)
		for i in 6:
			var fog := Vector2(fposmod(i * 260.0 + time * (10 + layer * 14), s.x + 300) - 150, floor_y - 15 - layer * 6)
			draw_set_transform(fog, 0.0, Vector2(3.5, 0.6))
			draw_circle(Vector2.ZERO, 45, Color(tint, 0.06))
			draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, floor_y, s.x, s.y - floor_y), Color(0.025, 0.015, 0.045))
	draw_line(Vector2(0, floor_y), Vector2(s.x, floor_y), tint, 3)
	for i in 14:
		var x := fposmod(i * 110.0 - shift * 0.15, s.x + 100) - 50
		draw_line(Vector2(x, floor_y), Vector2(x - 40, s.y), Color(tint, 0.15), 2)
	for i in 35:
		var y := floor_y - fposmod(time * (18 + i % 5 * 9) + i * 71, floor_y)
		draw_circle(Vector2(fposmod(i * 173.0 + sin(time + i) * 25, s.x), y), 1.0 + i % 3, Color(tint.lightened(0.5), 0.5))
