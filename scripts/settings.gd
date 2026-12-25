extends RefCounted
const PATH := "user://settings.cfg"
const DEFAULTS := {"music": 0.7, "sfx": 0.8, "size": 1.0, "alpha": 0.45, "particles": 1.0, "eco": false, "layout": {}}

static func data() -> Dictionary:
	var c := ConfigFile.new()
	c.load(PATH)
	var d := {}
	for key in DEFAULTS:
		d[key] = c.get_value("s", key, DEFAULTS[key])
	d.layout = d.layout.duplicate()
	return d

static func write(d: Dictionary) -> void:
	var c := ConfigFile.new()
	for key in d:
		c.set_value("s", key, d[key])
	c.save(PATH)

static func apply(d: Dictionary) -> void:
	_volume("Musica", d.music)
	_volume("Fx", d.sfx)
	Engine.max_fps = 30 if d.eco else 60

static func _volume(bus: String, v: float) -> void:
	var idx := AudioServer.get_bus_index(bus)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.001)))
	AudioServer.set_bus_mute(idx, v <= 0.01)

static func layout(s: Vector2, d: Dictionary) -> Dictionary:
	var spots := {
		"JOY": Vector2(170, s.y - 150), "ATQ": Vector2(s.x - 190, s.y - 115),
		"SALTO": Vector2(s.x - 65, s.y - 220), "FUERTE": Vector2(s.x - 280, s.y - 240),
		"DASH": Vector2(s.x - 340, s.y - 85), "TP": Vector2(s.x - 150, s.y - 320),
		"GUARDIA": Vector2(s.x - 460, s.y - 200), "PLATINA": Vector2(s.x - 310, s.y - 365),
		"ESPADA": Vector2(s.x - 460, s.y - 340)
	}
	for id in d.layout:
		spots[id] = d.layout[id]
	return spots
