extends Node2D
const JEFES:=preload("res://arte/jefes.png")
const REINA:=preload("res://arte/reina_jefe.png")
const JefesVista:=preload("res://vista/jefes_vista.gd")
const Region:=preload("res://datos/region.gd")
const Mundo:=preload("res://datos/campana_mundial.gd")
const Pasillos := preload("res://vista/pasillos.gd")
var tramos := 3
var zona:=0
const ATLAS := preload("res://arte/especiales.png")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const CORTES := [0,391,710,1107,1448]
const CENTROS := [187,544,907,1267]
const ORO := Color("ffbf54")
const ROJO := Color("ff5039")
const HUESO := Color("fff3db")
var d := {}
var paso := 0
var final := 0.
var herida := -100
var omitir := false
var reducido := false
var victoria := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func reiniciar() -> void:
	herida = -100

func presentar(s: Dictionary, eventos: Array, saltar: bool, fijo: bool, fin: float) -> void:
	zona=s.get("zona",0)
	tramos = s.tramos.size()
	d = s.get("duelo",{})
	paso = s.paso
	final = fin
	omitir = saltar
	reducido = fijo
	victoria = s.estado == "despejado"
	for e in eventos:
		if e.tipo == "impacto" and not d.is_empty() and e.id == d.jefe.id: herida = e.paso
	queue_redraw()

func _rotulo(txt: String, p: Vector2, tam: int, color: Color, fuente: Font = TITULO) -> void:
	draw_string(fuente,p+Vector2(3,4),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,Color("140f1b",color.a))
	draw_string(fuente,p,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,color)

func _presentacion(edad: int) -> void:
	if omitir or edad < 10 or edad >= 109: return
	var op := smoothstep(10,26,edad)*(1.-smoothstep(89,109,edad))
	var x := 158.-(1.-op)*280.
	draw_set_transform_matrix(global_transform.affine_inverse() * Transform2D(-.045, Vector2(x, 186)))
	for i in 25:
		var y := i*7
		draw_rect(Rect2(-255,y,910+sin(i*3.1)*34-i*3,8),Color(.095,.037,.058,.90*op))
	for i in 4:
		draw_rect(Rect2(-210,5+i*4,905-i*51,4),Color(ROJO,op*(1.-i*.2)))
	for i in 3:
		var p := Vector2(560+i*28,41-i*12)
		draw_line(p,p+Vector2(-61,123),Color(ROJO,op),9.-i*2)
	var info_z: Dictionary = Mundo.zona_info(zona)
	var es_reg: bool = bool(info_z.lider.get("es_regional", false))
	var tag_j := "12   /   JEFE FINAL" if zona == 11 else ("%02d   /   JEFE REGIONAL" % (zona + 1) if es_reg else "%02d   /   MINIJEFE" % (zona + 1))
	_rotulo(tag_j,Vector2(0,53),26,Color(ORO,op),MONO)
	_rotulo(d.jefe.nombre.to_upper(),Vector2(-3,151),96 if es_reg else 110,Color(HUESO,op))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _impacto(p: Vector2, t: float, zarpazo: bool) -> void:
	if t < 0. or t > 38.: return
	var u := t/38.
	if not reducido:
		for i in 36:
			var q := p+Vector2((i*71%470-235)*u,-(125+i*57%400)*u+365*u*u)
			if q.y > p.y: continue
			draw_rect(Rect2(q,Vector2(4+i%10,3+i%5)),Color(ORO if i%2 else ROJO,1.-u))
		draw_set_transform(p,0.,Vector2(1.,.15))
		draw_arc(Vector2.ZERO,195*sqrt(u),0,TAU,48,Color(ORO,(1.-u)*.65),7.)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if zarpazo:
		for j in 2:
			var f := clampf((t-j*6.)/16.,0.,1.)
			if f <= 0. or f >= 1.: continue
			for i in 3:
				var a := p+Vector2(35+i*27,-237+j*120)
				var b := a+Vector2(-207,150-j*300)*minf(f*4.,1.)
				draw_line(a,b,Color(ROJO,1.-f),16.)
				draw_line(a,b,Color(HUESO,1.-f),5.)

