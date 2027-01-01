extends "res://../pruebas/c20_pinar.gd"
## Repeticiones de C20.8 sin acceder a perfiles. Los cortes omiten solo dibujo.
const Lab := preload("res://../pruebas/c208_laboratorio.gd")
const Cuenta := preload("res://../pruebas/c20_reservas.gd")
# Reconstrucción del calendario de desbloqueos del vídeo histórico.
func _actualizar_base() -> void:
	var etapa := mini(reservas.liberadas,3)
	if etapa==3 and reservas.chasis==4 and reservas.arma_reforzada: etapa=4
	if bases.is_empty() or etapa_visible==etapa: return
	anterior=refugio
	refugio=bases[etapa]
	etapa_visible=etapa
	cambio_base=fotograma

func _sesion() -> Dictionary:
	var datos := super()
	datos.etapa_video=etapa_visible
	return datos

var piloto: Lab.Piloto
var fotos := false

func _esperar(pasos:int) -> void:
	if fotos:
		fotograma+=pasos
		return
	for i in pasos:
		await physics_frame
		fotograma+=1
		panel.queue_redraw()

func _foto_base() -> void:
	if not fotos: return
	_actualizar_base()
	var nombre := "base_%d"%etapa_visible
	for ancho in [800,1280]:
		await _snap_flujo(nombre+"_"+str(ancho),Vector2i(ancho,ancho*9/16))

func _tramo(hasta:int,mostrar:bool) -> void:
	while campo.paso<hasta and not campo.fin:
		if mostrar:
			await physics_frame
			fotograma+=1
		piloto.actuar(campo)
		gasto_ronda=piloto.gasto
		_paso_combate()
		if mostrar: _presentar()

func _cerrar(mostrar:bool) -> void:
	print("Z",campo.zona," · ",piloto.perfil," · ",campo.paso," pasos · ",campo.bajas," bajas · ",campo.aliados," vivos · apoyo ",campo.propias," · totales ",campo.bajas_acumuladas)
	_registrar_cierre()
	for i in DURACION:
		if mostrar: await physics_frame
		_paso_combate()
		if mostrar: _presentar()
	estado="fin"
	aviso=""

func _salida(ruta:String,estilo:String) -> void:
	piloto=Lab.Piloto.new(semilla,ruta,estilo,"rebaja")
	_accion("jugar")

func _bases() -> void:
	campo.iniciar(semilla)
	estado="campamento"
	await _esperar(175)
	await _foto_base()
	_accion("reiniciar")
	for z in range(1,4):
		if z>1: _accion("avanzar")
		_salida("mixta","experto")
		await _tramo(10800,false)
		if not campo.victoria: return quit(1)
		await _cerrar(false)
		_accion("campamento")
		_accion("tab1")
		await _esperar(156)
		_accion(["motor","blindaje","arma"][z-1])
		if not reservas.convoy[["motor","blindaje","arma"][z-1]]: return quit(1)
		await _esperar(145)
		await _foto_base()
		_accion("tab0")
		_accion("botiquin")
		_accion("ejercito")
		await _esperar(90)
	_accion("tab1")
	_accion("capacidad")
	await _esperar(235)
	await _foto_base()
	if reservas.chasis!=4 or not reservas.arma_reforzada: return quit(1)
	_accion("tab2")
	await _esperar(180)
	_accion("reiniciar")
	if campo.oro!=36 or campo.motor_convoy!=1: return quit(1)
	_salida("mixta","experto")
	await _tramo(335,false)
	await _tramo(730,not fotos)
	quit(0)

func _especialistas() -> void:
	semilla=20035
	_reiniciar()
	for z in range(1,4):
		if z>1: _accion("avanzar")
		_salida("especialistas","experto")
		if z==2:
			await _tramo(300,false)
			_presentar()
			_accion("clases")
			await _esperar(185)
			_accion("pausa")
			await _tramo(2340,false)
			await _tramo(2950,true)
			await _tramo(4110,false)
		if z==3:
			await _tramo(2060,false)
			await _tramo(2650,true)
			await _tramo(3850,false)
		await _tramo(10800,z!=1)
		if not campo.victoria: return quit(1)
		await _cerrar(z!=1)
		if z!=1: await _esperar(118)
		_accion("campamento")
		_accion("tab2")
		await _esperar(195 if z!=3 else 304)
		piloto.campamento(reservas)
	quit(0)

func _apoyo() -> void:
	var rotulos := ["Sin apoyo manual","Apoyo ocasional","Apoyo experto"]
	for i in 3:
		reservas=Cuenta.new()
		aserradero_recuperado=false
		_reiniciar()
		_salida("mixta",Lab.PERFILES[i])
		await _tramo(1260,false)
		aviso="EL PINAR   ·   "+rotulos[i]+"   ·   Semilla "+str(semilla)
		await _tramo(1650,true)
		while not campo.fin and campo.paso<10800:
			await _tramo(campo.paso+1,campo.jefe_activo or campo.aliados<2)
		if not campo.fin: return quit(1)
		await _cerrar(true)
		_accion("bajas")
		await _esperar(174)
	quit(0)

func _ejecutar() -> void:
	ensayo=true
	campo.pasivas=false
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
	if opciones.has("--especialistas"): await _especialistas()
	elif opciones.has("--apoyo"): await _apoyo()
	else: await _bases()
