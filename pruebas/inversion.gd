extends SceneTree
const Catalogo := preload("res://datos/catalogo.gd")
const Comparacion := preload("res://simulacion/comparacion.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const SEMILLA := 19026
var fallos := 0

func comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func correr(datos: Dictionary, opcion: String, fps: int, segundo := 1) -> Dictionary:
	var reloj := Reloj.new(datos,SEMILLA)
	var sim := reloj.partida
	comprobar(reloj.iniciar_repeticion(opcion,segundo),"Inicio de la prueba")
	var eventos := []
	for i in 45*fps:
		reloj.actualizar(1./fps)
		eventos.append_array(sim.extraer_eventos())
		if sim.terminada(): break
	var final := sim.instantanea()
	var impactos := {}
	var cerradas := {}
	var entradas := []
	var dano := 0
	var compras := 0
	for e in eventos:
		if e.tipo == "entrada": entradas.append(e)
		if e.tipo == "mejora" or (e.tipo == "recluta" and e.id == 2):
			compras += 1
			comprobar(e.paso == 60*segundo,"Instante de la compra")
		if e.tipo == "fin_bala":
			comprobar(not cerradas.has(e.id),"Final doble")
			cerradas[e.id] = true
		if e.tipo != "impacto": continue
		dano += e.dano
		if not impactos.has(e.bala): impactos[e.bala] = []
		comprobar(not cerradas.has(e.bala) and not e.id in impactos[e.bala],"Impacto repetido")
		impactos[e.bala].append(e.id)
		comprobar(impactos[e.bala].size() <= (2 if opcion == "carabina" else 1),"Perforación")
		if e.restantes == 0: cerradas[e.bala] = true
	comprobar(sim.terminada() and cerradas.size() == final.disparos and dano == final.dano,"Daño y cierre de balas")
	comprobar(compras == (0 if opcion == "base" else 1),"Número de compras")
	comprobar(not sim.invertir("carabina") and not sim.invertir("refuerzo"),"Compra tras finalizar")
	return {"final":final,"eventos":eventos,"entradas":entradas}

func probar_asedio(datos: Dictionary) -> void:
	var tabla := Comparacion.ejecutar(datos,SEMILLA)
	var esperado := [[1574,19,215,69,0],[1090,24,264,71,3],[1041,24,264,43,31]]
	var entradas := []
	comprobar(tabla.size() == 3,"Tabla de estrategias")
	for i in tabla.size():
		var fila: Dictionary = tabla[i]
		var base := correr(datos,fila.opcion,60)
		if i == 0: entradas = base.entradas
		comprobar(base.entradas == entradas and entradas.size() == 24,"Misma horda")
		comprobar([fila.paso,fila.bajas,fila.dano,fila.monedas,fila.coste] == esperado[i],"Referencia "+fila.opcion)
		for clave in base.final:
			comprobar(fila[clave] == base.final[clave],"Tabla y combate "+str(clave))
		for fps in [30,120,144]:
			comprobar(correr(datos,fila.opcion,fps) == base, "Evento distinto a %d FPS" % fps)
		print(fila.opcion," · ",fila.estado," · paso ",fila.paso," · daño ",fila.dano," · saldo ",fila.monedas)
	var mitad := Comparacion.ejecutar(datos,SEMILLA,15)
	comprobar(mitad[1].tramos == [14,10,0] and mitad[2].tramos == [14,12,2],"Brecha a los 15 segundos")
	var tarde := Comparacion.ejecutar(datos,SEMILLA,24)
	comprobar(tarde[1].estado == "derrota" and tarde[1].bajas == 20 and tarde[2].estado == "despejado" and tarde[2].vida == 26,"Decisión a los 24 segundos")
	for s in [15,24]:
		for opcion in ["carabina","refuerzo"]:
			var resultado := correr(datos,opcion,60,s)
			comprobar(resultado.entradas == entradas,"Cambio en la horda por la compra tardía")
			for fps in [30,120,144]:
				comprobar(correr(datos,opcion,fps,s) == resultado,"Variación en compra tardía")
	var dos: Array = tabla[2].defensores
	comprobar(dos.size() == 2 and dos[0].dano > 0 and dos[1].dano > 0 and dos[0].dano+dos[1].dano == 264,"Daño de ambos puestos")

func probar_compras(datos: Dictionary) -> void:
	for opcion in ["refuerzo","carabina"]:
		var coste: int = datos.aliado.refuerzo if opcion == "refuerzo" else datos.mejora.coste
		var justos := datos.duplicate(true)
		justos.ola.saldo = 25+coste
		var sim := Reloj.new(justos,SEMILLA).partida
		comprobar(not sim.invertir(opcion) and sim.reclutar() and sim.invertir(opcion) and sim.resumen().monedas == 0,"Saldo exacto")
		justos.ola.saldo -= 1
		sim = Reloj.new(justos,SEMILLA).partida
		sim.reclutar()
		var antes := sim.instantanea()
		comprobar(not sim.invertir(opcion) and antes == sim.instantanea(),"Fondos insuficientes")
		sim = Reloj.new(datos,SEMILLA).partida
		sim.reclutar()
		sim.avanzar()
		var bala: Dictionary = sim.instantanea().balas[0]
		comprobar(sim.invertir(opcion) and not sim.invertir(opcion) and sim.resumen().monedas == 50-coste,"Compra única")
		comprobar(sim.instantanea().balas[0] == bala,"No modificar disparos anteriores")
		comprobar(sim.invertir("carabina" if opcion == "refuerzo" else "refuerzo"),"Compras compatibles")
		sim.avanzar()
		comprobar(sim.resumen().monedas == 16 and sim.instantanea().balas.back().dano == 9,"Equipo de clase")
	var tardio := Reloj.new(datos,SEMILLA)
	tardio.partida.reclutar()
	for i in 1573: tardio.partida.avanzar()
	tardio.partida.invertir("refuerzo")
	tardio.partida.avanzar()
	var estado := tardio.partida.instantanea()
	comprobar(estado.defensores[0].vida == 0 and estado.defensores[1].vida == 25 and not tardio.partida.terminada(),"Relevo tras la caída")
	var tiros: int = estado.defensores[0].disparos
	tardio.actualizar(10.)
	comprobar(tardio.partida.instantanea().defensores[0].disparos == tiros,"El caído deja de disparar")

func _initialize() -> void:
	var datos := Catalogo.cargar("asedio_pinar")
	probar_asedio(datos)
	probar_compras(datos)
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalogo.RUTA))
	for clave in ["coste","perforacion"]:
		var rota := raw.duplicate(true)
		rota.armas.carabina[clave] = -1
		comprobar(Catalogo.resolver(rota,"asedio_pinar").has("error"),"Dato inválido")
	raw.unidades.voluntario.refuerzo = 0
	comprobar(Catalogo.resolver(raw,"asedio_pinar").has("error"),"Precio inválido")
	print("Inversión · ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
