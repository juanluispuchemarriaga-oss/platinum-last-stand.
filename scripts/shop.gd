extends Control
const Weapons := preload("res://scripts/weapons.gd")
var cards := {}
var flash := 0.0
var left := 0.0

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	left = get_viewport_rect().size.x / 2 - 570
	var i := 0
	for id in Weapons.LIST:
		cards[id] = _button(Vector2(left + i * 390 + 30, 520), Vector2(300, 70), _buy.bind(id))
		i += 1
	_button(Vector2(left, 620), Vector2(300, 65), _equip.bind("base")).text = "ESPADA INICIAL"
	_button(Vector2(left + 840, 620), Vector2(300, 65), _back).text = "VOLVER"
	_refresh()

func _button(pos: Vector2, dim: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.position = pos
	b.size = dim
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(action)
	add_child(b)
	return b

func _refresh() -> void:
	var d: Dictionary = Weapons.data()
	for id in cards:
		var text := "COMPRAR  %d" % Weapons.LIST[id].price
		if id in d.owned:
			text = "EQUIPADA" if d.equipped == id else "EQUIPAR"
		cards[id].text = text
	queue_redraw()

func _buy(id: String) -> void:
	var d: Dictionary = Weapons.data()
	var price: int = Weapons.LIST[id].price
	if id in d.owned:
		_equip(id)
		return
	if d.platina < price:
		Sfx.play("boom", -18.0)
		return
	d.platina -= price
	d.owned.append(id)
	d.equipped = id
	Weapons.write(d)
	flash = 1.0
	Sfx.play("reveal")
	Sfx.play("slash")
	_refresh()

func _equip(id: String) -> void:
	var d: Dictionary = Weapons.data()
	d.equipped = id
	Weapons.write(d)
	Sfx.play("click")
	_refresh()

func _back() -> void:
	Sfx.play("click")
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _process(delta: float) -> void:
	if flash > 0.0:
		flash -= delta
		queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.04, 0.02, 0.09))
	draw_string(font, Vector2(left, 80), "ARSENAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 50)
	draw_string(font, Vector2(left + 840, 80), "Platina: %d" % Weapons.data().platina, HORIZONTAL_ALIGNMENT_RIGHT, 300, 34)
	var i := 0
	for id in Weapons.LIST:
		var w: Dictionary = Weapons.LIST[id]
		var x: float = left + i * 390
		draw_rect(Rect2(x, 110, 360, 495), Color(w.color, 0.12))
		draw_rect(Rect2(x, 110, 360, 495), w.color, false, 3.0)
		draw_string(font, Vector2(x, 150), "%s  [%s]" % [w.name, w.rank], HORIZONTAL_ALIGNMENT_CENTER, 360, 28)
		Weapons.draw_blade(self, id, Vector2(x + 110, 360), -0.9, 210.0)
		draw_string(font, Vector2(x, 420), w.skill, HORIZONTAL_ALIGNMENT_CENTER, 360, 26, w.color)
		draw_multiline_string(font, Vector2(x + 25, 455), w.desc, HORIZONTAL_ALIGNMENT_CENTER, 310, 20)
		i += 1
	if flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(1, 1, 1, flash * 0.35))
