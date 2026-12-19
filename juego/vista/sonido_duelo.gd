extends Node
## Síntesis local de los acentos del combate. Nada de audio durante el salto de ensayo.
var clips := {}
var canales: Array[AudioStreamPlayer] = []
var canal := 0

func _ready() -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 4:
		var voz := AudioStreamPlayer.new()
		voz.volume_db = -10.
		add_child(voz)
		canales.append(voz)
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
	for e in eventos:
		_tocar(e.tipo)

func _tocar(nombre: String) -> void:
	if not clips.has(nombre): return
	var voz := canales[canal]
	voz.stream = clips[nombre]
	voz.play()
	canal = (canal+1)%canales.size()

func silenciar() -> void:
	for voz in canales: voz.stop()

func secuencia(antes: float, ahora: float) -> void:
	if antes == ahora: return
	for i in [83,94,104,113,121,128]:
		if antes < i and ahora >= i: _tocar("lama")
	for paso in GOLPES:
		if antes < paso and ahora >= paso: _tocar(GOLPES[paso])

const GOLPES := {135:"tope",155:"cerrojo",170:"cerrojo",177:"nota1",185:"nota2",193:"nota3"}
