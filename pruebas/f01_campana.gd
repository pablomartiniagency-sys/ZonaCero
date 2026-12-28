extends SceneTree
## F01. Un Reloj en memoria por perfil y semilla. Nunca se abre un guardado.
const Reloj := preload("res://simulacion/reloj.gd")
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Equipo := preload("res://datos/equipo.gd")
const H := preload("res://datos/habilidades_clases.gd")
const Vet := preload("res://datos/veterania.gd")
const Jugador := preload("res://pruebas/jugador07.gd")
const V2 := preload("res://../pruebas/f01_partida_v2.gd")
const V21 := preload("res://../pruebas/f01_v21.gd")
const Cobertura := preload("res://../pruebas/f01_cobertura.gd")
const V22 := preload("res://../pruebas/f01_v22.gd")
var largo := false
var piloto := false
const Mando := preload("res://../pruebas/f01_mando_v2.gd")
const INTERVENCIONES := {
	"ocasional":"Reclutar con ráfagas ocasionales de torreta básica.",
	"activo":"Reclutar con torreta básica y las reservas de explosivos gratuitas.",
	"especialista":"Reclutar, priorizando mejoras de la torreta y lotes de explosivos con monedas."
}
var experimental := false
var mando: Mando
const PERFILES := {
	"testigo": "Solo el reclutamiento inicial, sin gestión. Control de derrota.",
	"aprendiz": "Una acción cada 12 s como máximo. Gasta antes los puntos del Voluntario. Sin estrellas ni especialidades.",
	"refuerzo": "Como Aprendiz. Solo en la segunda expedición prioriza el segundo Voluntario antes de repartir los puntos.",
	"reclutar": "Recluta y equipa todas las clases disponibles cada segundo. Prioriza estrellas de fuego.",
	"tranquilo": "Mismas compras que Reclutar en modo tranquilo.",
	"voluntarios": "Solo Voluntarios, con obras, Balística y estrellas. Sin especialidades.",
	"fortificar": "Prioriza obras de era, estrellas defensivas y Ráfaga.",
	"perforante": "Prioriza clases, Balística, fuego y especialización Perforante.",
	"napalm": "Prioriza clases, Sanidad, estrellas de pelotón y Napalm.",
	"logistica": "Almacén, Logística, niveles de Base, Veteranía y reclutamiento sin especialidades."
}
const RAMAS := {"fortificar":"rafaga", "perforante":"perforante", "napalm":"napalm"}
const HZ := Partida.HZ
var filas: Array[Dictionary] = []
var error := ""

func _init() -> void:
	_ejecutar()

