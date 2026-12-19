extends SceneTree

const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const SEMILLA := 19026
var fallos := 0

func probar(condicion: bool, mensaje: String) -> void:
	if not condicion:
		fallos += 1
		push_error(mensaje)

func correr(config: Dictionary, semilla: int, tiempos: Array, dibujar := true) -> Dictionary:
	var reloj := Reloj.new(config, semilla)
	var eventos := []
	var fotograma := 0
	while not reloj.partida.terminada() and fotograma < 12000:
		reloj.actualizar(tiempos[fotograma % tiempos.size()])
		if dibujar:
			var foto := reloj.partida.instantanea()
			# Un consumidor hostil tampoco puede modificar el estado de campaña.
			foto.monedas = -1
			if not foto.enemigos.is_empty():
				foto.enemigos[0].vida = 0
			foto.balas.clear()
			eventos.append_array(reloj.partida.extraer_eventos())
		fotograma += 1
	probar(reloj.partida.terminada(), "El ensayo no termina")
	eventos.append_array(reloj.partida.extraer_eventos())
	var final := reloj.partida.instantanea()
	reloj.actualizar(9.0)
	probar(final == reloj.partida.instantanea() and reloj.partida.extraer_eventos().is_empty(), "Doble cierre")
	return {"final": final, "eventos": eventos}

func _initialize() -> void:
	var datos := Catalogo.cargar("ensayo_pinar")
	if datos.has("error"):
		push_error(datos.error)
		quit(1)
		return
	var base := correr(datos, SEMILLA, [1./60.], false)
	print("Referencia sin dibujo · ", base.final, " · eventos ", base.eventos.size())
	probar(base.final.estado == "despejado" and base.final.bajas == 9 and base.final.monedas == 59, "Bajas y saldo")
	for fps in [30, 60, 120, 144]:
		var serie := correr(datos, SEMILLA, [1./fps])
		probar(serie == base, "Diferencia en %d FPS" % fps)
		print(fps, " FPS · paso ", serie.final.paso, " · eventos idénticos ", serie == base)
	probar(correr(datos, SEMILLA, [.003, .127, .0002, .5, .012]) == base, "Intervalos irregulares")
	probar(correr(datos, SEMILLA + 1, [1./60.]).eventos != base.eventos, "Semilla ineficaz")
	var reloj := Reloj.new(datos, SEMILLA)
	reloj.actualizar(1./120.)
	reloj.pausado = true
	reloj.actualizar(123.)
	probar(reloj.partida.resumen().paso == 0, "Avance en pausa")
	reloj.pausado = false
	reloj.actualizar(1./120.)
	probar(reloj.partida.resumen().paso == 1, "Fracción perdida en pausa")
	var debil := datos.duplicate(true)
	debil.arma.intervalo = 200
	debil.aliado.vida = 1
	var derrota := correr(debil, SEMILLA, [1./30.])
	probar(derrota.final.estado == "derrota" and derrota == correr(debil, SEMILLA, [1./120.]), "Derrota")
	var duelo := datos.duplicate(true)
	duelo.ola.cantidad = 1
	duelo.ola.variacion = 0
	duelo.ola.distancia = 47
	duelo.enemigo.vida = duelo.arma.dano
	duelo.enemigo.avance = 50
	duelo.arma.intervalo = 1
	var cruce := correr(duelo, SEMILLA, [.1])
	probar(cruce.final.paso == 2 and cruce.final.vida == 23 and cruce.final.bajas == 1 and cruce.final.monedas == 51, "Cruce y premio único")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalogo.RUTA))
	for clave in ["version", "unidades", "armas", "oleadas"]:
		var otra := raw.duplicate(true)
		otra.erase(clave)
		probar(Catalogo.resolver(otra, "ensayo_pinar").has("error"), "Falta " + clave)
	for valor in [0, -1, 1.5, "6", null]:
		raw.armas.pistola.dano = valor
		probar(Catalogo.resolver(raw, "ensayo_pinar").has("error"), "Valor inválido aceptado")
	raw.armas.pistola.dano = 6
	raw.unidades.voluntario.arma = "ausente"
	probar(Catalogo.resolver(raw, "ensayo_pinar").has("error"), "Referencia rota")
	probar(Catalogo.cargar("inexistente").has("error"), "ID desconocido")
	print("Pruebas del motor · ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)
