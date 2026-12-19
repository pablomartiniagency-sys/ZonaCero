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
	clips.despejado = _crear(1.26,220.,110.,.04)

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
		if not clips.has(e.tipo): continue
		var voz := canales[canal]
		voz.stream = clips[e.tipo]
		voz.play()
		canal = (canal+1)%canales.size()