func _ejecutar() -> void:
	var opciones := {"semillas":"19026,20261,7741", "perfiles":"", "intentos":"2", "salida":"", "economia":"actual"}
	for arg in OS.get_cmdline_user_args():
		var par := arg.trim_prefix("--").split("=", true, 1)
		if par.size() != 2 or not opciones.has(par[0]):
			return _fallar("Argumento inválido: " + arg)
		opciones[par[0]] = par[1]
	var intentos := int(opciones.intentos)
	if not str(opciones.intentos).is_valid_int() or intentos < 1 or intentos > 20:
		return _fallar("Se admiten de 1 a 20 expediciones por cuenta")
	if opciones.economia not in ["actual", "v2", "v21","v22"]: return _fallar("Economía desconocida")
	largo = opciones.economia == "v22"
	piloto = largo or opciones.economia == "v21"
	experimental = piloto or opciones.economia == "v2"
	var disponibles := PERFILES.duplicate()
	if largo:
		disponibles.mentor = "Guiado con recomendación de inversión tras derrota y cobertura parcial."
		disponibles.taller = "Como Mentor, tras perder en Z4 prioriza una pieza cada 12 s antes de habilidades."
		disponibles.relevos = "Como Mentor, tras perder en Z4 prioriza dos defensores por clase."
		disponibles.ritmo = "Como Mentor, tras perder en Z4 toma una decisión cada 6 segundos."
		disponibles.parcial = "Guiado con cobertura parcial y sin recomendaciones de inversión."
	if piloto:
		disponibles.cobertura = "Guiado con una intercepción de 20 monedas por duelo ante un golpe al defensor."
		disponibles.guiado = "Aprendiz que acepta el aviso de segundo Voluntario en su próxima decisión."
		disponibles.equipar = "Reclutar con prioridad para las piezas de equipo antes de repetir clase."
	if experimental: disponibles.merge(INTERVENCIONES)
	if opciones.perfiles.is_empty(): opciones.perfiles = ",".join(disponibles.keys())
	var perfiles := {}
	if not opciones.salida.is_empty() and (not opciones.salida.is_absolute_path() or opciones.salida.get_extension().to_lower() != "json"):
		return _fallar("Se espera una ruta absoluta a un archivo JSON")
	for nombre in str(opciones.perfiles).split(","):
		if not disponibles.has(nombre) or perfiles.has(nombre):
			return _fallar("Perfil inválido o duplicado: " + nombre)
		perfiles[nombre] = disponibles[nombre]
	var semillas: Array[int] = []
	for valor in str(opciones.semillas).split(","):
		if not valor.is_valid_int() or int(valor) < 1 or int(valor) in semillas:
			return _fallar("Semilla inválida o duplicada: " + valor)
		semillas.append(int(valor))
	for nombre in perfiles:
		for semilla in semillas:
			_cuenta(nombre, semilla, intentos)
			if not error.is_empty(): return _fallar(error)
	if not opciones.salida.is_empty():
		var archivo := FileAccess.open(opciones.salida, FileAccess.WRITE)
		if not archivo: return _fallar("No se pudo escribir " + opciones.salida)
		archivo.store_string(JSON.stringify({"perfiles":perfiles, "filas":filas}) + "\n")
		archivo.flush()
		var resultado := archivo.get_error()
		archivo.close()
		if resultado != OK: return _fallar(error_string(resultado))
	quit(0)

func _fallar(motivo: String) -> void:
	push_error(motivo)
	quit(1)

func _cuenta(nombre: String, semilla: int, intentos: int) -> void:
	var reloj := Reloj.new(Catalogo.cargar("expedicion_pinar"), semilla)
	reloj.partida.campana_extendida = true
	reloj.partida.tranquilo = nombre == "tranquilo"
	for vuelta in intentos:
		if vuelta > 0:
			var anterior := reloj.partida
			reloj.nueva_expedicion()
			if reloj.partida.maestria.guardar() != anterior.maestria.guardar() or reloj.partida.descubrimiento.conocidas != anterior.descubrimiento.conocidas:
				error = "Se perdió progreso al reiniciar %s %d" % [nombre, semilla]
				return
		if experimental:
			var variante: V2 = V21.new(reloj._config, reloj.semilla_inicial) if piloto else V2.new(reloj._config, reloj.semilla_inicial)
			if nombre == "cobertura": variante = Cobertura.new(reloj._config, reloj.semilla_inicial)
			if largo and nombre in ["mentor","especialista","parcial","taller","relevos","ritmo"]:
				var nueva := V22.new(reloj._config,reloj.semilla_inicial)
				nueva.acepta = true
				variante = nueva
			if not variante.adoptar_inicio(reloj.partida):
				error = "No se pudo restaurar el progreso V2"
				return
			reloj.partida = variante
			mando = V21.Apoyo.new() if piloto else Mando.new()
		var p := reloj.partida
		var politica := "guiado" if nombre in ["cobertura","parcial"] else nombre
		if vuelta > 0: _campamento(p, politica)
		p.aplicar_bonos_inicio_ronda()
		for zona in 12:
			var f := _zona(p, politica)
			if not error.is_empty(): return
			if largo:
				f.total_h = p.maestria.componentes_totales()
				f.total_v = p.maestria.meritos_totales()
				f.veterania = 0
				for clase in p.maestria.veterania.values():
					for nivel in clase.values(): f.veterania += int(nivel)
			f.merge({"perfil":nombre, "semilla":semilla, "intento":vuelta+1, "zona":zona+1, "semilla_efectiva":reloj.semilla_inicial})
			filas.append(f)
			if not f.victoria or zona == 11:
				print("%s %d vuelta %d Z%02d %s · saldo %d · vivos %d" % [nombre, semilla, vuelta+1, zona+1, "victoria" if f.victoria else "derrota", f.monedas, f.vivos])
				if f.victoria: _pasivas(p, nombre)
				break
			if not p.descansar():
				error = "No se pudo descansar"
				return
			_pasivas(p, nombre)
			_campamento(p, politica)
			if not p.siguiente() or p.zona != zona+1 or p._saldo != f.monedas:
				error = "Transición de zona incoherente"
				return

