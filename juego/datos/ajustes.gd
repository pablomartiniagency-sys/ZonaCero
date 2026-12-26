extends RefCounted
## F02 · Ajustes persistentes de audio, pantalla, accesibilidad y gestión de 3 perfiles.
## Mantiene arranque seguro en silencio y compatibilidad exacta con `user://expedicion-campana`.

const Guardado := preload("res://datos/guardado.gd")
const Region := preload("res://datos/region.gd")

const RESOLUCIONES := ["1280x720", "1920x1080", "2560x1440"]
const ETIQUETAS_RES := {
	"1280x720": "1280 × 720 (720p)",
	"1920x1080": "1920 × 1080 (1080p)",
	"2560x1440": "2560 × 1440 (1440p)",
}
const PERFILES := ["perfil_1", "perfil_2", "perfil_3"]
const NOMBRES_PERFIL := {
	"perfil_1": "Perfil 1 · Principal",
	"perfil_2": "Perfil 2",
	"perfil_3": "Perfil 3",
}
const CARPETAS_PERFIL := {
	"perfil_1": "expedicion-campana",
	"perfil_2": "expedicion-campana-p2",
	"perfil_3": "expedicion-campana-p3",
}
const PICO_DB := -10.0

static var datos: Dictionary = por_defecto()
static var ruta_actual: String = "user://ajustes.json"
static var aislado: bool = false
static var raiz_perfiles: String = "user://"

static func por_defecto() -> Dictionary:
	return {
		"version": 1,
		"vol_general": 25,
		"vol_musica": 45,
		"vol_sfx": 75,
		"silencio": true,
		"vibracion": true,
		"movimiento_reducido": false,
		"pantalla_completa": false,
		"graficos_bajos": false,
		"resolucion": "1280x720",
		"perfil_activo": "perfil_1",
	}

static func sanear(raw: Variant) -> Dictionary:
	var out: Dictionary = por_defecto()
	if not raw is Dictionary:
		return out
	var d: Dictionary = raw
	if d.has("vol_general") and (d.vol_general is int or d.vol_general is float):
		out.vol_general = clampi(int(round(float(d.vol_general))), 0, 100)
	if d.has("vol_musica") and (d.vol_musica is int or d.vol_musica is float):
		out.vol_musica = clampi(int(round(float(d.vol_musica))), 0, 100)
	if d.has("vol_sfx") and (d.vol_sfx is int or d.vol_sfx is float):
		out.vol_sfx = clampi(int(round(float(d.vol_sfx))), 0, 100)
	if d.has("silencio") and d.silencio is bool:
		out.silencio = bool(d.silencio)
	if d.has("vibracion") and d.vibracion is bool:
		out.vibracion = bool(d.vibracion)
	if d.has("movimiento_reducido") and d.movimiento_reducido is bool:
		out.movimiento_reducido = bool(d.movimiento_reducido)
	if d.has("pantalla_completa") and d.pantalla_completa is bool:
		out.pantalla_completa = bool(d.pantalla_completa)
	if d.has("graficos_bajos") and d.graficos_bajos is bool:
		out.graficos_bajos = bool(d.graficos_bajos)
	var res: String = str(d.get("resolucion", "1280x720"))
	if res in RESOLUCIONES:
		out.resolucion = res
	var perf: String = str(d.get("perfil_activo", "perfil_1"))
	if perf in PERFILES:
		out.perfil_activo = perf
	return out

static func cargar(ruta: String = "user://ajustes.json", solo_memoria: bool = false) -> Dictionary:
	ruta_actual = ruta
	aislado = solo_memoria
	datos = por_defecto()
	if solo_memoria:
		return datos.duplicate(true)
	if not FileAccess.file_exists(ruta):
		return datos.duplicate(true)
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return datos.duplicate(true)
	var txt: String = f.get_as_text()
	f.close()
	if txt.is_empty() or txt.length() > 65536:
		return datos.duplicate(true)
	var json := JSON.new()
	if json.parse(txt) != OK:
		return datos.duplicate(true)
	datos = sanear(json.data)
	return datos.duplicate(true)

