extends "res://pruebas/continuar.gd"
## Prueba de campaña con reglas de expedición. Guarda en una carpeta propia.
func carpeta() -> String:
	var id := "%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	for arg in args:
		if arg.begins_with("--serie="): id = arg.sha256_text().left(16)
	var ruta := "user://prueba-exp-"+id
	DirAccess.make_dir_recursive_absolute(ruta)
	return ruta

func foto(nombre: String) -> void:
	if not fotos: return
	await RenderingServer.frame_post_draw
	var ruta := "user://C06-%s-%d.png" % [nombre,get_window().size.x]
	comprobar(get_viewport().get_texture().get_image().save_png(ruta) == OK, ruta)

func avanzar(juego, paso: int) -> void:
	_avanzar(juego,paso)
	juego.set_process(false)

func elegir(juego,id: String) -> void:
	var sim = juego.reloj.partida
	var antes: Dictionary = sim.instantanea()
	pulsar(juego,"Consultas/Acceso1")
	var arbol = juego.get_node("Consultas/Arbol")
	pulsar(arbol,id)
	comprobar(juego.reloj.pausado and sim.instantanea()==antes,"Inspeccionar en pausa")
	pulsar(arbol,"Aprender")
	comprobar(sim.instantanea().puntos==antes.puntos-1 and sim.resumen().monedas==antes.monedas,"Aprender "+id)
	comprobar(arbol.aceptar.disabled,"Evitar doble gasto")
	pulsar(juego,"Consultas/Cerrar")
	comprobar(not juego.reloj.pausado,"Reanudar tras elegir")

func _otras_rutas() -> void:
	var datos = preload("res://datos/catalogo.gd").cargar("expedicion_pinar")
	var ruta := ["vigor","blindaje","sacos","bastion","guardia","socorro","carga","punta","polvora","letal","reserva","esquirlas","centinela"]
	for defensa in [false,true]:
		var reloj = preload("res://simulacion/reloj.gd").new(datos,19026)
		var sim = reloj.partida
		sim.reclutar()
		var reparaciones := 0
		for i in 1200:
			if not sim.en_marcha(): break
			reloj.actualizar(.1)
			sim.extraer_eventos()
			if defensa:
				if not ruta.is_empty() and sim.invertir(ruta.front()): ruta.pop_front()
				sim.invertir("refuerzo")
			elif sim.resumen().monedas>=15:
				var antes: Dictionary = sim.instantanea()
				if sim.invertir("reparar"):
					reparaciones += 1
					var despues: Dictionary = sim.instantanea()
					comprobar(despues.monedas==antes.monedas-15 and antes.tramos!=despues.tramos,"Reparación con coste")
					for j in antes.tramos.size():
						var pv: int = antes.tramos[j]
						comprobar(despues.tramos[j]==(mini(pv+8,antes.resistencia) if pv>0 else 0),"Conservar las brechas")
		if defensa:
			comprobar(ruta.is_empty() and sim.instantanea().parte.sellado and not sim.instantanea().mejorada,"Victoria con pistolas")
		else:
			comprobar(reparaciones>0 and reparaciones<=3,"Usos de reparación")

func _probar_base() -> void:
	var datos = preload("res://datos/catalogo.gd").cargar("expedicion_pinar")
	var formato = preload("res://simulacion/continuidad.gd").new(datos)
	var reloj = preload("res://simulacion/reloj.gd").new(datos,19026)
	var sim = reloj.partida
	var lista = sim.Base.ORDEN
	comprobar(sim.Base.validar(10,lista) and not sim.Base.validar(9,lista) and not sim.Base.validar(10,["academia"]) and not sim.Base.validar(10,["almacen","almacen"]),"Validar base")
	sim.preparar_veterania(10,lista)
	sim.reclutar()
	var s = sim.instantanea()
	comprobar(s.max_vida==33 and s.monedas==10 and s.puntos==1 and s.tramos==[17,17,17],"Seis obras")
	for i in 500:
		reloj.actualizar(.1)
		s = sim.instantanea()
		if sim.invertir("reparar"):
			for j in 3:
				var pv: int = s.tramos[j]
				comprobar(sim.instantanea().tramos[j]==(mini(17,pv+12) if pv>0 else 0),"Taller")
			break
	var vista := {"reposo":false,"reducido":false,"omitir":false,"final":0,"transicion":0,"presion":0}
	var registro = formato.registrar(reloj,vista)
	comprobar(sim.instantanea().reparaciones==1 and formato.recuperar(registro).estado==sim.instantanea(),"Restaurar base")
	registro.base=["academia"]
	comprobar(formato.recuperar(registro).is_empty(),"Descartar datos inválidos")

