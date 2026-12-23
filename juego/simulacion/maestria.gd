extends RefCounted
## D03 · Simulación de progresión permanente:
## - 72 mejoras permanentes de Veteranía por clase (méritos)
## - 43 mejoras permanentes de Tecnología por componentes + 4 Doctrinas (1 activa, cambio gratis)
## - Árbol integrado de 6 obras permanentes de Base (juego/datos/base.gd)
## Persiste una sola vez sin duplicar premios ni niveles tras cargas consecutivas.

const Vet := preload("res://datos/veterania.gd")
const Tec := preload("res://datos/tecnologia.gd")
const BaseObras := preload("res://datos/base.gd")

# Recursos permanentes acumulados (fuentes registradas para evitar duplicaciones)
var zonas_liberadas := 0     # Mejor marca de zonas liberadas (0..12)
var medallas_regionales := 0 # 0..4
var derrotas := 0
var victorias_finales := 0
var componentes_extra := 0   # Jefes tras liberar 12 zonas o premios adicionales registrados por evento único
var eventos_registrados := {} # id_evento -> true (evita doble cobro tras cargar)

# Inversiones permanentes
var veterania := {}          # clase -> { rama_id -> nivel (0..4) }
var tecnologias := []        # Array[String] en orden de compra
var doctrina_activa := ""    # "", "evacuacion", "caza_mayor", "recuperacion", "fuego_en_linea"
var obras_base := []         # Array[String] de BaseObras.ORDEN
var veterania_obras_pts := 0 # Puntos de obras de campaña (tope 10 según B06.2)

func _init() -> void:
	reiniciar()

func reiniciar() -> void:
	zonas_liberadas = 0
	medallas_regionales = 0
	derrotas = 0
	victorias_finales = 0
	componentes_extra = 0
	eventos_registrados.clear()
	veterania.clear()
	for c in Vet.CLASES:
		var mapa := {}
		for r in Vet.RAMAS[c]:
			mapa[r.id] = 0
		veterania[c] = mapa
	tecnologias.clear()
	doctrina_activa = ""
	obras_base.clear()
	veterania_obras_pts = 0

# --- Registro único de hitos (idempotente ante recargas) ---
func registrar_liberacion(zona_num: int) -> bool:
	if zona_num < 1 or zona_num > 12:
		return false
	var clave := "lib_%d" % zona_num
	if eventos_registrados.has(clave):
		return false
	eventos_registrados[clave] = true
	if zona_num > zonas_liberadas:
		zonas_liberadas = zona_num
	# Cada región cerrada (zonas 3, 6, 9, 12) da +1 medalla regional y +1 componente regional
	if zona_num % 3 == 0:
		medallas_regionales = maxi(medallas_regionales, zona_num / 3)
		componentes_extra += 1
	veterania_obras_pts = mini(10, veterania_obras_pts + 2)
	return true

func registrar_derrota(ronda_alcanzada: int, id_expedicion: String) -> bool:
	if ronda_alcanzada < 1 or id_expedicion.is_empty():
		return false
	var clave := "der_%s" % id_expedicion
	if eventos_registrados.has(clave):
		return false
	eventos_registrados[clave] = true
	derrotas += 1
	componentes_extra += clampi(ronda_alcanzada, 1, 12)
	veterania_obras_pts = mini(10, veterania_obras_pts + 1)
	return true

func registrar_victoria_final(id_expedicion: String) -> bool:
	if id_expedicion.is_empty():
		return false
	var clave := "vic_%s" % id_expedicion
	if eventos_registrados.has(clave):
		return false
	eventos_registrados[clave] = true
	victorias_finales += 1
	zonas_liberadas = 12
	medallas_regionales = 4
	return true

func registrar_jefe_postcampana(es_regional: bool, id_evento: String) -> bool:
	if zonas_liberadas < 12 or id_evento.is_empty():
		return false
	var clave := "post_%s" % id_evento
	if eventos_registrados.has(clave):
		return false
	eventos_registrados[clave] = true
	componentes_extra += 4 if es_regional else 2
	return true

