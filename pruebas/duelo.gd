extends SceneTree
const C := preload("res://datos/catalogo.gd")
const R := preload("res://simulacion/reloj.gd")
var fallos := 0

func verificar(ok: bool, mensaje: String) -> void:
	if not ok:
		push_error(mensaje)
		fallos += 1

func partida(config: Dictionary, fps: int, opcion: String) -> Dictionary:
	var reloj := R.new(config,19026)
	var sim := reloj.partida
	sim.reclutar()
	var eventos := []
	var avisos := []
	var ataques := []
	var bajas := 0
	var inicio := -1
	var abatido := -1
	var cerradas := {}
	for frame in 110*fps:
		if frame == 20*fps:
			if opcion in ["ambas","carabina"]: sim.invertir("carabina")
			if opcion in ["ambas","refuerzo"]: sim.invertir("refuerzo")
		reloj.actualizar(1./fps)
		for evento in sim.extraer_eventos():
			eventos.append(evento)
			match evento.tipo:
				"baja": bajas += 1
				"duelo":
					verificar(inicio == -1 and bajas == 78 and evento.paso >= 3600, "Entrada anticipada o duplicada")
					inicio = evento.paso
				"salto": verificar(evento.paso == inicio+50,"Salida del aserradero")
				"aterrizaje": verificar(evento.paso == inicio+84,"Aterrizaje")
				"aviso_lider":
					verificar(evento.id == avisos.size() and evento.paso > inicio+84,"Orden de los avisos")
					avisos.append(evento.paso)
					reloj.pausado = true
					var copia := sim.instantanea()
					reloj.actualizar(90.)
					verificar(sim.instantanea() == copia and sim.extraer_eventos().is_empty(),"Pausa altera el duelo")
					reloj.pausado = false
				"ataque_lider":
					verificar(evento.id == ataques.size() and evento.paso == avisos[evento.id]+config.lider.ataques[evento.id].aviso,"Golpe mal sincronizado")
					ataques.append(evento.paso)
				"abatido":
					verificar(abatido == -1 and sim.en_marcha(),"Cerrar antes del último golpe")
					abatido = evento.paso
				"impacto":
					verificar(not cerradas.has(evento.bala),"Impacto después del fin")
					if evento.restantes == 0: cerradas[evento.bala] = true
				"fin_bala":
					verificar(not cerradas.has(evento.id),"Bala resuelta dos veces")
					cerradas[evento.id] = true
		if sim.terminada(): break
	var fin := sim.instantanea()
	verificar(sim.terminada() and cerradas.size()==fin.disparos and fin.balas.is_empty(),"Fin de los proyectiles")
	verificar(avisos.size()==ataques.size(),"Ataque sin resolver")
	if abatido > 0:
		verificar(ataques.size()==4 and ataques.back()>abatido and fin.duelo.jefe.vida == 0,"Contraataque")
		verificar(fin.dano == 78*11+342,"Daño efectivo al minijefe")
	var victoria: bool = opcion == "ambas"
	var sellos := eventos.filter(func(e): return e.tipo == "sellado")
	verificar(sellos.size() == (1 if victoria else 0) and fin.parte.sellado == victoria,"Sellado único")
	verificar(fin.parte.perdidas == {"base":91,"refuerzo":97,"carabina":125,"ambas":0}[opcion], "Pérdida de saldo")
	verificar(fin.parte.monedas == fin.monedas and fin.parte.bajas == bajas and fin.parte.vida == fin.vida, "Parte real")
	verificar(sim.descansar() == victoria and not sim.descansar() and sim.en_descanso() == victoria,"Descanso único")
	var copia_final := sim.instantanea()
	copia_final.parte.sellado = not victoria
	copia_final.parte.tramos.clear()
	verificar(not sim.invertir("carabina") and not sim.reclutar(), "No hay compras de combate tras el cierre")
	reloj.actualizar(60.)
	verificar(sim.instantanea()==fin and sim.extraer_eventos().is_empty(),"Cierre repetido")
	return {"eventos":eventos,"fin":[inicio,fin.paso,fin.estado,fin.vida,fin.monedas,ataques.size()]}

func golpe_simultaneo() -> void:
	# La décima bala al líder llega en el mismo paso que el segundo ataque.
	var datos := C.cargar("duelo_pinar")
	datos.ola.cantidad = 1
	datos.ola.duracion = 100
	datos.aliado.vida = 10
	datos.lider.vida = 60
	datos.lider.ataques[1].aviso = 185
	var reloj := R.new(datos,19026)
	var sim := reloj.partida
	sim.reclutar()
	reloj.actualizar(15.)
	var eventos := sim.extraer_eventos()
	var finales := eventos.filter(func(e): return e.tipo in ["abatido","caida","derrota"])
	verificar(finales.size()==3 and finales.all(func(e): return e.paso==522), "Caídas simultáneas")
	verificar(not eventos.any(func(e): return e.tipo=="sellado"), "Sellado en empate")
	var f := sim.instantanea()
	verificar(f.estado=="derrota" and f.parte.lider==0 and f.parte.vivos==0 and not f.parte.sellado and not sim.descansar(),"Empate sin supervivientes")
	verificar(f.parte.faltaron==1 and f.monedas==0 and f.parte.perdidas==51, "Informe de empate")
	print("Golpe simultáneo · paso ",f.paso," · ",f.estado)

func _initialize() -> void:
	golpe_simultaneo()
	var esperados := {
		"base":[-1,3378,"derrota",0,0,0],
		"carabina":[4187,4961,"derrota",0,0,2],
		"refuerzo":[4172,6056,"derrota",0,0,4],
		"ambas":[3600,4500,"despejado",25,94,4]}
	var config := C.cargar("duelo_pinar")
	for opcion in esperados:
		var base := partida(config,60,opcion)
		print(opcion," · ",base.fin)
		verificar(base.fin == esperados[opcion],opcion)
		for fps in [30,120,144]:
			verificar(partida(config,fps,opcion) == base, "Eventos distintos a %d FPS" % fps)
	var datos = JSON.parse_string(FileAccess.get_file_as_string(C.RUTA))
	for campo in ["dano","umbral","aviso","nombre"]:
		var rota: Dictionary = datos.duplicate(true)
		rota.lideres.velocista.ataques[1].erase(campo)
		verificar(C.resolver(rota,"duelo_pinar").has("error"),"Ataque sin "+campo)
	datos.lideres.velocista.ataques[3].umbral = 1
	verificar(C.resolver(datos,"duelo_pinar").has("error"),"Contraataque antes de caer")
	print("Duelo y cierre B02 · ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