func _figura(p: Vector2, alto: float, giro: float, fase: int, tinta: Color) -> void:
	if zona == 11:
		# La Reina · sprite pixel art dedicado + corona/aura cristalina
		var h_r := alto * 1.38
		var sc := h_r / float(REINA.get_height())
		var bw := float(REINA.get_width()) * sc
		if not reducido:
			var pul := 0.16 + 0.08 * sin(float(paso) * 0.14)
			draw_circle(p + Vector2(0., -h_r * 0.54), h_r * 0.44, Color(0.92, 0.18, 0.62, pul * tinta.a))
			draw_circle(p + Vector2(-8., -h_r * 0.56), h_r * 0.24, Color(1.0, 0.55, 0.85, pul * 1.1 * tinta.a))
		draw_set_transform(p, giro, Vector2(sc, sc))
		draw_texture_rect(REINA, Rect2(-float(REINA.get_width()) * 0.5, -float(REINA.get_height()), float(REINA.get_width()), float(REINA.get_height())), false, tinta)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	if zona >= 3:
		var info_l: Dictionary = Mundo.zona_info(zona).lider
		var col_l: Color = info_l.get("color", Color("ff8e47"))
		var es_reg: bool = bool(info_l.get("es_regional", false))
		var usar_jefe := es_reg or zona in [4, 7, 9, 10]
		var ancho := 313 if usar_jefe else 362
		var recorte := Rect2(ancho * fase + 2, 0 if usar_jefe else 725, ancho - 4, 310 if usar_jefe else 360)
		var h_z := alto * float(info_l.get("escala", 1.2))
		var tinta_reg := tinta.lerp(Color(col_l.r, col_l.g, col_l.b, tinta.a), 0.34)
		if not reducido:
			draw_circle(p + Vector2(0., -h_z * 0.52), h_z * (0.42 if es_reg else 0.32), Color(col_l.r, col_l.g, col_l.b, 0.16 * tinta.a))
		draw_set_transform(p, giro, Vector2.ONE * h_z / recorte.size.y)
		draw_texture_rect_region(JEFES if usar_jefe else ATLAS, Rect2(-ancho * 0.5, -recorte.size.y, recorte.size.x, recorte.size.y), recorte, tinta_reg)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		# Rasgos distintivos de los jefes regionales de Pueblos (El Incendiario) y Ciudades (El Alcaide)
		if zona == 5:
			# El Incendiario: tanque dorsal y llama activa
			draw_rect(Rect2(p.x + 26., p.y - h_z * 0.72, 24., 54.), Color("8e3b1f", tinta.a))
			draw_circle(p + Vector2(-58., -h_z * 0.50), 22. + 6. * sin(float(paso) * 0.3), Color(1.0, 0.45, 0.08, 0.55 * tinta.a))
			draw_circle(p + Vector2(-66., -h_z * 0.50), 12., Color(1.0, 0.90, 0.35, 0.75 * tinta.a))
		elif zona == 8:
			# El Alcaide: escudo antidisturbios y arcos eléctricos cian
			draw_rect(Rect2(p.x - 66., p.y - h_z * 0.76, 26., h_z * 0.52), Color("243b52", tinta.a))
			draw_rect(Rect2(p.x - 66., p.y - h_z * 0.76, 26., h_z * 0.52), Color("69dbff", tinta.a), false, 3.0)
			if not reducido:
				var arc_a := p + Vector2(-32., -h_z * 0.82)
				var arc_b := p + Vector2(-78., -h_z * (0.55 + 0.1 * sin(float(paso) * 0.5)))
				draw_line(arc_a, arc_b, Color("72dcff", 0.85 * tinta.a), 4.0)
		return
	if zona:
		var lenador:=zona==2
		var ancho:=313 if lenador else 362
		var recorte:=Rect2(ancho*fase+2,0 if lenador else 725,ancho-4,310 if lenador else 360)
		var h:=alto*(1.15 if lenador else 1.12)
		draw_set_transform(p,giro,Vector2.ONE*h/recorte.size.y)
		draw_texture_rect_region(JEFES if lenador else ATLAS,Rect2(-ancho*.5,-recorte.size.y,recorte.size.x,recorte.size.y),recorte,tinta)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var ratio := alto/333.
	var rect := Rect2(CORTES[fase],13,CORTES[fase+1]-CORTES[fase],345)
	draw_set_transform(p,giro,Vector2.ONE*ratio)
	draw_texture_rect_region(ATLAS,Rect2(CORTES[fase]-CENTROS[fase],-335,rect.size.x,rect.size.y),rect,tinta)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw() -> void:
	if d.is_empty(): return
	var edad: int = d.edad
	var z: Dictionary = d.jefe
	var t: float = paso-d.golpe+final if d.indice >= 0 else -2000.
	var vuelo := clampf(float(edad-d.salida)/(d.aterrizaje-d.salida),0.,1.)
	var estocada := t >= -16 and t <= 10
	var etapa := int(d.get("etapa", clampi(floori(d.indice / 2.), 0, 2)))
	var doble: bool = d.get("doble", d.indice in [2,3] if zona == 2 else zona == 0 and d.indice in [1,3])
	if doble and t>10. and t<=20.: estocada=true
	var pies := Pasillos.pie_lider(tramos, z, vuelo)
	var x := pies.x
	var piso := pies.y
	var objetivo := Pasillos.centro_muro(tramos, clampi(z.tramo, 0, tramos - 1))
	if d.objetivo <= 155:
		objetivo.x = 280.
	var reg_idx := JefesVista.indice_regional(zona)
	var mini_idx := JefesVista.indice_minijefe(zona)
	var usa_hoja_jefe := reg_idx >= 0 or mini_idx >= 0
	var aviso: bool = d.indice >= 0 and t < 0.
	if aviso:
		var tono := ROJO if d.ultimo or doble or etapa==2 else ORO
		draw_rect(Rect2(objetivo.x,objetivo.y-12,maxf(x-objetivo.x,5.),20),Color(tono,.28))
		for i in 14:
			var px := objetivo.x+fposmod(i*58.-paso*(0. if reducido else 3.),812.)
			if px < x-85: draw_polyline(PackedVector2Array([Vector2(px+12,objetivo.y-12),Vector2(px,objetivo.y-2),Vector2(px+12,objetivo.y+8)]),Color(tono,.83),4.)
		draw_set_transform(objetivo,0.,Vector2(1.,.24))
		draw_arc(Vector2.ZERO,69 if d.objetivo > 155 else 96,0,TAU,48,tono,9.)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	var giro := 0.
	var alto := lerpf(159. if zona < 3 else 102.,326.,smoothstep(0.,1.,vuelo))
	var fase := 1
	var op := smoothstep(19,43,edad)
	var luz := 1.-smoothstep(0.,12.,paso-herida+final)
	var color := Color(.89+.95*luz,.92+.43*luz,.94+.15*luz,op)
	var modo_reg := JefesVista.MARCHA
	if edad < d.salida:
		color = Color(.39,.20,.21,op)
		if edad > 23:
			var ojo := pies+Vector2(-56,-135)
			for i in 10: draw_circle(ojo,3.+i*2,Color(1.,.13,.02,.15*op))
			draw_rect(Rect2(ojo-Vector2(25,2),Vector2(59,4)),Color(ORO,op))
	if vuelo > 0. and vuelo < 1.:
		fase = int(edad/5.)%4
		giro = -.18*sin(vuelo*PI)
		pies.y -= 127.*4.*vuelo*(1.-vuelo)
		modo_reg = JefesVista.MARCHA
	elif t > -40. and t < -16.:
		fase = 3
		giro = .06*smoothstep(-40,-20,t) if usa_hoja_jefe else .12*smoothstep(-40,-20,t)
		pies.y += (8. if usa_hoja_jefe else 14.)*smoothstep(-40,-18,t)
		modo_reg = JefesVista.TELEGRAFIA
	elif estocada:
		fase = 2 if t < -5. else 0
		giro = (-.10 if t < 4. else -.04) if usa_hoja_jefe else (-.29 if t < 4. else -.13)
		if doble and t >= 3.: fase = 2
		pies.y -= (32. if usa_hoja_jefe else 48.)*sin(PI*clampf((t+16.)/16.,0.,1.))
		modo_reg = JefesVista.ATAQUE
	elif t > 10. and t < 43.:
		fase = int(edad/6.)%4 if usa_hoja_jefe else 3
		pies.y -= (48. if usa_hoja_jefe else 74.)*sin(PI*(t-10.)/33.)
		modo_reg = JefesVista.MARCHA
	else:
		giro = .03*sin(edad*.12)+.07*luz if usa_hoja_jefe else .042*sin(edad*.12)+.105*luz
		alto += 5.*sin(edad*.15)
		fase = int(edad/9.)%4 if usa_hoja_jefe else (3 if (edad >= d.aterrizaje and edad < d.aterrizaje+15) else 1)
		if reg_idx >= 0:
			var hp_frac := float(z.vida) / float(maxi(1, z.vida_max))
			if (edad >= d.aterrizaje and edad < d.aterrizaje + 26) or (hp_frac <= 0.34) or (aviso and t <= -40.):
				modo_reg = JefesVista.FASE if (hp_frac <= 0.34 or (edad >= d.aterrizaje and edad < d.aterrizaje + 26)) else JefesVista.TELEGRAFIA
		elif mini_idx >= 0 and aviso:
			modo_reg = JefesVista.TELEGRAFIA
	if zona==2 and not victoria and edad>=d.aterrizaje:
		if etapa==2:
			color.g*=.65
			color.b*=.54
			if not reducido:
				for i in 36:
					var v:=fposmod(paso*.022+i*.273,1.)
					var brasa:=pies+Vector2(sin(i*47.)*156,-v*397)
					draw_rect(Rect2(brasa,Vector2(6,14)),Color(ROJO,1.-v))
		var corte:=t-16. if doble and t>=8. else t
		if corte>=-9. and corte<=8. and not reducido:
			var arco:=smoothstep(-9.,8.,corte)
			for j in 4:
				draw_arc(pies-Vector2(0,175),190.+j*6,PI*1.52-2.7*arco,PI*1.52,30,Color(ORO if j else HUESO,1.-arco*.85),6.)
	if victoria or (z.vida == 0 and final > 0.):
		var caida := smoothstep(11.,42.,final)
		var golpe := sin(PI*smoothstep(42.,55.,final))
		var impulso := sin(PI*smoothstep(0.,32.,final))
		if usa_hoja_jefe:
			modo_reg = JefesVista.DERROTA if final >= 16. else JefesVista.FASE
			giro = .12 * impulso * (1. - caida)
			pies.x += 22. * impulso + 48. * caida
			pies.y -= 18. * impulso * (1. - caida)
			color.a *= 1. - smoothstep(82., 122., final)
		else:
			fase = 3 if final < 11. else 1
			giro = .26*impulso+1.54*caida-.09*golpe
			pies.x += 35.*impulso+115.*caida+11.*smoothstep(42.,55.,final)
			pies.y -= 64.*caida+27.*impulso+15.*golpe
			color.a *= 1.-smoothstep(78.,117.,final)
	draw_set_transform(Vector2(pies.x,piso),0.,Vector2(1.,.13))
	for j in 6: draw_circle(Vector2.ZERO,(154-j*14)*alto/326.,Color(.018,.012,.04,.3*color.a))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var t_anim := float(paso) / 60.0 + final / 60.0
	if not reducido and ((vuelo > 0. and vuelo < 1.) or estocada) and not victoria:
		for i in 20:
			var a := pies+Vector2(i*21%128,-(55+i*43%215)*alto/326.)
			draw_line(a,a+Vector2(75+i*37%307,-12.),Color(ORO if i%3 else ROJO,.36),2.+i%5)
		for j in [3,2,1]:
			if reg_idx >= 0:
				JefesVista.dibujar(self, reg_idx, pies+Vector2(49*j,-3*j), alto * float(Mundo.zona_info(zona).lider.get("escala", 1.24)) * 0.92, giro, modo_reg, fase, etapa, t_anim, Color(1.,.28,.12,.26-.06*j), true)
			elif mini_idx >= 0:
				JefesVista.dibujar_minijefe(self, mini_idx, pies+Vector2(49*j,-3*j), alto * float(Mundo.zona_info(zona).lider.get("escala", 1.20)) * 0.90, giro, modo_reg, t_anim, Color(1.,.28,.12,.24-.06*j), true)
			else:
				_figura(pies+Vector2(49*j,-3*j),alto,giro,fase,Color(1.,.28,.12,.31-.07*j))
	if reg_idx >= 0:
		var esc_reg: float = float(Mundo.zona_info(zona).lider.get("escala", 1.24))
		JefesVista.dibujar(self, reg_idx, pies, alto * esc_reg * 0.92, giro, modo_reg, fase, etapa, t_anim, color, reducido)
	elif mini_idx >= 0:
		var esc_m: float = float(Mundo.zona_info(zona).lider.get("escala", 1.20))
		JefesVista.dibujar_minijefe(self, mini_idx, pies, alto * esc_m * 0.90, giro, modo_reg, t_anim, color, reducido)
	else:
		_figura(pies,alto,giro,fase,color)
	_impacto(Vector2(1068,614 if zona < 3 else 575),edad-d.aterrizaje,false)
	_impacto(objetivo,t,doble)
	if doble: _impacto(objetivo,t-16.,false)
	if t >= 0. and t < 16. and not reducido:
		var choque := objetivo-Vector2(0,106)
		var intensidad := 1.-t/16.
		for i in 12:
			draw_circle(choque,i*8,Color(1.,.48,.08,.105*intensidad))
		for i in 13:
			var eje := Vector2.from_angle(3.+i*PI/12.)
			var punta := choque+eje*(66.+(47*i)%93)*sqrt(1.-intensidad)
			draw_line(punta-eje*27,punta,Color(ORO,intensidad),3.)
	if victoria: _impacto(Vector2(pies.x+170,618),final-38.,false)
	_presentacion(edad)
	if aviso:
		_aviso_carga(z.tramo, doble, etapa, 1. + t / d.aviso)