# --- Saldos derivados (nunca se pierden ni duplican al cargar) ---
func meritos_totales() -> int:
	var meritos_convoy := 0
	for numero in range(1, zonas_liberadas + 1):
		if eventos_registrados.has("convoy_%d" % numero):
			meritos_convoy += 1
	return zonas_liberadas * 2 + derrotas * 3 + victorias_finales * 6 + meritos_convoy

func meritos_gastados() -> int:
	var s := 0
	for c in Vet.CLASES:
		for r in Vet.RAMAS[c]:
			var nv: int = int(veterania[c][r.id])
			for i in nv:
				s += Vet.coste_nivel(i)
	return s

func meritos_disponibles() -> int:
	return meritos_totales() - meritos_gastados()

func componentes_totales() -> int:
	# Los tres suministros del final llegan antes de los primeros jefes regionales.
	# Con 15 tras Costa Norte es posible llevar al Comando a Metrópolis.
	var suministros := int(zonas_liberadas >= 2) + int(zonas_liberadas >= 5) + int(zonas_liberadas >= 8)
	return zonas_liberadas + suministros + componentes_extra

func componentes_gastados(gasto_clases: int = 0) -> int:
	var s := gasto_clases
	for id in tecnologias:
		s += int(Tec.NODOS[id].coste)
	return s

func componentes_disponibles(gasto_clases: int = 0) -> int:
	return componentes_totales() - componentes_gastados(gasto_clases)

func puntos_obras_disponibles() -> int:
	return BaseObras.saldo(veterania_obras_pts, obras_base)

# --- Veteranía (72 mejoras) ---
func nivel_veterania(clase: String, rama_id: String) -> int:
	if not veterania.has(clase) or not veterania[clase].has(rama_id):
		return 0
	return int(veterania[clase][rama_id])

func veterania_descubierta(clase: String, nivel_idx: int, ronda_max: int) -> bool:
	return ronda_max >= Vet.ronda_descubrimiento(clase, nivel_idx)

func puede_comprar_veterania(clase: String, rama_id: String, ronda_max: int, clase_conocida: bool = true) -> bool:
	if not clase_conocida or not veterania.has(clase) or not veterania[clase].has(rama_id):
		return false
	var actual: int = int(veterania[clase][rama_id])
	if actual >= 4:
		return false
	if not veterania_descubierta(clase, actual, ronda_max):
		return false
	return meritos_disponibles() >= Vet.coste_nivel(actual)

func comprar_veterania(clase: String, rama_id: String, ronda_max: int, clase_conocida: bool = true) -> Dictionary:
	if not puede_comprar_veterania(clase, rama_id, ronda_max, clase_conocida):
		return {"ok": false, "coste": 0}
	var actual: int = int(veterania[clase][rama_id])
	var coste := Vet.coste_nivel(actual)
	veterania[clase][rama_id] = actual + 1
	return {"ok": true, "coste": coste, "nivel": actual + 1}

# --- Tecnología (43 mejoras) y Doctrinas ---
func rama_tecnologia_abierta(rama: String) -> bool:
	return zonas_liberadas >= int(Tec.ZONA_REQUERIDA.get(rama, 99))

func puede_investigar(id: String, gasto_clases: int = 0) -> bool:
	if not Tec.NODOS.has(id) or id in tecnologias:
		return false
	var nodo: Dictionary = Tec.NODOS[id]
	if not rama_tecnologia_abierta(str(nodo.rama)):
		return false
	if not Tec.tiene_requisitos(id, tecnologias):
		return false
	return componentes_disponibles(gasto_clases) >= int(nodo.coste)

func investigar(id: String, gasto_clases: int = 0) -> Dictionary:
	if not puede_investigar(id, gasto_clases):
		return {"ok": false, "coste": 0, "doctrina_equipada": false}
	var nodo: Dictionary = Tec.NODOS[id]
	tecnologias.append(id)
	var equipada := false
	if nodo.get("tipo", "") == "doctrina":
		var doc_id: String = str(nodo.doctrina)
		if doctrina_activa.is_empty():
			doctrina_activa = doc_id
			equipada = true
	return {"ok": true, "coste": int(nodo.coste), "doctrina_equipada": equipada}

