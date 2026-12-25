extends SceneTree
## Prueba automatizada F02 · Audio completo, ajustes, accesibilidad y 3 perfiles aislados.
## - Ajustes: valores por defecto, saneado de JSON corrupto/fuera de rango, guardado atómico y doble carga.
## - Buses: Master, Musica y SFX; silencio inicial seguro y volúmenes independientes.
## - Música procedural: 7 temas válidos y mapeo correcto por región/minijefe/jefe regional.
## - SFX: armas de las 6 clases + clips de interfaz no vacíos y con señal audible.
## - Accesibilidad/Pantalla: vibración independiente de movimiento reducido y 720p/1080p/1440p.
## - Perfiles: 3 ranuras aisladas, resumen, duplicación a ranura vacía y reinicio con respaldo.

const Ajustes := preload("res://datos/ajustes.gd")
const Musica := preload("res://vista/musica.gd")
const Sonido := preload("res://vista/sonido_duelo.gd")
const Guardado := preload("res://datos/guardado.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const Catalogo := preload("res://datos/catalogo.gd")

var errores := 0

func verificar(ok: bool, msg: String) -> void:
	if not ok:
		errores += 1
		push_error("F02 FALLO: " + msg)

func _pcm_pico(wav: AudioStreamWAV) -> int:
	if wav == null or wav.data.size() < 4:
		return 0
	var pico := 0
	var paso := maxi(2, int(wav.data.size() / 2000) * 2)
	var i := 0
	while i + 1 < wav.data.size():
		var v := absi(wav.data.decode_s16(i))
		if v > pico:
			pico = v
		i += paso
	return pico

func _init() -> void:
	var dir_tmp := "user://prueba-f02-%d" % int(Time.get_unix_time_from_system())
	DirAccess.make_dir_recursive_absolute(dir_tmp)
	Ajustes.raiz_perfiles = dir_tmp

	# 1. Valores por defecto y saneado
	var def := Ajustes.por_defecto()
	verificar(bool(def.silencio) == true and str(def.resolucion) == "1280x720" and str(def.perfil_activo) == "perfil_1",
		"Por defecto arranca en silencio, 720p y perfil_1")
	var san := Ajustes.sanear({
		"vol_general": 999, "vol_musica": -20, "vol_sfx": 65,
		"silencio": "no_bool", "vibracion": false, "movimiento_reducido": true,
		"resolucion": "9999x9999", "perfil_activo": "hack", "pantalla_completa": true,
	})
	verificar(int(san.vol_general) == 100 and int(san.vol_musica) == 0 and int(san.vol_sfx) == 65,
		"Saneado acota volúmenes 0..100")
	verificar(bool(san.silencio) == true and bool(san.vibracion) == false and bool(san.movimiento_reducido) == true,
		"Saneado valida booleanos y conserva vibración/reducido independientes")
	verificar(str(san.resolucion) == "1280x720" and str(san.perfil_activo) == "perfil_1" and bool(san.pantalla_completa) == true,
		"Saneado rechaza resolución y perfil fuera de lista blanca")

	# 2. Guardado atómico y doble carga
	var ruta_aj := dir_tmp.path_join("ajustes.json")
	Ajustes.cargar(ruta_aj, false)
	Ajustes.fijar("vol_general", 70, false)
	Ajustes.fijar("vol_musica", 30, false)
	Ajustes.fijar("vol_sfx", 85, false)
	Ajustes.fijar("silencio", false, false)
	Ajustes.fijar("vibracion", false, false)
	Ajustes.fijar("movimiento_reducido", true, false)
	Ajustes.fijar("resolucion", "2560x1440", false)
	Ajustes.fijar("pantalla_completa", true, false)
	Ajustes.fijar("perfil_activo", "perfil_2", true)
	var c1 := Ajustes.cargar(ruta_aj, false)
	var c2 := Ajustes.cargar(ruta_aj, false)
	verificar(c1 == c2 and int(c2.vol_general) == 70 and int(c2.vol_musica) == 30 and int(c2.vol_sfx) == 85,
		"Doble carga de ajustes conserva volúmenes")
	verificar(bool(c2.vibracion) == false and bool(c2.movimiento_reducido) == true and str(c2.resolucion) == "2560x1440" and str(c2.perfil_activo) == "perfil_2",
		"Doble carga conserva accesibilidad, pantalla y perfil activo")

	# Archivo corrupto vuelve a valores seguros
	var fc := FileAccess.open(ruta_aj, FileAccess.WRITE)
	if fc != null:
		fc.store_string("{json roto")
		fc.close()
	var c_rot := Ajustes.cargar(ruta_aj, false)
	verificar(bool(c_rot.silencio) == true and str(c_rot.resolucion) == "1280x720",
		"JSON corrupto vuelve a valores por defecto seguros")

	# 3. Buses de audio (Master, Musica, SFX)
	Ajustes.aplicar_audio(true)
	verificar(AudioServer.get_bus_index("Musica") >= 0 and AudioServer.get_bus_index("SFX") >= 0,
		"Buses Musica y SFX creados")
	verificar(AudioServer.is_bus_mute(0), "Master silenciado con silencio=true")
	Ajustes.fijar("silencio", false, false)
	Ajustes.fijar("vol_general", 80, false)
	Ajustes.fijar("vol_musica", 0, false)
	Ajustes.fijar("vol_sfx", 60, false)
	Ajustes.aplicar_audio(true)
	verificar(not AudioServer.is_bus_mute(0), "Master activo con silencio=false y vol_general>0")
	verificar(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musica")), "Bus Musica silenciado a 0%")
	verificar(not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "Bus SFX activo a 60%")
	Ajustes.aplicar_audio(false)
	verificar(AudioServer.is_bus_mute(0), "Al perder el foco se silencia Master")

	# 4. Resoluciones whitelist
	verificar(Ajustes.tamano_resolucion("1280x720") == Vector2i(1280, 720), "720p exacto")
	verificar(Ajustes.tamano_resolucion("1920x1080") == Vector2i(1920, 1080), "1080p exacto")
	verificar(Ajustes.tamano_resolucion("2560x1440") == Vector2i(2560, 1440), "1440p exacto")

	# 5. Música procedural (mapeo + síntesis válida)
	verificar(Musica.tema_para_combate(0, false) == "region_0", "Z01 usa region_0")
	verificar(Musica.tema_para_combate(4, false) == "region_1", "Z05 usa region_1")
	verificar(Musica.tema_para_combate(7, false) == "region_2", "Z08 usa region_2")
	verificar(Musica.tema_para_combate(10, false) == "region_3", "Z11 usa region_3")
	verificar(Musica.tema_para_combate(1, true) == "jefe_mini", "El Gigante usa jefe_mini")
	verificar(Musica.tema_para_combate(2, true) == "jefe_regional", "El Leñador usa jefe_regional")
	verificar(Musica.tema_para_combate(11, true) == "jefe_regional", "La Reina usa jefe_regional")
	for t_id in Musica.TEMAS:
		var wav_m: AudioStreamWAV = Musica.sintetizar_tema(t_id)
		var pico_m := _pcm_pico(wav_m)
		verificar(wav_m.loop_mode == AudioStreamWAV.LOOP_FORWARD and pico_m > 1500,
			"Tema %s loopable y audible (pico=%d)" % [t_id, pico_m])

	# 6. SFX de las 6 clases + UI
	for s_arm in Sonido.CLIPS_ARMAS:
		var wa: AudioStreamWAV = Sonido.sintetizar_clip_sfx(s_arm)
		verificar(_pcm_pico(wa) > 1000, "SFX arma %s audible" % s_arm)
	for s_ui in Sonido.CLIPS_UI:
		var wu: AudioStreamWAV = Sonido.sintetizar_clip_sfx(s_ui)
		verificar(_pcm_pico(wu) > 1000, "SFX UI %s audible" % s_ui)

	# 7. Gestión de 3 perfiles (vacíos, guardar partida real, duplicar, reiniciar con respaldo)
	for pid in Ajustes.PERFILES:
		verificar(bool(Ajustes.resumen_perfil(pid).vacio), "Perfil %s inicialmente vacío" % pid)
	var c1_dir := Ajustes.carpeta_perfil("perfil_1")
	DirAccess.make_dir_recursive_absolute(c1_dir)
	var g := Guardado.new(c1_dir, true)
	var rel := Reloj.new(Catalogo.cargar("expedicion_pinar"), 19026)
	rel.partida.campana_extendida = true
	verificar(g.guardar(rel, {"reposo": false, "reducido": false, "omitir": false, "final": 0.0, "transicion": 0.0, "presion": 0.0, "campamento": true}),
		"Guardar partida real en perfil_1")
	var r1 := Ajustes.resumen_perfil("perfil_1")
	verificar(not bool(r1.vacio) and not bool(r1.bloqueado) and "El Pinar" in str(r1.titulo),
		"Resumen válido de perfil_1: %s" % str(r1))
	var dup_ok := Ajustes.duplicar_perfil("perfil_1", "perfil_2")
	verificar(bool(dup_ok.ok) and not bool(Ajustes.resumen_perfil("perfil_2").vacio),
		"Duplicar perfil_1 -> perfil_2")
	var dup_no := Ajustes.duplicar_perfil("perfil_1", "perfil_2")
	verificar(not bool(dup_no.ok), "No permite sobrescribir perfil_2 ocupado")
	var rei_ok := Ajustes.reiniciar_perfil("perfil_2")
	verificar(bool(rei_ok.ok) and bool(Ajustes.resumen_perfil("perfil_2").vacio) and FileAccess.file_exists(Ajustes.carpeta_perfil("perfil_2").path_join("partida.json.respaldo-anterior")),
		"Reiniciar perfil_2 deja ranura vacía y copia .respaldo-anterior")

	# Dejar Ajustes en modo silencioso/aislado al salir
	Ajustes.cargar("user://ajustes.json", true)
	Ajustes.aplicar_audio(false)
	print("Prueba F02 · %d fallos · 7 temas · %d armas SFX · %d UI SFX · 3 perfiles OK" % [errores, Sonido.CLIPS_ARMAS.size(), Sonido.CLIPS_UI.size()])
	quit(0 if errores == 0 else 1)
