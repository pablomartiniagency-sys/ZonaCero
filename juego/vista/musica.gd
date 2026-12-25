extends Node
## F02 · Música procedural local por región, campamento y jefe.
## Sintetiza bucles `AudioStreamWAV` de 16 bits bajo demanda, con crossfade entre dos canales
## en el bus "Musica" y atenuación suave en pausa. En headless/Dummy no crea reproductores.

const Ajustes := preload("res://datos/ajustes.gd")

const RATE := 22050
const TEMAS := [
	"campamento",
	"region_0",
	"region_1",
	"region_2",
	"region_3",
	"jefe_mini",
	"jefe_regional",
]
const NOMBRES_TEMA := {
	"campamento": "Hoguera (Campamento)",
	"region_0": "Aldeas · Tensión rural",
	"region_1": "Pueblos · Pulso industrial",
	"region_2": "Ciudades · Alerta urbana",
	"region_3": "Metrópolis · Último frente",
	"jefe_mini": "Minijefe · Emboscada",
	"jefe_regional": "Jefe regional · Asedio",
}

static var _cache: Dictionary = {}

var _reproductores: Array[AudioStreamPlayer] = []
var _activo_idx: int = 0
var _tema_actual: String = ""
var _pausado: bool = false
var _fade_t: float = 1.0
var _sin_audio: bool = false

func _ready() -> void:
	name = "Musica"
	process_mode = Node.PROCESS_MODE_ALWAYS
	Ajustes.asegurar_buses()
	_sin_audio = DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy"
	if _sin_audio:
		return
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Musica"
		p.volume_db = -80.0
		add_child(p)
		_reproductores.append(p)

static func tema_para_combate(zona: int, en_duelo: bool) -> String:
	if en_duelo:
		if zona in [2, 5, 8, 11]:
			return "jefe_regional"
		return "jefe_mini"
	var reg: int = clampi(floori(float(maxi(0, zona)) / 3.0), 0, 3)
	return "region_%d" % reg

static func nombre_tema(id: String) -> String:
	return str(NOMBRES_TEMA.get(id, id))

func tema_actual() -> String:
	return _tema_actual

func reproducir(id: String) -> void:
	if id not in TEMAS:
		return
	if id == _tema_actual:
		return
	_tema_actual = id
	if _sin_audio or _reproductores.size() < 2:
		return
	var stream: AudioStreamWAV = _obtener_cache(id)
	var nuevo_idx: int = 1 - _activo_idx
	var p_nuevo: AudioStreamPlayer = _reproductores[nuevo_idx]
	p_nuevo.stream = stream
	p_nuevo.volume_db = -40.0
	p_nuevo.play()
	_activo_idx = nuevo_idx
	_fade_t = 0.0

func fijar_pausa(pausado: bool) -> void:
	_pausado = pausado

func _process(delta: float) -> void:
	if _sin_audio or _reproductores.size() < 2:
		return
	_fade_t = minf(1.0, _fade_t + delta * 1.15)
	var db_objetivo: float = -12.0 if _pausado else -6.0
	var p_act: AudioStreamPlayer = _reproductores[_activo_idx]
	var p_viejo: AudioStreamPlayer = _reproductores[1 - _activo_idx]
	p_act.volume_db = lerpf(-36.0, db_objetivo, _fade_t)
	if p_viejo.playing:
		p_viejo.volume_db = lerpf(db_objetivo, -46.0, _fade_t)
		if _fade_t >= 1.0:
			p_viejo.stop()

static func _obtener_cache(id: String) -> AudioStreamWAV:
	if not _cache.has(id):
		_cache[id] = sintetizar_tema(id)
	return _cache[id]

static func _nota_hz(midi: int) -> float:
	return 440.0 * pow(2.0, float(midi - 69) / 12.0)

