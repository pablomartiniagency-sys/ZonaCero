extends "res://../pruebas/c20_pinar.gd"
## Repeticiones en memoria. Los cortes omiten el dibujo, nunca pasos de simulación.
const Lab := preload("res://../pruebas/c207_laboratorio.gd")
var piloto: Lab.Piloto
var parada := false

func _esperar(pasos: int) -> void:
	for i in pasos:
		await physics_frame
		fotograma+=1
		panel.queue_redraw()

func _tramo(hasta_paso: int, grabar: bool) -> void:
	while campo.paso<hasta_paso and not campo.fin:
		if grabar:
			await physics_frame
			fotograma+=1
		if parada: _orden_convoy()
		else:
			piloto.actuar(campo)
			gasto_ronda=piloto.gasto
		_paso_combate()
		if grabar: _presentar()

func _cerrar(grabar: bool) -> void:
	if not campo.victoria:
		push_error("La zona no se ha superado")
		quit(1)
		return
	print("C207 Z",campo.zona," paso ",campo.paso," vivos ",campo.aliados," escuderos ",campo.escuderos," oro ",campo.oro," XP ",campo.xp)
	_registrar_cierre()
	for i in DURACION:
		if grabar: await physics_frame
		_paso_combate()
		if grabar: _presentar()
	estado="fin"
	if grabar: await _esperar(135)
	_accion("campamento")

func _ejecutar() -> void:
	ensayo=true
	_montar_convoy()
	if not arte.cargar(): return quit(1)
	arte.pivote_torre=bosque.PIVOTE
	hud.torretas=arte.torretas
	arte.era=0
	s=campo
	a=campo
	_montar()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	parada=opciones.has("--base")
	var eras := opciones.has("--eras")
	escudos=int(parada)
	_reiniciar()
	for zona in range(1,4):
		if zona>1: _accion("avanzar")
		if campo.zona!=zona: return quit(1)
		piloto=Lab.Piloto.new(semilla,"mixta","alta")
		_accion("jugar")
		if parada:
			await _tramo(3330,false)
			await _tramo(10800,true)
			await _cerrar(true)
			await _esperar(155)
			_accion("tab2")
			await _esperar(212)
			_accion("tab1")
			await _esperar(143)
			_accion("motor")
			await _esperar(166)
			_accion("tab0")
			await _esperar(80)
			_accion("ejercito")
			await _esperar(135)
			_accion("avanzar")
			await _esperar(115)
			return quit(0 if campo.zona==2 and campo.motor_convoy==1 and campo.escuderos==1 else 1)
		if eras and zona<3:
			await _tramo(10800,false)
			await _cerrar(false)
			piloto.campamento(reservas)
			continue
		if zona==1:
			await _tramo(1910,false)
			_presentar()
			_accion("clases")
			await _esperar(192)
			_accion("pausa")
			await _tramo(2620,true)
			await _tramo(3150,false)
		elif zona==2:
			await _tramo(2690,false)
			await _tramo(3300,true)
			await _tramo(4140,false)
		else:
			await _tramo(2360,false)
			await _tramo(3180,true)
			await _tramo(3660,false)
		await _tramo(10800,true)
		await _cerrar(true)
		_accion("tab2")
		await _esperar(180)
		if zona>=2: return quit(0 if depositados==181 else 1)
		piloto.campamento(reservas)
