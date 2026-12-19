extends "res://ensayo/control.gd"

func _ready() -> void:
	super()
	if _config.has("error"):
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
	$Carta.configurar(_config)
	super()
	$Carta.grab_focus()

func reclutar() -> void:
	if reloj and reloj.partida.reclutar():
		_presentar(0.)
		$Pausa.grab_focus()

func _actualizar_interfaz(estado: Dictionary, eventos: Array) -> void:
	var espera := reloj.partida.preparando()
	var fin := reloj.partida.terminada()
	$Carta.actualizar(espera, _config.aliado.vida if espera else estado.vida, estado.monedas)
	$Puesto.set_process(not reloj.pausado)
	$Puesto.actualizar(estado, eventos)
	$Cambiar.visible = espera or fin
	$Marcador.actualizar(estado, _config.ola.cantidad, reloj.pausado, oleada)
	$Pausa.visible = reloj.partida.en_marcha()
	$Pausa.text = "Continuar" if reloj.pausado else "Pausa"
	if fin and not $Repetir.visible:
		$Repetir.show()
		$Repetir.grab_focus()
	elif not fin:
		$Repetir.hide()
