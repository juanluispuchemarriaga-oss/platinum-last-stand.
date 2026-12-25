extends Node
const RATE := 22050
var cache := {}

func _ready() -> void:
	cache["boom"] = _make(70.0, 30.0, 1.2, 0.25)
	cache["spark"] = _make(1800.0, 300.0, 0.35, 0.7)
	cache["reveal"] = _make(330.0, 660.0, 0.8, 0.05)
	cache["click"] = _make(700.0, 1100.0, 0.09, 0.0)
	cache["jump"] = _make(220.0, 440.0, 0.18, 0.1)
	cache["slash"] = _make(900.0, 150.0, 0.16, 0.8)

func _make(f0: float, f1: float, dur: float, noise: float) -> AudioStreamWAV:
	var n := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var k := float(i) / n
		phase += TAU * lerpf(f0, f1, k) / RATE
		var v := sin(phase) * (1.0 - noise) + randf_range(-1.0, 1.0) * noise
		v *= pow(1.0 - k, 2.0) * minf(1.0, i / 200.0)
		data.encode_s16(i * 2, int(v * 20000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav

func play(id: String, db := -6.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = cache[id]
	p.volume_db = db
	p.pitch_scale = randf_range(0.95, 1.05)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
