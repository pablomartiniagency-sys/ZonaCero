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
	reloj.actualizar(60.)
	verificar(sim.instantanea()==fin and sim.extraer_eventos().is_empty(),"Cierre repetido")
	return {"eventos":eventos,"fin":[inicio,fin.paso,fin.estado,fin.vida,fin.monedas,ataques.size()]}

func _initialize() -> void:
	var esperados := {
		"base":[-1,3378,"derrota",0,91,0],
		"carabina":[4187,4961,"derrota",0,125,2],
		"refuerzo":[4172,6056,"derrota",0,97,4],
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
	print("Duelo B01 · ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
