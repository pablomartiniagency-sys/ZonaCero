extends RefCounted
## D04 · Automatización controlada de reclutas y encargos.
## Reglas inviolables:
## - Gasta ÚNICAMENTE monedas (jamás componentes, méritos, puntos de habilidad ni obras).
## - Nunca descubre clases, nunca elige habilidades ni obras de Base.
## - Respeta pausas manuales, descanso pausado y paneles abiertos (Clases / Habilidades / Estadísticas).
## - Al cambiar de rama de especialización, cancela encargos sin cobrar de la rama anterior
##   conservando todas las piezas y mejoras ya pagadas.

const Eq := preload("res://datos/equipo.gd")

var auto_reclutar := {}        # clase -> bool
var encargos := []             # Array[Dictionary]: {"tipo":"pieza"|"espec", "clase":String, "pieza"|"rama"+"nodo"}
var pausa_manual := false
var panel_abierto := ""        # "", "clases", "habilidades", "estadisticas", "tienda"
var pausa_antes_panel := false
var historial_compras := []    # Registro auditable de cada compra automática

func _init() -> void:
	reiniciar()

func reiniciar() -> void:
	auto_reclutar.clear()
	for c in Eq.CLASES:
		auto_reclutar[c] = false
	encargos.clear()
	pausa_manual = false
	panel_abierto = ""
	pausa_antes_panel = false
	historial_compras.clear()

# --- Pausa y paneles ---
func pausado() -> bool:
	return pausa_manual or not panel_abierto.is_empty()

func alternar_pausa_manual() -> void:
	if not panel_abierto.is_empty():
		return
	pausa_manual = not pausa_manual

func abrir_panel(nombre: String) -> void:
	if nombre.is_empty():
		return
	if panel_abierto.is_empty():
		pausa_antes_panel = pausa_manual
	panel_abierto = nombre

func cerrar_panel() -> void:
	if panel_abierto.is_empty():
		return
	panel_abierto = ""
	pausa_manual = pausa_antes_panel

# --- Configuración de automatización (solo clases conocidas) ---
func fijar_auto_reclutar(clase: String, activo: bool, descubrimiento) -> bool:
	if not descubrimiento.es_conocida(clase):
		return false
	auto_reclutar[clase] = activo
	return true

func encargar_pieza(clase: String, pieza: String, descubrimiento, armamento) -> bool:
	if not descubrimiento.es_conocida(clase) or pieza not in Eq.PIEZAS:
		return false
	if pieza in armamento.compradas(clase):
		return false
	for enc in encargos:
		if enc.tipo == "pieza" and enc.clase == clase and enc.pieza == pieza:
			return false
	encargos.append({"tipo": "pieza", "clase": clase, "pieza": pieza})
	return true

func encargar_especialidad(clase: String, rama: String, nodo: String, descubrimiento, armamento) -> bool:
	if not descubrimiento.es_conocida(clase):
		return false
	if not armamento.completo(clase) or armamento.rama_activa[clase] != rama:
		return false
	if nodo not in Eq.ORDEN_ESPEC or nodo in armamento.espec[clase][rama]:
		return false
	for enc in encargos:
		if enc.tipo == "espec" and enc.clase == clase and enc.rama == rama and enc.nodo == nodo:
			return false
	encargos.append({"tipo": "espec", "clase": clase, "rama": rama, "nodo": nodo})
	return true

## Al cambiar de rama de especialización se conservan las compras ya pagadas y se cancela
## todo encargo avanzado sin cobrar perteneciente a la rama anterior.
func al_cambiar_rama(clase: String, nueva_rama: String) -> int:
	var cancelados := 0
	var filtrados := []
	for enc in encargos:
		if enc.tipo == "espec" and enc.clase == clase and enc.rama != nueva_rama:
			cancelados += 1
		else:
			filtrados.append(enc)
	encargos = filtrados
	return cancelados

## Al cargar o revisar requisitos: mantiene compras pagadas y elimina encargos sin cobrar imposibles o ya cubiertos.
func depurar_encargos(armamento, descubrimiento) -> int:
	var eliminados := 0
	var validos := []
	for enc in encargos:
		if not descubrimiento.es_conocida(str(enc.get("clase", ""))):
			eliminados += 1
			continue
		if enc.tipo == "pieza":
			var c: String = enc.clase
			var pz: String = enc.pieza
			if pz in armamento.compradas(c) or pz not in Eq.PIEZAS:
				eliminados += 1
				continue
			validos.append(enc)
		elif enc.tipo == "espec":
			var c: String = enc.clase
			var rm: String = enc.rama
			var nd: String = enc.nodo
			if not armamento.completo(c) or armamento.rama_activa[c] != rm or nd in armamento.espec[c][rm]:
				eliminados += 1
				continue
			validos.append(enc)
		else:
			eliminados += 1
	encargos = validos
	return eliminados

