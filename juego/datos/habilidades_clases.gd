extends RefCounted
## Tres ramas por clase. Tras el segundo nodo se puede elegir cualquiera de dos
## rutas de dos mejoras, que vuelven a reunirse antes de la maestría.
const CLASES := ["exploradora", "cazador", "soldado", "francotiradora", "comando"]
const COLORES_RAMA := [Color("ffbf54"), Color("72dcff"), Color("84e7bf"), Color("ffe89e")]
const PUNTOS_POR_ZONA := 4
const MAESTRIAS := [7, 15, 23]
const EVOLUCION := 24

# Se conservan los identificadores de 0.6, incluidas las maestrías ya pagadas.
# Cada fila contiene id, nombre, complemento visible y efecto en la simulación.
const FICHAS := {
	"exploradora": [
		["exp_p1", "Ojo de águila", "arma1", {"dano_pct": 20}],
		["exp_p2", "Doble tiro", "dispersion", {"doble_cada_4": 1}],
		["exp_diana", "Diana", "punteria", {"corredor_pct": 25}],
		["exp_silenciador", "Silenciador", "arma2", {"perf": 1}],
		["exp_seguimiento", "Seguimiento", "cadencia", {"cadencia_pct": 8}],
		["exp_foco", "Diana fija", "punteria", {"blindado_pct": 25}],
		["exp_eco", "Eco", "dispersion", {"dano_pct": 10}],
		["exp_p3", "Intercepción", "quemadura", {"corredor_pct": 40, "freno_pasos": 90}],

		["exp_r1", "Marca táctica", "punteria", {"marca_pasos": 180}],
		["exp_r2", "Aguja", "arma2", {"perf": 1}],
		["exp_baliza", "Baliza", "cadencia", {"cadencia_pct": 8}],
		["exp_red", "Red trampa", "dispersion", {"freno_pasos": 120}],
		["exp_rastro", "Rastro", "arma1", {"herido_pct": 15}],
		["exp_remate", "Cacería", "quemadura", {"marcado_pct": 30}],
		["exp_grupo", "Batida", "dispersion", {"dano_pct": 8}],
		["exp_r3", "Rastro letal", "quemadura", {"herido_pct": 35}],

		["exp_m1", "Gatillo", "cadencia", {"cadencia_pct": 12}],
		["exp_m2", "Paso firme", "armadura", {"vida": 10}],
		["exp_flanqueo", "Flanqueo", "arma1", {"cercano_pct": 20}],
		["exp_alambre", "Alambre", "dispersion", {"muro_pv": 4}],
		["exp_aguante", "Aguante", "armadura", {"vida": 8}],
		["exp_escape", "Repliegue", "punteria", {"brecha_pct": 35}],
		["exp_cinta", "Cinta ligera", "arma2", {"dano_pct": 10}],
		["exp_m3", "Fuego rápido", "cadencia", {"cadencia_pct": 15}],
		["exp_evo", "Lince", "combo", {"dano_pct": 15, "perf": 1, "marca_pasos": 240}],
	],
	"cazador": [
		["caz_c1", "Postas", "arma1", {"dano_pct": 20}],
		["caz_c2", "Abanico", "dispersion", {"postas_extra": 2}],
		["caz_cobre", "Cobre", "punteria", {"cercano_pct": 20}],
		["caz_doble", "Doble cañón", "arma2", {"postas_extra": 1}],
		["caz_estria", "Estrías", "arma2", {"ignora_blindaje": 50}],
		["caz_flecha", "Flechettes", "quemadura", {"blindado_pct": 35}],
		["caz_tubo", "Tubo corto", "cadencia", {"cadencia_pct": 8}],
		["caz_c3", "Perforante", "arma2", {"perf": 1}],

		["caz_z1", "Chaleco", "armadura", {"vida": 12}],
		["caz_z2", "Escudo", "armadura", {"muro_pv": 4}],
		["caz_estribo", "Estribo", "punteria", {"intacto_pct": 15}],
		["caz_sacos", "Parapeto", "dispersion", {"muro_pv": 6}],
		["caz_hombrera", "Hombrera", "armadura", {"vida": 10}],
		["caz_feroz", "Acorralado", "arma1", {"brecha_pct": 40}],
		["caz_aguante", "Aguante", "cadencia", {"cadencia_pct": 6}],
		["caz_z3", "Piel de acero", "armadura", {"vida": 16, "cura_10": 4}],

		["caz_b1", "Recarga", "cadencia", {"cadencia_pct": 12}],
		["caz_b2", "A bocajarro", "punteria", {"cercano_pct": 35}],
		["caz_cepo", "Cepo", "dispersion", {"freno_pasos": 90}],
		["caz_jauria", "Jauría", "arma1", {"corredor_pct": 35}],
		["caz_lobo", "Olfato", "arma2", {"herido_pct": 15}],
		["caz_rugido", "Rugido", "quemadura", {"marca_pasos": 60}],
		["caz_garra", "Garra", "arma1", {"dano_pct": 10}],
		["caz_b3", "Sangrado", "quemadura", {"fuego_dano": 2, "fuego_pasos": 180}],
		["caz_evo", "Muralla", "combo", {"postas_extra": 1, "cercano_pct": 20, "muro_pv": 6}],
	],
	"soldado": [
		["sol_k1", "Tambor", "cadencia", {"cadencia_pct": 12}],
		["sol_k2", "Ráfaga de 4", "dispersion", {"rafaga_extra": 1}],
		["sol_escape", "Escape de gas", "arma1", {"dano_pct": 10}],
		["sol_cinta", "Cinta larga", "cadencia", {"rafaga_extra": 1}],
		["sol_cierre", "Cierre", "punteria", {"cadencia_pct": 8}],
		["sol_plomo", "Plomo", "arma2", {"cercano_pct": 25}],
		["sol_pulso", "Estabilizador", "armadura", {"intacto_pct": 12}],
		["sol_k3", "Sin tregua", "dispersion", {"cadencia_pct": 15}],

		["sol_s1", "Trazadoras", "arma1", {"dano_pct": 18}],
		["sol_s2", "Supresión", "dispersion", {"freno_pasos": 120}],
		["sol_sena", "Señal", "punteria", {"marca_pasos": 90}],
		["sol_presa", "Tiro cruzado", "cadencia", {"marcado_pct": 20}],
		["sol_nucleo", "Núcleo", "arma2", {"ignora_blindaje": 50}],
		["sol_magma", "Incendiaria", "quemadura", {"fuego_dano": 3, "fuego_pasos": 120}],
		["sol_bipode", "Bípode", "armadura", {"blindado_pct": 20}],
		["sol_s3", "Barrido", "arma2", {"perf": 1}],

		["sol_b1", "Casco", "armadura", {"vida": 12}],
		["sol_b2", "Cobertura", "punteria", {"intacto_pct": 20}],
		["sol_trinchera", "Trinchera", "dispersion", {"muro_pv": 5}],
		["sol_guardia", "Guardia", "arma1", {"corredor_pct": 35}],
		["sol_culata", "Culata", "arma2", {"cercano_pct": 20}],
		["sol_refuerzo", "Refuerzo", "armadura", {"vida": 16}],
		["sol_turno", "Relevo", "cadencia", {"cadencia_pct": 8}],
		["sol_b3", "Última línea", "quemadura", {"brecha_pct": 30}],
		["sol_evo", "Bastión", "combo", {"rafaga_extra": 1, "dano_pct": 15, "freno_pasos": 150}],
	],
	"francotiradora": [
		["fra_o1", "Precisión", "arma1", {"dano_pct": 22}],
		["fra_o2", "Punto débil", "punteria", {"blindado_pct": 40}],
		["fra_distancia", "Telémetro", "punteria", {"intacto_pct": 12}],
		["fra_as", "As de tiro", "arma2", {"blindado_pct": 30}],
		["fra_lente", "Lente roja", "dispersion", {"marca_pasos": 120}],
		["fra_binoculo", "Binocular", "cadencia", {"marcado_pct": 35}],
		["fra_contrapeso", "Contrapeso", "armadura", {"cadencia_pct": 7}],
		["fra_o3", "Tiro certero", "quemadura", {"doble_cada_3": 1}],

		["fra_b1", "Calibre .50", "dispersion", {"perf": 1}],
		["fra_b2", "Tungsteno", "arma2", {"dano_pct": 28}],
		["fra_larga", "Larga punta", "arma1", {"perf": 1}],
		["fra_vuelo", "Estela", "quemadura", {"fuego_dano": 6, "fuego_pasos": 180}],
		["fra_pulso", "Pulso", "cadencia", {"cadencia_pct": 9}],
		["fra_hueca", "Punta hueca", "punteria", {"herido_pct": 30}],
		["fra_seca", "Bala seca", "dispersion", {"dano_pct": 12}],
		["fra_b3", "Línea mortal", "quemadura", {"perf": 2}],

		["fra_a1", "Cerrojo", "cadencia", {"cadencia_pct": 14}],
		["fra_a2", "Observadora", "dispersion", {"marca_pasos": 240}],
		["fra_radio", "Radio", "punteria", {"marcado_pct": 20}],
		["fra_retraso", "Inhibidor", "arma2", {"freno_pasos": 180}],
		["fra_abrigo", "Camuflaje", "armadura", {"vida": 12}],
		["fra_guardia", "Vigía", "arma1", {"brecha_pct": 40}],
		["fra_estela", "Contratirador", "punteria", {"corredor_pct": 30}],
		["fra_a3", "Apoyo", "armadura", {"cadencia_pct": 14, "vida": 10}],
		["fra_evo", "Halcón", "combo", {"blindado_pct": 30, "perf": 2, "cadencia_pct": 10}],
	],
	"comando": [
		["com_a1", "Carga", "arma1", {"dano_pct": 20}],
		["com_a2", "Onda", "dispersion", {"radio_extra": 55}],
		["com_mortero", "Mortero", "arma2", {"radio_extra": 35}],
		["com_conmocion", "Conmoción", "armadura", {"freno_pasos": 90}],
		["com_guiada", "Guía láser", "punteria", {"blindado_pct": 25}],
		["com_fragmento", "Fragmentos", "quemadura", {"herido_pct": 30}],
		["com_relevo", "Relevo", "cadencia", {"cadencia_pct": 7}],
		["com_a3", "Obús pesado", "arma2", {"dano_pct": 35}],

		["com_d1", "Napalm", "quemadura", {"fuego_dano": 3, "fuego_pasos": 240}],
		["com_d2", "Rompecorazas", "punteria", {"ignora_blindaje": 100}],
		["com_gel", "Gel", "dispersion", {"fuego_dano": 3, "fuego_pasos": 240}],
		["com_lumbre", "Fuego vivo", "arma2", {"radio_extra": 45}],
		["com_camino", "Bengala", "arma1", {"marca_pasos": 120}],
		["com_aguijon", "Detonador", "cadencia", {"marcado_pct": 30}],
		["com_presion", "Presión", "arma2", {"dano_pct": 10}],
		["com_d3", "Purificador", "quemadura", {"fuego_pct": 50}],

		["com_b1", "Servoarmadura", "armadura", {"vida": 18}],
		["com_b2", "Cargador", "cadencia", {"cadencia_pct": 15}],
		["com_hormigon", "Hormigón", "dispersion", {"muro_pv": 6}],
		["com_foso", "Foso", "arma1", {"cercano_pct": 30}],
		["com_casco", "Casco", "armadura", {"vida": 12}],
		["com_furia", "Represalia", "punteria", {"brecha_pct": 40}],
		["com_guantes", "Guantes", "cadencia", {"cadencia_pct": 8}],
		["com_b3", "Impacto", "dispersion", {"freno_pasos": 120}],
		["com_evo", "Titán", "combo", {"radio_extra": 40, "dano_pct": 25, "ignora_blindaje": 100}],
	],
}

