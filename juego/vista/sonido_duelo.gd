extends Node
## Síntesis local de los acentos del combate (6 clases) y de la interfaz.
## Enrutado al bus "SFX". Nada de audio durante el salto de ensayo.
const Ajustes := preload("res://datos/ajustes.gd")

const CLIPS_UI := ["clic", "compra", "mejora", "reparar", "era", "error"]
const CLIPS_ARMAS := ["pistola", "carabina", "rifle", "escopeta", "rafaga", "francotirador", "granada"]

var clips := {}
var canales: Array[AudioStreamPlayer] = []
var canal := 0
var efecto := 4

func _ready() -> void:
	Ajustes.asegurar_buses()
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy": return
	for i in 12:
		var voz := AudioStreamPlayer.new()
		voz.bus = "SFX"
		voz.volume_db = -16.
		add_child(voz)
		canales.append(voz)
	for nom in CLIPS_ARMAS:
		clips[nom] = sintetizar_clip_sfx(nom)
	for nom_u in CLIPS_UI:
		clips[nom_u] = sintetizar_clip_sfx(nom_u)
	clips.impacto = _crear(.13,183.,-136.,.69)
	clips.baja = _crear(.24,108.,-71.,.48)
	clips.golpe_muro = _crear(.18,257.,-178.,.58)
	clips.brecha = _crear(.59,95.,-57.,.76)
	clips.contacto = _crear(.27,143.,-103.,.37)
	clips.caida = _crear(.54,103.,-64.,.41)
	clips.duelo = _crear(1.53,127.,-58.,.31)
	clips.salto = _crear(.48,115.,187.,.75)
	clips.aviso_lider = _crear(.62,417.,-64.,.09)
	clips.aterrizaje = _crear(.67,118.,-99.,.51)
	clips.ataque_lider = _crear(.57,162.,-122.,.69)
	clips.derrota = _crear(1.16,112.,-70.,.14)
	clips.lama = _crear(.115,151.,-87.,.74)
	clips.tope = _crear(.68,126.,-88.,.48)
	clips.cerrojo = _crear(.24,285.,-145.,.58)
	clips.nota1 = _crear(.83,329.63,0.,.015)
	clips.nota2 = _crear(.91,493.88,0.,.015)
	clips.nota3 = _crear(1.26,659.26,0.,.015)

static func sintetizar_clip_sfx(nombre: String) -> AudioStreamWAV:
	match nombre:
		"pistola":
			return _disparo_perfil(142.0, 35.0, 0.28, 187, 0.29)
		"carabina":
			return _disparo_perfil(83.0, 23.0, 0.28, 623, 0.29)
		"rifle":
			return _disparo_perfil(112.0, 26.0, 0.26, 701, 0.34)
		"escopeta":
			return _disparo_perfil(58.0, 16.0, 0.34, 809, 0.62)
		"rafaga":
			return _disparo_perfil(128.0, 32.0, 0.19, 911, 0.38)
		"francotirador":
			return _disparo_perfil(66.0, 13.0, 0.42, 997, 0.48)
		"granada":
			return _disparo_perfil(44.0, 9.0, 0.48, 1103, 0.72)
		"clic":
			return _crear_static(0.06, 520.0, -140.0, 0.10)
		"compra":
			return _crear_static(0.22, 440.0, 220.0, 0.04)
		"mejora":
			return _crear_static(0.32, 523.25, 261.63, 0.03)
		"reparar":
			return _crear_static(0.26, 210.0, -60.0, 0.55)
		"era":
			return _crear_static(0.65, 261.63, 261.63, 0.08)
		"error":
			return _crear_static(0.20, 175.0, -45.0, 0.22)
		_:
			return _crear_static(0.14, 240.0, -90.0, 0.30)