func _pasivas(p: Partida, nombre: String) -> void:
	if nombre == "testigo": return
	for i in 12:
		if p.mundo.pasiva_disponible(i): p.mundo.recoger_pasiva(i)

func _campamento(p: Partida, nombre: String) -> void:
	if nombre == "testigo": return
	if nombre in ["mentor","taller","relevos","ritmo"]:
		# El perfil simula aceptar la sugerencia. Nunca se ejecuta en una partida personal.
		p.descubrir_clase_campana()
		if p.maestria.derrotas > 0:
			for clase in p.descubrimiento.conocidas:
				for rama in Vet.RAMAS[clase]:
					if p.comprar_veterania_campana(clase,rama.id): return
			for obra in ["estacas_camp","taller_camp","almacen_camp"]:
				if p.construir_obra_campamento(obra).ok: return
		return
	if nombre == "voluntarios":
		for obra in ["estacas_camp","taller_camp","almacen_camp","era_puesto","era_operaciones","era_mando"]:
			p.construir_obra_campamento(obra)
		p.desbloquear_doctrina_campamento("balistica")
	elif nombre == "fortificar":
		p.construir_obra_campamento("estacas_camp")
		for obra in ["era_puesto","era_operaciones","era_mando"]:
			p.construir_obra_campamento(obra)
	elif nombre == "logistica":
		p.construir_obra_campamento("almacen_camp")
		p.desbloquear_doctrina_campamento("logistica")
		for n in range(1, 13):
			if p.investigar_tec_campana("base_%02d" % n): break
		for clase in p.descubrimiento.conocidas:
			for rama in Vet.RAMAS[clase]: p.comprar_veterania_campana(clase, rama.id)
	if nombre != "voluntarios": p.descubrir_clase_campana()
	if nombre in ["aprendiz","refuerzo","guiado","logistica"]: return
	if nombre == "perforante": p.desbloquear_doctrina_campamento("balistica")
	if nombre == "napalm": p.desbloquear_doctrina_campamento("sanidad")
	var ruta := ["N1","N2A","N2B","N3","O1","O2A","O2B","O3","S1","E1","E2A"]
	if nombre == "fortificar": ruta = ["O1","O2A","O2B","O3","S1","N1","N2A","N2B","N3","P1","E1"]
	if nombre == "napalm": ruta = ["E1","E2A","S1","N1","O1","O2A","N2B","P1","N2A","N3"]
	for estrella in ruta: p.encender_estrella_campana(estrella)

