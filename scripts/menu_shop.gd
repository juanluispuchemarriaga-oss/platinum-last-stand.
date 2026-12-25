extends "res://scripts/menu.gd"

func _select(option: String) -> void:
	if option == "TIENDA":
		Sfx.play("click")
		get_tree().change_scene_to_file("res://scenes/shop.tscn")
	else:
		super(option)
