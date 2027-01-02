extends SceneTree
## C20.10 · Cinco victorias con una cuenta nueva, sin dinero ni tropas de prueba.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const Laboratorio := preload("res://../pruebas/c209_laboratorio.gd")
var fallos := 0

func comprobar(ok: bool, texto: String) -> void:
	if not ok:
		push_error(texto)
		fallos += 1

func _initialize() -> void:
	_embestidas()
	_ruta()
	print("C20.10 · Valle Verde y Acechador · ",fallos," fallos")
	quit(int(fallos>0))

func _embestidas() -> void:
	# Aísla las decisiones del Acechador incluso si en la ruta real el
	# pelotón alcanza a matarlo antes de terminar el segundo ataque.
	var c := Campo.new()
	c._preparar(19030,5,0,1,1)
	c.salidos=c.JEFE
	c.bajas=c.JEFE
	c._entradas()
	c.pos[c.JEFE]=Vector2(1160,718)
	c.muro[7]=30
	c.muro[12]=60
	var avisos := [0,0]
	var impactos := 0
	var salto := false
	while c.paso<480 and impactos<2:
		c.paso+=1
		var anterior := c.pos[c.JEFE]
		c._marchar()
		comprobar(anterior.distance_to(c.pos[c.JEFE])<12.,"Salto fuera del margen de colisión")
		if c.aviso_carga>0 or (c.cargando and c.pos[c.JEFE]==anterior):
			avisos[impactos]+=1
		if c.retirada!=Vector2.ZERO: salto=true
		if c.ataque[c.JEFE]==c.paso:
			var flanco := 7 if impactos==0 else 12
			comprobar(c.muro[flanco]==0 and c.objetivo_carga.y==c.estacas[flanco].y,"Elección del flanco vulnerable")
			impactos+=1
	comprobar(avisos==[90,54] and impactos==2 and salto,"Dos avisos con retirada intermedia")
	c.iniciar(19026)
	comprobar(c.retirada==Vector2.ZERO and c._primer_flanco==-1 and c.TOTAL==181,"Sin ataques heredados")

func _ruta() -> void:
	var c := Campo.new()
	var r := Reservas.new()
	for zona in range(1,6):
		var ids := PackedInt32Array()
		if zona>1:
			for d in c.reclutas:
				if c.salud[d]>0: ids.append(c.identidad[d])
			var saldo := c.oro
			comprobar(c.continuar(19025+zona) and c.zona==zona and c.oro==saldo and c.identidad==ids,"Viaje con supervivientes y oro")
		comprobar(r.iniciar(c),"Preparación Z%d"%zona)
		if zona==5:
			comprobar(c.LIMITE==10 and c.TOTAL==301 and c._plan.size()==300,"Tamaño del valle")
			comprobar(c.vida_jefe_max==32000 and not c.continuar(19031),"Carga de la quinta defensa")
		var piloto := Laboratorio.Piloto.new(19026,"mixta","experto","siempre","convoy")
		var victimas := {}
		var jefe := false
		var oro := c.oro
		while not c.fin and c.paso<10800:
			piloto.actuar(c)
			c.avanzar()
			for b in c.bajas_paso:
				comprobar(not victimas.has(b.id) and b.id>=0 and b.id<c.TOTAL,"Identificador duplicado o fuera del campo")
				victimas[b.id]=true
			if c.jefe_activo and not jefe:
				jefe=true
				comprobar(c.bajas==c.JEFE and c.vida[c.JEFE]>0,"Líder tras acabar la horda")
		print("Z",zona," · ",c.paso," pasos · ",c.bajas," bajas · ",c.aliados," vivos · oro ",c.oro," · brechas ",c.brechas)
		comprobar(c.fin and c.victoria and c.aliados>0 and jefe and victimas.size()==c.TOTAL and r.resolver(c),"Victoria de la zona %d"%zona)
		if not c.victoria: return
		comprobar(c.oro+piloto.gasto==oro+c.bonus+c.oro_madera+c.JEFE+30,"Caja al finalizar la zona")
		piloto.campamento(r)
	comprobar(r.liberadas==5 and c.continuar(19031),"Valle Verde da paso al puerto")
