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

func probar_apertura(base: Dictionary) -> void:
	var datos := Catalogo.cargar("apertura_pinar")
	probar(not datos.has("error"), "Configuración inicial")
	if datos.has("error"): return
	var pobre := datos.duplicate(true)
	pobre.ola.saldo = 24
	var sin_fondos := Reloj.new(pobre, SEMILLA).partida
	probar(not sin_fondos.reclutar() and sin_fondos.resumen().monedas == 24 and sin_fondos.preparando(), "Fondos insuficientes")
	for fps in [30,60,120,144]:
		var reloj := Reloj.new(datos, SEMILLA)
		var sim := reloj.partida
		reloj.actualizar(3600.01)
		sim.avanzar()
		probar(sim.preparando() and not sim.terminada() and sim.resumen().paso == 0 and sim.resumen().vida == 0 and sim.resumen().monedas == 75 and sim.extraer_eventos().is_empty(), "Espera sin deuda de tiempo")
		probar(sim.reclutar() and not sim.reclutar(), "Reclutamiento único")
		var compra := sim.extraer_eventos()
		probar(compra.size() == 1 and compra[0].tipo == "recluta" and sim.resumen().monedas == 50 and sim.resumen().vida == 25, "Premio o coste duplicado")
		reloj.actualizar(1./120.)
		probar(sim.resumen().paso == 0, "Se acumuló tiempo anterior al reclutamiento")
		reloj.actualizar(1./120.)
		probar(sim.resumen().disparos == 1 and sim.resumen().monedas == 50, "Primer paso con fuego automático")
		for i in 2000:
			if sim.terminada(): break
			reloj.actualizar(1./fps)
		probar(not sim.reclutar() and sim.instantanea() == base.final and sim.extraer_eventos() == base.eventos, "Combate tras la compra a %d FPS" % fps)
	var crudo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalogo.RUTA))
	for coste in [0,-5,2.1,"25",null]:
		crudo.unidades.voluntario.coste = coste
		probar(Catalogo.resolver(crudo,"apertura_pinar").has("error"),"Coste inválido")
	crudo.unidades.voluntario.coste = 25
	crudo.oleadas.apertura_pinar.reclutar = 1
	probar(Catalogo.resolver(crudo,"apertura_pinar").has("error"),"Modo de inicio inválido")

func _initialize() -> void:
	var datos := Catalogo.cargar("ensayo_pinar")
	if datos.has("error"):
		push_error(datos.error)
		quit(1)
		return
	var base := correr(datos, SEMILLA, [1./60.], false)
	probar_apertura(base)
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
