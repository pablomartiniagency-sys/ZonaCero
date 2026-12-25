extends RefCounted
## D06 · Simulación determinista a 60 Hz de defensa conjunta con las 6 clases
## (Voluntario, Exploradora, Cazador, Soldado, Francotiradora y Comando)
## detrás de una fortificación evolutiva (Refugio -> Puesto avanzado -> Operaciones -> Mando)
## que distingue estrictamente nivel construido y daño actual incluso tras guardar y cargar.

const C := preload("res://datos/clases.gd")
const Eq := preload("res://datos/equipo.gd")
const Mando := preload("res://datos/mando.gd")
const Arma := preload("res://simulacion/armamento.gd")

const MURO_X := 515.0
const TRAMOS_Y := [472.0, 566.0, 660.0]

var lugares := 0               # 0..24 -> define la era construida (Refugio..Mando)
var puntos_rango := 0          # 0..16 -> define el rango (Recluta..General)
var pv_max_tramo := 14
var tramos: Array[int] = [14, 14, 14]
var golpes_tramo: Array[int] = [-500, -500, -500]

var armamento: Arma
var paso := 0
var disparos := 0
var bajas := 0
var dano_total := 0
var defensores: Array = []     # Las 6 clases en defensa simultánea
var enemigos: Array = []
var vuelos: Array = []
var impactos: Array = []
var _rng := RandomNumberGenerator.new()
var _serie := 0
var _semilla := 406

func _init(lugares_ini: int = 0, rango_pts: int = 0, semilla: int = 406, equipo_sim = null) -> void:
	_semilla = semilla
	armamento = equipo_sim if equipo_sim != null else Arma.new()
	reiniciar(lugares_ini, rango_pts, semilla)

func reiniciar(lugares_ini: int = 0, rango_pts: int = 0, semilla: int = 406) -> void:
	_semilla = semilla
	_rng.seed = semilla
	lugares = clampi(lugares_ini, 0, 24)
	puntos_rango = maxi(0, rango_pts)
	var era := Mando.era_por_lugares(lugares)
	pv_max_tramo = int(era.resistencia_base)
	tramos = [pv_max_tramo, pv_max_tramo, pv_max_tramo]
	golpes_tramo = [-500, -500, -500]
	paso = 0
	disparos = 0
	bajas = 0
	dano_total = 0
	_serie = 0
	defensores.clear()
	enemigos.clear()
	vuelos.clear()
	impactos.clear()

	# Colocar las 6 clases defendiendo juntas en dos filas tácticas detrás de los 3 tramos
	var puestos := [
		{"h": 0, "tramo": 2, "x": 385.0, "y": 656.0}, # Voluntario (primera línea baja)
		{"h": 2, "tramo": 0, "x": 370.0, "y": 476.0}, # Cazador (primera línea alta)
		{"h": 3, "tramo": 1, "x": 360.0, "y": 566.0}, # Soldado (primera línea centro)
		{"h": 1, "tramo": 0, "x": 225.0, "y": 462.0}, # Exploradora (retaguardia alta)
		{"h": 4, "tramo": 1, "x": 205.0, "y": 556.0}, # Francotiradora (retaguardia centro)
		{"h": 5, "tramo": 2, "x": 220.0, "y": 650.0}, # Comando (retaguardia baja)
	]
	for i in puestos.size():
		var p: Dictionary = puestos[i]
		var h: int = int(p.h)
		defensores.append({
			"id": i, "h": h, "clase": Eq.CLASES[h], "tramo": int(p.tramo),
			"x": float(p.x), "y": float(p.y),
			"balas": C.CARGADOR[h], "turno": 18 + i * 5, "ultimo": -500,
			"recargando": false, "disparos": 0, "bajas": 0, "dano": 0,
		})

	# Oleada mixta inicial repartida por los 3 tramos (caminantes, corredores, blindados)
	for i in 12:
		_crear_enemigo(i % 3, 840.0 + float(i) * 58.0)

