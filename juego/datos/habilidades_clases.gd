extends RefCounted
## Árboles de habilidades tácticas en partida (H) para las 5 clases avanzadas:
## Exploradora (Lince), Cazador (Muralla), Soldado (Bastión), Francotiradora (Halcón) y Comando (Titán).
## Cada clase tiene una constelación compacta y balanceada de 10 estrellas:
## 3 ramas × 3 nodos (1 punto de la bolsa común cada uno) + 1 Evolución definitiva (0 pt al completar 2 ramas).
## Todos los porcentajes son aditivos dentro de su categoría para evitar explosiones multiplicativas.

const CLASES := ["exploradora", "cazador", "soldado", "francotiradora", "comando"]

const COLORES_RAMA := [Color("ffbf54"), Color("72dcff"), Color("84e7bf"), Color("ffe89e")]

## Coordenadas radiales comunes para las 10 estrellas (centro del personaje en Vector2(540, 470)).
## Rama 0 (izquierda), Rama 1 (arriba-izquierda/derecha), Rama 2 (derecha), Evolución (cúspide arriba).
const POSICIONES := [
	# Rama 0 (Oeste · 3 nodos)
	Vector2(410, 480), Vector2(305, 445), Vector2(215, 390),
	# Rama 1 (Sur-Este / Diagonal · 3 nodos)
	Vector2(540, 575), Vector2(445, 650), Vector2(635, 650),
	# Rama 2 (Este · 3 nodos)
	Vector2(670, 480), Vector2(775, 445), Vector2(865, 390),
	# Evolución (Norte · Cúspide)
	Vector2(540, 315),
]