const RAMAS := {
	"exploradora": ["Puntería", "Rastreo", "Movilidad"],
	"cazador": ["Cartucho", "Coraza", "Batida"],
	"soldado": ["Cadencia", "Supresión", "Baluarte"],
	"francotiradora": ["Óptica", "Balística", "Apoyo"],
	"comando": ["Artillería", "Demolición", "Blindaje"]
}

const DESCRIPCIONES := {
	"dano_pct": "+%d %% de daño",
	"cadencia_pct": "−%d %% de intervalo entre disparos",
	"vida": "+%d PV por recluta",
	"muro_pv": "+%d PV por tramo en pie",
	"rafaga_extra": "+%d bala por ráfaga",
	"radio_extra": "+%d de radio de explosión",
	"ignora_blindaje": "Ignora el %d %% de la coraza",
	"corredor_pct": "+%d %% de daño a corredores",
	"blindado_pct": "+%d %% contra blindados y líderes",
	"herido_pct": "+%d %% de daño a heridos",
	"cercano_pct": "+%d %% de daño cerca del muro",
	"intacto_pct": "+%d %% de daño sin brechas",
	"brecha_pct": "+%d %% de daño con brechas",
	"marcado_pct": "+%d %% de daño a blancos marcados",
	"fuego_pct": "+%d %% de daño del napalm",
	"cura_10": "Recupera %d PV cada 10 bajas del pelotón",
}