func _bifurcaciones() -> void:
	var datos = preload("res://datos/catalogo.gd").cargar("expedicion_pinar")
	var t = preload("res://datos/voluntario.gd")
	for i in t.METAS.size():
		comprobar(t.nivel(t.METAS[i]-1)==i and t.nivel(t.METAS[i])==i+1,"Umbral de experiencia")
	for rama in t.SENDAS:
		for via in [2,4]:
			var reloj = preload("res://simulacion/reloj.gd").new(datos,19026)
			var sim = reloj.partida
			sim.reclutar()
			reloj.actualizar(10.)
			var antes=sim.instantanea()
			comprobar(antes.nivel==2 and antes.puntos==2 and antes.xp==antes.dano-66,"Experiencia por daño efectivo")
			for id in [rama[1],rama[via],rama[7],"centinela"]: comprobar(not sim.invertir(id),"Bloqueo de "+id)
			comprobar(sim.invertir(rama[0]) and sim.invertir(rama[1]) and not sim.invertir(rama[via]),"Gastar los dos puntos")
			comprobar(sim.devolver() and sim.devolver() and sim.instantanea()==antes,"Devolver y restaurar "+rama[1])
			sim.invertir(rama[0])
			sim.invertir(rama[1])
			reloj.actualizar(15.)
			comprobar(sim.invertir(rama[via]) and sim.invertir(rama[via+1]),"Bifurcación "+rama[via+1])
			var estado=sim.instantanea()
			comprobar(t.ruta_hasta(rama[7],estado.talentos)==[rama[6],rama[7]] and estado.poder==4 and not sim.invertir("centinela"),"Cuatro puntos sin maestría")
			for k in 220:
				reloj.actualizar(.1)
				sim.invertir("refuerzo")
				if sim.instantanea().puntos>=2: break
			comprobar(sim.invertir(rama[6]) and sim.invertir(rama[7]) and not sim.invertir("centinela"),"Una sola maestría")
			for k in 2: comprobar(sim.devolver(),"Deshacer última pareja")
			comprobar(not sim.devolver() and sim.instantanea().poder==4,"No devolver puntos de pasos anteriores")
			if rama[via+1]=="ritmo": comprobar(estado.arma.intervalo==27 and estado.arma.dano==8,"Ritmo")
			if rama[via+1]=="placas": comprobar(estado.max_vida==47,"Placas")
			if rama[via+1]=="tungsteno": comprobar(estado.arma.perforacion==2,"Tungsteno")

func _probar_regreso() -> void:
	const R=preload("res://simulacion/reloj.gd")
	var datos=preload("res://datos/catalogo.gd").cargar("expedicion_pinar")
	var formato=preload("res://simulacion/continuidad.gd").new(datos)
	var vista={"reposo":false,"reducido":false,"omitir":false,"final":0,"transicion":0,"presion":0}
	var caida=R.new(datos,19026)
	caida.partida.reclutar()
	caida.actualizar(60.)
	var legado=formato.registrar(caida,vista)
	legado.version=4
	for clave in ["progreso","preparando","recogido","rapido","freno"]: legado.erase(clave)
	var antes=caida.partida.instantanea()
	antes.campana=caida.partida.despliegue.estado()
	legado.estado=JSON.stringify(antes).sha256_text()
	for i in 2:
		comprobar(formato.recuperar(legado).get("estado",{})==caida.partida.instantanea(),"Migrar derrota C03 sin acumular")
	var datos_fin=caida.partida.progreso.siguiente(antes.parte)
	for hz in [30,60,120]:
		var r=R.new(datos,19027)
		var sim=r.partida
		comprobar(sim.progreso.cargar(datos_fin,0) and sim.reclutar(),"Recuperar hito")
		for i in hz: r.presentar_tiempo(1./hz)
		comprobar(r.freno>0 and sim.instantanea().puntos==2,"Frenar al ganar dos puntos")
		var base=sim.paso_actual()
		r.pausado=true
		r.presentar_tiempo(.2)
		comprobar(base==sim.paso_actual(),"Pausa durante la recuperación")
		var registro=formato.registrar(r,vista)
		var copia=formato.recuperar(registro)
		comprobar(copia.reloj.freno==r.freno and copia.reloj.pausado and copia.estado==sim.instantanea(),"Guardar el freno")
		registro.progreso.componentes=99
		comprobar(formato.recuperar(registro).is_empty(),"Rechazar saldo imposible")
		r.pausado=false
		for i in hz: r.presentar_tiempo(1./hz)
		comprobar(sim.paso_actual()==base+60,"Ventana de decisión a ×1")
		var normal=R.new(datos,19027)
		normal.partida.progreso.cargar(datos_fin,0)
		normal.partida.reclutar()
		normal.actualizar(sim.paso_actual()/60.)
		comprobar(sim.instantanea()==normal.partida.instantanea(),"Mismos impactos y saldo a cualquier velocidad")
		var limite=R.new(datos,19027)
		limite.partida.progreso.cargar(datos_fin,0)
		limite.partida.reclutar()
		limite.partida.progreso.paso=120
		for i in hz: limite.presentar_tiempo(1./hz)
		comprobar(limite.partida.paso_actual()==170 and not limite.partida.recuperable(),"Detener ×12 en el paso de la caída")
		print("C06 regreso ",hz," Hz · primer segundo ",base," pasos · límite ",limite.partida.paso_actual())

