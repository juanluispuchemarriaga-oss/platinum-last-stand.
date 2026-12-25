extends "res://scripts/menu_opt.gd"
const HeroArt := preload("res://scripts/hero_art.gd")

func _ready() -> void:
	super()
	for child in get_children():
		if child.has_method("jump"):
			var art := HeroArt.new()
			art.hero = child
			child.add_child(art)
			child.self_modulate.a = 0.0
