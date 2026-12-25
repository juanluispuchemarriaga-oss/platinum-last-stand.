extends AudioStreamPlayer
const RATE := 11025
# duración de nota, volumen de pulso, notas
const TRACKS := {
	"menu": [0.75, 0.0, [220.0, 261.6, 329.6, 261.6, 174.6, 220.0, 261.6, 220.0]],
	"survival": [0.3, 0.25, [220.0, 220.0, 329.6, 261.6, 220.0, 349.2, 329.6, 261.6]],
	"boss": [0.22, 0.4, [146.8, 155.6, 146.8, 220.0, 146.8, 155.6, 233.1, 220.0]],
	"platinum": [0.18, 0.35, [440.0, 523.3, 659.3, 880.0, 784.0, 659.3, 523.3, 659.3]]
}
var current := ""

func play_track(id: String) -> void:
	if id == current:
		return
	current = id
	var data: Array = TRACKS[id]
	var step: float = data[0]
	var notes: Array = data[2]
	var per := int(RATE * step)
	var total := per * notes.size() * 2
	var bytes := PackedByteArray()
	bytes.resize(total * 2)
	for i in total:
		var n := int(float(i) / per)
		var t := float(i % per) / RATE
		var f: float = notes[n % notes.size()]
		var env := minf(1.0, t * 60.0) * minf(1.0, (step - t) * 12.0)
		var v := sin(TAU * f * t) * exp(-t * 3.0) * 0.25
		v += sin(TAU * f * 0.25 * t) * 0.2
		v += sin(TAU * 55.0 * t) * exp(-t * 18.0) * float(data[1])
		bytes.encode_s16(i * 2, int(v * env * 20000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = total
	wav.data = bytes
	stream = wav
	bus = "Musica"
	volume_db = -10.0
	play()
