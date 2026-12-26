extends SceneTree
## F04 · Caza de bugs y blindaje de progreso (sin tocar perfiles personales):
## - Migración/carga de formatos anteriores (v1 duelo_pinar, v5 expedición, ejercito_guardado UTF-8).
## - Cierre inesperado: limpieza de archivos .tmp/.bak.tmp huérfanos y recuperación de principal truncado.
## - Daño e incompatibilidad: principal v999 con .bak válido, v6 con vista corrupta/SHA256 alterado,
##   doble corrupción bloqueada y detección de cambio externo en disco.
## - Tiempo ausente extremo: -3600, 0, NAN, INF, 1 000 000 s (acotado), panel abierto en automatización
##   y 4 h en modo tranquilo con fracción < 1.0.
## - Cero duplicaciones tras doble carga consecutiva v6 en combate activo y en descanso/Campamento.

const Catalogo := preload("res://datos/catalogo.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const Guardado := preload("res://datos/guardado.gd")
const EjercitoGuardado := preload("res://datos/ejercito_guardado.gd")
const Ausente := preload("res://simulacion/ausente.gd")
const Continuidad := preload("res://simulacion/continuidad.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("F04 FALLO: " + msg)

func _vista_limpia(reposo: bool = false) -> Dictionary:
	return {
		"reposo": reposo, "reducido": false, "omitir": false,
		"final": 0.0, "transicion": 0.0, "presion": 0.25,
	}

func _escribir(ruta: String, texto: String) -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f != null:
		f.store_string(texto)
		f.close()

func _envolver_sobre(datos: Dictionary) -> String:
	var cuerpo := JSON.stringify(datos, "", true, true)
	return JSON.stringify({"datos": cuerpo, "control": cuerpo.sha256_text()})

func _leer_json_sobre(ruta: String) -> Dictionary:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return {}
	var j := JSON.new()
	if j.parse(f.get_as_text()) != OK or not j.data is Dictionary:
		return {}
	var s: Dictionary = j.data
	if j.parse(str(s.get("datos", ""))) != OK or not j.data is Dictionary:
		return {}
	return j.data

func _sub(base: String, nombre: String) -> String:
	var d := base.path_join(nombre)
	DirAccess.make_dir_recursive_absolute(d)
	return d

func _init() -> void:
	var root_tmp := "user://prueba-f04-%d" % int(Time.get_unix_time_from_system())
	DirAccess.make_dir_recursive_absolute(root_tmp)

	_probar_formatos_anteriores(root_tmp)
	_probar_ejercito_guardado(root_tmp)
	_probar_cierre_y_corrupcion(root_tmp)
	_probar_cambio_externo(root_tmp)
	_probar_tiempo_ausente_extremo()
	_probar_doble_carga_combate(root_tmp)
	_probar_doble_carga_descanso(root_tmp)

	print("Prueba F04 · %d fallos" % errores)
	quit(0 if errores == 0 else 1)

func _probar_formatos_anteriores(base: String) -> void:
	# v1 duelo_pinar
	var d_v1 := _sub(base, "v1")
	var g_v1 := Guardado.new(d_v1, false)
	var r_v1 := Reloj.new(Catalogo.cargar("duelo_pinar"), 19026)
	verificar(r_v1.partida.reclutar(), "v1 recluta")
	for _i in 600:
		r_v1.partida.avanzar()
	verificar(g_v1.guardar(r_v1, _vista_limpia(false)), "v1 guardar")
	var c_v1 := Guardado.new(d_v1, false).cargar()
	verificar(not c_v1.is_empty() and int(c_v1.estado.paso) == 600, "v1 cargar exacto en paso 600")

	# v5 expedición (campana_extendida = false)
	var d_v5 := _sub(base, "v5")
	var g_v5 := Guardado.new(d_v5, true)
	var r_v5 := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	r_v5.partida.campana_extendida = false
	verificar(r_v5.partida.reclutar(), "v5 recluta")
	for _i in 720:
		r_v5.partida.avanzar()
	verificar(g_v5.guardar(r_v5, _vista_limpia(false)), "v5 guardar")
	var raw_v5 := _leer_json_sobre(g_v5.ruta)
	verificar(int(raw_v5.get("version", 0)) == 5, "Formato expedición histórica es v5")
	var c_v5 := Guardado.new(d_v5, true).cargar()
	verificar(not c_v5.is_empty() and int(c_v5.estado.paso) == 720, "v5 cargar exacto en paso 720")

func _probar_ejercito_guardado(base: String) -> void:
	var d_ej := _sub(base, "ej")
	var eg := EjercitoGuardado.new(d_ej)
	var payload := {
		"version": 1,
		"nota": "Señalización · Pólvora · Acción",
		"activos": ["voluntario", "exploradora"],
		"paso": 123,
	}
	verificar(eg.guardar(payload), "ejercito_guardado guarda payload UTF-8")
	# Dejar huérfanos .tmp/.bak.tmp y corromper principal
	_escribir(eg.ruta + ".tmp", "basura_tmp")
	_escribir(eg.ruta + ".bak.tmp", "basura_bak_tmp")
	_escribir(eg.ruta, "{truncado")
	var rec := EjercitoGuardado.new(d_ej).cargar()
	verificar(str(rec.get("nota", "")) == "Señalización · Pólvora · Acción", "ejercito_guardado recupera desde .bak")
	verificar(not FileAccess.file_exists(eg.ruta + ".tmp") and not FileAccess.file_exists(eg.ruta + ".bak.tmp"),
		"ejercito_guardado limpia .tmp/.bak.tmp huérfanos al cargar")

	# Exceder MAX_BYTES en UTF-8 debe rechazarse sin sobrescribir el bueno
	var enorme := "ñ".repeat(20000) # 40 000 bytes UTF-8 > 32 768 MAX_BYTES aunque length() sea 20 000
	verificar(not EjercitoGuardado.new(d_ej).guardar({"big": enorme}), "ejercito_guardado rechaza tamaño real en bytes UTF-8")

func _probar_cierre_y_corrupcion(base: String) -> void:
	var d := _sub(base, "corrupto")
	var g := Guardado.new(d, true)
	var r := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	r.partida.campana_extendida = true
	verificar(r.partida.reclutar(), "v6 recluta")
	for _i in 300:
		r.partida.avanzar()
	verificar(g.guardar(r, _vista_limpia(false)), "v6 guardar válido + .bak")
	var raw_ok := _leer_json_sobre(g.ruta)

	# 1) Huérfanos .tmp y principal vacío/truncado -> recupera desde .bak
	_escribir(g.ruta + ".tmp", "parcial")
	_escribir(g.ruta + ".bak.tmp", "parcial2")
	_escribir(g.ruta, "")
	var g1 := Guardado.new(d, true)
	var c1 := g1.cargar()
	verificar(not c1.is_empty() and g1.aviso == "Copia de seguridad recuperada", "Principal vacío recupera desde .bak")
	verificar(not FileAccess.file_exists(g1.ruta + ".tmp") and not FileAccess.file_exists(g1.ruta + ".bak.tmp"),
		"Limpia archivos .tmp y .bak.tmp tras cierre inesperado")
	verificar(g1.guardar(c1.reloj, c1.vista), "Tras recuperar .bak se puede volver a guardar")

	# 2) Principal con versión futura/incompatible (999) firmada + .bak válido -> PRESERVA y bloquea (invariante B03)
	var v999 := raw_ok.duplicate(true)
	v999.version = 999
	_escribir(g.ruta, _envolver_sobre(v999))
	var g2 := Guardado.new(d, true)
	var c2 := g2.cargar()
	verificar(c2.is_empty() and g2.bloqueado and g2.aviso == "Guardado incompatible",
		"Principal de versión futura (v999) se preserva y bloquea sin sobrescribir con .bak")

	# 3) Principal v6 con vista.final = 9999 + .bak válido -> recupera desde .bak
	var bad_final := raw_ok.duplicate(true)
	bad_final.vista.final = 9999.0
	_escribir(g.ruta, _envolver_sobre(bad_final))
	var g3 := Guardado.new(d, true)
	var c3 := g3.cargar()
	verificar(not c3.is_empty() and g3.aviso == "Copia de seguridad recuperada",
		"v6 con vista.final=9999 rechazado y recuperado desde .bak")

	# 4) Principal v6 con vista.presion = -1 + .bak válido -> recupera desde .bak
	var bad_pres := raw_ok.duplicate(true)
	bad_pres.vista.presion = -1.0
	_escribir(g.ruta, _envolver_sobre(bad_pres))
	var g4 := Guardado.new(d, true)
	var c4 := g4.cargar()
	verificar(not c4.is_empty() and g4.aviso == "Copia de seguridad recuperada",
		"v6 con vista.presion=-1 rechazado y recuperado desde .bak")

	# 5) Principal con SHA256 alterado + .bak válido -> recupera desde .bak
	_escribir(g.ruta, JSON.stringify({"datos": JSON.stringify(raw_ok), "control": "0".repeat(64)}))
	var g5 := Guardado.new(d, true)
	var c5 := g5.cargar()
	verificar(not c5.is_empty() and g5.aviso == "Copia de seguridad recuperada",
		"SHA256 alterado recupera desde .bak")

	# 6) Ambos corruptos -> bloqueado == true
	_escribir(g.ruta, "{roto")
	_escribir(g.ruta + ".bak", "{roto2")
	var g6 := Guardado.new(d, true)
	var c6 := g6.cargar()
	verificar(c6.is_empty() and g6.bloqueado and g6.aviso == "No se pudo leer la partida ni su copia",
		"Doble corrupción bloquea con aviso claro")

	# 7) Ambos incompatibles -> bloqueado == true con aviso incompatible
	_escribir(g.ruta, _envolver_sobre(v999))
	_escribir(g.ruta + ".bak", _envolver_sobre(v999))
	var g7 := Guardado.new(d, true)
	var c7 := g7.cargar()
	verificar(c7.is_empty() and g7.bloqueado and g7.aviso == "Guardado incompatible",
		"Doble incompatibilidad bloquea con aviso Guardado incompatible")

func _probar_cambio_externo(base: String) -> void:
	var d := _sub(base, "externo")
	var g := Guardado.new(d, true)
	var r := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	r.partida.campana_extendida = true
	r.partida.reclutar()
	verificar(g.guardar(r, _vista_limpia(false)), "Guardar inicial para test externo")
	var contenido_externo := _envolver_sobre({"version": 999, "marca": "externo"})
	_escribir(g.ruta, contenido_externo)
	for _i in 30:
		r.partida.avanzar()
	verificar(not g.guardar(r, _vista_limpia(false)) and g.bloqueado,
		"Cambio externo en disco bloquea guardado sin sobrescribir")
	var ver := FileAccess.open(g.ruta, FileAccess.READ)
	verificar(ver != null and ver.get_as_text() == contenido_externo,
		"El archivo externo permanece intacto")

func _probar_tiempo_ausente_extremo() -> void:
	var r := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	r.partida.campana_extendida = true
	r.partida.reclutar()
	for bad_s in [-3600.0, 0.0, NAN, INF]:
		var inf_b := Ausente.simular(r, bad_s)
		verificar(int(inf_b.pasos_simulados) == 0 and str(inf_b.motivo_parada) == "sin_tiempo",
			"Tiempo ausente inválido (%s) no avanza pasos" % str(bad_s))

	# Panel abierto en automatizacion bloquea avance ausente
	r.partida.automatizacion.abrir_panel("clases")
	var inf_pan := Ausente.simular(r, 120.0)
	verificar(int(inf_pan.pasos_simulados) == 0 and str(inf_pan.motivo_parada) == "pausa",
		"Panel abierto en partida.automatizacion bloquea tiempo ausente")
	r.partida.automatizacion.cerrar_panel()

	# Exceder tope (1 000 000 s) con max_segundos negativo vuelve al tope por defecto
	var r_cap := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	r_cap.partida.campana_extendida = true
	r_cap.partida.reclutar()
	var inf_cap := Ausente.simular(r_cap, 1000000.0, {"max_segundos": -5.0, "tranquilo": true, "detener_en_descanso": true})
	verificar(str(inf_cap.motivo_parada) == "descanso" and r_cap.partida.en_descanso() and r_cap.fraccion() < 1.0,
		"Ausencia extrema (1 000 000 s) con tope inválido se acota y detiene en descanso")

	# 4 h en modo tranquilo
	var r_4h := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	r_4h.partida.campana_extendida = true
	r_4h.partida.reclutar()
	var inf_4h := Ausente.simular(r_4h, 14400.0, {"tranquilo": true, "detener_en_descanso": true})
	verificar(str(inf_4h.motivo_parada) == "descanso" and r_4h.fraccion() >= 0.0 and r_4h.fraccion() < 1.0,
		"4 h en modo tranquilo se detiene en descanso con fracción válida < 1.0")

func _probar_doble_carga_combate(base: String) -> void:
	var d := _sub(base, "doble_combate")
	var r_cont := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	var p := r_cont.partida
	p.campana_extendida = true
	p._ejercito_activo = true
	p.maestria.registrar_liberacion(1)
	p.maestria.registrar_liberacion(2)
	p.construir_obra_campamento("estacas_camp")
	p.desbloquear_doctrina_campamento("balistica")
	p.encender_estrella_campana("N1")
	p.aplicar_bonos_inicio_ronda()
	p.reclutar()

	# Avanzar hasta tener balas en vuelo, daño en muro y XP acumulada
	for _i in 1800:
		p.avanzar()
		if _i > 600 and p._balas.size() > 0:
			break
	p._tramos[0] = maxi(1, int(p._datos.muro.resistencia) - 4)
	r_cont.recuperar_fraccion(0.42)

	# Clonar referencia continua ANTES de guardar/cargar
	var g := Guardado.new(d, true)
	verificar(g.guardar(r_cont, _vista_limpia(false)), "Guardar combate activo v6")

	# Avanzar referencia continua 300 pasos
	var snap_ini := p.resumen()
	var balas_ini := p._balas.size()
	var tramos_ini := p._tramos.duplicate()
	var obras_ini := p.campamento.obras.duplicate()
	var est_ini := p.constelacion.encendidas.duplicate()
	var doc_ini := p.campamento.doctrina_activa
	for _i in 300:
		p.avanzar()
	var ref_fin := p.resumen()
	var ref_tramos := p._tramos.duplicate()

	# Primera carga -> guardar -> segunda carga
	var g1 := Guardado.new(d, true)
	var c1 := g1.cargar()
	verificar(not c1.is_empty(), "Primera carga v6 combate activo")
	verificar(g1.guardar(c1.reloj, c1.vista), "Re-guardar tras primera carga")
	var g2 := Guardado.new(d, true)
	var c2 := g2.cargar()
	verificar(not c2.is_empty(), "Segunda carga consecutiva v6 combate activo")

	var p2 = c2.reloj.partida
	verificar(p2.resumen() == snap_ini and p2._balas.size() == balas_ini and p2._tramos == tramos_ini,
		"Doble carga v6 conserva paso, balas, muro y XP exactos")
	verificar(p2.campamento.obras == obras_ini and p2.constelacion.encendidas == est_ini and p2.campamento.doctrina_activa == doc_ini,
		"Doble carga v6 conserva obras, estrellas y doctrina sin duplicar")

	for _i in 300:
		p2.avanzar()
	verificar(p2.resumen() == ref_fin and p2._tramos == ref_tramos,
		"Tras 300 pasos la doble carga coincide bit a bit con la partida continua")

func _probar_doble_carga_descanso(base: String) -> void:
	var d := _sub(base, "doble_descanso")
	var r := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	var p := r.partida
	p.campana_extendida = true
	p._ejercito_activo = true
	p.reclutar()
	Ausente.simular(r, 600.0, {"tranquilo": true, "detener_en_descanso": true})
	verificar(p.en_descanso() and p.terminada(), "Llega a descanso tras liberar zona")
	var mon_0 := int(p.resumen().monedas)
	var comp_0 := p.componentes_campana()
	var mer_0 := p.meritos_campana()
	var obras_0 := p.campamento.obras.duplicate()

	var g := Guardado.new(d, true)
	verificar(g.guardar(r, _vista_limpia(true)), "Guardar descanso v6")
	var g1 := Guardado.new(d, true)
	var c1 := g1.cargar()
	verificar(not c1.is_empty() and g1.guardar(c1.reloj, c1.vista), "Primera carga y re-guardado en descanso")
	var g2 := Guardado.new(d, true)
	var c2 := g2.cargar()
	verificar(not c2.is_empty(), "Segunda carga consecutiva en descanso")
	var p2 = c2.reloj.partida
	verificar(int(p2.resumen().monedas) == mon_0 and p2.componentes_campana() == comp_0 and p2.meritos_campana() == mer_0 and p2.campamento.obras == obras_0,
		"Cero duplicaciones de monedas, componentes, méritos u obras tras doble carga en descanso")
