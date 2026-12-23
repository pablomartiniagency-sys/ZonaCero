extends RefCounted
## D02 · Simulación determinista de Equipo (7 piezas), combinaciones y especializaciones
## (Ráfaga, Perforante, Napalm) por clase.
## Garantiza:
## - Cambio gratuito de especialización al completar las 7 piezas conservando inversiones previas.
## - Aplicación exclusiva de la rama activa.
## - Instantánea de proyectil inmutable al disparar (los proyectiles en vuelo conservan su rama).

const Equipo := preload("res://datos/equipo.gd")
const Clases := preload("res://datos/clases.gd")

var piezas := {}       # clase -> Array[String]
var habilidades := {}  # clase -> Array[String] (empieza con ["nucleo"])
var rama_activa := {}  # clase -> String ("", "rafaga", "perforante", "napalm")
var espec := {}        # clase -> { "rafaga": [], "perforante": [], "napalm": [] }

func _init() -> void:
	reiniciar()

func reiniciar() -> void:
	piezas.clear()
	habilidades.clear()
	rama_activa.clear()
	espec.clear()
	for c in Equipo.CLASES:
		piezas[c] = []
		habilidades[c] = ["nucleo"]
		rama_activa[c] = ""
		espec[c] = {"rafaga": [], "perforante": [], "napalm": []}

func arma_desbloqueada(clase: String) -> bool:
	return "arma_hab" in habilidades.get(clase, [])

func puede_comprar_habilidad(clase: String, nodo: String, puntos: int) -> bool:
	if not habilidades.has(clase) or not Equipo.NODOS_HABILIDAD.has(nodo):
		return false
	if nodo in habilidades[clase]:
		return false
	if puntos < 1:
		return false
	return Equipo.tiene_requisitos_habilidad(nodo, habilidades[clase])

func comprar_habilidad(clase: String, nodo: String, puntos: int) -> Dictionary:
	if not puede_comprar_habilidad(clase, nodo, puntos):
		return {"ok": false, "coste": 0, "arma_nueva": false}
	habilidades[clase].append(nodo)
	return {"ok": true, "coste": 1, "arma_nueva": nodo == "arma_hab"}

func compradas(clase: String) -> Array:
	return piezas.get(clase, [])

func completo(clase: String) -> bool:
	return piezas.has(clase) and piezas[clase].size() == Equipo.PIEZAS.size()

func tiene_vehiculo(clase: String) -> bool:
	if clase not in ["francotiradora", "comando"]:
		return false
	var comp: Array = piezas.get(clase, [])
	for p in Equipo.FILAS_BASE:
		if p not in comp:
			return false
	return true

func vehiculo_infernal(clase: String) -> bool:
	return tiene_vehiculo(clase) and "quemadura" in piezas.get(clase, [])

func combo_activo(clase: String) -> bool:
	if not Equipo.COMBOS.has(clase):
		return false
	var comp: Array = piezas.get(clase, [])
	for p in Equipo.COMBOS[clase].piezas:
		if p not in comp:
			return false
	return true

func aspecto_definitivo(clase: String) -> bool:
	if Equipo.maestrias_habilidad(habilidades.get(clase, [])) >= 2:
		return true
	if not completo(clase):
		return false
	var r: String = rama_activa.get(clase, "")
	if r.is_empty():
		return false
	return "remate" in espec[clase][r]

func nombre_aspecto_definitivo(clase: String) -> String:
	return str(Equipo.ASPECTO_DEFINITIVO.get(clase, ""))

func etapa_arma(clase: String) -> int:
	var comp: Array = piezas.get(clase, [])
	if "quemadura" in comp:
		return 3
	if "arma2" in comp:
		return 2
	if "arma1" in comp or arma_desbloqueada(clase):
		return 1
	return 0

func puede_comprar_pieza(clase: String, pieza: String, saldo: int, ronda: int = 12, descuento := 0) -> bool:
	if not piezas.has(clase) or pieza not in Equipo.PIEZAS:
		return false
	if pieza in piezas[clase]:
		return false
	if ronda < Equipo.ronda_pieza(clase, pieza):
		return false
	if not Equipo.tiene_requisitos_pieza(clase, pieza, piezas[clase]):
		return false
	return saldo >= Equipo.coste_pieza(clase, pieza, descuento)

func comprar_pieza(clase: String, pieza: String, saldo: int, ronda: int = 12, descuento := 0) -> Dictionary:
	if not puede_comprar_pieza(clase, pieza, saldo, ronda, descuento):
		return {"ok": false, "coste": 0, "combo": false}
	var antes := combo_activo(clase)
	var coste := Equipo.coste_pieza(clase, pieza, descuento)
	piezas[clase].append(pieza)
	return {"ok": true, "coste": coste, "combo": (not antes and combo_activo(clase))}

func puede_elegir_rama(clase: String, rama: String) -> bool:
	return completo(clase) and rama in Equipo.RAMAS_ESPEC

