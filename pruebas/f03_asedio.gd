extends SceneTree
## Ensayo F03 independiente de la partida, desde la raíz con Godot 4.8
## --path juego --audio-driver Dummy --script ../pruebas/f03_asedio.gd
## Para cronometrar, añadir --disable-vsync -- --medir (un paso por imagen).
## --sin-restos oculta la capa persistente y --sin-caidas las animaciones.
## --general mantiene en plano el campo entero. En Windows release usar
## la copia temporal descrita en f03_rendimiento.gd y copiar también
## f03_campo.gd a la raíz del proyecto temporal, ajustando su preload.
const Campo := preload("res://../pruebas/f03_campo.gd")
const Cuadros := preload("res://vista/cuadros.gd")
const Vfx := preload("res://vista/vfx_combate.gd")
const FONDO := preload("res://arte/metropolis_fondo.png")
const MURO := preload("res://arte/parapeto_mando.png")
const TROPAS := [preload("res://arte/defensores/evoluciones/acero.png"),
	preload("res://arte/defensores/evoluciones/bosque.png"),
	preload("res://arte/defensores/evoluciones/escarlata.png")]
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const ORO := Color("ffcb69")
const MENTA := Color("87fadd")
const ROJO := Color("ff7972")
const TINTA := Color("0c1421")
const DURACION := 48
const MARCHA := """
shader_type canvas_item;
render_mode unshaded;
uniform float reloj;
varying float impacto;
varying vec2 pie;
void vertex(){
	float t = reloj * INSTANCE_CUSTOM.y + INSTANCE_CUSTOM.w;
	vec2 q = VERTEX + vec2(.5);
	UV = (q + vec2(mod(floor(t),4.),INSTANCE_CUSTOM.x))*.25;
	impacto = INSTANCE_CUSTOM.z;
	pie = (q - vec2(.5,.953))*vec2(2.7,18.);
	VERTEX.y -= .47 + abs(sin(t*1.57))*.027;
	VERTEX.x += (sin(t*1.57)*.044+sin(t*.53+INSTANCE_CUSTOM.w)*.061)*(1.-q.y);
}
void fragment(){
	vec4 c = texture(TEXTURE,UV);
	float sombra = (1.-smoothstep(.15,1.,dot(pie,pie)))*.72;
	COLOR = vec4(mix(c.rgb*vec3(1.11,1.08,1.05)+impacto*vec3(.85,.28,.14),vec3(.055,.04,.05),1.-c.a),max(c.a,sombra));
}
"""
# Una instancia inmutable por baja. El charco y el cuerpo comparten cuadrilátero.
const RESTOS := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D decapitados : source_color, filter_nearest;
uniform float paso;
uniform float opacidad_antigua = 1.0;
varying vec2 charco;
varying float sin_cabeza;
varying float reciente;
void vertex(){
	// La última pose ocupa x=26..365, y=185..249 en los dos atlas.
	// Conservar margen para el charco y el mismo pivote (192,247).
	vec2 q = VERTEX * vec2(352.,84.) + vec2(192.,214.);
	VERTEX = q - vec2(192.,247.);
	UV = (q / vec2(384.,256.) + vec2(3.,INSTANCE_CUSTOM.x))*.25;
	sin_cabeza = INSTANCE_CUSTOM.y;
	reciente = 1.-smoothstep(0.,250.,paso-INSTANCE_CUSTOM.z);
	charco = (q-vec2(188.,229.))*vec2(.007,.039)*INSTANCE_CUSTOM.w;
}
void fragment(){
	float r = dot(charco,charco);
	vec4 c = sin_cabeza>.5 ? texture(decapitados,UV) : texture(TEXTURE,UV);
	vec3 rojo = vec3(.24,.018,.034)*(1.+reciente*.5);
	vec3 cuerpo = c.rgb*mix(vec3(.48,.43,.45),vec3(.85,.76,.72),reciente);
	float opacidad = mix(opacidad_antigua,1.,reciente);
	COLOR = vec4(mix(rojo,cuerpo,c.a),opacidad*max(c.a,.77*(1.-smoothstep(.45,1.,r))));
}
"""

var gotas := PackedVector2Array()
var brillos := PackedVector2Array()
var s := Campo.new()
var mundo := Node2D.new()
var fondo := Node2D.new()
var grava: ImageTexture
var guarnicion := Node2D.new()
var accion := Node2D.new()
var panel := Node2D.new()
var vivos := MultiMeshInstance2D.new()
var restos := MultiMeshInstance2D.new()
var datos := PackedFloat32Array()
var caidas: Array[Dictionary] = []
var visibles: Array[Dictionary] = []
var encuadre := Rect2()
var balas: Array[Dictionary] = []
var estallidos: Array[Dictionary] = []
var depositados := 0
var max_caidas := 0
var registro := PackedByteArray()
var final := -1
var opciones := OS.get_cmdline_user_args()
var medir := opciones.has("--medir")
var persistir := not opciones.has("--sin-restos")
var animar := not opciones.has("--sin-caidas")
var tiempos := PackedFloat64Array()
var simulacion := PackedFloat64Array()

func _initialize() -> void:
	_ejecutar.call_deferred()

func _ejecutar() -> void:
	registro.resize(Campo.N)
	var grafico := DisplayServer.get_name() != "headless"
	if grafico:
		if not medir: Engine.max_fps = 60
		_montar()
		_presentar()
		for i in (45 if medir else 1):
			await RenderingServer.frame_post_draw
	else:
		for nodo in [mundo,fondo,guarnicion,accion,panel,vivos,restos]: nodo.free()
	var anterior := Time.get_ticks_usec()
	while s.paso < 3600:
		var inicio := Time.get_ticks_usec()
		s.avanzar()
		if medir: simulacion.append((Time.get_ticks_usec()-inicio)*.001)
		if final < 0 and (s.bajas == Campo.N or s.aliados == 0): final = s.paso
		for c in s.bajas_paso:
			if registro[c.id] != 0:
				push_error("Baja repetida")
				quit(1)
				return
			registro[c.id] = 1
			caidas.append(c)
		while not caidas.is_empty() and s.paso - caidas[0].paso >= DURACION:
			var c := caidas.pop_front() as Dictionary
			if grafico and persistir: _depositar(c)
			depositados += 1
		max_caidas = maxi(max_caidas,caidas.size())
		if grafico:
			_presentar()
			await RenderingServer.frame_post_draw
			if medir:
				var ahora := Time.get_ticks_usec()
				tiempos.append((ahora-anterior)*.001)
				anterior = ahora
		if final >= 0 and s.paso >= final + 140: break
	print("F03 fin=%d bajas=%d defendiendo=%d brechas=%d tiros=%d pico_paso=%d pico_anim=%d suelo=%d persistencia=%s animar=%s" %
		[final,s.bajas,s.aliados,s.brechas,s.tiros,s.pico,max_caidas,depositados,persistir,animar])
	if medir and grafico:
		print("Ventana ",root.size," | ",RenderingServer.get_video_adapter_name())
		_resumen("sim",simulacion)
		_resumen("total",tiempos)
		_resumen("inicio",tiempos.slice(0,360))
		_resumen("combate",tiempos.slice(360,1080))
		_resumen("final",tiempos.slice(1080))
	var valido := registro.count(1) == Campo.N and depositados == Campo.N and caidas.is_empty() \
		and s.aliados > 0 and s.brechas > 0 and s.aliados < Campo.D
	if grafico and persistir: valido = valido and restos.multimesh.visible_instance_count == Campo.N
	quit(0 if valido else 1)

func _resumen(etiqueta: String, serie: PackedFloat64Array) -> void:
	# Conservar el orden cronológico para las mediciones de cada fase.
	serie = serie.duplicate()
	serie.sort()
	var n := serie.size()
	var suma := 0.
	var lentos := 0
	for t in serie:
		suma += t
		if t > 1000./60.: lentos += 1
	print("%s n=%d media=%.3f ms p50=%.3f p95=%.3f p99=%.3f max=%.3f fuera=%d" %
		[etiqueta,n,suma/n,serie[n/2],serie[ceili(.95*n)-1],serie[ceili(.99*n)-1],serie[-1],lentos])

func _capacidad() -> int:
	return Campo.N

func _lote(n: MultiMeshInstance2D, tex: Texture2D, programa: String) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = programa
	n.material = mat
	n.texture = tex
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_2D
	m.use_custom_data = true
	var plano := QuadMesh.new()
	plano.size = Vector2.ONE
	m.mesh = plano
	m.instance_count = _capacidad()
	m.custom_aabb = AABB(Vector3(-200,-200,-1),Vector3(3900,1900,2))
	n.multimesh = m

func _montar() -> void:
	root.add_child(mundo)
	mundo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for capa in [fondo,restos,guarnicion,vivos,accion]: mundo.add_child(capa)
	root.add_child(panel)
	fondo.draw.connect(_suelo)
	guarnicion.draw.connect(_peloton)
	accion.draw.connect(_efectos)
	panel.draw.connect(_marcador)
	_lote(vivos,Cuadros.ZOMBIS,MARCHA)
	_lote(restos,Cuadros.CAIDAS,RESTOS)
	restos.material.set_shader_parameter("decapitados",Cuadros.Z_DECAPITADO)
	restos.multimesh.visible_instance_count = 0
	# Dos filas de transformación 2D y cuatro datos de animación por instancia.
	datos.resize(_capacidad()*12)
	for i in _capacidad():
		var k := i*12
		datos[k] = Campo.ALTOS[i%8]*1.1
		datos[k+5] = datos[k]
		datos[k+8] = i%4
		datos[k+9] = s.ritmo[i]*.063
		datos[k+11] = (i%37)*.41

func _presentar() -> void:
	_camara()
	encuadre = Rect2(-mundo.position/mundo.scale,Vector2(1600,900)/mundo.scale)
	# El margen cubre incluso el vuelo, los fragmentos y el arco de una
	# granada. Al mover la cámara se recupera la fase de caída correcta.
	visibles.clear()
	if animar:
		var campo := encuadre.grow(210.)
		for c in caidas:
			if campo.has_point(c.p): visibles.append(c)
	for c in s.bajas_paso:
		var k: int = c.id*12
		datos[k] = 0.
		datos[k+5] = 0.
	# Los asedios reutilizan el índice compacto. El Pinar conserva el
	# recorrido de su propia reserva, que incluye plazas aún sin desplegar.
	var asedio := _capacidad()==Campo.N
	var elementos := s.activos.size() if asedio else _capacidad()
	var posiciones := s.pos
	var heridas := s.herida
	var salud := s.vida
	var paso := s.paso
	for j in elementos:
		var i := s.activos[j] if asedio else j
		if salud[i] <= 0: continue
		var k := i*12
		var pie := posiciones[i]
		datos[k+3] = pie.x
		datos[k+7] = pie.y
		datos[k+10] = maxf(0.,1.-(paso-heridas[i])*.2)
	restos.material.set_shader_parameter("paso",float(paso))
	vivos.multimesh.buffer = datos
	vivos.material.set_shader_parameter("reloj",s.paso/60.)
	balas.append_array(s.disparos)
	estallidos.append_array(s.impactos)
	while not balas.is_empty() and s.paso-balas[0].paso >= 5: balas.pop_front()
	while not estallidos.is_empty() and s.paso-estallidos[0].paso >= 22: estallidos.pop_front()
	guarnicion.queue_redraw()
	accion.queue_redraw()
	panel.queue_redraw()

func _camara() -> void:
	var t := s.paso / 60.
	var foco := Vector2(1680,710)
	var zoom := .46
	if not opciones.has("--general"):
		var entrar := smoothstep(1.25,4.25,t)
		var detalle := smoothstep(4.5,6.6,t) - smoothstep(10.6,13.3,t)
		var sur := smoothstep(12.8,16.,t) - smoothstep(18.9,22.3,t)
		var salir := smoothstep(19.2,22.7,t)
		foco = foco.lerp(Vector2(640,685),entrar)
		foco += Vector2(-31.,-100.+98.*sin(t*1.1))*detalle + Vector2(-85,440)*sur
		foco = foco.lerp(Vector2(970,710),salir)
		zoom = lerpf(zoom,1.36,entrar) + 1.02*detalle + 1.07*sur
		zoom = lerpf(zoom,.524,salir)
	mundo.scale = Vector2.ONE*zoom
	mundo.position = Vector2(800,483) - foco*zoom

func _crear_grava() -> void:
	if grava == null:
		var ruido := FastNoiseLite.new()
		ruido.frequency = .028
		grava = ImageTexture.create_from_image(ruido.get_image(1024,512))

func _suelo() -> void:
	fondo.draw_rect(Rect2(-1000,-1400,5400,4200),Color("2e2c36"))
	fondo.draw_texture_rect_region(FONDO,Rect2(-410,-230,4240,250),Rect2(0,75,1600,548))
	_crear_grava()
	var campo := Rect2(-690,0,4510,1830)
	fondo.draw_rect(campo,Color("28262e"))
	fondo.draw_texture_rect(grava,campo,false,Color("958b8761"))
	fondo.draw_texture_rect(grava,Rect2(-1100,0,5560,2090),false,Color("afacc32b"))
	var azar := RandomNumberGenerator.new()
	azar.seed = 34
	for i in 2600:
		var p := Vector2(azar.randf_range(-640,3600),azar.randf_range(1,1600))
		var v := Vector2(azar.randf_range(2,11),azar.randf_range(1,5))
		fondo.draw_rect(Rect2(p,v),Color("13162277"))
		fondo.draw_rect(Rect2(p+Vector2(1,-1),v*.56),Color("e9b88843"))
	for i in 88:
		var p := Vector2(azar.randf_range(-460,3300),azar.randf_range(1,1420))
		for k in 9:
			var q := p+Vector2(azar.randf_range(-26,22),azar.randf_range(3,19))
			fondo.draw_line(p,q,Color("14151c92"),1.7)
			p = q

func _peloton() -> void:
	for c in visibles:
		var u: float = (s.paso-c.paso)/float(DURACION)
		var suelo: Vector2 = c.p + c.vuelo*(1.-(1.-u)*(1.-u))
		guarnicion.draw_set_transform(suelo,0.,Vector2(1.,.26))
		guarnicion.draw_circle(Vector2.ZERO,11.+19.*u,Color("690d1f99"))
	guarnicion.draw_set_transform_matrix(Transform2D.IDENTITY)
	_parapetos()
	_defensores()

func _defensores() -> void:
	for d in Campo.D:
		var arma: int = Campo.ARMAS[d%10]
		var tex: Texture2D = TROPAS[(d/5+arma)%3]
		var tam := tex.get_size()/Vector2(3,2)
		var src := Rect2(Vector2(arma%3,arma/3)*tam,tam)
		var p := s.puestos[d]
		var retroceso := maxf(0.,1.-(s.paso-s.ultimo[d])*.13)
		guarnicion.draw_set_transform(p,0.,Vector2(1.,.26))
		guarnicion.draw_circle(Vector2.ZERO,34.,Color("080813a9"))
		if s.salud[d] == 0:
			guarnicion.draw_set_transform(p,1.52,Vector2.ONE)
			guarnicion.draw_texture_rect_region(tex,Rect2(-28,-58,58,58),src,Color("996660"))
		else:
			guarnicion.draw_set_transform(p,-.075*retroceso,Vector2.ONE)
			guarnicion.draw_texture_rect_region(tex,Rect2(-39,-74,78,78),src)
		guarnicion.draw_set_transform_matrix(Transform2D.IDENTITY)
		if s.salud[d] > 0 and s.salud[d] < 100:
			guarnicion.draw_rect(Rect2(p+Vector2(-19,3),Vector2(38,4)),TINTA)
			guarnicion.draw_rect(Rect2(p+Vector2(-19,3),Vector2(.38*s.salud[d],4)),MENTA if s.salud[d]>44 else ROJO)
		if s.salud[d] > 0 and retroceso > .55:
			Vfx.fogonazo(guarnicion,p+Vector2(30,-58),arma,50.*retroceso)

func _parapetos() -> void:
	var celda := MURO.get_size()*.5
	for j in Campo.MUROS:
		var p := s.estacas[j]
		var estado := 3 if s.muro[j] == 0 else (155-s.muro[j])/52
		var origen := Vector2(estado%2,estado/2)*celda
		guarnicion.draw_texture_rect_region(MURO,Rect2(p-Vector2(50,56),Vector2(97,74)),Rect2(origen,celda))

func _giro_final(i: int, vuelo: Vector2) -> float:
	# La componente transversal del golpe inclina el cuerpo. La dispersión
	# estable por ID evita consumir el generador aleatorio de la batalla.
	var giro := ((i*137)%311 - 155)*.003
	return giro + clampf(vuelo.y*.010,-.65,.65)*signf(vuelo.x)

func _lado(i: int, vuelo: Vector2) -> float:
	return -1. if (vuelo.x<0.) != (i%5==1) else 1.

func _depositar(c: Dictionary) -> void:
	var i: int = c.id
	var k := _altura_caida(i)/245.
	var vuelo: Vector2 = c.vuelo
	var punto: Vector2 = c.p+vuelo
	var base := Transform2D(_giro_final(i,vuelo),Vector2(_lado(i,vuelo),1.)*k,0.,punto)
	restos.multimesh.set_instance_transform_2d(depositados,base)
	var ficha := Color(i%4,float(_decapitado(c)),c.paso+DURACION,1.+(i%8)*.063)
	restos.multimesh.set_instance_custom_data(depositados,ficha)
	restos.multimesh.visible_instance_count = depositados+1

func _decapitado(c: Dictionary) -> bool:
	return c.arma == 4 or (c.arma == 5 and c.id%5 == 0)

func _altura_caida(i: int) -> float:
	return Campo.ALTOS[i%8]

func _caida(c: Dictionary) -> void:
	var i: int = c.id
	var h := _altura_caida(i)
	var u: float = (s.paso-c.paso)/float(DURACION)
	var v: Vector2 = c.vuelo
	var fuerte: bool = c.arma == 5 or c.arma == 4
	# El impacto define la altura y el tiempo hasta tocar suelo. Las
	# explosiones lanzan, los impactos leves pliegan las rodillas antes.
	var impulso := minf(1.,v.length()/110.)
	var alto := (7.+impulso*61.) if fuerte else 3.+impulso*21.
	var contacto := .52+.21*impulso+(i%7)*.021
	var arco := minf(1.,u/contacto)
	var pie: Vector2 = c.p + v*(1.-(1.-u)*(1.-u))
	var rebote := clampf((u-contacto)*7.,0.,1.)
	var salto := alto*(4.*arco*(1.-arco)+.38*rebote*(1.-rebote))
	var col := 0 if arco<.18 else 1 if arco<.51 else 2 if arco<.95 else 3
	var lado := _lado(i,v)
	var giro := _giro_final(i,v)*arco + 4.*arco*(1.-arco)*lado*(impulso if fuerte else .17)
	var cabeza := _decapitado(c)
	var tex := Cuadros.Z_DECAPITADO if cabeza else Cuadros.CAIDAS
	var k := h/245.
	accion.draw_set_transform(pie-Vector2(0,salto),giro,Vector2(lado,1.))
	var flash := maxf(0.,1.-u*8.)
	var tinte := Color(1.14+flash,.99-.48*flash,.93-.65*flash).lerp(Color(.85,.76,.72),smoothstep(.68,1.,u))
	accion.draw_texture_rect_region(tex,Rect2(-Vector2(192,247)*k,Vector2(384,256)*k),
		Rect2(384*col,256*(i%4),384,256),tinte)
	accion.draw_set_transform_matrix(Transform2D.IDENTITY)
	if cabeza:
		var pos: Vector2 = c.p + (v+Vector2(lado*(28.+i%27),12.))*u
		pos.y -= (1.-u)*(h*.86+u*(125.+alto*2.))
		Cuadros.dibujar_resto(accion,pos,h*1.3,i,16,u*10.,Color.WHITE)
	if u < .52:
		var origen: Vector2 = c.p - Vector2(0,h*(.58+.036*(i%8)))
		var angulo := v.angle()
		for j in (7 if fuerte else 4):
			var direccion := Vector2.from_angle(angulo+((i*37+j*97)%149-74)*.017)
			var p := origen + direccion*u*(75.+j*23.)
			p.y += 230.*u*u-97.*u
			var lote := brillos if j%3==0 else gotas
			lote.append(p)
			lote.append(p+direccion*(10.-u*14.))

func _origen_tiro(d: int) -> Vector2:
	return s.puestos[d]+Vector2(33,-57)

func _efectos() -> void:
	# Hasta 239 caídas simultáneas. Dos llamadas para todas las salpicaduras.
	gotas.clear()
	brillos.clear()
	for c in visibles: _caida(c)
	if not gotas.is_empty(): accion.draw_multiline(gotas,Color("790f20"),2.8)
	if not brillos.is_empty(): accion.draw_multiline(brillos,Color("df3841"),2.)
	for b in balas:
		var u: float = (s.paso-b.paso)*.2
		var origen := _origen_tiro(b.d)
		var destino: Vector2 = b.p-Vector2(0,34)
		var tint := Color("ffdb82") if b.arma != 4 else Color("a6f5ff")
		tint.a = .93*(1.-u)
		accion.draw_line(origen.lerp(destino,u),destino,tint,2.4 if b.arma==4 else 1.35)
		accion.draw_circle(destino,4.*(1.-u),tint)
	for b in s.bombas:
		var u: float = (s.paso-b.paso)/22.
		var p := _origen_tiro(b.d).lerp(b.p,u)-Vector2(0,310.*u*(1.-u))
		accion.draw_circle(p,6.,TINTA)
		accion.draw_circle(p,3.,ORO)
	for e in estallidos:
		var u: float = (s.paso-e.paso)/22.
		Vfx.explosion(accion,e.p-Vector2(0,18),u,146.,true)

func _texto(x: int,y: int,t: String,tam: int,color: Color,grande := false) -> void:
	panel.draw_string(TITULO if grande else MONO,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _numero(n: int) -> String:
	return str(n) if n < 1000 else "%d.%03d" % [n/1000,n%1000]

func _marcador() -> void:
	panel.draw_rect(Rect2(0,0,1600,84),TINTA)
	panel.draw_rect(Rect2(26,18,6,47),ORO)
	_texto(48,55,"ZONA CERO",49,Color.WHITE,true)
	_texto(257,49,"CAMPO ABIERTO",20,ORO)
	var valores := [s.aliados,Campo.N-s.bajas,s.bajas]
	var colores := [MENTA,ROJO,ORO]
	for j in 3:
		var x := 516+286*j
		panel.draw_rect(Rect2(x-24,20,2,43),Color("354155"))
		_texto(x,49,["DEFENSORES","ZOMBIS","BAJAS"][j],20,Color("ccd4dd"))
		_texto(x+137,59,_numero(valores[j]),52,colores[j],true)
	_texto(1403,54,"%02d:%02d" % [s.paso/3600,(s.paso/60)%60],34,Color.WHITE)
	panel.draw_rect(Rect2(0,81,1600,4),Color("522533"))
	panel.draw_rect(Rect2(0,81,1600.*s.bajas/Campo.N,4),ORO)
	panel.draw_rect(Rect2(0,844,1600,56),TINTA)
	_texto(30,881,"BRECHAS  %02d" % s.brechas,23,ROJO)
	_texto(345,881,"EN CAÍDA  %03d" % caidas.size(),23,Color.WHITE)
	_texto(705,881,"CADÁVERES  "+_numero(depositados if persistir else 0),23,ORO)
	_texto(1240,881,"POSICIÓN DEFENDIDA" if s.bajas == Campo.N else "ASALTO EN CURSO",23,MENTA)
