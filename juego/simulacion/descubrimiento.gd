extends RefCounted
## D04 · Descubrimiento secuencial de clases (solo con componentes y siempre manual)
## y ocultación estricta de identidades desconocidas en barra de reclutamiento,
## panel Clases, Habilidades, Análisis, Tienda y vistas previas.

const Eq := preload("res://datos/equipo.gd")
const Vet := preload("res://datos/veterania.gd")

const ORDEN := ["voluntario", "exploradora", "cazador", "soldado", "francotiradora", "comando"]
# Costes en componentes: 0, 1, 2, 3, 4, 5 (total 15 componentes para las 5 clases bloqueadas).
const COSTES := {"voluntario": 0, "exploradora": 1, "cazador": 2, "soldado": 3, "francotiradora": 4, "comando": 5}
# Rondas mínimas de reclutamiento según GUIA_DEL_JUEGO.md §3 ("1, 2, 4, 6 y 8 respectivamente").
const RONDAS_RECLUTA := {"voluntario": 1, "exploradora": 1, "cazador": 2, "soldado": 4, "francotiradora": 6, "comando": 8}

var conocidas := ["voluntario"]
var paso_ultimo_descubrimiento := -999
var ms_ultimo_descubrimiento := -99999
var clase_recien_descubierta := ""

func reiniciar() -> void:
	conocidas = ["voluntario"]
	paso_ultimo_descubrimiento = -999
	ms_ultimo_descubrimiento = -99999
	clase_recien_descubierta = ""

func es_conocida(clase: String) -> bool:
	return clase in conocidas

func siguiente_por_descubrir() -> String:
	if conocidas.size() >= ORDEN.size():
		return ""
	return ORDEN[conocidas.size()]

func componentes_gastados() -> int:
	var s := 0
	for c in conocidas:
		s += int(COSTES[c])
	return s

func puede_descubrir(componentes_disponibles: int) -> bool:
	var sig := siguiente_por_descubrir()
	if sig.is_empty():
		return false
	return componentes_disponibles >= int(COSTES[sig])

## Acción estrictamente manual del jugador. Gasta SOLO componentes, nunca monedas.
## Bloquea el reclutamiento por doble clic en la misma ranura o en el mismo paso lógico.
func descubrir_siguiente(componentes_disponibles: int, paso_actual: int) -> Dictionary:
	var sig := siguiente_por_descubrir()
	if sig.is_empty():
		return {"ok": false, "coste_componentes": 0, "clase": ""}
	var coste := int(COSTES[sig])
	if componentes_disponibles < coste:
		return {"ok": false, "coste_componentes": 0, "clase": ""}
	conocidas.append(sig)
	paso_ultimo_descubrimiento = paso_actual
	ms_ultimo_descubrimiento = Time.get_ticks_msec()
	clase_recien_descubierta = sig
	return {"ok": true, "coste_componentes": coste, "clase": sig}

## Evita que un doble clic tras descubrir gaste monedas reclutando en el mismo paso o ventana breve (15 pasos = 0,25 s).
func bloqueado_por_doble_clic(clase: String, paso_actual: int) -> bool:
	return clase == clase_recien_descubierta and abs(paso_actual - paso_ultimo_descubrimiento) <= 15

## Versión en tiempo real (ms) para compras manuales en menús pausados donde el paso lógico no avanza.
func bloqueado_por_doble_clic_ui(clase: String, ventana_ms: int = 280) -> bool:
	return clase == clase_recien_descubierta and (Time.get_ticks_msec() - ms_ultimo_descubrimiento) < ventana_ms

func puede_reclutar_en_ronda(clase: String, ronda_actual: int) -> bool:
	return es_conocida(clase) and ronda_actual >= int(RONDAS_RECLUTA.get(clase, 99))

# --- Vistas filtradas (ocultación total de lo desconocido) ---

## Barra inferior de Reclutar: SOLO clases conocidas.
func vista_barra_reclutar(ronda_actual: int) -> Array:
	var out := []
	for c in conocidas:
		out.append({
			"clase": c,
			"nombre": Eq.NOMBRES[c],
			"coste_monedas": Eq.COSTE_RECLUTA[c],
			"ronda_min": RONDAS_RECLUTA[c],
			"habilitada": ronda_actual >= int(RONDAS_RECLUTA[c]),
		})
	return out