func _zona(p: Partida, nombre: String) -> Dictionary:
	var f := {"entrada":p._saldo, "gasto_reclutas":0, "gasto_equipo":0, "gasto_reparar":0, "decisiones":0, "golpes":0, "ingresos":0}
	if p.preparando():
		if not p.reclutar():
			error = "No se pudo contratar el Voluntario inicial"
			return {}
		f.gasto_reclutas = f.entrada - p._saldo
	if experimental:
		mando.iniciar_zona(p, nombre)
		f.gasto_mando = 0
		f.capacidad = (p as V2).capacidad_v2()
		f.presion_pct = V2.PRESION[p.zona]
	var frecuencia := HZ * (12 if nombre in ["aprendiz","refuerzo","guiado"] else 1)
	if nombre in ["mentor","taller","relevos","ritmo"]: frecuencia = 12 * HZ
	if nombre == "ritmo" and int(p.maestria.eventos_registrados.get("v2_derrota",0))>=4:
		frecuencia = 6 * HZ
	var ultima := 0
	var hueco := 0
	var primer_golpe := -1
	var duelo := -1
	var antes_final := 0
	while p.en_marcha() and p.paso_actual() < 300*HZ:
		var paso := p.paso_actual()
		if nombre != "testigo" and paso % frecuencia == 0:
			var n := 0
			if experimental and nombre in INTERVENCIONES:
				var saldo := p._saldo
				n = mando.comprar(p)
				f.gasto_mando += saldo - p._saldo
			n += _decidir(p, nombre, f)
			if n > 0:
				f.decisiones += n
				hueco = maxi(hueco, paso - ultima)
				ultima = paso
		antes_final = p._saldo
		if experimental and nombre in INTERVENCIONES: mando.intervenir(p)
		p.avanzar()
		if p is Cobertura and p.ordenes > 0 and not f.has("ordenes"):
			f.ordenes = 1
			f.gasto_ordenes = p.coste if p is V22 else 20
			f.decisiones += 1
			hueco = maxi(hueco,p.paso_actual()-ultima)
			ultima = p.paso_actual()
			antes_final -= int(f.gasto_ordenes)
		if p._saldo > antes_final: f.ingresos += p._saldo - antes_final
		for ev in p.extraer_eventos():
			if p is V22 and ev.tipo == "aviso_lider": p.reaccionar()
			if ev.tipo == "golpe_muro" and not p._duelo:
				f.golpes += 1
				if primer_golpe < 0: primer_golpe = p.paso_actual()
		if p._duelo and duelo < 0: duelo = p.paso_actual()
	if not p.terminada() or p._parte.is_empty():
		error = "Tiempo agotado: %s Z%d" % [nombre, p.zona+1]
		return {}
	var parte := p._parte
	f.gasto = f.gasto_reclutas + f.gasto_equipo + f.gasto_reparar
	f.gasto += int(f.get("gasto_ordenes",0))
	if experimental:
		f.gasto += f.gasto_mando
		f.merge(mando.resumen())
		var cercanas := int(parte.bajas) - int(parte.get("bajas_perimetro",0)) - int(parte.get("bajas_apoyo",0))
		if f.bajas_mando > cercanas or f.gasto_mando != f.gasto_torreta + f.gasto_suministros or p._defensores.size() > f.capacidad:
			error = "Revisar el mando o el cupo V2 en %s Z%d" % [nombre, p.zona+1]
		f.bajas_frente = cercanas
		var propias := int(f.bajas_mando)
		var dano := int(f.dano_mando)
		for fila in p._detalle:
			propias += int(fila.horda.bajas)
			dano += int(fila.horda.dano) + int(fila.lider.dano)
		if propias != cercanas or dano != p._dano_util:
			error = "Descuadre de bajas o daño %s Z%d" % [nombre, p.zona+1]
	f.perdidas = parte.perdidas + parte.monedas_rescatadas
	f.monedas = p._saldo
	# El último paso de una derrota liquida el saldo. Si incluye bajas, sumar solo su premio.
	if f.perdidas > 0: f.ingresos += int(f.perdidas) - antes_final
	if f.entrada + f.ingresos != f.gasto + f.perdidas + f.monedas or f.monedas < 0:
		error = "Caja descuadrada: %s Z%d %s" % [nombre, p.zona+1, f]
	if parte.sellado and (parte.lider != 0 or parte.vivos <= 0 or parte.bajas != parte.total):
		error = "Victoria incompleta: %s Z%d" % [nombre, p.zona+1]
	hueco = maxi(hueco, p.paso_actual()-ultima)
	f.merge({"victoria":parte.sellado, "vivos":parte.vivos, "caidos":parte.caidos, "formacion":parte.vivos+parte.caidos,
		"bajas":parte.bajas, "era":p.era_efectiva()+1, "clases":p.descubrimiento.conocidas.size(),
		"duracion_s":p.paso_actual()/float(HZ), "hueco_s":hueco/float(HZ), "puntos_libres":parte.libres,
		"componentes":p.componentes_campana(), "meritos":p.meritos_campana(), "gana_componentes":parte.ganancia_componentes,
		"gana_meritos":parte.ganancia_meritos, "rescate":parte.monedas_rescatadas, "premio_lider":parte.premio_lider,
		"primer_golpe_s":primer_golpe/float(HZ) if primer_golpe >= 0 else -1, "duelo_s":(p.paso_actual()-duelo)/float(HZ) if duelo >= 0 else 0,
		"pasivas":p.mundo.pasivas_recogidas.size(), "rango_pts":p.maestria.puntos_rango(), "tecnologias":p.maestria.tecnologias.size(),
		"meritos_estrellas":p.constelacion.meritos_gastados(), "obras":p.campamento.obras.size(), "doctrina":p.campamento.doctrina_activa})
	return f

