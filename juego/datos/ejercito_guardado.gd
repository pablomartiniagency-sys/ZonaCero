extends RefCounted
## Persistencia lateral segura del estado D02–D06 (armamento, maestría, descubrimiento,
## automatización, modo tranquilo y marca temporal para simular tiempo ausente)
## dentro de la carpeta del perfil, sin romper compatibilidad con partida.json (formato 1..5).

const MAX_BYTES := 32768
var ruta: String

func _init(carpeta: String) -> void:
	ruta = carpeta.path_join("ejercito.json")

func _leer(nombre: String) -> String:
	if not FileAccess.file_exists(nombre):
		return ""
	var f := FileAccess.open(nombre, FileAccess.READ)
	if not f or f.get_length() <= 0 or f.get_length() > MAX_BYTES:
		return ""
	return f.get_as_text()

func _decodificar(texto: String) -> Dictionary:
	if texto.is_empty():
		return {}
	var json := JSON.new()
	if json.parse(texto) != OK or not json.data is Dictionary:
		return {}
	var sobre: Dictionary = json.data
	if not sobre.get("datos") is String or sobre.datos.sha256_text() != sobre.get("control"):
		return {}
	if json.parse(sobre.datos) != OK or not json.data is Dictionary:
		return {}
	return json.data

func _limpiar_tmp(nombre: String) -> void:
	var tmp := nombre + ".tmp"
	if FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(tmp)

func guardar(datos: Dictionary) -> bool:
	var cuerpo := JSON.stringify(datos, "", true, true)
	var texto := JSON.stringify({"datos": cuerpo, "control": cuerpo.sha256_text()})
	if texto.to_utf8_buffer().size() > MAX_BYTES:
		return false
	var tmp := ruta + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(texto)
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK or _leer(tmp) != texto:
		_limpiar_tmp(ruta)
		return false
	if DirAccess.rename_absolute(tmp, ruta) != OK:
		_limpiar_tmp(ruta)
		return false
	# Copia de seguridad verificada antes de sustituir
	var tmp_b := ruta + ".bak.tmp"
	var fb := FileAccess.open(tmp_b, FileAccess.WRITE)
	if fb:
		fb.store_string(texto)
		fb.flush()
		var err_b := fb.get_error()
		fb.close()
		if err_b == OK and _leer(tmp_b) == texto:
			if DirAccess.rename_absolute(tmp_b, ruta + ".bak") != OK:
				_limpiar_tmp(ruta + ".bak")
		else:
			_limpiar_tmp(ruta + ".bak")
	return true

func cargar() -> Dictionary:
	_limpiar_tmp(ruta)
	_limpiar_tmp(ruta + ".bak")
	var d := _decodificar(_leer(ruta))
	if d.is_empty():
		d = _decodificar(_leer(ruta + ".bak"))
	return d
