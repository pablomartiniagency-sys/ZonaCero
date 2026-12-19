extends SceneTree
const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
var fallos := 0

func comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func simular(id: String, fps: int) -> Dictionary:
	var reloj := Reloj.new(Catalogo.cargar(id),19026)
	var sim := reloj.partida
	sim.reclutar()
	var eventos := []
	var vida := [14,14,14]
	var golpes := {}
	var muertes := {}
	var tiros := {}
	var brechas := []
	var caido := false
	for i in 45*fps:
		reloj.actualizar(1./fps)
		for e in sim.extraer_eventos():
			eventos.append(e)
			match e.tipo:
				"tiro":
					comprobar(not caido and not tiros.has(e.id), "Disparo tras la caída o duplicado")
					tiros[e.id] = true
				"impacto", "fin_bala":
					var bala: int = e.bala if e.tipo == "impacto" else e.id
					comprobar(tiros.erase(bala), "Proyectil inexistente o resuelto dos veces")
				"baja":
					comprobar(not muertes.has(e.id), "Baja repetida")
					muertes[e.id] = true
				"golpe_muro":
					comprobar(not muertes.has(e.id) and not brechas.has(e.tramo), "Golpe inválido")
					if golpes.has(e.id): comprobar(e.paso-golpes[e.id] == 60, "Cadencia del caminante")
					golpes[e.id] = e.paso
					vida[e.tramo] -= 2
				"brecha":
					comprobar(vida[e.tramo] == 0 and not brechas.has(e.tramo), "Brecha duplicada o anticipada")
					brechas.append(e.tramo)
				"contacto": comprobar(not brechas.is_empty() and not muertes.has(e.id), "Zarpazo sin acceso")
				"caida": caido = true
		var copia := sim.instantanea()
		comprobar(copia.tramos == vida, "Daño fuera del tramo atacado")
		copia.tramos[0] = -1
		if sim.terminada(): break
	var final := sim.instantanea()
	comprobar(final.balas.is_empty() and tiros.is_empty(), "Proyectiles pendientes")
	comprobar(final.monedas == 50+muertes.size() and muertes.size() == final.bajas, "Pago por baja")
	if id == "asedio_pinar":
		comprobar(final.estado == "derrota" and final.vida == 0 and final.tramos == [6,0,0] and brechas == [2,1], "Dos brechas y un tramo en pie")
	else:
		comprobar(final.estado == "despejado" and final.vida == 25 and final.tramos == [14,8,2], "Patrulla con daños")
	reloj.actualizar(10.)
	comprobar(final == sim.instantanea() and sim.extraer_eventos().is_empty(), "Cierre único")
	print(id," · ",fps," FPS · paso ",final.paso," · tramos ",final.tramos," · ",final.estado)
	return {"estado":final,"eventos":eventos}

func ultimo_disparo() -> void:
	# Bala lenta, atacante rápido y un solo punto de vida a cada lado.
	var datos := Catalogo.cargar("asedio_pinar")
	datos.ola.cantidad = 1
	datos.aliado.vida = 1
	datos.muro.resistencia = 1
	datos.enemigo.vida = 1
	datos.enemigo.avance = 1500
	datos.enemigo.intervalo = 1
	datos.arma.avance = 20
	var reloj := Reloj.new(datos,19026)
	var sim := reloj.partida
	sim.reclutar()
	sim.avanzar()
	var inicio := sim.instantanea()
	comprobar(inicio.vida == 1 and inicio.tramos == [1,0,1], "El daño sobrante se descarta")
	sim.avanzar()
	var baja := sim.instantanea()
	comprobar(baja.vida == 0 and baja.balas.size() == 1 and not sim.terminada(), "El disparo sobrevive")
	reloj.pausado = true
	reloj.actualizar(3.)
	comprobar(sim.instantanea() == baja, "Pausa con bala pendiente")
	reloj.pausado = false
	reloj.actualizar(1.)
	var final := sim.instantanea()
	comprobar(final.paso == 4 and final.estado == "derrota" and final.disparos == 1 and final.bajas == 1 and final.monedas == 51 and final.balas.is_empty(), "Baja póstuma y derrota")
	var orden := []
	for e in sim.extraer_eventos(): orden.append(e.tipo)
	comprobar(orden == ["recluta","entrada","tiro","golpe_muro","brecha","contacto","caida","impacto","baja","derrota"], "Secuencia de la última bala")
	print("Última bala · ", orden)

func _initialize() -> void:
	for id in ["patrulla_pinar","asedio_pinar"]:
		var base := simular(id,60)
		for fps in [30,120,144]:
			comprobar(base == simular(id,fps), "Cambio según FPS")
	ultimo_disparo()
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalogo.RUTA))
	for rutas in [[],[3],[-1],[1.5],["1"]]:
		raw.oleadas.asedio_pinar.rutas = rutas
		comprobar(Catalogo.resolver(raw,"asedio_pinar").has("error"), "Ruta inválida")
	raw.oleadas.asedio_pinar.rutas = [1]
	for frente in [[1,2,3], [230,210,400], [230,340], [230,340,1500]]:
		raw.barricadas.sacos.frente = frente
		comprobar(Catalogo.resolver(raw,"asedio_pinar").has("error"), "Geometría inválida")
	print("Barricada · ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
