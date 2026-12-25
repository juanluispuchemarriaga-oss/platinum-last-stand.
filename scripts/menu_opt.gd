extends "res://scripts/menu_shop.gd"
const Settings := preload("res://scripts/settings.gd")
const Music := preload("res://scripts/music.gd")

func _ready() -> void:
	super()
	Settings.apply(Settings.data())
	var music := Music.new()
	add_child(music)
	music.play_track("menu")

func _select(option: String) -> void:
	if option == "CONFIGURACIÓN":
		Sfx.play("click")
		get_tree().change_scene_to_file("res://scenes/options.tscn")
	else:
		super(option)
