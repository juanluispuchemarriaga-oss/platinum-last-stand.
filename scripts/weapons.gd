extends RefCounted
const PATH := "user://save.cfg"
const LIST := {
	"void": {"name": "VOID BLADE", "rank": "C", "price": 5000, "mult": 1.25, "cd": 5.0, "color": Color(0.6, 0.25, 1.0), "skill": "VOID SLASH", "desc": "Corte violeta que atraviesa enemigos."},
	"celestial": {"name": "CELESTIAL EDGE", "rank": "S", "price": 25000, "mult": 1.6, "cd": 10.0, "color": Color(0.25, 0.7, 1.0), "skill": "CELESTIAL STORM", "desc": "Ataques veloces y tormenta con descarga final."},
	"oblivion": {"name": "PLATINUM OBLIVION", "rank": "SSS", "price": 100000, "mult": 2.2, "cd": 20.0, "color": Color(1.0, 0.92, 0.65), "skill": "TEMPORAL BREAK", "desc": "Detiene el tiempo durante 5 segundos."}
}

static func data() -> Dictionary:
	var c := ConfigFile.new()
	c.load(PATH)
	return {"platina": c.get_value("p", "platina", 0), "owned": c.get_value("p", "owned", []), "equipped": c.get_value("p", "equipped", "base")}

static func write(d: Dictionary) -> void:
	var c := ConfigFile.new()
	for key in d:
		c.set_value("p", key, d[key])
	c.save(PATH)

static func draw_blade(canvas: CanvasItem, id: String, base: Vector2, angle: float, length: float) -> void:
	var shapes := {
		"void": [Vector2(0, -0.05), Vector2(0.6, -0.06), Vector2(0.7, -0.13), Vector2(0.76, -0.05), Vector2(1, 0), Vector2(0.5, 0.07), Vector2(0, 0.05)],
		"celestial": [Vector2(0, -0.08), Vector2(0.8, -0.08), Vector2(1, 0), Vector2(0.8, 0.08), Vector2(0, 0.08)],
		"oblivion": [Vector2(0, -0.04), Vector2(0.18, -0.13), Vector2(0.3, -0.04), Vector2(0.85, -0.05), Vector2(1, 0), Vector2(0.85, 0.05), Vector2(0.3, 0.04), Vector2(0.18, 0.13), Vector2(0, 0.04)]
	}
	var points := PackedVector2Array()
	for p in shapes[id]:
		points.append(base + (p * length).rotated(angle))
	var color: Color = LIST[id].color
	canvas.draw_line(base, base + Vector2.from_angle(angle) * length, Color(color, 0.35), length * 0.2)
	canvas.draw_colored_polygon(points, color.lightened(0.5))
	canvas.draw_line(base, base - Vector2.from_angle(angle) * length * 0.18, color.darkened(0.6), 7)