static func precio_recluta(clase: String, cantidad_actual: int, descuento := 0) -> int:
	var base := int(Eq.COSTE_RECLUTA.get(clase, 999999))
	# Escalado entero determinista (Voluntario: 25 -> 31 para el segundo recluta)
	var factor := pow(1.24, float(maxi(0, cantidad_actual)))
	return roundi(base * factor * (100 - descuento) / 100.0)

## Ejecuta un ciclo de automatización. Modifica ÚNICAMENTE estado.monedas, estado.reclutas y armamento.
## Jamás toca componentes, méritos, habilidades de XP ni obras de Base.
## `estado`: {"monedas": int, "ronda": int, "paso": int, "reclutas": Dictionary(clase -> int), "en_descanso": bool}
func procesar(estado: Dictionary, armamento, descubrimiento) -> Dictionary:
	if pausado():
		return {"compras": 0, "gastado_monedas": 0}
	var compras := 0
	var gastado := 0
	var ronda: int = int(estado.get("ronda", 1))
	var paso: int = int(estado.get("paso", 0))
	var reclutas: Dictionary = estado.reclutas
	var descuento_equipo := int(estado.get("descuento_equipo", 0))

	# 1. Procesar encargos de Equipo y Especialidad por orden (solo monedas)
	var pendientes := []
	for enc in encargos:
		var comprada := false
		if enc.tipo == "pieza":
			var c: String = enc.clase
			var pz: String = enc.pieza
			if descubrimiento.es_conocida(c) and armamento.puede_comprar_pieza(c, pz, int(estado.monedas), ronda, descuento_equipo):
				var r: Dictionary = armamento.comprar_pieza(c, pz, int(estado.monedas), ronda, descuento_equipo)
				if r.ok:
					estado.monedas = int(estado.monedas) - int(r.coste)
					gastado += int(r.coste)
					compras += 1
					comprada = true
					historial_compras.append({"paso": paso, "tipo": "pieza", "clase": c, "id": pz, "coste": int(r.coste), "moneda": "monedas"})
		elif enc.tipo == "espec":
			var c: String = enc.clase
			var rm: String = enc.rama
			var nd: String = enc.nodo
			if descubrimiento.es_conocida(c) and armamento.rama_activa[c] == rm and armamento.puede_comprar_especialidad(c, nd, int(estado.monedas)):
				var r: Dictionary = armamento.comprar_especialidad(c, nd, int(estado.monedas))
				if r.ok:
					estado.monedas = int(estado.monedas) - int(r.coste)
					gastado += int(r.coste)
					compras += 1
					comprada = true
					historial_compras.append({"paso": paso, "tipo": "espec", "clase": c, "rama": rm, "id": nd, "coste": int(r.coste), "moneda": "monedas"})
		if not comprada:
			pendientes.append(enc)
	encargos = pendientes

	# 2. Reclutamiento automático (solo monedas, solo clases conocidas y habilitadas por ronda)
	for c in Eq.CLASES:
		if not bool(auto_reclutar.get(c, false)):
			continue
		if not descubrimiento.puede_reclutar_en_ronda(c, ronda):
			continue
		if descubrimiento.bloqueado_por_doble_clic(c, paso):
			continue
		var cant: int = int(reclutas.get(c, 0))
		if estado.has("topes") and cant >= int(estado.topes[c]):
			continue
		var coste := precio_recluta(c, cant, int(estado.get("descuento_recluta", 0)))
		if int(estado.monedas) >= coste:
			estado.monedas = int(estado.monedas) - coste
			reclutas[c] = cant + 1
			gastado += coste
			compras += 1
			historial_compras.append({"paso": paso, "tipo": "recluta", "clase": c, "coste": coste, "moneda": "monedas"})

	return {"compras": compras, "gastado_monedas": gastado}

func guardar() -> Dictionary:
	return {
		"auto_reclutar": auto_reclutar.duplicate(true),
		"encargos": encargos.duplicate(true),
		"pausa_manual": pausa_manual,
	}

func cargar(datos: Variant, armamento, descubrimiento) -> bool:
	if not datos is Dictionary:
		return false
	var ar = datos.get("auto_reclutar", {})
	var en = datos.get("encargos", [])
	var pm = datos.get("pausa_manual", false)
	if not ar is Dictionary or not en is Array or not pm is bool:
		return false
	reiniciar()
	for c in Eq.CLASES:
		auto_reclutar[c] = bool(ar.get(c, false)) and descubrimiento.es_conocida(c)
	encargos = en.duplicate(true)
	pausa_manual = pm
	depurar_encargos(armamento, descubrimiento)
	return true