func elegir_rama(clase: String, rama: String) -> bool:
	if not puede_elegir_rama(clase, rama):
		return false
	rama_activa[clase] = rama
	return true

func puede_comprar_especialidad(clase: String, nodo: String, saldo: int) -> bool:
	if not completo(clase):
		return false
	var r: String = rama_activa.get(clase, "")
	if r.is_empty() or nodo not in Equipo.ORDEN_ESPEC:
		return false
	var compr: Array = espec[clase][r]
	if nodo in compr:
		return false
	if not Equipo.tiene_requisitos_espec(r, nodo, compr):
		return false
	return saldo >= Equipo.coste_especialidad(clase, r, nodo)

func comprar_especialidad(clase: String, nodo: String, saldo: int) -> Dictionary:
	if not puede_comprar_especialidad(clase, nodo, saldo):
		return {"ok": false, "coste": 0}
	var r: String = rama_activa[clase]
	var coste := Equipo.coste_especialidad(clase, r, nodo)
	espec[clase][r].append(nodo)
	return {"ok": true, "coste": coste, "rama": r}

# Calcula la instantánea inmutable de combate para un proyectil recién disparado por `clase`.
# `ctx` opcional: {"horda_final": bool, "lider": bool, "carriles": int, "bono_dano_pct": int, "bono_perf": int, "bono_fuego_pct": int}
func perfil_disparo(clase: String, ctx := {}) -> Dictionary:
	var idx := Equipo.CLASES.find(clase)
	if idx < 0:
		idx = 0
	var dano_base: int = Clases.DANOS[idx]
	var paso_base: int = Clases.PASOS[idx]
	var proy_base := 5 if clase == "cazador" else 1
	var perf_base := 0
	var ret_pct := 65
	var blindaje_pct := 100 if clase == "francotiradora" else 0
	var fuego_dano := 0
	var fuego_pasos := 0
	var dano_pct := 100 + int(ctx.get("bono_dano_pct", 0))
	var cad_pct := 100
	var pv_extra := 0

	# 0. Sumar núcleo y habilidades de clase (incluyendo desbloqueo de arma)
	for hnodo in habilidades.get(clase, []):
		var fh: Dictionary = Equipo.NODOS_HABILIDAD[hnodo]
		dano_pct += int(fh.get("dano_pct", 0))
		cad_pct += int(fh.get("cad_pct", 0))
		pv_extra += int(fh.get("pv", 0))
		if hnodo == "arma_hab":
			var fa: Dictionary = Equipo.ARMA_HABILIDAD[clase]
			dano_pct += int(fa.get("dano_pct", 0))
			cad_pct += int(fa.get("cad_pct", 0))
			perf_base += int(fa.get("perf", 0))
			proy_base += int(fa.get("proy", 0))
			blindaje_pct += int(fa.get("blindaje", 0))
			var fga := int(fa.get("fuego", 0))
			if fga > 0:
				fuego_dano += fga
				fuego_pasos = maxi(fuego_pasos, 120)

	# 1. Sumar todas las piezas de Equipo compradas
	var kit: Dictionary = Equipo.KITS[clase]
	for p in piezas[clase]:
		var f: Dictionary = kit[p]
		dano_pct += int(f.get("dano_pct", 0))
		cad_pct += int(f.get("cad_pct", 0))
		perf_base += int(f.get("perf", 0))
		proy_base += int(f.get("proy", 0))
		blindaje_pct += int(f.get("blindaje", 0))
		pv_extra += int(f.get("pv", 0))
		var fg := int(f.get("fuego", 0))
		if fg > 0:
			fuego_dano += fg
			fuego_pasos = maxi(fuego_pasos, 120)

	# 2. Combinación de dos piezas (rombos)
	var combo := combo_activo(clase)
	var convertir_fuego := 0
	if combo:
		match clase:
			"voluntario":
				if ctx.get("horda_final", false):
					dano_pct += 10
			"exploradora":
				cad_pct = maxi(cad_pct, 175)
				if ctx.get("lider", false):
					dano_pct += 8
			"cazador":
				proy_base = maxi(proy_base, 5)
				if int(ctx.get("carriles", 1)) >= 2:
					dano_pct += 8
			"soldado":
				if rama_activa[clase] != "perforante":
					ret_pct += 8
			"francotiradora":
				blindaje_pct += 20
			"comando":
				convertir_fuego = 30

	# 3. Aplicar ÚNICAMENTE la especialización activa (las demás ramas conservan compras sin efecto)
	var rama: String = rama_activa.get(clase, "")
	if completo(clase) and not rama.is_empty():
		var tabla: Dictionary = Equipo.ESPECIALIDADES[rama].nodos
		for nodo in espec[clase][rama]:
			var fn: Dictionary = tabla[nodo]
			dano_pct += int(fn.get("dano_pct", 0))
			cad_pct += int(fn.get("cad_pct", 0))
			perf_base += int(fn.get("perf", 0))
			ret_pct += int(fn.get("ret_pct", 0))
			proy_base += int(fn.get("proy", 0))
			blindaje_pct += int(fn.get("blindaje", 0))
			fuego_dano += int(fn.get("fuego_dano", 0))
			fuego_pasos += int(fn.get("fuego_pasos", 0))

	perf_base += int(ctx.get("bono_perf", 0))
	var dano_final := maxi(1, int(floor(float(dano_base * dano_pct) / 100.0)))
	if convertir_fuego > 0:
		var conv := mini(dano_final - 1, convertir_fuego)
		if conv > 0:
			dano_final -= conv
			fuego_dano += maxi(1, int(ceil(float(conv) / 3.0)))
			fuego_pasos = maxi(fuego_pasos, 180)
	if fuego_dano > 0 and int(ctx.get("bono_fuego_pct", 0)) > 0:
		fuego_dano = maxi(1, int(floor(float(fuego_dano * (100 + int(ctx.bono_fuego_pct))) / 100.0)))

	var intervalo := maxi(8, int(round(float(paso_base * 100) / float(maxi(100, cad_pct)))))
	var tono: Color = Clases.TONOS[idx]
	if rama == "napalm":
		tono = tono.lerp(Color("ff6a33"), 0.55)
	elif rama == "perforante":
		tono = tono.lerp(Color("72dcff"), 0.50)
	elif rama == "rafaga":
		tono = tono.lerp(Color("ffdf66"), 0.45)

	return {
		"clase": clase,
		"indice": idx,
		"dano": dano_final,
		"intervalo": intervalo,
		"perforacion": perf_base,
		"retencion_pct": clampi(ret_pct, 30, 100),
		"ignora_blindaje_pct": clampi(blindaje_pct, 0, 100),
		"proyectiles": maxi(1, proy_base),
		"fuego_dano": fuego_dano,
		"fuego_pasos": fuego_pasos,
		"rama": rama,
		"arma_etapa": etapa_arma(clase),
		"armadura": "armadura" in piezas[clase],
		"punteria": "punteria" in piezas[clase],
		"combo": combo,
		"vehiculo": tiene_vehiculo(clase),
		"infernal": vehiculo_infernal(clase),
		"definitivo": aspecto_definitivo(clase),
		"pv_extra": pv_extra,
		"tono": tono,
	}

