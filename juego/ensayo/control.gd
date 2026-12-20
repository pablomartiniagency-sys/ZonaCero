extends Node2D
## Conexión compartida entre catálogo, reglas y presentación del frente.
const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const SEMILLA := 19026
@export var oleada := "ensayo_pinar"
var reloj: Reloj
var _config: Dictionary
var _vista: Node2D
signal volver

func _ready() -> void:
	_config = Catalogo.cargar(oleada)
	if _config.has("error"):
		$Repetir.disabled = true
		$Pausa.disabled = true
		push_error(_config.error)
		$Error.text = _config.error
		set_process(false)
		return
	_vista = $Frente
	reiniciar()

func reiniciar() -> void:
	if _config.has("error"): return
	reloj = Reloj.new(_config, SEMILLA)
	_vista.iniciar(SEMILLA, reloj.partida.HZ, _config.ola.cantidad)
	_presentar(0.)

func pausa() -> void:
	if not reloj or not reloj.partida.en_marcha(): return
	reloj.pausado = not reloj.pausado
	_presentar(0.)

func _process(delta: float) -> void:
	if reloj.pausado or reloj.partida.preparando(): return
	reloj.presentar_tiempo(delta)
	_presentar(delta)

func _presentar(delta: float) -> void:
	var sim := reloj.partida
	var estado := sim.instantanea()
	var eventos := sim.extraer_eventos()
	_vista.presentar(estado, eventos, reloj.pausado, delta)
	$Fondo.material.set_shader_parameter("reloj", float(estado.paso)/sim.HZ)
	_actualizar_interfaz(estado, eventos)

func _actualizar_interfaz(_estado: Dictionary, _eventos: Array) -> void:
	$Pausa.disabled = reloj.partida.terminada()
	$Pausa.text = "Continuar" if reloj.pausado else "Pausa"

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE:
				if not reloj or not reloj.partida.en_marcha(): return
				pausa()
			KEY_R: reiniciar()
			KEY_ESCAPE: volver.emit()
			_: return
		get_viewport().set_input_as_handled()
