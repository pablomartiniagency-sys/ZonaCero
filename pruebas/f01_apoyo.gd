extends SceneTree
## F01 · Comparación emparejada de órdenes en el prototipo del Bastión.
## --headless --path juego --script ../pruebas/f01_apoyo.gd -- --semillas=19026,20261,7741 --salida=C:/ruta/apoyo.json
## Cada fila simula un único asedio. No hay compras, progresión ni perfil de campaña.

const Apoyo := preload("res://../pruebas/f03_apoyo.gd")
const PERFILES := {
	"pasivo": "Solo dispara el pelotón.",
	"ocasional": "Tres ráfagas de un segundo a los 4, 10 y 16 s. Revisa la amenaza más cercana cada 250 ms.",
	"fija": "Torreta en el centro de la brecha con los tiempos de disparo de la demo.",
	"barrido": "Barrido de la torreta de la demo, sin explosivos.",
	"ideal": "Torreta con los tiempos de la demo. Sigue al infectado más adelantado a 60 Hz. Referencia de precisión ideal.",
	"explosivos": "Solo las granadas y minas de la demo.",
	"activo": "Demo completa con barrido de torreta, granadas y minas.",
}
const SEMILLAS := "19026,20261,7741"
const CAMPO := 19026
const LIMITE := 3000

func _init() -> void:
	var lista := SEMILLAS
	var ruta := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--semillas="):
			lista = arg.trim_prefix("--semillas=")
		elif arg.begins_with("--salida="):
			ruta = arg.trim_prefix("--salida=")
			if not ruta.is_absolute_path() or ruta.get_extension().to_lower() != "json":
				_error("Se espera una ruta absoluta a un archivo JSON.")
				return
		else:
			_error("Argumento desconocido %s" % arg)
			return
	var semillas: Array[int] = []
	for valor in lista.split(","):
		var semilla := valor.strip_edges()
		if not semilla.is_valid_int() or int(semilla) < 0 or int(semilla) in semillas:
			_error("Semilla inválida o duplicada en %s" % lista)
			return
		semillas.append(int(semilla))
	if semillas.is_empty():
		_error("Se necesita al menos una semilla.")
		return
	var filas := []
	for semilla in semillas:
		for perfil in PERFILES:
			var fila := _asedio(semilla, perfil)
			if fila.is_empty():
				_error("Resultado incoherente en %s, semilla %d." % [perfil, semilla])
				return
			filas.append(fila)
			print("F01 %d · %s · apoyo %d · vivos %d · brechas %d · golpes %d" %
				[semilla, perfil, fila.apoyo, fila.vivos, fila.brechas, fila.golpes])
	if not ruta.is_empty():
		var archivo := FileAccess.open(ruta, FileAccess.WRITE)
		if archivo == null:
			_error("No se pudo abrir %s (%s)" % [ruta, error_string(FileAccess.get_open_error())])
			return
		var informe := {
			"perfiles": PERFILES, "filas": filas, "semillas": semillas,
			"defensores": Apoyo.D, "infectados": Apoyo.N, "semilla_campo": CAMPO,
			"metodo": "Campo fijo de F03. 19026 conserva la secuencia original. Las demás semillas cambian el azar desde el primer paso de combate.",
		}
		archivo.store_line(JSON.stringify(informe, "\t", false))
		archivo.flush()
		var error := archivo.get_error()
		archivo.close()
		if error != OK:
			_error("Error al escribir %s (%s)" % [ruta, error_string(error)])
			return
	print("F01 · %d asedios comprobados." % filas.size())
	quit(0)

func _error(mensaje: String) -> void:
	push_error(mensaje)
	quit(1)

func _asedio(semilla: int, perfil: String) -> Dictionary:
	var a := Apoyo.new()
	# El constructor de F03 fija el campo con 19026 y deja su generador avanzado.
	if semilla != CAMPO:
		a.azar.seed = semilla
	var rotos := a.muro.count(0)
	while a.paso < LIMITE and a.bajas < a.N and a.aliados > 0:
		_ordenes(a, perfil)
		a.avanzar()
	if a.bajas < a.N and a.aliados > 0:
		return {}
	var muertos := 0
	for pv in a.vida:
		if pv <= 0: muertos += 1
	if muertos != a.bajas or a.aliados != a.D - a.salud.count(0) or a.brechas != a.muro.count(0) - rotos:
		return {}
	if a.total_apoyo() > a.bajas or a.propias.min() < 0 or a.propias[0] > a.usos[0]:
		return {}
	if (a.usos[0] > 0) != (perfil not in ["pasivo", "explosivos"]):
		return {}
	var explosivos := perfil in ["explosivos", "activo"]
	if (a.usos[1] > 0) != explosivos or (a.usos[2] > 0) != explosivos:
		return {}
	var muro := 0
	for pv in a.muro: muro += pv
	return {
		"perfil": perfil, "semilla": semilla, "duracion_s": a.paso / 60.0,
		"bajas": a.bajas, "apoyo": a.total_apoyo(), "peloton": a.bajas - a.total_apoyo(),
		"torreta": a.propias[0], "granadas": a.propias[1], "minas": a.propias[2],
		"disparos": a.usos[0], "lanzadas": a.usos[1], "plantadas": a.usos[2], "detonadas": a.activadas,
		"vivos": a.aliados, "brechas": a.brechas, "golpes": a.golpes, "muro": muro,
	}

func _ordenes(a: Apoyo, perfil: String) -> void:
	if perfil == "pasivo": return
	if perfil == "ocasional":
		a.gatillo = a.paso >= 240 and a.paso < 1020 and (a.paso - 240) % 360 < 60
		if a.gatillo and a.paso % 15 == 0: a.objetivo = _amenaza(a)
		return
	# Mismas ventanas de gatillo y órdenes de explosivos que f03_bastion._demostracion.
	var t := a.paso / 60.0
	if perfil != "explosivos":
		a.gatillo = t > 1.65 and fmod(t, 3.8) < 2.45
		if a.gatillo:
			match perfil:
				"fija": a.objetivo = Vector2(798, 676)
				"ideal": a.objetivo = _amenaza(a)
				_: a.objetivo = Vector2(798 + 117*cos(t*1.7), 676 + 149*sin(t*1.53))
	if perfil in ["explosivos", "activo"]:
		if a.paso in [36, 270, 515, 794, 1055]:
			a.plantar(Vector2(813 if a.paso == 36 else 747, 717 + 95*cos(t*2.0)))
		if a.paso in [152, 392, 636, 886, 1120]:
			a.lanzar(Vector2(940 + 37*cos(t), 673 + 76*sin(2.0*t)))

func _amenaza(a: Apoyo) -> Vector2:
	# Sin amenazas en los últimos 800 px, cubrir el centro de la brecha.
	var objetivo := Vector2(800, 710)
	for i in a.N:
		if a.vida[i] > 0 and a.pos[i].x < objetivo.x:
			objetivo = a.pos[i]
	return objetivo - Vector2(0, 29)
