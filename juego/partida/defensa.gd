extends "res://ensayo/control.gd"

func _ready() -> void:
	super()
	if _config.has("error"):
		$Carta.hide()
		$Marcador.hide()
		$Pausa.hide()
		$Repetir.hide()

func reiniciar() -> void:
	if _config.has("error"): return
	$Carta.configurar(_config)
	super()
	$Carta.grab_focus()

func reclutar() -> void:
	if reloj and reloj.partida.reclutar():
		_presentar(0.)
		$Pausa.grab_focus()

func _actualizar_interfaz(estado: Dictionary) -> void:
	var espera := reloj.partida.preparando()
	var fin := reloj.partida.terminada()
	$Carta.actualizar(espera, _config.aliado.vida if espera else estado.vida, estado.monedas)
	$Puesto.set_process(not reloj.pausado)
	$Marcador.actualizar(estado, _config.ola.cantidad, reloj.pausado)
	$Pausa.visible = reloj.partida.en_marcha()
	$Pausa.text = "Continuar" if reloj.pausado else "Pausa"
	if fin and not $Repetir.visible:
		$Repetir.show()
		$Repetir.grab_focus()
	elif not fin:
		$Repetir.hide()
