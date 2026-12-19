extends SceneTree
const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
var errores := 0

func comprobar(bien: bool, mensaje: String) -> void:
	if not bien:
		errores += 1
		push_error(mensaje)

func jugar(config: Dictionary, fps: int, opcion: String) -> Dictionary:
	var reloj := Reloj.new(config,19026)
	var sim := reloj.partida
	reloj.actualizar(3600.)
	comprobar(sim.preparando() and sim.paso_actual() == 0, "Tiempo antes de contratar")
	comprobar(sim.reclutar(), "Reclutamiento")
	var entradas := []
	var eventos := []
	for i in 80*fps:
		if i == 20*fps:
			comprobar(sim.paso_actual() == 1200, "Instante de inversión")
			if opcion in ["carabina","ambas"]: comprobar(sim.invertir("carabina"), "Carabina")
			if opcion in ["refuerzo","ambas"]: comprobar(sim.invertir("refuerzo"), "Refuerzo")
		reloj.actualizar(1./fps)
		for evento in sim.extraer_eventos():
			eventos.append(evento)
			if evento.tipo == "entrada": entradas.append(evento.paso)
		if sim.terminada(): break
	comprobar(entradas[0] == 1 and entradas[18] == 1369 and entradas[38] == 2569, "Inicio de cada fase")
	if sim.resumen().estado == "despejado":
		comprobar(entradas.size() == 78 and entradas.back() == 3544, "Último caminante")
		comprobar(sim.paso_actual() >= 3600, "Victoria prematura")
	var fin := sim.instantanea()
	return {"resultado":[fin.paso,fin.vida,fin.bajas,fin.monedas,fin.tramos],"eventos":eventos}

func _initialize() -> void:
	var config := Catalogo.cargar("minuto_pinar")
	var referencias := {
		"base":[3378,0,41,91,[0,0,0]],
		"carabina":[4187,17,78,125,[6,0,0]],
		"refuerzo":[4172,46,78,97,[14,0,0]],
		"ambas":[3600,50,78,94,[14,14,14]]
	}
	for opcion in referencias:
		var base := jugar(config,60,opcion)
		comprobar(base.resultado == referencias[opcion],opcion)
		for fps in [30,120,144]:
			comprobar(base == jugar(config,fps,opcion), "%s a %d FPS" % [opcion,fps])
	var datos = JSON.parse_string(FileAccess.get_file_as_string(Catalogo.RUTA))
	var ola: Dictionary = datos.oleadas.minuto_pinar
	for clave in ["nombre","intervalo","cantidad"]:
		var rota := datos.duplicate(true) as Dictionary
		rota.oleadas.minuto_pinar.fases[1].erase(clave)
		comprobar(Catalogo.resolver(rota,"minuto_pinar").has("error"), "Falta "+clave)
	ola.duracion = 3543
	comprobar(Catalogo.resolver(datos,"minuto_pinar").has("error"),"Entrada fuera del minuto")
	ola.fases = []
	comprobar(Catalogo.resolver(datos,"minuto_pinar").has("error"),"Fases vacías")
	print("Minuto de El Pinar · ",errores," fallos")
	quit(0 if errores == 0 else 1)