static func _config_tema(id: String) -> Dictionary:
	match id:
		"campamento":
			return {
				"bpm": 76.0, "pasos": 16, "semilla": 101, "amplitud": 0.44,
				"bajo": [38, 38, 41, 41, 43, 43, 40, 40, 38, 38, 41, 41, 45, 45, 40, 38],
				"arp": [62, 65, 69, 65, 64, 67, 69, 64, 62, 65, 69, 72, 69, 64, 62, 57],
				"golpe": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
				"calidez": 0.85,
			}
		"region_0":
			return {
				"bpm": 108.0, "pasos": 16, "semilla": 202, "amplitud": 0.50,
				"bajo": [40, 40, 40, 40, 43, 43, 43, 43, 38, 38, 38, 38, 39, 39, 40, 40],
				"arp": [64, 67, 71, 67, 64, 67, 72, 67, 62, 66, 69, 66, 63, 67, 71, 64],
				"golpe": [1, 0, 0, 0, 2, 0, 1, 0, 1, 0, 0, 1, 2, 0, 0, 0],
				"calidez": 0.55,
			}
		"region_1":
			return {
				"bpm": 118.0, "pasos": 16, "semilla": 303, "amplitud": 0.54,
				"bajo": [40, 0, 40, 43, 40, 0, 45, 43, 38, 0, 38, 41, 40, 0, 43, 40],
				"arp": [64, 64, 71, 67, 69, 64, 72, 67, 62, 69, 66, 62, 64, 71, 74, 71],
				"golpe": [1, 0, 1, 0, 2, 0, 1, 0, 1, 0, 1, 1, 2, 0, 1, 2],
				"calidez": 0.35,
			}
		"region_2":
			return {
				"bpm": 126.0, "pasos": 16, "semilla": 404, "amplitud": 0.56,
				"bajo": [41, 41, 44, 41, 41, 48, 44, 41, 39, 39, 43, 39, 40, 40, 44, 43],
				"arp": [65, 68, 72, 75, 72, 68, 65, 72, 63, 67, 70, 74, 64, 68, 71, 76],
				"golpe": [1, 0, 1, 0, 2, 0, 1, 1, 1, 0, 1, 0, 2, 1, 1, 0],
				"calidez": 0.25,
			}
		"region_3":
			return {
				"bpm": 134.0, "pasos": 16, "semilla": 505, "amplitud": 0.60,
				"bajo": [36, 36, 43, 36, 39, 39, 46, 39, 38, 38, 45, 38, 35, 35, 43, 36],
				"arp": [60, 63, 67, 72, 67, 70, 75, 70, 62, 65, 69, 74, 59, 62, 67, 71],
				"golpe": [1, 1, 0, 1, 2, 0, 1, 1, 1, 1, 0, 1, 2, 1, 2, 0],
				"calidez": 0.18,
			}
		"jefe_mini":
			return {
				"bpm": 138.0, "pasos": 16, "semilla": 606, "amplitud": 0.62,
				"bajo": [38, 38, 44, 38, 38, 38, 45, 44, 38, 38, 44, 38, 37, 37, 43, 38],
				"arp": [62, 68, 62, 69, 62, 74, 68, 62, 65, 68, 65, 71, 61, 67, 64, 62],
				"golpe": [1, 0, 1, 1, 2, 0, 1, 1, 1, 0, 1, 1, 2, 1, 2, 1],
				"calidez": 0.12,
			}
		_:
			# jefe_regional (La Reina / jefes de región)
			return {
				"bpm": 144.0, "pasos": 16, "semilla": 707, "amplitud": 0.66,
				"bajo": [36, 36, 48, 36, 39, 39, 51, 39, 41, 41, 53, 41, 35, 38, 43, 47],
				"arp": [60, 67, 72, 75, 63, 70, 75, 79, 65, 72, 77, 80, 62, 67, 71, 74],
				"golpe": [1, 1, 1, 0, 2, 1, 1, 1, 1, 1, 1, 0, 2, 1, 2, 2],
				"calidez": 0.20,
			}

static func sintetizar_tema(id: String) -> AudioStreamWAV:
	var cfg: Dictionary = _config_tema(id)
	var bpm: float = float(cfg.bpm)
	var pasos: int = int(cfg.pasos)
	var dur_paso: float = 60.0 / bpm / 2.0 # corcheas
	var dur_total: float = dur_paso * float(pasos)
	var n: int = int(round(dur_total * float(RATE)))
	var datos := PackedByteArray()
	datos.resize(n * 2)

	var bajo: Array = cfg.bajo
	var arp: Array = cfg.arp
	var golpe: Array = cfg.golpe
	var amp: float = float(cfg.amplitud)
	var calidez: float = float(cfg.calidez)

	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.semilla)

	var fase_bajo: float = 0.0
	var fase_arp: float = 0.0
	var fase_pad: float = 0.0

	for i in n:
		var t: float = float(i) / float(RATE)
		var pos_paso: float = t / dur_paso
		var idx: int = mini(pasos - 1, int(floor(pos_paso)))
		var frac: float = pos_paso - float(idx)
		var t_paso: float = frac * dur_paso

		var m_bajo: int = int(bajo[idx])
		var m_arp: int = int(arp[idx])
		var g: int = int(golpe[idx])

		var muestra: float = 0.0
		if m_bajo > 0:
			var f_b: float = _nota_hz(m_bajo)
			fase_bajo += TAU * f_b / float(RATE)
			var env_b: float = smoothstep(0.0, 0.012, t_paso) * exp(-t_paso * (3.2 if calidez > 0.6 else 5.8))
			var onda_b: float = sin(fase_bajo) * 0.72 + sin(fase_bajo * 2.0) * (0.18 if calidez > 0.6 else 0.28)
			muestra += onda_b * env_b * 0.50

			var f_p: float = _nota_hz(m_bajo + 12)
			fase_pad += TAU * f_p / float(RATE)
			var env_p: float = 0.45 + 0.55 * sin(PI * (float(i) / float(n)))
			muestra += (sin(fase_pad) * 0.6 + sin(fase_pad * 1.498) * 0.4) * env_p * (0.20 if calidez > 0.5 else 0.14)

		if m_arp > 0:
			var f_a: float = _nota_hz(m_arp)
			fase_arp += TAU * f_a / float(RATE)
			var env_a: float = smoothstep(0.0, 0.008, t_paso) * exp(-t_paso * (4.5 if calidez > 0.6 else 8.2))
			var tri: float = (2.0 / PI) * asin(sin(fase_arp))
			var onda_a: float = lerpf(tri, sin(fase_arp), calidez)
			muestra += onda_a * env_a * 0.26

		if g == 1:
			var k_env: float = exp(-t_paso * 24.0)
			var k_f: float = 52.0 + 96.0 * exp(-t_paso * 36.0)
			muestra += sin(TAU * k_f * t_paso) * k_env * 0.44
		elif g == 2:
			var s_env: float = exp(-t_paso * 28.0)
			var ruido: float = rng.randf_range(-1.0, 1.0)
			muestra += (ruido * 0.75 + sin(TAU * 185.0 * t_paso) * 0.25) * s_env * 0.30

		# Fundido mínimo de borde (8 ms) para evitar clics al repetir en bucle
		var borde: float = smoothstep(0.0, 0.008, t) * smoothstep(0.0, 0.008, dur_total - t)
		var out_v: float = tanh(muestra * 1.35) * amp * borde
		datos.encode_s16(i * 2, clampi(roundi(out_v * 30000.0), -32767, 32767))

	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.stereo = false
	clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	clip.loop_begin = 0
	clip.loop_end = n
	clip.data = datos
	return clip