static func guardar() -> bool:
	if aislado:
		return true
	datos = sanear(datos)
	var dir_base: String = ruta_actual.get_base_dir()
	if not dir_base.is_empty():
		DirAccess.make_dir_recursive_absolute(dir_base)
	var tmp: String = ruta_actual + ".tmp"
	var texto: String = JSON.stringify(datos, "\t", true, true)
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texto)
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK:
		return false
	var ver := FileAccess.open(tmp, FileAccess.READ)
	if ver == null or ver.get_as_text() != texto:
		return false
	ver.close()
	return DirAccess.rename_absolute(tmp, ruta_actual) == OK

static func fijar(clave: String, valor: Variant, guardar_disco: bool = true) -> void:
	if not por_defecto().has(clave):
		return
	var copia: Dictionary = datos.duplicate(true)
	copia[clave] = valor
	datos = sanear(copia)
	if guardar_disco:
		guardar()

static func vibracion_activa() -> bool:
	return bool(datos.get("vibracion", true))

static func movimiento_reducido() -> bool:
	return bool(datos.get("movimiento_reducido", false))

static func graficos_bajos() -> bool:
	return bool(datos.get("graficos_bajos", false))

static func perfil_activo() -> String:
	var p: String = str(datos.get("perfil_activo", "perfil_1"))
	return p if p in PERFILES else "perfil_1"

static func asegurar_buses() -> void:
	for nombre_bus in ["Musica", "SFX"]:
		if AudioServer.get_bus_index(nombre_bus) == -1:
			var idx: int = AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, nombre_bus)
			AudioServer.set_bus_send(idx, "Master")

static func aplicar_audio(foco: bool = true) -> void:
	asegurar_buses()
	var vg: int = clampi(int(datos.get("vol_general", 25)), 0, 100)
	var vm: int = clampi(int(datos.get("vol_musica", 45)), 0, 100)
	var vs: int = clampi(int(datos.get("vol_sfx", 75)), 0, 100)
	var sil: bool = bool(datos.get("silencio", true))

	AudioServer.set_bus_volume_db(0, PICO_DB + linear_to_db(maxf(0.001, float(vg) / 100.0)))
	AudioServer.set_bus_mute(0, not foco or sil or vg <= 0)

	var idx_m: int = AudioServer.get_bus_index("Musica")
	if idx_m >= 0:
		AudioServer.set_bus_volume_db(idx_m, linear_to_db(maxf(0.001, float(vm) / 100.0)))
		AudioServer.set_bus_mute(idx_m, vm <= 0)

	var idx_s: int = AudioServer.get_bus_index("SFX")
	if idx_s >= 0:
		AudioServer.set_bus_volume_db(idx_s, linear_to_db(maxf(0.001, float(vs) / 100.0)))
		AudioServer.set_bus_mute(idx_s, vs <= 0)

static func tamano_resolucion(clave: String) -> Vector2i:
	match clave:
		"1920x1080":
			return Vector2i(1920, 1080)
		"2560x1440":
			return Vector2i(2560, 1440)
		_:
			return Vector2i(1280, 720)

static func aplicar_pantalla(ventana: Window) -> void:
	if ventana == null or DisplayServer.get_name() == "headless":
		return
	var full: bool = bool(datos.get("pantalla_completa", false))
	if full:
		ventana.mode = Window.MODE_FULLSCREEN
		return
	ventana.mode = Window.MODE_WINDOWED
	var deseo: Vector2i = tamano_resolucion(str(datos.get("resolucion", "1280x720")))
	var scr: int = ventana.current_screen
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(scr)
	if usable.size.x > 320 and usable.size.y > 240:
		var max_w: int = maxi(800, usable.size.x)
		var max_h: int = maxi(450, usable.size.y)
		var w: int = mini(deseo.x, max_w)
		var h: int = mini(deseo.y, max_h)
		ventana.size = Vector2i(w, h)
		ventana.position = usable.position + (usable.size - ventana.size) / 2
	else:
		ventana.size = deseo

static func carpeta_perfil(id: String) -> String:
	var pid: String = id if id in PERFILES else "perfil_1"
	var sub: String = str(CARPETAS_PERFIL[pid])
	return raiz_perfiles.path_join(sub)