func _probar_campana() -> void:
	var datos=preload("res://datos/catalogo.gd").cargar("expedicion_pinar")
	var formato=preload("res://simulacion/continuidad.gd").new(datos)
	var vista={"reposo":true,"reducido":false,"omitir":false,"final":242,"transicion":1,"presion":1}
	for hito in [0,1,2]:
		var reloj=preload("res://simulacion/reloj.gd").new(datos,19026)
		var sim=reloj.partida
		sim.despliegue.iniciar(hito)
		sim.reclutar()
		comprobar(not sim.alistar("exploradora") and not sim.alistar("descubrir"),"Solo en descanso")
		for paso in [[550,"apoyo"],[550,"pulso"],[1360,"mira"],[1360,"fusil"],[1680,"refuerzo"],[1950,"temple"],[1950,"salva"],[2800,"vigor"],[2800,"blindaje"],[3300,"sacos"],[3300,"bastion"],[4040,"guardia"],[4040,"socorro"]]:
			reloj.actualizar((paso[0]-sim.paso_actual())/60.)
			comprobar(sim.invertir(paso[1]),"Ruta de referencia")
		if hito==2:
			while sim.en_marcha():
				if sim.invertir("reparar"): break
				reloj.actualizar(.05)
		reloj.actualizar(55.)
		comprobar(sim.descansar(),"Acceso al descanso")
		var s=sim.instantanea()
		comprobar(s.campana.primera==(hito==0) and s.campana.meritos==2 and s.campana.componentes==int(hito!=2),"Premio único por liberación")
		print("C06 hito ",hito," · saldo ",s.monedas," · reparaciones ",s.reparaciones)
		if hito==0:
			var viejo=formato.registrar(reloj,vista)
			viejo.version=2
			viejo.erase("hito")
			viejo.erase("alistamiento")
			var referencia=s.duplicate(true)
			referencia.erase("campana")
			referencia.monedas-=18
			referencia.parte.monedas-=18
			viejo.estado=JSON.stringify(referencia).sha256_text()
			for i in 2: comprobar(formato.recuperar(viejo).get("estado",{})==s,"Migrar una victoria de B06.7 una sola vez")
		if hito!=2:
			comprobar(not sim.alistar("exploradora") and sim.alistar("descubrir") and not sim.alistar("descubrir"),"Orden de descubrimiento")
			comprobar(sim.resumen().monedas==172 and sim.alistar("exploradora") and sim.resumen().monedas==12,"Coste en monedas")
		else:
			comprobar(s.monedas==157 and not sim.alistar("exploradora") and s==sim.instantanea(),"Faltan tres monedas")
		var copia=formato.registrar(reloj,vista)
		copia.alistamiento=["descubrir","descubrir"]
		comprobar(formato.recuperar(copia).is_empty(),"Rechazar operaciones repetidas")
		comprobar(formato.recuperar(formato.registrar(reloj,vista)).get("estado",{})==sim.instantanea(),"Restaurar el pelotón")
		var legado=formato.registrar(reloj,vista)
		legado.version=3
		legado.erase("previas")
		legado.erase("record")
		comprobar(formato.recuperar(legado).get("estado",{})==sim.instantanea(),"Migrar descanso de C02")
		comprobar(sim.siguiente() and not sim.siguiente(),"Un solo avance")
		reloj.recuperar_fraccion(0.)
		reloj.pausado=false
		reloj.actualizar(15.)
		if hito==2:
			comprobar(sim.invertir("exploradora") and not sim.invertir("exploradora"),"Reclutar durante la defensa")
		var campo={"reposo":false,"reducido":false,"omitir":false,"final":0,"transicion":0,"presion":0}
		var actual=formato.registrar(reloj,campo)
		comprobar(formato.recuperar(actual).get("estado",{})==sim.instantanea(),"Reanudar oleada mixta")
		actual.previas[0].descanso=false
		comprobar(formato.recuperar(actual).is_empty(),"No viajar sin descanso")
		if hito==2:
			reloj.actualizar(120.)
			comprobar(sim.descansar() and sim.siguiente(),"Segunda transición")
			reloj.recuperar_fraccion(0.)
			reloj.pausado=false
			reloj.actualizar(17.)
			var valle=formato.registrar(reloj,campo)
			for j in 2: comprobar(formato.recuperar(valle).get("estado",{})==sim.instantanea(),"Restaurar Valle Verde tras contratar en combate")
			# Forzar un frente a 1 PV en una copia para verificar el cierre al perder.
			while not sim._duelo and sim.en_marcha(): sim.avanzar()
			sim.progreso.zona=2
			sim.progreso.paso=9000
			var inicio_duelo=sim.paso_actual()
			reloj.presentar_tiempo(.2)
			comprobar(sim.paso_actual()==inicio_duelo+12 and not sim.recuperable(),"Duelo sin acelerar")
			for d in sim._defensores: d.vida=0
			sim._defensores[0].vida=1
			sim._tramos.fill(0)
			while sim.en_marcha(): sim.avanzar()
			comprobar(not sim.instantanea().parte.sellado and not sim.descansar() and not sim.siguiente() and sim.instantanea().campana.meritos==7 and sim.instantanea().campana.bonos==3,"Caer ante el jefe premia tres rondas sin sellar")

