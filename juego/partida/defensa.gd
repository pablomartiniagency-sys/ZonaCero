extends "res://ensayo/control.gd"

var _escenario: Node2D
var _atajo := false

func _ready() -> void:
	if oleada == "duelo_pinar":
		_escenario = preload("res://vista/aserradero.gd").new()
		add_child(_escenario)
		move_child(_escenario,$Frente.get_index())
	super()
	if _config.has("error"):
		$Comparar.hide()
		$Carabina.hide()
		$Refuerzo.hide()
		$Cambiar.hide()
		$Carta.hide()
		$Marcador.hide()
		$Pausa.hide()
		$Repetir.hide()

func cambiar() -> void:
	if not reloj or (not reloj.partida.preparando() and not reloj.partida.terminada()): return
	var id := "patrulla_pinar" if oleada == "asedio_pinar" else "asedio_pinar"
	var datos := Catalogo.cargar(id)
	if datos.has("error"):
		$Error.text = datos.error
		return
	oleada = id
	_config = datos
	reiniciar()

func reiniciar() -> void:
	if _config.has("error"): return
	$Cambiar.text = "Probar patrulla" if oleada == "asedio_pinar" else "Probar asedio"
	$Carabina.configurar(_config)
	$Refuerzo.configurar(_config)
	$Carta.configurar(_config)
	super()
	$Carta.grab_focus()

	if _atajo: _saltar_horda()

func ensayo_duelo() -> void:
	if not reloj: return
	_atajo = true
	_saltar_horda()

func _saltar_horda() -> void:
	# La misma partida de Jugar con ambas compras al segundo 20.
	reloj.partida.reclutar()
	reloj.actualizar(20.)
	reloj.partida.invertir("carabina")
	reloj.partida.invertir("refuerzo")
	reloj.actualizar(38.)
	reloj.partida.extraer_eventos()
	_presentar(0.)
	$Pausa.grab_focus()

func reclutar() -> void:
	if reloj and reloj.partida.reclutar():
		_presentar(0.)
		$Pausa.grab_focus()

func comprar(opcion: String) -> void:
	if reloj.repeticion.is_empty() and reloj.partida.invertir(opcion):
		_presentar(0.)

func comparar() -> void:
	if not reloj or reloj.partida.en_marcha(): return
	for boton in [$Comparar,$Cambiar,$Repetir,$Inicio,$Carta]:
		boton.focus_mode = Control.FOCUS_NONE
	$Resultados.abrir(_config,SEMILLA)

func cerrar_tabla() -> void:
	$Resultados.hide()
	for boton in [$Comparar,$Cambiar,$Repetir,$Inicio,$Carta]:
		boton.focus_mode = Control.FOCUS_ALL
	$Comparar.grab_focus()

func reproducir(opcion: String, segundo: int) -> void:
	cerrar_tabla()
	reiniciar()
	if reloj.iniciar_repeticion(opcion,segundo):
		_presentar(0.)
		$Pausa.grab_focus()

func _input(e: InputEvent) -> void:
	if $Resultados.visible:
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_R]:
			cerrar_tabla()
			if e.keycode == KEY_R: reiniciar()
			get_viewport().set_input_as_handled()
		return
	super(e)

func _actualizar_interfaz(estado: Dictionary, eventos: Array) -> void:
	if _escenario: _escenario.presentar(estado,eventos,reloj.pausado)
	var espera := reloj.partida.preparando()
	var fin := reloj.partida.terminada()
	# Dejar terminar el gesto de reclutamiento antes de cambiar la superficie de compra.
	var opciones: bool = reloj.partida.en_marcha() and reloj.repeticion.is_empty() and estado.vida > 0 and (estado.paso >= 36 or reloj.pausado)
	$Comparar.visible = (espera or fin) and not _config.ola.has("fases")
	$Carabina.visible = opciones
	$Refuerzo.visible = opciones
	$Carta.visible = not opciones
	$Carta.equipo(estado,_config)
	$Carta.actualizar(espera, _config.aliado.vida if espera else estado.vida, estado.monedas)
	if opciones:
		$Carabina.actualizar(estado)
		$Refuerzo.actualizar(estado)
	$Puesto.set_process(not reloj.pausado)
	$Puesto.actualizar(estado, eventos)
	$Cambiar.visible = $Comparar.visible
	$Marcador.actualizar(estado, _config.ola.cantidad, reloj.pausado, oleada, reloj.repeticion, reloj.segundo_compra,
		opciones and not $Carabina.disabled, opciones and not $Refuerzo.disabled)
	$Pausa.visible = reloj.partida.en_marcha()
	$Pausa.text = "Continuar" if reloj.pausado else "Pausa"
	if fin and not $Repetir.visible:
		$Repetir.show()
		$Repetir.grab_focus()
	elif not fin:
		$Repetir.hide()