static func resumen_perfil(id: String) -> Dictionary:
	var pid: String = id if id in PERFILES else "perfil_1"
	var carpeta: String = carpeta_perfil(pid)
	var ruta: String = carpeta.path_join("partida.json")
	var existe: bool = FileAccess.file_exists(ruta) or FileAccess.file_exists(ruta + ".bak")
	var out: Dictionary = {
		"id": pid,
		"nombre": str(NOMBRES_PERFIL[pid]),
		"carpeta": carpeta,
		"vacio": not existe,
		"bloqueado": false,
		"titulo": "Vacío",
		"detalle": "Listo para empezar una campaña nueva",
		"zona": 0,
		"monedas": 0,
		"veterania": 0,
	}
	if not existe:
		return out
	var g := Guardado.new(carpeta, true)
	var carga: Dictionary = g.cargar()
	if g.bloqueado or carga.is_empty():
		out.vacio = false
		out.bloqueado = true
		out.titulo = "Incompatible"
		out.detalle = g.aviso if not g.aviso.is_empty() else "No se pudo leer la ranura"
		return out
	var est: Dictionary = carga.get("estado", {})
	var z: int = clampi(int(est.get("zona", 0)), 0, Region.NOMBRES.size() - 1)
	var nom_z: String = str(Region.NOMBRES[z])
	var mon: int = int(est.get("monedas", 0))
	var vet: int = int(est.get("veterania", 0)) + int(est.get("parte", {}).get("premio", 0))
	var fase_txt: String = "Campamento" if bool(carga.get("vista", {}).get("campamento", false)) else str(est.get("fase", "En curso"))
	if est.has("parte"):
		fase_txt = "Victoria" if bool(est.parte.get("sellado", false)) else "Derrota"
	elif str(est.get("estado", "")) == "preparacion":
		fase_txt = "Nuevo intento"
	out.vacio = false
	out.zona = z
	out.monedas = mon
	out.veterania = vet
	out.titulo = "Z%02d · %s" % [z + 1, nom_z]
	out.detalle = "%s · %d m · Vet. %d" % [fase_txt, mon, vet]
	return out

static func duplicar_perfil(origen_id: String, destino_id: String) -> Dictionary:
	if origen_id not in PERFILES or destino_id not in PERFILES or origen_id == destino_id:
		return {"ok": false, "motivo": "Selecciona dos perfiles distintos."}
	var orig: String = carpeta_perfil(origen_id)
	var dest: String = carpeta_perfil(destino_id)
	var r_orig: String = orig.path_join("partida.json")
	var r_dest: String = dest.path_join("partida.json")
	if not FileAccess.file_exists(r_orig):
		return {"ok": false, "motivo": "El perfil de origen está vacío."}
	if FileAccess.file_exists(r_dest) or FileAccess.file_exists(r_dest + ".bak"):
		return {"ok": false, "motivo": "La ranura destino ya tiene datos."}
	DirAccess.make_dir_recursive_absolute(dest)
	if DirAccess.copy_absolute(r_orig, r_dest) != OK:
		return {"ok": false, "motivo": "No se pudo copiar la partida."}
	if FileAccess.file_exists(r_orig + ".bak"):
		DirAccess.copy_absolute(r_orig + ".bak", r_dest + ".bak")
	return {"ok": true, "motivo": "Perfil duplicado en %s." % str(NOMBRES_PERFIL[destino_id])}

static func reiniciar_perfil(id: String) -> Dictionary:
	if id not in PERFILES:
		return {"ok": false, "motivo": "Perfil desconocido."}
	var carpeta: String = carpeta_perfil(id)
	var ruta: String = carpeta.path_join("partida.json")
	var respaldo: String = ruta + ".respaldo-anterior"
	if FileAccess.file_exists(ruta):
		DirAccess.copy_absolute(ruta, respaldo)
		if DirAccess.remove_absolute(ruta) != OK:
			return {"ok": false, "motivo": "No se pudo reiniciar la ranura."}
	if FileAccess.file_exists(ruta + ".bak"):
		DirAccess.remove_absolute(ruta + ".bak")
	return {"ok": true, "motivo": "Ranura reiniciada (copia en .respaldo-anterior)."}