static var ARBOLES := _crear_arboles()

static func icono(indice: int) -> int:
	if indice == EVOLUCION:
		return 9
	return (indice / 8) * 3 + [0,1,0,1,1,2,1,2][indice % 8]

static func _descripcion(efecto: Dictionary) -> String:
	var lineas := PackedStringArray()
	for clave in efecto:
		var valor: int = efecto[clave]
		match clave:
			"doble_cada_4": lineas.append("Cada cuarto disparo lanza dos balas")
			"doble_cada_3": lineas.append("Cada tercer disparo causa daño doble")
			"marca_pasos": lineas.append("Marca +%s s (+25 %% de daño del pelotón)" % str(valor / 60.0).replace(".", ","))
			"freno_pasos": lineas.append("Frena al blanco +%s s" % str(valor / 60.0).replace(".", ","))
			"fuego_dano": lineas.append("+%d PV de daño/s durante %d s" % [valor * 2, efecto.fuego_pasos / 60])
			"fuego_pasos": continue
			"perf": lineas.append("+%d objetivo%s por proyectil" % [valor, "s" if valor > 1 else ""])
			"postas_extra": lineas.append("+%d posta%s por descarga" % [valor, "s" if valor > 1 else ""])
			_: lineas.append(DESCRIPCIONES[clave] % valor)
	return ". ".join(lineas) + "."