func doctrinas_investigadas() -> Array:
	var out := []
	for d in Tec.DOCTRINAS.keys():
		if d in tecnologias:
			out.append(d)
	return out

func elegir_doctrina(doc_id: String) -> bool:
	if doc_id not in doctrinas_investigadas():
		return false
	doctrina_activa = doc_id
	return true

func doctrina_aplicable(ronda_actual: int) -> String:
	if doctrina_activa.is_empty():
		return ""
	var info: Dictionary = Tec.DOCTRINAS[doctrina_activa]
	if ronda_actual < int(info.ronda_min):
		return ""
	return doctrina_activa

# --- Árbol de obras de la base (base.gd integrado) ---
func puede_construir_obra(id: String) -> bool:
	if not BaseObras.disponible(id, obras_base):
		return false
	return puntos_obras_disponibles() >= int(BaseObras.NODOS[id][3])

func construir_obra(id: String) -> Dictionary:
	if not puede_construir_obra(id):
		return {"ok": false, "coste": 0}
	obras_base.append(id)
	return {"ok": true, "coste": int(BaseObras.NODOS[id][3])}

# --- Puntos de rango (para D06: medallas regionales + niveles de Base) ---
func niveles_base() -> int:
	var n := 0
	for id in tecnologias:
		if Tec.NODOS[id].get("tipo", "") == "rango":
			n += 1
	return n

func puntos_rango() -> int:
	return medallas_regionales + niveles_base()

# --- Exportación de bonificaciones de combate (efectos de pelotón aplicados UNA vez por clase) ---
func bonos_combate(clases_desplegadas: Array, ronda_actual: int = 1, en_duelo: bool = false) -> Dictionary:
	var out := {
		"dano_pct": 0, "pv_pct": 0, "cad_pct": 0, "perf": 0, "fuego_pct": 0,
		"blindaje": 0, "monedas_pct": 0, "muro_pv": 0, "pv_fijo": 0,
		"capital_extra": 0, "curacion_pct": 0, "contraataque_red_pct": 0,
		"premio_lider_pct": 0, "reparacion": 8, "puntos_hab_extra": 0,
	}
	# 1. Veteranía: cada clase desplegada aporta sus mejoras compradas UNA sola vez aunque haya varios reclutas
	var vistas := {}
	for c in clases_desplegadas:
		if vistas.has(c) or not veterania.has(c):
			continue
		vistas[c] = true
		for rama in Vet.RAMAS[c]:
			var nv: int = int(veterania[c][rama.id])
			for i in nv:
				var ef: Dictionary = rama.niveles[i]
				for k in ["dano_pct", "pv_pct", "cad_pct", "perf", "fuego_pct", "blindaje", "monedas_pct", "muro_pv"]:
					out[k] = int(out[k]) + int(ef.get(k, 0))
	# 2. Tecnología (excepto doctrinas)
	for id in tecnologias:
		var nodo: Dictionary = Tec.NODOS[id]
		if nodo.get("tipo", "") == "doctrina":
			continue
		for k in ["dano_pct", "pv_pct", "cad_pct", "perf", "fuego_pct", "blindaje", "monedas_pct", "muro_pv", "capital_extra", "curacion_pct"]:
			out[k] = int(out[k]) + int(nodo.get(k, 0))
	# 3. Doctrina activa (solo si ronda_actual >= ronda_min)
	var doc := doctrina_aplicable(ronda_actual)
	if not doc.is_empty():
		var info: Dictionary = Tec.DOCTRINAS[doc]
		if doc == "evacuacion":
			out.contraataque_red_pct += int(info.contraataque_red_pct)
		elif doc == "caza_mayor" and en_duelo:
			out.dano_pct += int(info.duelo_dano_pct)
		elif doc == "recuperacion":
			out.premio_lider_pct += int(info.premio_lider_pct)
		elif doc == "fuego_en_linea":
			out.perf += int(info.perf_extra)
	# 4. Obras permanentes de Base (base.gd)
	if "estacas" in obras_base:
		out.muro_pv += 3
	if "taller" in obras_base:
		out.reparacion = 12
	if "botiquin" in obras_base:
		out.pv_fijo += 3
	if "enfermeria" in obras_base:
		out.pv_fijo += 5
	if "almacen" in obras_base:
		out.capital_extra += 5
	if "academia" in obras_base:
		out.puntos_hab_extra += 1
	return out

