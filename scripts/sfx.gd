extends Node
const RATE := 22050
var cache := {}

func _ready() -> void:
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, "Fx")
	var reverb := AudioEffectReverb.new()
	reverb.room_size = 0.75
	reverb.wet = 0.22
	reverb.dry = 0.85
	AudioServer.add_bus_effect(idx, reverb)

	cache["drone"] = _wav(_tone(7.0, [55.0, 82.4, 110.3, 164.8], 2.0, 0.15, 0.3))
	cache["pencil"] = _wav(_pencil(4.2))
	cache["reveal"] = _wav(_tone(2.5, [523.25, 784.0, 1046.5, 1318.5], 0.02, 1.8, 0.25))
	cache["spark"] = _wav(_noise(1.2, 0.02, 0.5, 0.8, 2.0, 0.5))
	cache["boom"] = _wav(_mix(_tone(2.2, [70.0, 105.0], 0.01, 2.0, 0.7, 0.5), _noise(2.2, 0.05, 0.005, 0.01, 3.0, 0.8)))
	cache["click"] = _wav(_tone(0.25, [880.0, 1320.0], 0.004, 18.0, 0.25))
	cache["jump"] = _wav(_noise(0.3, 0.03, 0.2, 0.08, 9.0, 0.8))
	cache["slash"] = _wav(_mix(_noise(0.35, 0.6, 0.08, 0.03, 10.0, 0.7), _tone(0.35, [2100.0, 3170.0], 0.005, 14.0, 0.08)))

func _tone(dur: float, freqs: Array, attack: float, decay: float, vol: float, slide := 1.0) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(RATE * dur))
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		phase += TAU * lerpf(1.0, slide, t / dur) / RATE
		var v := 0.0
		for n in freqs.size():
			v += sin(phase * freqs[n]) / (n + 1.0)
		var env := minf(1.0, t / attack) * exp(-t * decay) * clampf((dur - t) * 4.0, 0.0, 1.0)
		out[i] = v * env * vol
	return out

func _noise(dur: float, from: float, to: float, attack: float, decay: float, vol: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(RATE * dur))
	var low := 0.0
	for i in out.size():
		var t := float(i) / RATE
		low += (randf_range(-1.0, 1.0) - low) * lerpf(from, to, t / dur)
		out[i] = low * minf(1.0, t / attack) * exp(-t * decay) * clampf((dur - t) * 8.0, 0.0, 1.0) * vol
	return out

func _pencil(dur: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(RATE * dur))
	var low := 0.0
	var soft := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var white := randf_range(-1.0, 1.0)
		low += (white - low) * 0.15
		soft += (white - low - soft) * 0.5
		var stroke := 0.15 + 0.85 * pow(absf(sin(t * 11.0 + sin(t * 3.0))), 0.6)
		out[i] = soft * stroke * clampf(minf(t, dur - t) * 6.0, 0.0, 1.0) * 0.22
	return out

func _mix(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	for i in mini(a.size(), b.size()):
		a[i] += b[i]
	return a

func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav

func play(id: String, db := -6.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = cache[id]
	p.volume_db = db
	p.bus = "Fx"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p