static func _crear_arboles() -> Dictionary:
	const Eq := preload("res://datos/equipo.gd")
	const PASOS := [[], [0], [1], [2], [1], [4], [3, 5], [6]]
	var arboles := {}
	for clase in CLASES:
		var fichas: Array = FICHAS[clase]
		var nodos := []
		var por_id := {}
		for i in fichas.size():
			var rama := i / 8
			var requisitos := []
			var final := i == EVOLUCION
			for indice in (MAESTRIAS if final else PASOS[i % 8]):
				var previo: int = indice if final else rama * 8 + indice
				requisitos.append(fichas[previo][0])
			var fila: Array = fichas[i]
			var nodo := {
				"id": fila[0], "nombre": fila[1], "pieza": fila[2], "efecto": fila[3],
				"desc": _descripcion(fila[3]), "indice": i, "rama": rama, "req": requisitos,
				"coste": 0 if final else 1,
			}
			nodos.append(nodo)
			por_id[nodo.id] = nodo
		arboles[clase] = {
			"titulo": Eq.NOMBRES[clase], "ramas": RAMAS[clase], "nodos": nodos,
			"por_id": por_id, "evolucion_nombre": nodos[EVOLUCION].nombre,
		}
	return arboles

static func ficha_nodo(clase: String, id: String) -> Dictionary:
	return ARBOLES.get(clase, {}).get("por_id", {}).get(id, {})