## Cambia el nivel construido (Refugio -> Puesto avanzado -> Operaciones -> Mando)
## conservando el porcentaje/daño actual de los tramos sin borrar desperfectos de batalla.
func cambiar_nivel_construido(nuevos_lugares: int, nuevos_pts_rango: int = -1) -> void:
	var prev_max := maxi(1, pv_max_tramo)
	lugares = clampi(nuevos_lugares, 0, 24)
	if nuevos_pts_rango >= 0:
		puntos_rango = nuevos_pts_rango
	var era := Mando.era_por_lugares(lugares)
	var nuevo_max := int(era.resistencia_base)
	for i in tramos.size():
		if tramos[i] <= 0:
			tramos[i] = 0
		else:
			var ratio := float(tramos[i]) / float(prev_max)
			tramos[i] = clampi(int(round(ratio * float(nuevo_max))), 1, nuevo_max)
	pv_max_tramo = nuevo_max

func aplicar_dano_tramo(tramo: int, dano: int) -> void:
	if tramo < 0 or tramo >= tramos.size() or dano <= 0:
		return
	tramos[tramo] = maxi(0, tramos[tramo] - dano)
	golpes_tramo[tramo] = paso

func reparar_tramos() -> void:
	var cura := maxi(10, int(round(float(pv_max_tramo) * 0.35)))
	for i in tramos.size():
		if tramos[i] > 0:
			tramos[i] = mini(pv_max_tramo, tramos[i] + cura)

func estado_fortificacion() -> Dictionary:
	return Mando.estado_fortificacion(lugares, tramos, pv_max_tramo)

func estado_rango() -> Dictionary:
	return Mando.rango_por_puntos(puntos_rango)

func _crear_enemigo(tramo: int, x_ini: float = 1520.0) -> void:
	_serie += 1
	var tipo := 2 if _serie % 5 == 0 else (1 if _serie % 3 == 0 else 0)
	var jitter := _rng.randf_range(-14.0, 14.0)
	enemigos.append({
		"id": _serie, "tramo": tramo, "tipo": tipo,
		"x": x_ini + float(tramo * 24), "y": TRAMOS_Y[tramo] + jitter,
		"vida": C.VIDA[tipo] * 2, "vida_max": C.VIDA[tipo] * 2,
		"recibido": 0, "herido": -400, "caido": -1, "dist": 0.0,
		"ataque": -400, "fuego_pasos": 0, "fuego_dano": 0, "fuego_tic": 0,
	})

func _cerca(a: Dictionary, b: Dictionary) -> bool:
	return float(a.x) < float(b.x)

func _objetivo_para(h: int, tramo_pref: int) -> Dictionary:
	var vivos := enemigos.filter(func(e): return int(e.vida) > 0)
	if vivos.is_empty():
		return {}
	vivos.sort_custom(_cerca)
	if h == 1 or h == 4:
		var buscado := 1 if h == 1 else 2
		for e in vivos:
			if int(e.tipo) == buscado:
				return e
	elif h == 5:
		var mejor := 0
		var grupo: Dictionary = vivos[0]
		for e in vivos:
			var cuenta := 0
			for otro in vivos:
				if absf(float(otro.x) - float(e.x)) <= 180.0 and absf(float(otro.y) - float(e.y)) <= 130.0:
					cuenta += 1
			if cuenta > mejor:
				mejor = cuenta
				grupo = e
		return grupo
	for e in vivos:
		if int(e.tramo) == tramo_pref and float(e.x) <= 950.0:
			return e
	return vivos[0]