## Estructura de cada estrella:
## id, nombre, rama (0..2 o 3=evolución), req (Array de ids; en evolución requiere >= 2 finales),
## coste (1 o 0 para evolución), desc, efecto (Dictionary).
const ARBOLES := {
	"exploradora": {
		"titulo": "Exploradora",
		"subtitulo": "Rifle de precisión · Caza Corredores",
		"evolucion_nombre": "Lince",
		"ramas": ["Puntería", "Rastreo", "Movilidad"],
		"nodos": [
			{"id": "exp_p1", "nombre": "Ojo Águila", "rama": 0, "req": [], "coste": 1, "desc": "+20 % daño con el rifle.", "efecto": {"dano_pct": 20}},
			{"id": "exp_p2", "nombre": "Disparo Doble", "rama": 0, "req": ["exp_p1"], "coste": 1, "desc": "Cada 4.º disparo dispara 2 balas a la vez.", "efecto": {"doble_cada_4": 1}},
			{"id": "exp_p3", "nombre": "Caza Corredores", "rama": 0, "req": ["exp_p2"], "coste": 1, "desc": "+40 % daño contra Corredores rápidos.", "efecto": {"corredor_pct": 40}},
			{"id": "exp_r1", "nombre": "Marca Táctica", "rama": 1, "req": [], "coste": 1, "desc": "Sus impactos marcan al enemigo (+25 % daño recibido de todo el pelotón durante 3 s).", "efecto": {"marca_pasos": 180}},
			{"id": "exp_r2", "nombre": "Perforación Fina", "rama": 1, "req": ["exp_r1"], "coste": 1, "desc": "+1 perforación en cada disparo.", "efecto": {"perf": 1}},
			{"id": "exp_r3", "nombre": "Rastro Letal", "rama": 1, "req": ["exp_r2"], "coste": 1, "desc": "+35 % daño contra enemigos ya heridos.", "efecto": {"herido_pct": 35}},
			{"id": "exp_m1", "nombre": "Gatillo Ligero", "rama": 2, "req": [], "coste": 1, "desc": "-12 % tiempo entre disparos.", "efecto": {"cadencia_pct": 12}},
			{"id": "exp_m2", "nombre": "Paso Firme", "rama": 2, "req": ["exp_m1"], "coste": 1, "desc": "+10 PV máximos para la Exploradora.", "efecto": {"vida": 10}},
			{"id": "exp_m3", "nombre": "Fuego Rápido", "rama": 2, "req": ["exp_m2"], "coste": 1, "desc": "-15 % tiempo entre disparos.", "efecto": {"cadencia_pct": 15}},
			{"id": "exp_evo", "nombre": "★ Lince", "rama": 3, "req": ["exp_p3", "exp_r3", "exp_m3"], "min_req": 2, "coste": 0, "desc": "Evolución definitiva (requiere 2 ramas completas): +15 % daño, +1 perforación y marca permanente.", "efecto": {"dano_pct": 15, "perf": 1, "marca_pasos": 240}},
		],
	},
	"cazador": {
		"titulo": "Cazador",
		"subtitulo": "Escopeta táctica · Abanico de postas",
		"evolucion_nombre": "Muralla",
		"ramas": ["Cartucho", "Coraza", "Batida"],
		"nodos": [
			{"id": "caz_c1", "nombre": "Postas Pesadas", "rama": 0, "req": [], "coste": 1, "desc": "+20 % daño por cada posta.", "efecto": {"dano_pct": 20}},
			{"id": "caz_c2", "nombre": "Abanico Amplio", "rama": 0, "req": ["caz_c1"], "coste": 1, "desc": "+2 postas por disparo (5 → 7 postas en abanico).", "efecto": {"postas_extra": 2}},
			{"id": "caz_c3", "nombre": "Perdigón Perforante", "rama": 0, "req": ["caz_c2"], "coste": 1, "desc": "+1 perforación en todas las postas.", "efecto": {"perf": 1}},
			{"id": "caz_z1", "nombre": "Chaleco Reforzado", "rama": 1, "req": [], "coste": 1, "desc": "+12 PV máximos para el Cazador.", "efecto": {"vida": 12}},
			{"id": "caz_z2", "nombre": "Escudo del Frente", "rama": 1, "req": ["caz_z1"], "coste": 1, "desc": "+4 PV de resistencia a todos los tramos de barricada.", "efecto": {"muro_pv": 4}},
			{"id": "caz_z3", "nombre": "Piel de Acero", "rama": 1, "req": ["caz_z2"], "coste": 1, "desc": "+16 PV y recupera +4 PV cada 10 bajas.", "efecto": {"vida": 16, "cura_10": 4}},
			{"id": "caz_b1", "nombre": "Recarga Rápida", "rama": 2, "req": [], "coste": 1, "desc": "-12 % tiempo entre escopetazos.", "efecto": {"cadencia_pct": 12}},
			{"id": "caz_b2", "nombre": "Impacto Corto", "rama": 2, "req": ["caz_b1"], "coste": 1, "desc": "+35 % daño a zombis cerca de la barricada.", "efecto": {"cercano_pct": 35}},
			{"id": "caz_b3", "nombre": "Desangrado", "rama": 2, "req": ["caz_b2"], "coste": 1, "desc": "Las postas aplican sangrado continuo (4 PV/s durante 3 s).", "efecto": {"fuego_dano": 4, "fuego_pasos": 180}},
			{"id": "caz_evo", "nombre": "★ Muralla", "rama": 3, "req": ["caz_c3", "caz_z3", "caz_b3"], "min_req": 2, "coste": 0, "desc": "Evolución definitiva (requiere 2 ramas completas): +1 posta extra, +20 % daño cercano y +6 PV a la barricada.", "efecto": {"postas_extra": 1, "cercano_pct": 20, "muro_pv": 6}},
		],
	},
	"soldado": {
		"titulo": "Soldado",
		"subtitulo": "Fusil de asalto · Ráfagas de supresión",
		"evolucion_nombre": "Bastión",
		"ramas": ["Cadencia", "Supresión", "Baluarte"],
		"nodos": [
			{"id": "sol_k1", "nombre": "Tambor Ligero", "rama": 0, "req": [], "coste": 1, "desc": "-12 % pausa entre ráfagas.", "efecto": {"cadencia_pct": 12}},
			{"id": "sol_k2", "nombre": "Ráfaga de 4", "rama": 0, "req": ["sol_k1"], "coste": 1, "desc": "Aumenta la ráfaga de 3 a 4 disparos seguidos.", "efecto": {"rafaga_extra": 1}},
			{"id": "sol_k3", "nombre": "Fuego Incesante", "rama": 0, "req": ["sol_k2"], "coste": 1, "desc": "-15 % pausa entre ráfagas.", "efecto": {"cadencia_pct": 15}},
			{"id": "sol_s1", "nombre": "Munición Trazadora", "rama": 1, "req": [], "coste": 1, "desc": "+18 % daño por bala.", "efecto": {"dano_pct": 18}},
			{"id": "sol_s2", "nombre": "Fuego de Supresión", "rama": 1, "req": ["sol_s1"], "coste": 1, "desc": "Ralentiza un 35 % a los enemigos golpeados durante 2 s.", "efecto": {"freno_pasos": 120}},
			{"id": "sol_s3", "nombre": "Barrido Frontal", "rama": 1, "req": ["sol_s2"], "coste": 1, "desc": "+1 perforación en toda la ráfaga.", "efecto": {"perf": 1}},
			{"id": "sol_b1", "nombre": "Casco Táctico", "rama": 2, "req": [], "coste": 1, "desc": "+12 PV máximos para el Soldado.", "efecto": {"vida": 12}},
			{"id": "sol_b2", "nombre": "Cobertura Cruzada", "rama": 2, "req": ["sol_b1"], "coste": 1, "desc": "+20 % daño mientras la barricada siga sin brechas.", "efecto": {"intacto_pct": 20}},
			{"id": "sol_b3", "nombre": "Última Línea", "rama": 2, "req": ["sol_b2"], "coste": 1, "desc": "+30 % daño si algún tramo entra en brecha.", "efecto": {"brecha_pct": 30}},
			{"id": "sol_evo", "nombre": "★ Bastión", "rama": 3, "req": ["sol_k3", "sol_s3", "sol_b3"], "min_req": 2, "coste": 0, "desc": "Evolución definitiva (requiere 2 ramas completas): +1 disparo por ráfaga (hasta 5), +15 % daño y supresión.", "efecto": {"rafaga_extra": 1, "dano_pct": 15, "freno_pasos": 150}},
		],
	},
	"francotiradora": {
		"titulo": "Francotiradora",
		"subtitulo": "Antimaterial · Rompe Blindados",
		"evolucion_nombre": "Halcón",
		"ramas": ["Óptica", "Balística", "Apoyo"],
		"nodos": [
			{"id": "fra_o1", "nombre": "Mira de Precisión", "rama": 0, "req": [], "coste": 1, "desc": "+22 % daño de francotirador.", "efecto": {"dano_pct": 22}},
			{"id": "fra_o2", "nombre": "Punto Débil", "rama": 0, "req": ["fra_o1"], "coste": 1, "desc": "+40 % daño crítico contra Blindados y Líderes.", "efecto": {"blindado_pct": 40}},
			{"id": "fra_o3", "nombre": "Tiro Certero", "rama": 0, "req": ["fra_o2"], "coste": 1, "desc": "Cada 3.º disparo inflige daño doble.", "efecto": {"doble_cada_3": 1}},
			{"id": "fra_b1", "nombre": "Calibre .50", "rama": 1, "req": [], "coste": 1, "desc": "+1 perforación en línea.", "efecto": {"perf": 1}},
			{"id": "fra_b2", "nombre": "Tungsteno", "rama": 1, "req": ["fra_b1"], "coste": 1, "desc": "+28 % daño base.", "efecto": {"dano_pct": 28}},
			{"id": "fra_b3", "nombre": "Línea Mortal", "rama": 1, "req": ["fra_b2"], "coste": 1, "desc": "+2 perforación adicional: atraviesa filas enteras.", "efecto": {"perf": 2}},
			{"id": "fra_a1", "nombre": "Cerrojo Fluido", "rama": 2, "req": [], "coste": 1, "desc": "-14 % tiempo de recarga.", "efecto": {"cadencia_pct": 14}},
			{"id": "fra_a2", "nombre": "Observadora", "rama": 2, "req": ["fra_a1"], "coste": 1, "desc": "Marca al blanco (+25 % daño recibido del pelotón durante 4 s).", "efecto": {"marca_pasos": 240}},
			{"id": "fra_a3", "nombre": "Fuego de Cobertura", "rama": 2, "req": ["fra_a2"], "coste": 1, "desc": "-14 % tiempo de recarga y +10 PV.", "efecto": {"cadencia_pct": 14, "vida": 10}},
			{"id": "fra_evo", "nombre": "★ Halcón", "rama": 3, "req": ["fra_o3", "fra_b3", "fra_a3"], "min_req": 2, "coste": 0, "desc": "Evolución definitiva (requiere 2 ramas completas): +30 % daño a Blindados, +2 perforación y -10 % recarga.", "efecto": {"blindado_pct": 30, "perf": 2, "cadencia_pct": 10}},
		],
	},
	"comando": {
		"titulo": "Comando",
		"subtitulo": "Lanzagranadas · Explosiones en área",
		"evolucion_nombre": "Titán",
		"ramas": ["Artillería", "Demolición", "Blindaje"],
		"nodos": [
			{"id": "com_a1", "nombre": "Carga Ampliada", "rama": 0, "req": [], "coste": 1, "desc": "+20 % daño explosivo.", "efecto": {"dano_pct": 20}},
			{"id": "com_a2", "nombre": "Onda Expansiva", "rama": 0, "req": ["com_a1"], "coste": 1, "desc": "+55 de radio de explosión (195 → 250).", "efecto": {"radio_extra": 55}},
			{"id": "com_a3", "nombre": "Obús Pesado", "rama": 0, "req": ["com_a2"], "coste": 1, "desc": "+35 % daño explosivo.", "efecto": {"dano_pct": 35}},
			{"id": "com_d1", "nombre": "Napalm Táctico", "rama": 1, "req": [], "coste": 1, "desc": "Las explosiones prenden fuego (6 PV/s durante 4 s).", "efecto": {"fuego_dano": 6, "fuego_pasos": 240}},
			{"id": "com_d2", "nombre": "Rompecorazas", "rama": 1, "req": ["com_d1"], "coste": 1, "desc": "Las granadas ignoran el 100 % de la coraza de Blindados.", "efecto": {"ignora_blindaje": 100}},
			{"id": "com_d3", "nombre": "Fuego Purificador", "rama": 1, "req": ["com_d2"], "coste": 1, "desc": "+50 % daño de quemadura por fuego.", "efecto": {"fuego_pct": 50}},
			{"id": "com_b1", "nombre": "Servoarmadura", "rama": 2, "req": [], "coste": 1, "desc": "+18 PV máximos para el Comando.", "efecto": {"vida": 18}},
			{"id": "com_b2", "nombre": "Cargador Rápido", "rama": 2, "req": ["com_b1"], "coste": 1, "desc": "-15 % tiempo entre granadas.", "efecto": {"cadencia_pct": 15}},
			{"id": "com_b3", "nombre": "Impacto Contundente", "rama": 2, "req": ["com_b2"], "coste": 1, "desc": "La onda expansiva ralentiza un 40 % a los zombis durante 2 s.", "efecto": {"freno_pasos": 120}},
			{"id": "com_evo", "nombre": "★ Titán", "rama": 3, "req": ["com_a3", "com_d3", "com_b3"], "min_req": 2, "coste": 0, "desc": "Evolución definitiva (requiere 2 ramas completas): +40 radio, +25 % daño explosivo e ignora blindaje.", "efecto": {"radio_extra": 40, "dano_pct": 25, "ignora_blindaje": 100}},
		],
	},
}

