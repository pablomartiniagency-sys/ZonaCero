extends Node
## Síntesis local de los acentos del combate. Nada de audio durante el salto de ensayo.
var clips := {}
var canales: Array[AudioStreamPlayer] = []
var canal := 0
var efecto := 4

func _ready() -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 12:
		var voz := AudioStreamPlayer.new()
		voz.volume_db = -10.
		add_child(voz)
		canales.append(voz)
	clips.pistola = _disparo(false)
	clips.carabina = _disparo(true)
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

# Ataque seco, cuerpo grave, reflexión corta y tintineo del casquillo.
func _disparo(rifle: bool) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 44100
	var datos := PackedByteArray()
	var n := int(.65*clip.mix_rate)
	datos.resize(n*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 623 if rifle else 187
	var grave := 0.
	for i in n:
		var t := float(i)/clip.mix_rate
		var ruido := rng.randf_range(-1.,1.)
		grave = lerpf(grave,ruido,.13)
		var frecuencia := 83. if rifle else 142.
		var golpe := sin(TAU*(frecuencia*t+.74*(1.-exp(-149.*t))))
		var cuerpo := (.48*golpe+1.6*grave)*exp(-t*(23. if rifle else 35.))
		var ataque := ruido*.72*exp(-t*143.)
		var eco := grave*.31*exp(-absf(t-.096)*13.)
		var v := maxf(0.,t-.49)
		var metal := .09*(sin(19350.*v)+.47*sin(27130.*v))*exp(-v*33.)
		var muestra := tanh(cuerpo+ataque+eco+metal)*smoothstep(0.,.001,t)*(1.-smoothstep(.59,.65,t))
		datos.encode_s16(i*2,roundi(muestra*31100.))
	clip.data = datos
	return clip

func _crear(duracion: float, base: float, barrido: float, aire: float) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	var datos := PackedByteArray()
	var n := int(duracion*clip.mix_rate)
	datos.resize(n*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(base)
	var ruido := 0.
	for i in n:
		var u := float(i)/n
		var t := duracion*u
		var fase := TAU*t*(base+barrido*u*.5)
		ruido = lerpf(ruido,rng.randf_range(-1.,1.),.29)
		var envolvente := smoothstep(0.,.008,t)*pow(1.-u,2.)
		var tono := .58*sin(fase)+.23*sin(fase*1.5)+.19*sin(fase*2.013)
		datos.encode_s16(i*2,roundi(30300.*envolvente*lerpf(tono,ruido,aire)))
	clip.data = datos
	return clip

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
			if nombre=="tiro": nombre = "carabina" if e.carabina else "pistola"
			voz.volume_db = -12. if e.tipo=="tiro" else -15. if nombre in ["brecha","caida"] else -21.
			voz.pitch_scale = .96+.02*((e.id+e.paso)%5)
			voz.stream = clips[nombre]
			voz.play()
			efecto = 4+(efecto-3)%8
			voz.stream_paused = pausa
		else:
			_tocar(e.tipo)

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
