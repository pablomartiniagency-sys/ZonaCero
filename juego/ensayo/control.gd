extends Node2D
## Punto de conexión entre catálogo, reglas y presentación del ensayo.
const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const SEMILLA := 19026
var reloj: Reloj
var _config: Dictionary
var _vista: Node2D
signal volver

func _ready() -> void:
	_config = Catalogo.cargar("ensayo_pinar")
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
	if not reloj or reloj.partida.terminada(): return
	reloj.pausado = not reloj.pausado
	_presentar(0.)

func _process(delta: float) -> void:
	if reloj.pausado: return
	reloj.actualizar(delta)
	_presentar(delta)

func _presentar(delta: float) -> void:
	var sim := reloj.partida
	var estado := sim.instantanea()
	_vista.presentar(estado, sim.extraer_eventos(), reloj.pausado, delta)
	$Pausa.disabled = sim.terminada()
	$Pausa.text = "Continuar" if reloj.pausado else "Pausa"
	$Fondo.material.set_shader_parameter("reloj", float(estado.paso)/sim.HZ)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: pausa()
			KEY_R: reiniciar()
			KEY_ESCAPE: volver.emit()
			_: return
		get_viewport().set_input_as_handled()
