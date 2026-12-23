extends SceneTree
## Las dos configuraciones de cada clase se enfrentan al mismo frente con la misma semilla.
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const H := preload("res://datos/habilidades_clases.gd")
const Evo := preload("res://vista/defensor_evo.gd")
var fallos := 0

func comprobar(ok: bool, mensaje: String) -> void:
	if not ok:
		push_error(mensaje)
		fallos += 1

func _init() -> void:
	_comprobar_carabina()
	for clase in H.CLASES:
		var nodos: Array = H.ARBOLES[clase].nodos
		comprobar(nodos.size() == 25 and H.ARBOLES[clase].por_id.size() == 25, clase + " · catálogo")
		for rama in 3:
			var inicio: int = rama * 8
			var ruta: Array = []
			for i in [0, 1, 4, 5, 6, 7]:
				var id: String = nodos[inicio + i].id
				comprobar(H.disponible(clase, id, ruta), clase + " · desvío " + id)
				ruta.append(id)
			comprobar(H.validar_guardado({clase: ruta}), clase + " · rama alternativa")
			comprobar(H.validar_guardado({clase: [ruta[0], ruta[1], ruta[5]]}), clase + " · maestría de 0.6")
		var a := probar(clase, 0)
		var b := probar(clase, 2)
		comprobar(a != b, clase + " · ambas rutas deben tener efectos medibles")
		print(clase, " · disparos, daño, vida y muro ", a, " / ", b)
	print("J04 · 125 nodos · 10 configuraciones · %d fallos" % fallos)
	quit(0 if fallos == 0 else 1)

func _comprobar_carabina() -> void:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.preparar_zona_mundial(11, false)
	comprobar(p.comprar_pieza_campana("voluntario", "arma1"), "Equipar la carabina con monedas")
	for id in ["apoyo", "pulso", "mira"]:
		comprobar(p.invertir(id), "Ruta de la carabina · " + id)
	var antes := p._arma_voluntario().duplicate()
	comprobar(p.invertir("fusil"), "Mejorar el arma ya equipada")
	var reforzada := p._arma_voluntario()
	comprobar(reforzada.dano > antes.dano and reforzada.perforacion == antes.perforacion + 1, "Sinergia entre Equipo y H")
	comprobar(p.devolver() and p._arma_voluntario() == antes, "Al devolver el punto se mantiene la pieza pagada")

func probar(clase: String, rama: int) -> Array:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	var nodos: Array = H.ARBOLES[clase].nodos
	p.preparar_zona_mundial(11, false)
	comprobar(not p.aprender_habilidad_clase(clase, nodos[0].id), "Clase aún oculta")
	p.descubrimiento.conocidas.append(clase)
	p._incorporar_clase_campana(clase)
	var antes := p._puntos()
	var final: String = nodos[24].id
	comprobar(not p.aprender_habilidad_clase(clase, final), "Evolución sin requisitos")
	comprobar(not p.aprender_habilidad_clase(clase, nodos[7].id), "Maestría sin requisitos")
	for r in [rama, 1]:
		var meta: String = nodos[r * 8 + 7].id
		var ruta := H.ruta_hasta(clase, meta, p._talentos_clases.get(clase, []))
		comprobar(ruta.size() == 6, "Longitud de la ruta " + meta)
		for id in ruta:
			comprobar(p.aprender_habilidad_clase(clase, id), "Aprender " + id)
			comprobar(not p.aprender_habilidad_clase(clase, id), "Compra repetida " + id)
		if r == rama:
			comprobar(not p.aprender_habilidad_clase(clase, final), "Una maestría no basta")
			comprobar(p.aprender_habilidad_clase(clase, "devolver") and p._puntos() == antes - 5, "Deshacer " + meta)
			comprobar(p.aprender_habilidad_clase(clase, meta), "Reaprender " + meta)
	comprobar(p.aprender_habilidad_clase(clase, final) and p._puntos() == antes - 12, "Aspecto gratuito " + clase)
	var lista: Array = p._talentos_clases[clase]
	comprobar(Evo.resolver_etapa(clase, {}, [], lista) == "solar", "Aspecto definitivo " + clase)
	comprobar(Evo.dominio_activo(clase, [], lista) and not Evo.dominio_activo(clase, [], lista.slice(0, -1)), "Insignia " + clase)
	comprobar(Evo.complementos_activos(clase, {}, [], lista).size() >= 3, "Complementos " + clase)
	comprobar(H.validar_guardado(p._talentos_clases), "Ruta válida " + clase)
	for paso in 360: p.avanzar()
	comprobar(not p.aprender_habilidad_clase(clase, "devolver"), "No devolver tras disparar")
	var d: Dictionary = p._defensores[1]
	comprobar(d.disparos > 0 and d.dano > 0, "Participar en el combate " + clase)
	return [d.disparos, d.dano, d.vida, p._datos.muro.resistencia]