# Ataque amortiguado y cola corta. El casquillo se representa solo en pantalla.
static func _disparo_perfil(frecuencia: float, caida: float, dur: float, semilla: int, aire: float) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 44100
	var datos := PackedByteArray()
	var n := int(dur * clip.mix_rate)
	datos.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var grave := 0.
	for i in n:
		var t := float(i) / clip.mix_rate
		var ruido := rng.randf_range(-1., 1.)
		grave = lerpf(grave, ruido, .13)
		var golpe := sin(TAU * (frecuencia * t + .74 * (1. - exp(-149. * t))))
		var cuerpo := (.48 * golpe + 1.6 * grave) * exp(-t * caida)
		var ataque := ruido * aire * exp(-t * 124.)
		var eco := grave * .14 * exp(-absf(t - .08) * 21.)
		var muestra := tanh(cuerpo + ataque + eco) * smoothstep(0., .005, t) * (1. - smoothstep(dur * 0.72, dur, t))
		datos.encode_s16(i * 2, roundi(muestra * 31100.))
	clip.data = datos
	return clip

static func _crear_static(duracion: float, base: float, barrido: float, aire: float) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	var datos := PackedByteArray()
	var n := int(duracion * clip.mix_rate)
	datos.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(base)
	var ruido := 0.
	for i in n:
		var u := float(i) / n
		var t := duracion * u
		var fase := TAU * t * (base + barrido * u * .5)
		ruido = lerpf(ruido, rng.randf_range(-1., 1.), .29)
		var envolvente := smoothstep(0., .008, t) * pow(1. - u, 2.)
		var tono := .58 * sin(fase) + .23 * sin(fase * 1.5) + .19 * sin(fase * 2.013)
		datos.encode_s16(i * 2, roundi(30300. * envolvente * lerpf(tono, ruido, aire)))
	clip.data = datos
	return clip

func _disparo(rifle: bool) -> AudioStreamWAV:
	return _disparo_perfil(83. if rifle else 142., 23. if rifle else 35., .28, 623 if rifle else 187, .29)

func _crear(duracion: float, base: float, barrido: float, aire: float) -> AudioStreamWAV:
	return _crear_static(duracion, base, barrido, aire)

func actualizar(eventos: Array, pausa: bool, paso: int) -> void:
	for voz in canales:
		if paso == 0: voz.stop()
		voz.stream_paused = pausa
	if canales.is_empty(): return
	# Reservar los cuatro primeros canales para avisos, entrada y sellado.
	var usados := {}
	for e in eventos:
		if e.tipo in ["tiro","impacto","baja","golpe_muro","brecha","caida","contacto"]:
			if e.tipo in usados: continue
			usados[e.tipo] = true
			var nombre: String = e.tipo
			var voz := canales[efecto]
			if nombre == "tiro":
				var cl: String = str(e.get("clase", ""))
				match cl:
					"exploradora": nombre = "rifle"
					"cazador": nombre = "escopeta"
					"soldado": nombre = "rafaga"
					"francotiradora": nombre = "francotirador"
					"comando": nombre = "granada"
					_: nombre = "carabina" if e.carabina else "pistola"
			voz.volume_db = -20. if e.tipo=="tiro" else -18. if nombre in ["brecha","caida"] else -24.
			voz.pitch_scale = .96+.02*((e.id+e.paso)%5)
			voz.stream = clips[nombre]
			voz.play()
			efecto = 4+(efecto-3)%8
			voz.stream_paused = pausa
		else:
			_tocar(e.tipo)

func tocar_ui(nombre: String) -> void:
	if canales.is_empty() or not clips.has(nombre): return
	var voz := canales[canal]
	voz.volume_db = -14.0
	voz.pitch_scale = 1.0
	voz.stream = clips[nombre]
	voz.play()
	canal = (canal + 1) % 4

func _tocar(nombre: String) -> void:
	if canales.is_empty() or not clips.has(nombre): return
	var voz := canales[canal]
	voz.stream = clips[nombre]
	voz.play()
	canal = (canal+1)%4

func silenciar() -> void:
	for voz in canales: voz.stop()

func secuencia(antes: float, ahora: float) -> void:
	if antes == ahora: return
	for i in [83,94,104,113,121,128]:
		if antes < i and ahora >= i: _tocar("lama")
	for paso in GOLPES:
		if antes < paso and ahora >= paso: _tocar(GOLPES[paso])

const GOLPES := {135:"tope",155:"cerrojo",170:"cerrojo",177:"nota1",185:"nota2",193:"nota3"}