static func dominios(clase: String, aprendidos: Array) -> int:
	var total := 0
	for i in MAESTRIAS:
		if ARBOLES[clase].nodos[i].id in aprendidos:
			total += 1
	return total

static func disponible(clase: String, id: String, aprendidos: Array) -> bool:
	var n := ficha_nodo(clase, id)
	if n.is_empty() or id in aprendidos:
		return false
	if n.indice == EVOLUCION:
		return dominios(clase, aprendidos) >= 2
	return n.req.is_empty() or n.req.any(func(req): return req in aprendidos)

static func ruta_hasta(clase: String, id: String, aprendidos: Array) -> Array:
	if id in aprendidos:
		return []
	if disponible(clase, id, aprendidos):
		return [id]
	var n := ficha_nodo(clase, id)
	if n.is_empty() or n.indice == EVOLUCION:
		return []
	var corta := []
	for previo in n.req:
		var ruta := ruta_hasta(clase, previo, aprendidos)
		if corta.is_empty() or ruta.size() < corta.size():
			corta = ruta
	return corta + [id]

static func recomendar(clase: String, aprendidos: Array) -> String:
	var nodos: Array = ARBOLES[clase].nodos
	var evolucion: String = nodos[EVOLUCION].id
	if disponible(clase, evolucion, aprendidos):
		return evolucion
	var ruta := []
	for indice in MAESTRIAS:
		var siguiente := ruta_hasta(clase, nodos[indice].id, aprendidos)
		if not siguiente.is_empty() and (ruta.is_empty() or siguiente.size() < ruta.size()):
			ruta = siguiente
	if not ruta.is_empty():
		return ruta.front()
	for n in nodos:
		if disponible(clase, n.id, aprendidos):
			return n.id
	return evolucion

static func validar_guardado(datos: Variant) -> bool:
	if not datos is Dictionary:
		return false
	for clase in datos:
		if clase not in CLASES or not datos[clase] is Array:
			return false
		var aprendidos := []
		for id in datos[clase]:
			if not id is String or id in aprendidos:
				return false
			if not disponible(clase, id, aprendidos):
				# En 0.6 la maestría seguía inmediatamente al segundo nodo.
				var n := ficha_nodo(clase, id)
				if n.is_empty() or n.indice not in MAESTRIAS or ARBOLES[clase].nodos[n.rama * 8 + 1].id not in aprendidos:
					return false
			aprendidos.append(id)
	return true

static func bonos_clase(clase: String, aprendidos: Array) -> Dictionary:
	var bonos := {
		"dano_pct": 0, "cadencia_pct": 0, "perf": 0, "vida": 0, "muro_pv": 0,
		"postas_extra": 0, "rafaga_extra": 0, "radio_extra": 0, "ignora_blindaje": 0,
		"corredor_pct": 0, "blindado_pct": 0, "herido_pct": 0, "cercano_pct": 0,
		"intacto_pct": 0, "brecha_pct": 0, "doble_cada_4": 0, "doble_cada_3": 0,
		"marca_pasos": 0, "freno_pasos": 0, "fuego_dano": 0, "fuego_pasos": 0,
		"fuego_pct": 0, "cura_10": 0, "marcado_pct": 0,
	}
	for id in aprendidos:
		var efecto: Dictionary = ficha_nodo(clase, id).get("efecto", {})
		for clave in efecto:
			if clave in ["fuego_pasos", "ignora_blindaje"]:
				bonos[clave] = maxi(bonos[clave], efecto[clave])
			else:
				bonos[clave] += efecto[clave]
	return bonos
