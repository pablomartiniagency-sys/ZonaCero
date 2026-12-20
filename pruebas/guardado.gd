extends SceneTree
const Archivo := preload("res://datos/guardado.gd")
const Reloj := preload("res://simulacion/reloj.gd")
const Catalogo := preload("res://datos/catalogo.gd")
var config := Catalogo.cargar("duelo_pinar")
var carpeta := "user://prueba-guardado-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
var disco := Archivo.new(carpeta)
var vista := {"reposo":false,"reducido":false,"omitir":false,"presion":0.4,"transicion":0.,"final":0.}
var fallos := 0

func verificar(ok: bool, mensaje: String) -> void:
	if not ok:
		fallos += 1
		push_error(mensaje)

func _prueba(paso: int, compras: Array, descanso := false, ver_resumen := false) -> void:
	var r := Reloj.new(config,19026)
	var sim := r.partida
	sim.reclutar()
	for compra in compras:
		r.actualizar((compra[0]-sim.paso_actual())/60.)
		verificar(sim.invertir(compra[1]), "Compra rechazada")
	r.actualizar((paso-sim.paso_actual()+0.375)/60.)
	verificar(sim.paso_actual() == paso,"Paso esperado %s" % paso)
	sim.extraer_eventos()
	if descanso: verificar(sim.descansar(),"Descansar")
	var antes := sim.instantanea()
	vista.reposo = descanso and not ver_resumen
	vista.final = 242. if sim.terminada() else 0.
	if paso == 1: verificar(antes.balas.size() == 1, "Primera bala en vuelo")
	if paso == 4499: verificar(antes.duelo.jefe.vida == 0 and not sim.terminada(),"Contraataque pendiente")
	verificar(disco.guardar(r,vista),"Error de escritura")
	var copia: RefCounted
	for i in 2:
		var carga := Archivo.new(carpeta).cargar()
		verificar(carga.has("reloj"),"Abrir %d" % paso)
		if not carga.has("reloj"): return
		copia = carga.reloj
		verificar(copia.partida.instantanea() == antes and copia.fraccion() == r.fraccion(),"Estado y fracción exactos")
		verificar(copia.partida.ejemplo_compartido() == sim.ejemplo_compartido(),"Ejemplo de último golpe al cargar")
		verificar(copia.partida.estadisticas() == sim.estadisticas(),"Estadísticas por objetivo tras cargar")
		verificar(copia.partida.en_descanso() == descanso and carga.vista == vista,"Vista")
		verificar(copia.pausado == sim.en_marcha(),"Pausa al abrir")
		copia.actualizar(3600.)
		verificar(copia.partida.extraer_eventos().is_empty() and copia.partida.instantanea() == antes,"Sin premios ni eventos al cargar")
		if descanso: verificar(not copia.partida.descansar(),"Descanso duplicado")
		verificar(disco.guardar(copia,carga.vista),"Guardar segunda vez")
	copia.pausado = false
	for i in 12000:
		if sim.terminada(): break
		r.actualizar(1./90.)
		copia.actualizar(1./90.)
		if sim.extraer_eventos() != copia.partida.extraer_eventos():
			verificar(false,"Eventos distintos desde %d" % paso)
			break
	verificar(sim.terminada() and sim.instantanea() == copia.partida.instantanea(),"Fin de partida idéntico")
	verificar(sim.estadisticas() == copia.partida.estadisticas(),"Daño final después de dos cargas")
	print("Dos cargas · paso ",paso," · ",antes.balas.size()," balas · ",antes.monedas," monedas · ",antes.estado," · descanso ",descanso)

func _primer_premio() -> void:
	var r := Reloj.new(config,19026)
	r.partida.reclutar()
	while r.partida.resumen().bajas == 0 and r.partida.paso_actual() < 600:
		r.actualizar(1./60.)
	var paso := r.partida.paso_actual()
	verificar(r.partida.resumen().monedas == 51, "Premio por la primera baja")
	_prueba(paso-1,[])
	_prueba(paso,[])

func _archivos() -> void:
	var texto := FileAccess.get_file_as_string(disco.ruta)
	var carga := disco.cargar()
	if carga.is_empty():
		verificar(false,"Falta partida base")
		return
	var f := FileAccess.open(disco.ruta,FileAccess.WRITE)
	f.store_string("{truncado")
	f.close()
	var copia := disco.cargar()
	verificar(copia.get("estado") == carga.estado and not disco.aviso.is_empty(),"Recuperar copia")
	verificar(disco.guardar(carga.reloj,carga.vista) and FileAccess.get_file_as_string(disco.ruta)==texto,"Reparar principal")
	var datos := disco.formato.registrar(carga.reloj,carga.vista)
	for cambio in [{"paso":-1},{"paso":1e9},{"compras":[[1,"otra"]]}, {"vista":{}},{"semilla":[]},{"estado":"inventado"}]:
		verificar(disco.formato.recuperar(datos.merged(cambio,true)).is_empty(),"Rechazar datos inválidos")
	var futuro := JSON.stringify(datos.merged({"version":2},true))
	f = FileAccess.open(disco.ruta,FileAccess.WRITE)
	f.store_string(JSON.stringify({"datos":futuro,"control":futuro.sha256_text()}))
	f.close()
	verificar(not disco.guardar(carga.reloj,carga.vista),"Cambio en otra ventana")
	verificar(disco.cargar().is_empty() and disco.bloqueado and not disco.guardar(carga.reloj,carga.vista),"Preservar versión futura")
	for nombre in [disco.ruta,disco.ruta+".bak"]:
		f = FileAccess.open(nombre,FileAccess.WRITE)
		f.store_string("roto")
		f.close()
	verificar(disco.cargar().is_empty() and disco.bloqueado and not disco.guardar(carga.reloj,carga.vista),"Preservar dos archivos ilegibles")

func _initialize() -> void:
	if DirAccess.make_dir_absolute(carpeta) != OK:
		quit(1)
		return
	verificar(disco.cargar().is_empty() and not disco.bloqueado,"Primera partida")
	var ambas := [[1200,"carabina"],[1200,"refuerzo"]]
	_prueba(0,[])
	_prueba(1,[])
	_primer_premio()
	_prueba(1801,[[1780,"refuerzo"],[1800,"carabina"]])
	_prueba(3160,[[1800,"carabina"]])
	_prueba(3800,ambas)
	_prueba(4499,ambas)
	_prueba(4500,ambas)
	_prueba(4500,ambas,true)
	_prueba(4500,ambas,true,true)
	_prueba(3378,[])
	_prueba(6056,[[1200,"refuerzo"]])
	_archivos()
	for nombre in [disco.ruta,disco.ruta+".bak"]: DirAccess.remove_absolute(nombre)
	DirAccess.remove_absolute(carpeta)
	print("Guardado B03 · ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