# --- Persistencia estricta sin duplicación ---
func guardar() -> Dictionary:
	return {
		"zonas_liberadas": zonas_liberadas,
		"medallas_regionales": medallas_regionales,
		"derrotas": derrotas,
		"victorias_finales": victorias_finales,
		"componentes_extra": componentes_extra,
		"eventos_registrados": eventos_registrados.duplicate(true),
		"veterania": veterania.duplicate(true),
		"tecnologias": tecnologias.duplicate(),
		"doctrina_activa": doctrina_activa,
		"obras_base": obras_base.duplicate(),
		"veterania_obras_pts": veterania_obras_pts,
	}

func cargar(datos: Variant, gasto_clases: int = 0) -> bool:
	if not datos is Dictionary:
		return false
	var copia = get_script().new()
	var zl: int = int(datos.get("zonas_liberadas", -1))
	var mr: int = int(datos.get("medallas_regionales", -1))
	var der: int = int(datos.get("derrotas", -1))
	var vf: int = int(datos.get("victorias_finales", -1))
	var ce: int = int(datos.get("componentes_extra", -1))
	var vop: int = int(datos.get("veterania_obras_pts", -1))
	if zl < 0 or zl > 12 or mr < 0 or mr > 4 or der < 0 or vf < 0 or ce < 0 or vop < 0 or vop > 10:
		return false
	copia.zonas_liberadas = zl
	copia.medallas_regionales = mr
	copia.derrotas = der
	copia.victorias_finales = vf
	copia.componentes_extra = ce
	copia.veterania_obras_pts = vop
	var ev = datos.get("eventos_registrados", {})
	if not ev is Dictionary:
		return false
	copia.eventos_registrados = ev.duplicate(true)

	# Validar Veteranía
	var vin = datos.get("veterania")
	if not vin is Dictionary:
		return false
	for c in Vet.CLASES:
		var cm = vin.get(c)
		if not cm is Dictionary:
			return false
		for r in Vet.RAMAS[c]:
			var nv := int(cm.get(r.id, -1))
			if nv < 0 or nv > 4:
				return false
			copia.veterania[c][r.id] = nv
	if copia.meritos_disponibles() < 0:
		return false

	# Validar Tecnología en orden respetando requisitos y zona liberada
	var tin = datos.get("tecnologias")
	if not tin is Array:
		return false
	for id in tin:
		if not id is String or not Tec.NODOS.has(id) or id in copia.tecnologias:
			return false
		if not copia.rama_tecnologia_abierta(str(Tec.NODOS[id].rama)):
			return false
		if not Tec.tiene_requisitos(id, copia.tecnologias):
			return false
		copia.tecnologias.append(id)
	if copia.componentes_disponibles(gasto_clases) < 0:
		return false

	# Validar Doctrina activa
	var da = datos.get("doctrina_activa", "")
	if not da is String:
		return false
	if not da.is_empty() and da not in copia.doctrinas_investigadas():
		return false
	copia.doctrina_activa = da

	# Validar obras de Base (base.gd)
	var ob = datos.get("obras_base", [])
	if not BaseObras.validar(copia.veterania_obras_pts, ob):
		return false
	copia.obras_base = ob.duplicate()

	zonas_liberadas = copia.zonas_liberadas
	medallas_regionales = copia.medallas_regionales
	derrotas = copia.derrotas
	victorias_finales = copia.victorias_finales
	componentes_extra = copia.componentes_extra
	eventos_registrados = copia.eventos_registrados
	veterania = copia.veterania
	tecnologias = copia.tecnologias
	doctrina_activa = copia.doctrina_activa
	obras_base = copia.obras_base
	veterania_obras_pts = copia.veterania_obras_pts
	return true