func _segundo_clic(posicion:Vector2):
	for presionado in [true,false]:
		var e=InputEventMouseButton.new()
		e.pressed=presionado
		e.double_click=presionado
		e.position=posicion
		e.button_index=MOUSE_BUTTON_LEFT
		get_viewport().push_input(e,true)

func probar(menu) -> void:
	preload("res://pruebas/corredores.gd").probar(self)
	_probar_regreso()
	_probar_campana()
	_bifurcaciones()
	_probar_base()
	_otras_rutas()
	await get_tree().process_frame
	comprobar((menu.carga.is_empty()==("--segunda" not in args)) and AudioServer.is_bus_mute(0),"Perfil aislado y silencioso")
	await foto("Portada")
	if menu.externa:
		comprobar(not menu.get_node("Ensayo").visible and not menu.get_node("Horda").visible and not menu.get_node("Duelo").visible,"Portada sin atajos")
		await foto("Aldeas")
	else:
		var guardada=menu.carga.duplicate(true)
		pulsar(menu,"Duelo")
		comprobar(menu.probador!=null and not menu.ensayo,"Campo de tiro independiente")
		var sala=menu.probador
		sala._elegir(sala._localizar(sala._boton(9).get_center()))
		comprobar(sala.despliegue!=null and sala.despliegue.sim.figuras.size()==350,"Abrir formación completa")
		sala.despliegue._elegir(4)
		sala.despliegue._elegir(7)
		comprobar(not sala.despliegue and menu.carga==guardada,"Volver al pelotón sin modificar la expedición")
		menu.probador._elegir(15)
		menu.probador._process(.2)
		menu.probador._elegir(9)
		menu.probador._elegir(8)
		for frame in 3: await get_tree().process_frame
		comprobar(menu.carga==guardada and not menu.probador and menu.get_node("Duelo").visible,"Volver sin alterar la campaña")
		menu._abrir(preload("res://partida/defensa.tscn"),"Carta",menu.get_node("Horda"),"expedicion_pinar")
		var region=menu.ensayo
		region.ensayo_region()
		region.set_process(false)
		pulsar(region,"Informe/Descubrir")
		pulsar(region,"Informe/Avanzar")
		avanzar(region,1350)
		await foto("Rifle")
		comprobar(region.get_node("Rifle").z_index>region.get_node("Marcador").z_index,"La carta está delante del marcador")
		pulsar(region,"Rifle")
		comprobar(region.reloj.partida.instantanea().defensores.size()==3 and not region.get_node("Rifle").visible and not region._archivo,"Contratar en la oleada sin tocar la campaña")
		await _salir(region)
		var copia: Dictionary = menu.carga.duplicate()
		pulsar(menu,"Ensayo")
		var probador=menu.get_node("Equipo")
		pulsar(probador,"Pausa")
		probador.t=1.5
		for ruta in 3:
			pulsar(probador,"Ruta"+str(ruta))
			for etapa in 6:
				pulsar(probador,"Paso"+str(etapa))
				comprobar(probador.piezas==probador.RUTAS[ruta].slice(0,etapa),"Etapas del probador")
				if fotos: await foto("Equipo%d%d" % [ruta,etapa])
			pulsar(probador,"Anterior")
			comprobar("centinela" not in probador.piezas,"Retroceder")
			pulsar(probador,"Siguiente")
			comprobar("centinela" in probador.piezas,"Avanzar")
		pulsar(probador,"Cerrar")
		await get_tree().process_frame
		comprobar(menu.carga==copia and not menu.ensayo and not menu.probador,"El probador conserva la partida")
		menu.probar_centinela(true)
		var inicio=menu.ensayo
		var arbol_inicial=inicio._consultas.arbol
		var inicial=inicio.reloj.partida.instantanea()
		comprobar(inicial.puntos==2 and inicial.nivel==2 and not inicio._archivo,"Primer nivel en ensayo")
		pulsar(arbol_inicial,"fusil")
		comprobar(arbol_inicial.camino==["apoyo","pulso","mira","fusil"],"Ruta completa")
		for nodo in ["apoyo","pulso"]:
			pulsar(arbol_inicial,nodo)
			pulsar(arbol_inicial,"Aprender")
		await foto("Deshacer")
		for n in 2: pulsar(arbol_inicial,"Deshacer")
		comprobar(inicio.reloj.partida.instantanea()==inicial and not inicio.reloj.partida.devolver(),"Devolución exacta sin duplicar")
		pulsar(inicio,"Consultas/Cerrar")
		await _salir(inicio)
		pulsar(menu,"Horda")
		var demo = menu.ensayo
		comprobar(demo._consultando() and not demo._archivo and demo._consultas.arbol.elegido=="centinela","Ensayo independiente")
		await foto("Ensayo")
		pulsar(demo,"Consultas/Arbol/Voluntario")
		await foto("Atributos")
		pulsar(demo,"Consultas/Arbol/centinela")
		pulsar(demo,"Consultas/Arbol/Aprender")
		pulsar(demo,"Consultas/Cerrar")
		avanzar(demo,4110)
		comprobar("centinela" in demo.reloj.partida.instantanea().talentos,"Equipar en el ensayo")
		await foto("PrimerPlano")
		pulsar(demo,"Consultas/Acceso0")
		await foto("Clase")
		pulsar(demo,"Consultas/Cerrar")
		demo.reiniciar()
		comprobar(demo._consultando() and not demo._consultas.arbol.aceptar.disabled,"Repetir ensayo")
		pulsar(demo,"Consultas/Cerrar")
		await _salir(demo)
		comprobar(menu.carga==copia,"Conservar partida al salir del ensayo")
	if "--segunda" not in args:
		pulsar(menu,"Jugar")
		var prueba = menu.ensayo
		prueba.set_process(false)
		var sim = prueba.reloj.partida
		comprobar(sim.resumen().monedas==30 and sim.preparando(),"Iniciar")
		await foto("Reclutar")
		pulsar(prueba,"Carta")
		avanzar(prueba,60)
		comprobar(sim.resumen().monedas==5 and prueba.get_node("Refuerzo").disabled,"Sin refuerzo inmediato")
		comprobar(not sim.invertir("carabina") and not sim.invertir("fusil") and not sim.invertir("pulso"),"Sin compra directa")
		avanzar(prueba,540)
		var hud=prueba.get_node("Marcador")
		var frente_solo=prueba.get_node("Frente")
		comprobar(frente_solo._rodilla(1) and frente_solo._protegido(1),"El Voluntario se cubre sin esperar al refuerzo")
		comprobar(hud._guia.contains("HABILIDADES") and not prueba.reloj.pausado,"Aviso de nivel sin pausa forzada")
		var reparar=prueba.get_node("Carabina")
		comprobar(reparar.disabled and reparar._recuperable==0,"No ofrecer reparación con la madera intacta")
		await foto("Punto")
		pulsar(prueba,"Consultas/Acceso1")
		await foto("Arbol")
		for id in ["pulso","salva","socorro","esquirlas","ritmo","blindaje","bastion","placas","punta","letal","tungsteno"]:
			pulsar(prueba,"Consultas/Arbol/"+id)
			await foto(id.capitalize())
			comprobar(id in prueba._consultas.arbol.vista and sim.instantanea().talentos.is_empty(),"Inspeccionar sin gastar")
		pulsar(prueba,"Consultas/Arbol/fusil")
		comprobar(prueba._consultas.arbol.aceptar.disabled,"Requisito de Carabina")
		await foto("Bloqueo")
		pulsar(prueba,"Consultas/Arbol/centinela")
		await foto("Vista")
		comprobar(prueba._consultas.arbol.aceptar.disabled and not sim.invertir("centinela"),"Centinela bloqueado")
		pulsar(prueba,"Consultas/Cerrar")
		avanzar(prueba,1950)
		var rotura:Dictionary=sim.instantanea()
		var recuperable:=0
		for pv in rotura.tramos:
			if pv>0: recuperable+=mini(8,rotura.resistencia-pv)
		comprobar(recuperable>0 and reparar._recuperable==recuperable and not reparar.disabled,"La carta muestra los PV recuperables, sin contar brechas")
		await foto("Contacto")
		avanzar(prueba,2800)
		comprobar(sim.terminada() and sim.instantanea().parte.premio==1,"Premio de derrota")
		comprobar(sim.instantanea().campana.meritos==3 and sim.instantanea().campana.componentes==1,"Sin premio de liberación al perder")
		print("C06 derrota ",JSON.stringify(sim.instantanea().parte))
		prueba.set_process(true)
		await _resumen(prueba)
		await foto("Derrota")
		pulsar(prueba,"Informe/Base")
		var base = prueba.get_node("Consultas/Base")
		await foto("Base")
		pulsar(base,"enfermeria")
		comprobar(base.aceptar.disabled,"Requiere botiquín")
		pulsar(base,"botiquin")
		pulsar(base,"Aprender")
		comprobar(base.aceptar.disabled and sim.obras==["botiquin"] and not sim.construir("estacas"),"Respetar coste de la base")
		await foto("Obra")
		pulsar(prueba,"Consultas/Cerrar")
		await _salir(prueba,"Informe/Inicio")
		for i in 2:
			pulsar(menu,"Jugar")
			prueba = menu.ensayo
			comprobar(prueba.reloj.partida.instantanea().parte.premio==1 and prueba.reloj.partida.obras==["botiquin"],"Mismo premio al cargar")
			if i==0: await _salir(prueba,"Informe/Inicio")
		pulsar(prueba,"Informe/Principal")
		prueba.set_process(false)
		sim=prueba.reloj.partida
		comprobar(sim.instantanea().veterania==1 and sim.instantanea().max_vida==28 and sim.instantanea().talentos.is_empty(),"Ventaja entre intentos")
		await foto("Reintento")
		for i in 2:
			await _salir(prueba)
			pulsar(menu,"Jugar")
			prueba=menu.ensayo
			prueba.set_process(false)
			sim=prueba.reloj.partida
			comprobar(sim.preparando() and sim.progreso.derrotas==1 and sim.instantanea().campana.componentes==1,"Reanudar antes de reclutar sin duplicar la derrota")
		pulsar(prueba,"Carta")
		prueba.reloj.presentar_tiempo(.2)
		prueba._presentar(0.)
		comprobar(sim.paso_actual()==144,"Regreso ×12")
		pulsar(prueba,"Regreso")
		prueba.reloj.presentar_tiempo(.2)
		comprobar(sim.paso_actual()==156,"Regreso manual ×1")
		pulsar(prueba,"Regreso")
		avanzar(prueba,620)
		elegir(prueba,"apoyo")
		elegir(prueba,"pulso")
		comprobar(prueba._vista._estado.talentos==["apoyo","pulso"],"Actualizar cuerpo en el frente")
		comprobar(prueba.get_node("Marcador")._guia.begins_with("PULSO FIRME"),"Confirmar el efecto al volver al frente")
		await foto("Muneca")
		comprobar(not sim.invertir("pulso") and not sim.invertir("fusil"),"Sin puntos")
		avanzar(prueba,1580)
		elegir(prueba,"mira")
		elegir(prueba,"fusil")
		avanzar(prueba,1650)
		await foto("Mira")
		avanzar(prueba,1840)
		pulsar(prueba,"Refuerzo")
		avanzar(prueba,2100)
		elegir(prueba,"temple")
		elegir(prueba,"salva")
		avanzar(prueba,2880)
		pulsar(prueba,"Pausa")
		await foto("Salida")
		print("C06 salida ",JSON.stringify(sim.instantanea()).sha256_text()," ",sim.resumen())
		await _salir(prueba)
		if "--salida" in args:
			_terminar()
			return
	pulsar(menu,"Jugar")
	var juego = menu.ensayo
	var partida = juego.reloj.partida
	var estado: Dictionary = partida.instantanea()
	print("C06 recarga ",JSON.stringify(estado).sha256_text()," ",partida.resumen())
	comprobar(juego.reloj.pausado and estado.paso==2880 and estado.veterania==1 and estado.mejorada and estado.talentos==["apoyo","pulso","mira","fusil","temple","salva"] and estado.defensores.size()==2,"Reapertura")
	var frente=juego.get_node("Frente")
	var puesto=juego.get_node("Puesto")
	comprobar(not puesto._reforzado and puesto._frente.size()==3,"Madera al cargar sin Puntal")
	comprobar(frente.identidad(1)==0 and frente.identidad(2)==1 and not frente._fortificado(1),"Dos caras al reanudar, sin sacos antes de Puntal")
	var pie:Vector2=puesto.to_local(frente.to_global(frente._puesto(1)))
	var borde:Vector2=puesto._centro(0)-puesto._tam(0)*Vector2(.5,1.)
	comprobar(frente._protegido(1) and not frente._protegido(2),"Solo el tirador delantero se cubre en la madera")
	comprobar(pie.x < puesto._centro(2).x and pie.y >= puesto._centro(0).y,"El tirador apoya la rodilla tras la barricada 2.5D")
	await foto("Continuar")
	pulsar(juego,"Pausa")
	avanzar(juego,2930)
	elegir(juego,"vigor")
	elegir(juego,"blindaje")
	avanzar(juego,3090)
	await foto("Horda")
	avanzar(juego,3400)
	elegir(juego,"sacos")
	comprobar(puesto._reforzado and puesto._vida==partida.instantanea().tramos,"Puntal refuerza los tramos del escenario")
	elegir(juego,"bastion")
	avanzar(juego,3530)
	comprobar(frente._fortificado(1) and not frente._fortificado(2),"Puntal da cobertura al primer puesto")
	comprobar(pie.is_equal_approx(puesto.to_local(frente.to_global(frente._puesto(1)))),"Reforzar conserva la posición del tirador")
	await foto("Sacos")
	avanzar(juego,4040)
	elegir(juego,"guardia")
	elegir(juego,"socorro")
	pulsar(juego,"Consultas/Acceso1")
	await foto("Ramas")
	var arbol = juego.get_node("Consultas/Arbol")
	pulsar(arbol,"centinela")
	await foto("Centinela")
	var antes: Dictionary = partida.resumen()
	pulsar(arbol,"Aprender")
	comprobar(partida.resumen()==antes and "centinela" in partida.instantanea().talentos and partida.instantanea().puntos==0,"Aspecto sin alterar combate")
	comprobar(not partida.invertir("centinela") and arbol.aceptar.disabled,"Evolución única")
	await foto("Equipado")
	pulsar(juego,"Consultas/Cerrar")
	pulsar(juego,"Consultas/Zoom")
	avanzar(juego,4110)
	await foto("Frente")
	avanzar(juego,4200)
	pulsar(juego,"Pausa")
	estado=partida.instantanea()
	await _salir(juego)
	pulsar(menu,"Jugar")
	juego=menu.ensayo
	partida=juego.reloj.partida
	comprobar(juego.reloj.pausado and estado==partida.instantanea(),"Restaurar Centinela")
	frente=juego.get_node("Frente")
	comprobar(frente.identidad(1)==0 and frente.identidad(2)==1,"Mismos compañeros al restaurar Centinela")
	pulsar(juego,"Pausa")
	avanzar(juego,4750)
	await foto("Duelo")
	avanzar(juego,7200)
	juego.set_process(true)
	await _resumen(juego)
	var parte: Dictionary = partida.instantanea().parte
	print("C06 victoria ",JSON.stringify(parte)," ",partida.compras())
	comprobar(parte.sellado and parte.bajas==180 and parte.premio==2 and parte.vivos>0,"Victoria sobre 180 y líder")
	await foto("Victoria")
	if parte.sellado:
		pulsar(juego,"Informe/Base")
		var taller = juego.get_node("Consultas/Base")
		pulsar(taller,"estacas")
		pulsar(taller,"Aprender")
		pulsar(taller,"taller")
		comprobar(taller.aceptar.disabled and partida.obras==["botiquin","estacas"],"Reservar un punto")
		await foto("Reserva")
		pulsar(juego,"Consultas/Cerrar")
		pulsar(juego,"Informe/Principal")
		await get_tree().create_timer(.8).timeout
		await foto("Descanso")
		pulsar(juego,"Informe/Visita")
		comprobar(not juego.get_node("Visita/Recoger").visible and not juego.reloj.partida.recoger(),"Torre pendiente")
		await foto("Cabana")
		pulsar(juego,"Visita/Cerrar")
		await get_tree().process_frame
		for i in 2:
			await _salir(juego,"Informe/Inicio")
			pulsar(menu,"Jugar")
			juego=menu.ensayo
			comprobar(juego.reloj.partida.en_descanso() and juego.reloj.partida.instantanea().parte==parte,"Premio único")
		var ficha=juego.get_node("Informe")
		var sitio=ficha.get_node("Descubrir").get_global_rect().get_center()
		pulsar(ficha,"Descubrir")
		_segundo_clic(sitio)
		var descubierta=juego.reloj.partida.instantanea()
		comprobar(descubierta.campana.descubierta and descubierta.campana.componentes==1 and descubierta.campana.reserva.is_empty() and descubierta.monedas==172,"Descubrir y doble clic sin reclutar")
		await get_tree().create_timer(.95).timeout
		await foto("Descubierta")
		await _salir(juego,"Informe/Inicio")
		pulsar(menu,"Jugar")
		juego=menu.ensayo
		comprobar(juego.reloj.partida.instantanea()==descubierta,"Descubrimiento persistente")
		ficha=juego.get_node("Informe")
		sitio=ficha.get_node("Reclutar").get_global_rect().get_center()
		pulsar(ficha,"Reclutar")
		_segundo_clic(sitio)
		var contratada=juego.reloj.partida.instantanea()
		comprobar(contratada.monedas==12 and contratada.campana.reserva.size()==1 and not juego.reloj.partida.alistar("exploradora"),"Reclutamiento único")
		await get_tree().create_timer(.95).timeout
		await foto("Reclutada")
		pulsar(ficha,"Corredores")
		var muestra=juego.get_node("Corredores")
		muestra.set_process(false)
		muestra._avanzar(189)
		await foto("LasEras")
		comprobar(muestra.elegido==1 and muestra.parejas[1].especial,"Acceso desde la reserva")
		muestra.botones[0].pressed.emit()
		var t=muestra.paso
		muestra._process(2.)
		muestra.botones[3].pressed.emit()
		comprobar(muestra.elegido==0 and muestra.paso==t and muestra.pausa,"Cambio en el mismo segundo")
		muestra.botones[7].pressed.emit()
		comprobar(muestra.ahorro and not muestra.parejas[1].especial,"Comenzar tras tres reparaciones")
		muestra._avanzar(255)
		comprobar(muestra.parejas[1].especial and muestra.paso<muestra.Eras.PRIMERO,"Recuperar el coste")
		await foto("Ahorro")
		muestra.botones[2].pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
		comprobar(not juego.has_node("Corredores") and juego.reloj.partida.instantanea()==contratada,"Volver sin alterar la campaña")
		for i in 2:
			await _salir(juego,"Informe/Inicio")
			pulsar(menu,"Jugar")
			juego=menu.ensayo
			comprobar(juego.reloj.partida.instantanea()==contratada,"Cargar dos veces tras reclutar")
		pulsar(juego,"Informe/Resumen")
		await get_tree().process_frame
		await get_tree().process_frame
		pulsar(juego,"Informe/Principal")
		await get_tree().process_frame
		await get_tree().process_frame
		for zona in [1,2]:
			pulsar(juego,"Informe/Avanzar")
			partida=juego.reloj.partida
			comprobar(partida.instantanea().total==[180,198,416][zona],"Tamaño de la oleada")
			comprobar(partida.zona==zona and partida.instantanea().defensores.size()==3 and partida.instantanea().talentos==contratada.talentos,"Viajar con el pelotón")
			avanzar(juego,1350 if zona==1 else 1020)
			await foto("Granero" if zona==1 else "Mina")
			pulsar(juego,"Consultas/Acceso2")
			await foto("Estadisticas%d"%zona)
			pulsar(juego,"Consultas/Cerrar")
			while partida.en_marcha() and not partida._duelo:
				juego.reloj.actualizar(.1)
				partida.extraer_eventos()
			if not partida._duelo:
				comprobar(false,"No se alcanzó el duelo")
				_terminar()
				return
			avanzar(juego,partida._duelo.inicio+69)
			await foto("Entrada%d"%zona)
			for indice in ([0] if zona==1 else [0,2,4,5]):
				while partida.en_marcha() and partida._duelo.indice<indice: juego.reloj.actualizar(.05)
				avanzar(juego,partida._duelo.golpe-27)
				await foto("Duelo%d%d"%[zona,indice])
				if indice==0 or indice==2:
					pulsar(juego,"Pausa")
					estado=partida.instantanea()
					for j in 2:
						await _salir(juego)
						pulsar(menu,"Jugar")
						juego=menu.ensayo
						partida=juego.reloj.partida
						comprobar(juego.reloj.pausado and estado==partida.instantanea(),"Restaurar dos veces el ataque")
					pulsar(juego,"Pausa")
				avanzar(juego,partida._duelo.golpe+4)
				await foto("Golpe%d%d"%[zona,indice])
			avanzar(juego,10500)
			juego.set_process(true)
			await _resumen(juego)
			estado=partida.instantanea()
			print("C06 zona ",zona+1," ",partida.resumen()," ",estado.campana)
			comprobar(estado.parte.sellado and estado.vida>0 and estado.campana.meritos==3+2*(zona+1) and estado.campana.componentes==zona+1,"Sellar y premiar")
			await foto("Victoria%d"%zona)
			pulsar(juego,"Informe/Principal")
			await get_tree().create_timer(.9).timeout
			await foto("Descanso%d"%zona)
			if zona==1:
				pulsar(juego,"Informe/Visita")
				await foto("Torre")
				pulsar(juego,"Visita/Recoger")
				estado=partida.instantanea()
				comprobar(estado.campana.taller and not partida.recoger() and not partida.progreso.taller,"Recogida única para la siguiente expedición")
				await foto("Recogida")
				pulsar(juego,"Visita/Cerrar")
				await get_tree().process_frame
				for i in 2:
					var cargada=menu.archivo.cargar()
					comprobar(cargada.estado==estado and not cargada.reloj.partida.recoger(),"Recoger una vez incluso tras dos cargas")
			await _salir(juego,"Informe/Inicio")
			pulsar(menu,"Jugar")
			juego=menu.ensayo
			comprobar(juego.reloj.partida.instantanea()==estado and juego.reloj.partida.en_descanso(),"Recuperar el descanso")
		comprobar(not juego.reloj.partida.siguiente(),"Fin de Aldeas")
		pulsar(juego,"Informe/Repetir")
		var nuevo: Dictionary = juego.reloj.partida.instantanea()
		comprobar(nuevo.campana.descubierta and nuevo.campana.reserva.is_empty() and nuevo.campana.meritos==9 and nuevo.campana.componentes==3,"Conservar clase sin la unidad")
		comprobar(nuevo.proxima==63 and nuevo.campana.descuento,"Taller del Pinar activo")
		await foto("Taller")
		await _salir(juego)
		pulsar(menu,"Jugar")
		juego=menu.ensayo
		juego.set_process(false)
		comprobar(juego.reloj.partida.instantanea()==nuevo,"El taller permanece al volver a abrir")
		pulsar(juego,"Carta")
		avanzar(juego,560)
		comprobar(juego.reloj.partida.instantanea().nivel>=2 and juego.reloj.partida.instantanea().proxima==126,"Segundo umbral con taller")
		for i in 2:
			var activa=menu.archivo.cargar()
			comprobar(activa.reloj.partida.progreso.taller and activa.estado.proxima==126,"Mantener la pasiva en combate sin apilar")
		comprobar(nuevo.veterania==7 and nuevo.puntos==0 and nuevo.max_vida==28 and nuevo.resistencia==17 and nuevo.monedas==30 and nuevo.talentos.is_empty() and nuevo.obras.size()==2 and not nuevo.mejorada,"Veteranía acumulada")
	await _salir(juego)
	var ruta: String = menu.archivo.ruta
	for nombre in [ruta,ruta+".bak"]: DirAccess.remove_absolute(nombre)
	DirAccess.remove_absolute(ruta.get_base_dir())
	_terminar()

func _terminar() -> void:
	print("Prueba C06 · ",errores," fallos · ",get_window().size)
	get_tree().quit(0 if errores==0 else 1)
