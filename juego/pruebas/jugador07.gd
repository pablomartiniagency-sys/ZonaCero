extends RefCounted
## Decisiones reproducibles en pruebas, sin alterar saldos ni el reloj de la partida.
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Equipo := preload("res://datos/equipo.gd")
const H := preload("res://datos/habilidades_clases.gd")
const TALENTOS := ["apoyo","pulso","mira","fusil","gatillo","ritmo","carga","punta","polvora","letal","reserva","esquirlas","vigor","blindaje","sacos","bastion","guardia","socorro","temple","salva","acero","placas","nucleo","tungsteno","centinela"]

static func preparar_viaje(p: Partida, fortificar: bool) -> void:
	for i in p.zona:
		p.mundo.recoger_pasiva(i)
	if fortificar and p.zona >= 1:
		for obra in ["era_puesto","era_operaciones","era_mando"]:
			p.construir_obra_campamento(obra)
	p.descubrir_clase_campana()
	var ruta := ["N1","N2A","N2B","N3","O1","O2A","O2B","O3","S1","E1","E2A"]
	if fortificar:
		ruta = ["O1","O2A","O2B","O3","S1","N1","N2A","N2B","N3","P1","E1"]
	for nodo in ruta:
		p.encender_estrella_campana(nodo)

static func decidir(p: Partida, fortificar: bool) -> void:
	if p._puntos() > 0:
		for id in TALENTOS:
			if id not in p._talentos:
				p.invertir(id)
				if p._puntos() == 0:
					break
	for clase in p.descubrimiento.conocidas:
		p.reclutar_clase_campana(clase)
		if p.desplegados_clase(clase) > 0:
			if clase in H.CLASES:
				var lista: Array = p._talentos_clases.get(clase, [])
				for vuelta in 14:
					if lista.size() >= 13: break
					if not p.aprender_habilidad_clase(clase, H.recomendar(clase, lista)): break
					lista = p._talentos_clases[clase]
			for pieza in Equipo.PIEZAS:
				if pieza not in p.armamento.compradas(clase):
					p.comprar_pieza_campana(clase, pieza)
			if fortificar and p.armamento.completo(clase):
				if p.armamento.rama_activa[clase].is_empty():
					p.elegir_rama_campana(clase, "rafaga")
				for id in Equipo.ORDEN_ESPEC:
					if id not in p.armamento.espec[clase].rafaga:
						p.comprar_espec_campana(clase, id)
	if p._tramos.min() < p._datos.muro.resistencia - 8:
		p.invertir("reparar")