## Panel Clases: conocidas con identidad; siguiente desconocida solo candado + coste + ronda;
## posteriores solo candado bloqueado (nunca revela nombre, retrato ni arma).
func vista_panel_clases() -> Array:
	var out := []
	var sig := siguiente_por_descubrir()
	for i in ORDEN.size():
		var c: String = ORDEN[i]
		if es_conocida(c):
			out.append({
				"indice": i,
				"oculta": false,
				"clase": c,
				"nombre": Eq.NOMBRES[c],
				"aspecto": Eq.ASPECTO_DEFINITIVO[c],
				"coste_componentes": COSTES[c],
				"coste_monedas": Eq.COSTE_RECLUTA[c],
				"ronda_min": RONDAS_RECLUTA[c],
			})
		elif c == sig:
			out.append({
				"indice": i,
				"oculta": true,
				"candado": true,
				"descubrible": true,
				"coste_componentes": COSTES[c],
				"ronda_min": RONDAS_RECLUTA[c],
			})
		else:
			out.append({
				"indice": i,
				"oculta": true,
				"candado": true,
				"descubrible": false,
			})
	return out

## Habilidades (Equipo + Veteranía): solo clases conocidas; casillas de Veteranía futuras muestran solo ronda.
func vista_habilidades(ronda_max: int, maestria) -> Array:
	var out := []
	for c in conocidas:
		var ramas_vet := []
		for r in Vet.RAMAS[c]:
			var niveles := []
			var comprado: int = maestria.nivel_veterania(c, r.id)
			for idx in 4:
				var r_desc := Vet.ronda_descubrimiento(c, idx)
				if ronda_max >= r_desc:
					niveles.append({
						"oculta": false,
						"nombre": r.niveles[idx].nombre,
						"coste_meritos": Vet.coste_nivel(idx),
						"comprado": idx < comprado,
						"ronda_descubrimiento": r_desc,
					})
				else:
					niveles.append({
						"oculta": true,
						"ronda_descubrimiento": r_desc,
					})
			ramas_vet.append({"id": r.id, "nombre": r.nombre, "niveles": niveles})
		out.append({"clase": c, "nombre": Eq.NOMBRES[c], "veterania": ramas_vet})
	return out

## Análisis de daño: omite cualquier clase desconocida.
func vista_analisis(dano_por_clase: Dictionary) -> Dictionary:
	var out := {}
	for c in conocidas:
		out[c] = int(dano_por_clase.get(c, 0))
	return out

## Tienda: tecnología disponible y lista de clases conocidas (sin filtrar clases ocultas).
func vista_tienda(maestria) -> Dictionary:
	return {
		"clases_visibles": conocidas.duplicate(),
		"zonas_liberadas": maestria.zonas_liberadas,
		"doctrina_activa": maestria.doctrina_activa,
		"doctrinas_reserva": maestria.doctrinas_investigadas().filter(func(d): return d != maestria.doctrina_activa),
		"siguiente_clase_oculta": not siguiente_por_descubrir().is_empty(),
	}

## Vista previa de unidad/equipo: bloqueada si la clase no se conoce.
func vista_previa(clase: String) -> Dictionary:
	if not es_conocida(clase):
		return {}
	return {
		"clase": clase,
		"nombre": Eq.NOMBRES[clase],
		"aspecto": Eq.ASPECTO_DEFINITIVO[clase],
	}

func guardar() -> Dictionary:
	return {"conocidas": conocidas.duplicate()}

func cargar(datos: Variant) -> bool:
	if not datos is Dictionary:
		return false
	var lista = datos.get("conocidas")
	if not lista is Array or lista.is_empty() or lista.size() > ORDEN.size():
		return false
	# Debe ser un prefijo estricto de ORDEN (siempre empezando por voluntario)
	for i in lista.size():
		if not lista[i] is String or lista[i] != ORDEN[i]:
			return false
	conocidas = lista.duplicate()
	paso_ultimo_descubrimiento = -999
	clase_recien_descubierta = ""
	return true