func _disparar(d: Dictionary) -> void:
	var h: int = int(d.h)
	var blanco := _objetivo_para(h, int(d.tramo))
	if blanco.is_empty():
		return
	var perfil := armamento.perfil_disparo(str(d.clase), {"carriles": 3})
	d.ultimo = paso
	d.disparos = int(d.disparos) + 1
	disparos += 1
	d.balas = int(d.balas) - 1
	d.recargando = int(d.balas) == 0
	d.turno = paso + int(perfil.intervalo)
	if h == 3 and int(d.balas) % 3 != 0:
		d.turno = paso + 7
	if d.recargando:
		d.turno = paso + C.RECARGA[h]
	var proy: int = int(perfil.proyectiles)
	var vivos := enemigos.filter(func(e): return int(e.vida) > 0 and float(e.x) <= float(blanco.x) + 260.0)
	vivos.sort_custom(_cerca)
	for i in proy:
		var e: Dictionary = vivos[i % vivos.size()] if (proy > 1 and not vivos.is_empty()) else blanco
		var ticks := maxi(3, ceili(maxf(40.0, float(e.x) - float(d.x) - 32.0) / C.RAPIDEZ[h]))
		var destino := Vector2(maxf(MURO_X + 35.0, float(e.x) - float(ticks) * C.AVANCE[int(e.tipo)]), float(e.y) - 65.0)
		if proy > 1:
			destino.y += float(i) * 10.0 - float(proy - 1) * 5.0
		vuelos.append({
			"inicio": paso, "fin": paso + ticks, "defensor": d, "h": h, "objetivo": e,
			"origen": Vector2(float(d.x) + 34.0, float(d.y) - 56.0), "destino": destino,
			"dano": int(perfil.dano), "perforacion": int(perfil.perforacion),
			"retencion_pct": int(perfil.retencion_pct), "ignora_blindaje_pct": int(perfil.ignora_blindaje_pct),
			"fuego_dano": int(perfil.fuego_dano), "fuego_pasos": int(perfil.fuego_pasos),
			"rama": str(perfil.rama), "tono": perfil.tono,
		})

func _herir(e: Dictionary, d: Dictionary, valor: int, ignora_pct: int, es_fuego: bool) -> void:
	if int(e.vida) <= 0:
		return
	var v := valor
	if not es_fuego and int(e.tipo) == 2:
		var pct := clampi(ignora_pct, 0, 100)
		if pct == 0:
			v = ceili(float(v) * 0.5)
		elif pct < 100:
			v = maxi(1, ceili(float(v) * (50.0 + float(pct) * 0.5) / 100.0))
	var real := mini(int(e.vida), v)
	e.vida = int(e.vida) - real
	e.recibido = real + (int(e.recibido) if int(e.herido) == paso else 0)
	e.herido = paso
	dano_total += real
	if not d.is_empty():
		d.dano = int(d.dano) + real
	if int(e.vida) == 0:
		e.caido = paso
		e.fuego_pasos = 0
		bajas += 1
		if not d.is_empty():
			d.bajas = int(d.bajas) + 1

