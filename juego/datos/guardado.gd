extends RefCounted
## Una ranura local. Cada archivo se escribe y verifica antes de sustituir al anterior.
const Continuidad := preload("res://simulacion/continuidad.gd")
const Catalogo := preload("res://datos/catalogo.gd")
# La instantánea de campaña incluye cada enemigo y proyectil de los cuatro carriles.
const MAX_BYTES := 1024 * 1024
var formato := Continuidad.new(Catalogo.cargar(Continuidad.RONDA))
var ruta: String
var aviso := ""
var bloqueado := false
var principal_escrito := false
var _anterior := ""
var _copia := ""

func _init(carpeta := "user://", expedicion := false) -> void:
	if expedicion: formato = Continuidad.new(Catalogo.cargar("expedicion_pinar"))
	ruta = carpeta.path_join("partida.json")

func _leer(nombre: String) -> String:
	if not FileAccess.file_exists(nombre): return ""
	var archivo := FileAccess.open(nombre, FileAccess.READ)
	if not archivo or archivo.get_length() > MAX_BYTES or archivo.get_length() == 0: return "!"
	return archivo.get_as_text()

func _abrir(texto: String) -> Dictionary:
	if texto.is_empty(): return {}
	var json := JSON.new()
	if json.parse(texto) != OK or not json.data is Dictionary: return {}
	var sobre: Dictionary = json.data
	if not sobre.get("datos") is String or sobre.datos.sha256_text() != sobre.get("control"): return {}
	if json.parse(sobre.datos) != OK or not json.data is Dictionary: return {}
	return formato.recuperar(json.data)

func _limpiar_tmp(nombre: String) -> void:
	var temporal := nombre + ".tmp"
	if FileAccess.file_exists(temporal):
		DirAccess.remove_absolute(temporal)

func cargar() -> Dictionary:
	bloqueado = false
	aviso = ""
	_limpiar_tmp(ruta)
	_limpiar_tmp(ruta + ".bak")
	_anterior = _leer(ruta)
	_copia = _leer(ruta + ".bak")
	if _anterior.is_empty() and _copia.is_empty(): return {}
	var carga := _abrir(_anterior)
	if carga.is_empty():
		carga = _abrir(_copia)
		aviso = "Copia de seguridad recuperada"
	if carga.is_empty() or carga.has("incompatible"):
		bloqueado = true
		aviso = "Guardado incompatible" if carga.has("incompatible") else "No se pudo leer la partida ni su copia"
		return {}
	return carga

func _sustituir(nombre: String, texto: String) -> bool:
	var temporal := nombre + ".tmp"
	var archivo := FileAccess.open(temporal, FileAccess.WRITE)
	if not archivo: return false
	archivo.store_string(texto)
	archivo.flush()
	var error := archivo.get_error()
	archivo.close()
	if error != OK or _leer(temporal) != texto:
		_limpiar_tmp(nombre)
		return false
	if DirAccess.rename_absolute(temporal, nombre) != OK:
		_limpiar_tmp(nombre)
		return false
	return true

func guardar(reloj: RefCounted, vista: Dictionary) -> bool:
	principal_escrito = false
	if bloqueado: return false
	var datos := formato.registrar(reloj,vista)
	if datos.is_empty(): return true
	if _leer(ruta) != _anterior or _leer(ruta+".bak") != _copia:
		bloqueado = true
		aviso = "La partida cambió en disco. Vuelve al inicio para recargarla."
		return false
	var cuerpo := JSON.stringify(datos,"",true,true)
	var texto := JSON.stringify({"datos":cuerpo,"control":cuerpo.sha256_text()})
	if texto.to_utf8_buffer().size() > MAX_BYTES or (_anterior != texto and not _sustituir(ruta,texto)):
		aviso = "Error al guardar. Comprueba el espacio disponible."
		return false
	principal_escrito = true
	_anterior = texto
	# La copia también contiene la última compra, incluso si se cierra sin avanzar otro paso.
	if _copia != texto and not _sustituir(ruta+".bak",texto):
		aviso = "Partida guardada. No se pudo actualizar la copia."
		return false
	_copia = texto
	aviso = ""
	return true