func guardar() -> Dictionary:
	return {
		"piezas": piezas.duplicate(true),
		"habilidades": habilidades.duplicate(true),
		"rama_activa": rama_activa.duplicate(true),
		"espec": espec.duplicate(true),
	}

func cargar(datos: Variant) -> bool:
	if not datos is Dictionary:
		return false
	var p_in = datos.get("piezas")
	var h_in = datos.get("habilidades", {})
	var r_in = datos.get("rama_activa")
	var e_in = datos.get("espec")
	if not p_in is Dictionary or not h_in is Dictionary or not r_in is Dictionary or not e_in is Dictionary:
		return false
	var copia = get_script().new()
	for c in Equipo.CLASES:
		var lista = p_in.get(c, [])
		if not lista is Array:
			return false
		# Validar piezas en orden respetando prerequisitos
		for pz in lista:
			if not pz is String or pz not in Equipo.PIEZAS or pz in copia.piezas[c]:
				return false
			if not Equipo.tiene_requisitos_pieza(c, pz, copia.piezas[c]):
				return false
			copia.piezas[c].append(pz)
		var hlista = h_in.get(c, ["nucleo"])
		if not hlista is Array:
			return false
		copia.habilidades[c] = []
		for hn in hlista:
			if not hn is String or not Equipo.NODOS_HABILIDAD.has(hn) or hn in copia.habilidades[c]:
				return false
			if not Equipo.tiene_requisitos_habilidad(hn, copia.habilidades[c]):
				return false
			copia.habilidades[c].append(hn)
		if "nucleo" not in copia.habilidades[c]:
			copia.habilidades[c].push_front("nucleo")
		var r = r_in.get(c, "")
		if not r is String or (not r.is_empty() and (r not in Equipo.RAMAS_ESPEC or not copia.completo(c))):
			return false
		copia.rama_activa[c] = r
		var emap = e_in.get(c, {})
		if not emap is Dictionary:
			return false
		for rm in Equipo.RAMAS_ESPEC:
			var enodos = emap.get(rm, [])
			if not enodos is Array:
				return false
			if not enodos.is_empty() and not copia.completo(c):
				return false
			for nd in enodos:
				if not nd is String or nd not in Equipo.ORDEN_ESPEC or nd in copia.espec[c][rm]:
					return false
				if not Equipo.tiene_requisitos_espec(rm, nd, copia.espec[c][rm]):
					return false
				copia.espec[c][rm].append(nd)
	piezas = copia.piezas
	habilidades = copia.habilidades
	rama_activa = copia.rama_activa
	espec = copia.espec
	return true
