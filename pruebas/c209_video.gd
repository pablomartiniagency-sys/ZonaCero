extends "res://../pruebas/c20_pinar.gd"
## Repeticiones en memoria. Todos los cortes avanzan la simulación sin omitir pasos.
const Laboratorio := preload("res://../pruebas/c209_laboratorio.gd")
const Cuenta := preload("res://../pruebas/c20_reservas.gd")
var piloto: Laboratorio.Piloto
var fotos := false

func _pausa_video(pasos:int) -> void:
	if fotos:
		fotograma+=pasos
		return
	for i in pasos:
		await physics_frame
		fotograma+=1
		panel.queue_redraw()

func _vista(nombre:String) -> void:
	if not fotos: return
	_presentar()
	for ancho in [800,1280]:
		await _snap_flujo(nombre+"_"+str(ancho),Vector2i(ancho,ancho*9/16))

func _paso_video(mostrar:bool) -> void:
	if mostrar and not fotos:
		await physics_frame
		fotograma+=1
	piloto.actuar(campo)
	gasto_ronda=piloto.gasto
	_paso_combate()
	if mostrar and not fotos: _presentar()

func _tramo(hasta:int,mostrar:=false) -> void:
	while campo.paso<hasta and not campo.fin:
		await _paso_video(mostrar)

func _cerrar(mostrar:bool) -> void:
	print("Z",campo.zona," · ",campo.paso," pasos · ",campo.bajas," bajas · ",campo.aliados,"/",campo.reclutas," vivos · apoyo ",campo.propias," · oro ",campo.oro," · adelantadas ",campo.adelantos)
	_registrar_cierre()
	for i in DURACION:
		if mostrar and not fotos: await physics_frame
		_paso_combate()
		if mostrar and not fotos: _presentar()
	estado="fin"
	aviso=""

func _ruta(progreso:bool) -> void:
	_reiniciar()
	for zona in range(1,5):
		if zona>1: _accion("avanzar")
		if campo.zona!=zona: return quit(1)
		piloto=Laboratorio.Piloto.new(semilla,"mixta","experto","siempre","convoy")
		if zona==4:
			await _vista("preparar")
			if not progreso: await _pausa_video(110)
		_accion("jugar")
		if zona==4:
			await _tramo(485)
			await _tramo(965,not progreso)
			await _tramo(2100)
			await _vista("pueblo")
			await _tramo(2740,true)
			await _tramo(3340)
			var jefe := false
			while not campo.fin and campo.paso<10800:
				await _paso_video(not progreso)
				if campo.jefe_activo and not jefe and campo.pos[campo.JEFE].x<1130:
					jefe=true
					await _vista("carnicero")
		else:
			if progreso and zona==3:
				await _tramo(2410)
				await _tramo(2770,true)
			await _tramo(10800)
		if not campo.fin or not campo.victoria:
			push_error("No se completó Z%d en paso %d"%[zona,campo.paso])
			return quit(1)
		await _cerrar(zona==4 and not progreso)
		if zona==4:
			await _vista("resultado")
			if not progreso: await _pausa_video(150)
		_accion("campamento")
		if progreso:
			_accion("tab2")
			await _pausa_video(173)
			await _vista("grupo%d"%zona)
			if zona==2:
				_accion("tab3")
				await _pausa_video(115)
				await _vista("progreso")
				_accion("especializacion")
				_accion("logistica")
				if not reservas.logistica or not reservas.especializacion: return quit(1)
				await _pausa_video(164)
				await _vista("compras")
				continue
			if zona==3:
				_accion("tab0")
				await _pausa_video(94)
				_accion("aserradero")
				await _pausa_video(110)
				await _vista("aserradero")
		if zona==4:
			_accion("tab2")
			await _vista("veteranos")
			if not progreso: await _pausa_video(235)
			if campo.reclutas!=10 or depositados!=251: return quit(1)
		else:
			piloto.campamento(reservas)
	quit(0)

func _riesgo() -> void:
	for politica in ["siempre","nunca","moderado"]:
		reservas=Cuenta.new()
		aserradero_recuperado=false
		_reiniciar()
		piloto=Laboratorio.Piloto.new(semilla,"mixta","automatico",politica,"convoy")
		_accion("jugar")
		aviso="Sin apoyo manual   ·   "+str({"siempre":"Adelantar siempre","moderado":"Aceptar riesgo medio","nunca":"Esperar siempre"}[politica])
		var visto := false
		var decision := false
		while not campo.fin and campo.paso<10800:
			if not visto and campo.puede_adelantar:
				visto=true
				_presentar()
				await _vista("riesgo_"+politica)
				await _pausa_video(90)
			if politica=="moderado" and not decision and campo.puede_adelantar and campo.riesgo_adelanto()==1:
				decision=true
				_presentar()
				await _vista("momento")
				await _pausa_video(114)
			var mostrar := (visto and campo.paso<990) or (campo.paso>2700 and campo.aliados<2) or campo.jefe_activo or (campo.paso>=2530 and campo.paso<2660)
			await _paso_video(mostrar)
		if not campo.fin: return quit(1)
		await _cerrar(true)
		await _pausa_video(145)
	quit(0)

func _ejecutar() -> void:
	ensayo=true
	_montar_convoy()
	if not arte.cargar() or bases.has(null): return quit(1)
	arte.pivote_torre=bosque.PIVOTE
	hud.torretas=arte.torretas
	arte.era=0
	s=campo
	a=campo
	_montar()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for op in opciones:
		if op.begins_with("--fotos="):
			fotos=true
			capturas_flujo=op.trim_prefix("--fotos=")
			DirAccess.make_dir_recursive_absolute(capturas_flujo)
		if op.begins_with("--semilla="): semilla=int(op.trim_prefix("--semilla="))
	if opciones.has("--riesgo"): await _riesgo()
	else: await _ruta(opciones.has("--progreso"))