func _decidir(p: Partida, nombre: String, f: Dictionary) -> int:
	var n := 0
	var guiado := nombre in ["mentor","taller","relevos","ritmo"]
	var lento := guiado or nombre in ["aprendiz","refuerzo","guiado"]
	if (guiado or nombre == "guiado" or (nombre == "refuerzo" and p.maestria.derrotas > 0)) and p.voluntarios() == 1:
		var saldo := p._saldo
		if p.reclutar_clase_campana("voluntario"):
			f.gasto_reclutas += saldo - p._saldo
			return 1
	if guiado and p.maestria.derrotas>0 and p.zona>=1:
		var por_clase := 2 if nombre=="relevos" and int(p.maestria.eventos_registrados.get("v2_derrota",0))>=4 else 1
		for clase in p.descubrimiento.conocidas:
			if p.desplegados_clase(clase)>=por_clase: continue
			var saldo := p._saldo
			if p.reclutar_clase_campana(clase):
				f.gasto_reclutas += saldo-p._saldo
				return 1
	if nombre=="taller" and int(p.maestria.eventos_registrados.get("v2_derrota",0))>=4 and p.zona>=1:
		for clase in p.descubrimiento.conocidas:
			if p.desplegados_clase(clase)==0: continue
			for pieza in Equipo.PIEZAS:
				var saldo := p._saldo
				if pieza not in p.armamento.compradas(clase) and p.comprar_pieza_campana(clase,pieza):
					f.gasto_equipo += saldo-p._saldo
					return 1
	for id in Jugador.TALENTOS:
		if p._puntos() <= 0: break
		if id not in p._talentos and p.invertir(id):
			n += 1
			if lento: return n
	for clase in p.descubrimiento.conocidas:
		if nombre == "voluntarios" and clase != "voluntario": continue
		var saldo := p._saldo
		# Este control mantiene el máximo de dos puestos en ambas versiones.
		var reservar := nombre == "equipar" and p.desplegados_clase(clase) > 0 and not p.armamento.completo(clase)
		if not reservar and (nombre != "voluntarios" or p.voluntarios() < 2) and p.reclutar_clase_campana(clase):
			f.gasto_reclutas += saldo - p._saldo
			n += 1
			if lento: return n
		if p.desplegados_clase(clase) == 0: continue
		if clase in H.CLASES:
			for i in 13:
				var lista: Array = p._talentos_clases.get(clase, [])
				if lista.size() >= 13 or not p.aprender_habilidad_clase(clase, H.recomendar(clase,lista)): break
				n += 1
				if lento: return n
		saldo = p._saldo
		for pieza in Equipo.PIEZAS:
			if pieza not in p.armamento.compradas(clase) and p.comprar_pieza_campana(clase,pieza):
				n += 1
				if lento: break
		if RAMAS.has(nombre) and p.armamento.completo(clase):
			var rama: String = RAMAS[nombre]
			if p.armamento.rama_activa[clase].is_empty() and p.elegir_rama_campana(clase,rama): n += 1
			for id in Equipo.ORDEN_ESPEC:
				if id not in p.armamento.espec[clase][rama] and p.comprar_espec_campana(clase,id): n += 1
		f.gasto_equipo += saldo - p._saldo
		if lento and n > 0: return n
		# El perfil distribuye las compras entre consultas sucesivas al taller.
		if piloto and p.zona >= 3 and saldo > p._saldo: return n
	if p._tramos.min() < p._datos.muro.resistencia - 8:
		var saldo := p._saldo
		if p.invertir("reparar"):
			f.gasto_reparar += saldo - p._saldo
			n += 1
	return n