# El aviso forma parte del HUD. El sprite y la cámara no deben tapar el tramo ni la cuenta atrás.
func _aviso_carga(tramo: int, doble: bool, etapa: int, carga: float) -> void:
	var c := clampf(carga, 0.0, 1.0)
	var tono := ROJO if d.ultimo or doble or etapa == 2 else ORO
	var lugar := "PELOTÓN" if d.objetivo <= 155 else "TRAMO %02d" % (tramo + 1)
	var rotulo := "%s  ·  %s%s" % [lugar, d.ataque.to_upper(), " ×2" if doble else ""]
	if d.ultimo: rotulo = "ÚLTIMO GOLPE  ·  " + rotulo
	var tam_r := 24
	var ancho := minf(1504.0, MONO.get_string_size(rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_r).x + 80.0)
	while tam_r > 16 and MONO.get_string_size(rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_r).x > ancho - 68.0:
		tam_r -= 1
	draw_set_transform_matrix(global_transform.affine_inverse())
	var pos := Vector2(48, 177)
	draw_rect(Rect2(pos, Vector2(ancho, 60)), Color("210f1bf5"))
	draw_rect(Rect2(pos, Vector2(ancho, 60)), tono, false, 2)
	draw_rect(Rect2(pos + Vector2(0, 54), Vector2(ancho * c, 6)), tono)
	_rotulo("!", pos + Vector2(17, 44), 53, tono)
	_rotulo(rotulo, pos + Vector2(52, 36), tam_r, HUESO, MONO)
	draw_set_transform_matrix(Transform2D.IDENTITY)
