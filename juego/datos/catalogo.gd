extends RefCounted
## Traduce datos externos a una configuración de partida. Sin estado de combate.
const VERSION := 1
const RUTA := "res://datos/pinar.json"

static func cargar(id: String) -> Dictionary:
	var contenido := FileAccess.get_file_as_string(RUTA)
	var json := JSON.new()
	if json.parse(contenido) != OK:
		return {"error": "Catálogo ilegible en %s, línea %s" % [RUTA, json.get_error_line()]}
	return resolver(json.data, id)

static func _enteros(ficha: Dictionary, campos: Array, minimo := 1) -> bool:
	for campo in campos:
		var valor = ficha.get(campo)
		if typeof(valor) not in [TYPE_INT, TYPE_FLOAT]:
			return false
		if not is_finite(valor) or valor < minimo or valor > 1000000 or valor != int(valor):
			return false
		ficha[campo] = int(valor)
	return true

static func _ficha(tabla: Dictionary, id: Variant) -> Dictionary:
	if id is String and not id.is_empty() and tabla.get(id) is Dictionary:
		return tabla[id].duplicate(true)
	return {}

static func _calendario(ola: Dictionary) -> bool:
	if not ola.has("fases"):
		return _enteros(ola, ["cantidad", "intervalo"])
	if not _enteros(ola, ["duracion"]) or not ola.fases is Array or ola.fases.is_empty():
		return false
	var paso: int = ola.primer_paso
	ola.cantidad = 0
	for fase in ola.fases:
		if not fase is Dictionary or not _enteros(fase, ["cantidad", "intervalo"]):
			return false
		if not fase.get("nombre") is String or fase.nombre.strip_edges().is_empty():
			return false
		if fase.has("grupo") or fase.has("separacion"):
			if not _enteros(fase,["grupo","separacion"]) or fase.separacion>fase.intervalo or fase.grupo>fase.cantidad: return false
		fase.inicio = paso
		ola.cantidad += fase.cantidad
		paso += fase.cantidad * fase.intervalo
		if paso - fase.intervalo > ola.duracion: return false
	return true

static func _lider(ficha: Dictionary) -> bool:
	if not _enteros(ficha, ["vida"]) or not _enteros(ficha, ["tramo"], 0) or ficha.tramo > 2:
		return false
	if not ficha.get("nombre") is String or ficha.nombre.is_empty(): return false
	if not ficha.get("ataques") is Array or ficha.ataques.size() != 4: return false
	var anterior := 100
	for ataque in ficha.ataques:
		if not ataque is Dictionary or not _enteros(ataque, ["aviso","dano"]) or not _enteros(ataque, ["umbral"],0):
			return false
		if ataque.umbral >= anterior or ataque.aviso < 30 or not ataque.get("nombre") is String or ataque.nombre.is_empty():
			return false
		anterior = ataque.umbral
	return anterior == 0

static func resolver(datos: Variant, id: String) -> Dictionary:
	if not datos is Dictionary or datos.get("version") != VERSION:
		return {"error": "Versión de catálogo incompatible"}
	for tabla in ["unidades", "armas", "oleadas"]:
		if not datos.get(tabla) is Dictionary:
			return {"error": "Falta la tabla " + tabla}
	var ola := _ficha(datos.oleadas, id)
	var lider := {}
	if ola.has("base"):
		if not datos.get("lideres") is Dictionary: return {"error":"Faltan los líderes"}
		lider = _ficha(datos.lideres,ola.get("lider"))
		ola = _ficha(datos.oleadas,ola.base)
		if not _lider(lider) or not ola.has("barricada") or not ola.has("fases"):
			return {"error":"Duelo inválido en " + id}
	if not _enteros(ola, ["distancia", "primer_paso"]) or not _calendario(ola) \
			or not _enteros(ola, ["saldo", "variacion"], 0) or ola.variacion >= ola.distancia:
		return {"error": "Oleada inexistente o inválida: " + id}
	var aliado := _ficha(datos.unidades, ola.get("defensor"))
	var enemigo := _ficha(datos.unidades, ola.get("enemigo"))
	if not _enteros(aliado, ["vida"]) or not _enteros(enemigo, ["vida", "avance", "golpe", "intervalo", "monedas"]):
		return {"error": "Unidades inválidas en " + id}
	if not ola.get("reclutar", false) is bool or (ola.get("reclutar", false) and not _enteros(aliado, ["coste"])):
		return {"error": "Reclutamiento inválido en " + id}
	var arma := _ficha(datos.armas, aliado.get("arma"))
	if not _enteros(arma, ["dano", "intervalo", "avance"]):
		return {"error": "Arma inválida en " + id}
	var config := {"version": VERSION, "id": id, "ola": ola, "aliado": aliado, "arma": arma, "enemigo": enemigo}
	if ola.has("barricada"):
		var mejora := _ficha(datos.armas, aliado.get("mejora"))
		if not _enteros(aliado, ["refuerzo"]) or not _enteros(mejora, ["coste", "dano", "avance", "intervalo", "perforacion"]):
			return {"error": "Mejora o refuerzo inválido en " + id}
		config.mejora = mejora
		if not datos.get("barricadas") is Dictionary:
			return {"error": "Falta la tabla de barricadas"}
		var muro := _ficha(datos.barricadas, ola.barricada)
		if not _enteros(muro, ["resistencia", "contacto"]) or not muro.get("frente") is Array or muro.frente.size() != 3:
			return {"error": "Barricada inválida en " + id}
		var previo: int = muro.contacto
		for i in muro.frente.size():
			var valor = muro.frente[i]
			if typeof(valor) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(valor) or valor <= previo or valor >= ola.distancia - ola.variacion or valor != int(valor):
				return {"error": "Posición de tramo inválida"}
			muro.frente[i] = int(valor)
			previo = int(valor)
		if not ola.get("rutas") is Array or ola.rutas.is_empty():
			return {"error": "Oleada sin rutas"}
		for i in ola.rutas.size():
			var ruta = ola.rutas[i]
			if typeof(ruta) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(ruta) or ruta < 0 or ruta > 2 or ruta != int(ruta):
				return {"error": "Ruta de entrada inválida"}
			ola.rutas[i] = int(ruta)
		config.muro = muro
	if not lider.is_empty(): config.lider = lider
	return config