static func ficha_nodo(clase: String, id: String) -> Dictionary:
	if not ARBOLES.has(clase):
		return {}
	for n in ARBOLES[clase].nodos:
		if str(n.id) == id:
			return n
	return {}

static func disponible(clase: String, id: String, aprendidos: Array) -> bool:
	if id in aprendidos:
		return false
	var n := ficha_nodo(clase, id)
	if n.is_empty():
		return false
	var reqs: Array = n.req
	if reqs.is_empty():
		return true
	var min_r: int = int(n.get("min_req", reqs.size()))
	var cumplidos := 0
	for r in reqs:
		if r in aprendidos:
			cumplidos += 1
	return cumplidos >= min_r

static func bonos_clase(clase: String, aprendidos: Array) -> Dictionary:
	var b := {
		"dano_pct": 0, "cadencia_pct": 0, "perf": 0, "vida": 0, "muro_pv": 0,
		"postas_extra": 0, "rafaga_extra": 0, "radio_extra": 0, "ignora_blindaje": 0,
		"corredor_pct": 0, "blindado_pct": 0, "herido_pct": 0, "cercano_pct": 0,
		"intacto_pct": 0, "brecha_pct": 0, "doble_cada_4": 0, "doble_cada_3": 0,
		"marca_pasos": 0, "freno_pasos": 0, "fuego_dano": 0, "fuego_pasos": 0,
		"fuego_pct": 0, "cura_10": 0,
	}
	if not ARBOLES.has(clase):
		return b
	for id in aprendidos:
		var n := ficha_nodo(clase, str(id))
		if n.is_empty():
			continue
		var ef: Dictionary = n.efecto
		for k in ef:
			if k in ["marca_pasos", "freno_pasos", "fuego_pasos", "ignora_blindaje"]:
				b[k] = maxi(int(b.get(k, 0)), int(ef[k]))
			else:
				b[k] = int(b.get(k, 0)) + int(ef[k])
	return b