func avanzar() -> void:
	paso += 1
	# 1. Enemigos avanzan, queman y golpean la barricada
	for e in enemigos.duplicate():
		if int(e.vida) > 0:
			var tramo: int = int(e.tramo)
			var tope := MURO_X + 32.0 if tramos[tramo] > 0 else MURO_X - 45.0
			var previo: float = float(e.x)
			e.x = maxf(tope, previo - C.AVANCE[int(e.tipo)] * 1.15)
			e.dist = float(e.dist) + (previo - float(e.x))
			if float(e.x) <= tope + 2.0 and paso - int(e.ataque) >= 54:
				e.ataque = paso
				if tramos[tramo] > 0:
					var dmg_muro := 7 if int(e.tipo) == 2 else (5 if int(e.tipo) == 1 else 3)
					aplicar_dano_tramo(tramo, dmg_muro)
			if int(e.fuego_pasos) > 0:
				e.fuego_pasos = int(e.fuego_pasos) - 1
				e.fuego_tic = int(e.fuego_tic) - 1
				if int(e.fuego_tic) <= 0:
					e.fuego_tic = 30
					_herir(e, {}, int(e.fuego_dano), 100, true)
		elif paso - int(e.caido) >= 72:
			var tr := int(e.tramo)
			enemigos.erase(e)
			_crear_enemigo(tr, 1500.0 + _rng.randf_range(0.0, 90.0))

	# 2. Proyectiles en vuelo
	for v in vuelos.duplicate():
		if int(v.fin) > paso:
			continue
		vuelos.erase(v)
		impactos.append({"destino": v.destino, "paso": paso, "h": int(v.h), "tono": v.tono})
		var d: Dictionary = v.defensor
		var h: int = int(v.h)
		var dmg: int = int(v.dano)
		var ign: int = int(v.ignora_blindaje_pct)
		var fd: int = int(v.fuego_dano)
		var fp: int = int(v.fuego_pasos)
		if h == 5:
			for e in enemigos:
				if int(e.vida) > 0 and absf(float(e.x) - float(v.destino.x)) <= 165.0 and absf(float(e.y) - float(v.destino.y)) <= 145.0:
					_herir(e, d, dmg, ign, false)
					if fd > 0 and fp > 0 and int(e.vida) > 0:
						e.fuego_dano = maxi(int(e.fuego_dano), fd)
						e.fuego_pasos = maxi(int(e.fuego_pasos), fp)
						if int(e.fuego_tic) <= 0:
							e.fuego_tic = 30
		else:
			var obj: Dictionary = v.objetivo
			_herir(obj, d, dmg, ign, false)
			if fd > 0 and fp > 0 and int(obj.vida) > 0:
				obj.fuego_dano = maxi(int(obj.fuego_dano), fd)
				obj.fuego_pasos = maxi(int(obj.fuego_pasos), fp)
				if int(obj.fuego_tic) <= 0:
					obj.fuego_tic = 30
			var perf: int = int(v.perforacion)
			if perf > 0:
				var detras := enemigos.filter(func(o): return int(o.vida) > 0 and o != obj and float(o.x) >= float(obj.x) - 10.0)
				detras.sort_custom(_cerca)
				var dp := dmg
				for k in mini(perf, detras.size()):
					dp = maxi(1, int(floor(float(dp * int(v.retencion_pct)) / 100.0)))
					_herir(detras[k], d, dp, ign, false)

	while not impactos.is_empty() and paso - int(impactos.front().paso) > 30:
		impactos.pop_front()

	# 3. Turno de disparo de cada una de las 6 clases
	for d in defensores:
		if paso < int(d.turno):
			continue
		if d.recargando:
			d.recargando = false
			d.balas = C.CARGADOR[int(d.h)]
		_disparar(d)

func clases_que_han_disparado() -> int:
	var n := 0
	for d in defensores:
		if int(d.disparos) > 0:
			n += 1
	return n

# --- Persistencia separando nivel construido y daño actual ---
func guardar() -> Dictionary:
	return {
		"lugares": lugares,
		"puntos_rango": puntos_rango,
		"pv_max_tramo": pv_max_tramo,
		"tramos": tramos.duplicate(),
		"paso": paso,
		"disparos": disparos,
		"bajas": bajas,
		"dano_total": dano_total,
		"armamento": armamento.guardar(),
	}

func cargar(datos: Variant) -> bool:
	if not datos is Dictionary:
		return false
	var l := int(datos.get("lugares", -1))
	var pr := int(datos.get("puntos_rango", -1))
	var tr = datos.get("tramos")
	if l < 0 or l > 24 or pr < 0 or not tr is Array or tr.size() != 3:
		return false
	var era := Mando.era_por_lugares(l)
	var esperado_max := int(era.resistencia_base)
	var copia_tramos: Array[int] = []
	for v in tr:
		var iv := int(v)
		if iv < 0 or iv > esperado_max:
			return false
		copia_tramos.append(iv)
	if datos.has("armamento") and not armamento.cargar(datos.armamento):
		return false
	lugares = l
	puntos_rango = pr
	pv_max_tramo = esperado_max
	tramos = copia_tramos
	paso = maxi(0, int(datos.get("paso", 0)))
	disparos = maxi(0, int(datos.get("disparos", 0)))
	bajas = maxi(0, int(datos.get("bajas", 0)))
	dano_total = maxi(0, int(datos.get("dano_total", 0)))
	return true
