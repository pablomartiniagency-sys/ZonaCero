extends "res://ensayo/control.gd"

signal abrir_campamento(partida_ref)
signal abrir_final_campana(partida_ref)

const AusenteD05 := preload("res://simulacion/ausente.gd")
const EjercitoGuardado := preload("res://datos/ejercito_guardado.gd")
const Ajustes := preload("res://datos/ajustes.gd")
const Musica := preload("res://vista/musica.gd")
var _escenario: Node2D
var _ajustes_panel: Control
var _pausa_ajustes := false
var _rifle := Button.new()
var _regreso := Button.new()
var _btn_ejercito := Button.new()
var _ejercito: Control
var _barra_tactica: Control
var _ej_archivo: RefCounted
var _banner_ausente := ""
var _pausa_ejercito := false
var _region := false
var _atajo := false
var _horda := false
var _centinela := false
var _muestra_reclutas := false
var _desde_inicio := false
var _ensayo_derrota := false
var _informe: Control
var _reposo := false
var campana_unica := false
var _archivo: RefCounted
var _siguiente := 0
var _fin_guardado := false
var _informe_guardado := false
var _recuperando := false
var _consultas: Control
var _pausa_previa := false
var _foco_previo: Control

func _consultando() -> bool:
	return (_consultas != null and _consultas.pagina >= 0) or (_ejercito != null and _ejercito.abierto) or (_ajustes_panel != null and _ajustes_panel.visible)

func _abrir_ajustes() -> void:
	if _consultando() or _ajustes_panel != null: return
	_pausa_ajustes = reloj.pausado if reloj else false
	if reloj: reloj.pausado = true
	process_mode = Node.PROCESS_MODE_DISABLED
	if _consultas: _consultas.process_mode = Node.PROCESS_MODE_DISABLED
	if _escenario: _escenario.suspender_sonido(true)
	var panel: Control = preload("res://inicio/ajustes_panel.gd").new()
	panel.permitir_perfiles = false
	if reloj and reloj.partida:
		panel.tema_actual = Musica.tema_para_combate(int(reloj.partida.zona), reloj.partida._duelo != null)
	panel.cerrar.connect(_cerrar_ajustes, CONNECT_DEFERRED)
	panel.ajustes_cambiados.connect(_al_cambiar_ajustes)
	_ajustes_panel = panel
	add_child(panel)

func _al_cambiar_ajustes() -> void:
	if _escenario:
		_escenario._reducido = Ajustes.movimiento_reducido()
	var padre := get_parent()
	if padre != null and padre.get("volumen") != null and padre.volumen.has_method("sincronizar_desde_ajustes"):
		padre.volumen.sincronizar_desde_ajustes()

func _cerrar_ajustes() -> void:
	if _ajustes_panel == null: return
	_ajustes_panel.queue_free()
	_ajustes_panel = null
	if _consultas: _consultas.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_INHERIT
	if reloj: reloj.pausado = _pausa_ajustes
	if _escenario:
		_escenario._reducido = Ajustes.movimiento_reducido()
		_escenario.suspender_sonido(_pausa_ajustes)
	_presentar(0.)

func _abrir_ejercito(tab_ini: int = -1) -> void:
	if not reloj or oleada != "expedicion_pinar" or not _ejercito or _consultando(): return
	if campana_unica and reloj.partida.terminada(): return
	if _informe and _informe.visible and not _informe.listo: return
	_pausa_ejercito = reloj.pausado
	reloj.pausado = true
	reloj.partida.automatizacion.abrir_panel("ejercito")
	process_mode = Node.PROCESS_MODE_DISABLED
	if _consultas: _consultas.process_mode = Node.PROCESS_MODE_DISABLED
	if _escenario: _escenario.suspender_sonido(true)
	var modo_lab: bool = "--primera-linea" in OS.get_cmdline_user_args() or "--oro1000" in OS.get_cmdline_user_args()
	_ejercito.abrir_panel(reloj.partida, tab_ini, modo_lab)
	guardar()

func _cerrar_ejercito() -> void:
	if not _ejercito or not _ejercito.abierto: return
	_ejercito.cerrar_panel()
	if _consultas: _consultas.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_INHERIT
	if reloj:
		reloj.partida.automatizacion.cerrar_panel()
		reloj.pausado = _pausa_ejercito
	if _escenario: _escenario.suspender_sonido(_pausa_ejercito)
	_presentar(0.)
	guardar()

func _cambio_ejercito() -> void:
	_presentar(0.)
	guardar()

func _reclutar_desde_barra(clase: String) -> void:
	if _consultando() or not reloj or not reloj.repeticion.is_empty():
		return
	if reloj.partida.reclutar_clase_campana(clase, true):
		_presentar(0.)
		guardar()

func _auto_desde_barra(clase: String) -> void:
	if _consultando() or not reloj:
		return
	var est_ej: Dictionary = reloj.partida.estado_ejercito()
	var nuevo := not bool(est_ej.auto_reclutar.get(clase, false))
	reloj.partida.fijar_auto_campana(clase, nuevo)
	_presentar(0.)
	guardar()

func _reparar_desde_barra() -> void:
	comprar("carabina")

func _sincronizar_botones_barra(_tab: int = 0) -> void:
	if not _barra_tactica:
		return
	if _barra_tactica.visible:
		$Carabina.modulate.a = 0.0
		$Carabina.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$Refuerzo.modulate.a = 0.0
		if campana_unica:
			$Refuerzo.hide()
			$Carabina.hide()
			return
		var rv: Rect2 = _barra_tactica.rect_boton_voluntario()
		if rv.size.x > 10.0:
			$Refuerzo.position = rv.position
			$Refuerzo.size = rv.size
			$Refuerzo.z_index = 4
			$Refuerzo.mouse_filter = Control.MOUSE_FILTER_STOP
		else:
			$Refuerzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		$Carabina.modulate.a = 1.0
		$Carabina.mouse_filter = Control.MOUSE_FILTER_STOP
		$Refuerzo.modulate.a = 1.0
		$Refuerzo.mouse_filter = Control.MOUSE_FILTER_STOP

func _simular_ausencia_en_campana(segundos: float) -> void:
	if not reloj or not _ejercito: return
	var previa := reloj.pausado
	reloj.pausado = false
	reloj.partida.automatizacion.cerrar_panel()
	var inf := AusenteD05.simular(reloj, segundos, {"detener_en_descanso": true})
	reloj.partida.automatizacion.abrir_panel("ejercito")
	reloj.pausado = true
	_pausa_ejercito = previa
	_ejercito.registrar_ausencia(inf)
	_banner_ausente = "Tiempo ausente: %d s · +%d bajas · +%d monedas (%s)" % [
		int(round(float(inf.segundos_simulados))), int(inf.bajas_ganadas), int(inf.monedas_ganadas), str(inf.motivo_parada)
	]
	_presentar(0.)
	guardar()

func _abrir_consulta(indice: int) -> void:
	if campana_unica and indice == 0:
		_abrir_ejercito(0)
		return
	if not reloj or _consultando() or (_informe.visible and not _informe.listo): return
	_pausa_previa = reloj.pausado
	_foco_previo = get_viewport().gui_get_focus_owner()
	reloj.pausado = true
	if oleada == "expedicion_pinar":
		reloj.partida.automatizacion.abrir_panel("consultas")
	# Solo Consultas procesa entradas mientras el resto del frente está detenido.
	process_mode = Node.PROCESS_MODE_DISABLED
	_escenario.suspender_sonido(true)
	_consultas.reducido = _escenario._reducido
	_consultas.ejemplo = reloj.partida.ejemplo_compartido()
	_consultas.mostrar(indice,reloj.partida.instantanea(),_config,reloj.partida.estadisticas(),_pausa_previa,_reposo)
	guardar()

func _cerrar_consulta() -> void:
	if not _consultando(): return
	_consultas.ocultar()
	process_mode = Node.PROCESS_MODE_INHERIT
	if oleada == "expedicion_pinar" and reloj:
		reloj.partida.automatizacion.cerrar_panel()
	reloj.pausado = _pausa_previa
	_escenario.suspender_sonido(_pausa_previa)
	if is_instance_valid(_foco_previo) and _foco_previo.is_visible_in_tree():
		_foco_previo.grab_focus()

func vincular(archivo: RefCounted, carga: Dictionary) -> void:
	if not reloj or _atajo or not _escenario: return
	_archivo = archivo
	if oleada == "expedicion_pinar" and archivo != null and not campana_unica:
		_ej_archivo = EjercitoGuardado.new(archivo.ruta.get_base_dir())
	$Inicio.text = "Guardar y salir"
	$Inicio.add_theme_font_size_override("font_size",19)
	$Inicio.tooltip_text = "Guardar y volver al inicio (Esc)"
	if carga.is_empty(): return
	reloj = carga.reloj
	_reposo = carga.vista.reposo
	if campana_unica:
		$Inicio.text = "Campamento"
		$Inicio.tooltip_text = "Guardar y volver al Campamento (Esc)"
		_informe.campana_extendida = true
		_informe.campana_unica = true
		_consultas.unificar_clases()
		_barra_tactica.refuerzo_nativo = false
		_vista.iniciar(reloj.semilla_inicial, reloj.partida.HZ, reloj.partida._datos.ola.cantidad)
	var res_ej: Dictionary = carga.get("ejercito", {})
	if _ej_archivo:
		var ej_datos: Dictionary = _ej_archivo.cargar()
		if not ej_datos.is_empty():
			res_ej = reloj.partida.cargar_ejercito(ej_datos)
	if not res_ej.is_empty() and not res_ej.get("pausado", true) and reloj.partida.en_marcha() and not _reposo:
		var ahora := int(Time.get_unix_time_from_system())
		var transcurrido := float(ahora - int(res_ej.get("guardado_unix", ahora)))
		if transcurrido >= 5.0:
			reloj.pausado = false
			var inf := AusenteD05.simular(reloj, transcurrido, {"detener_en_descanso": true})
			if int(inf.pasos_simulados) > 0:
				_banner_ausente = "Tiempo ausente (%d s) · +%d bajas · +%d monedas" % [
					int(round(float(inf.segundos_simulados))), int(inf.bajas_ganadas), int(inf.monedas_ganadas)
				]
			reloj.pausado = reloj.partida.en_marcha()
	if campana_unica:
		carga.estado = reloj.partida.instantanea()
		_reposo = false
	_escenario.recuperar(carga.vista, carga.estado.paso)
	_recuperando = true
	$Marcador._monedas = -1
	_vista.presentar(carga.estado, carga.gestos, reloj.pausado, carga.vista.final/60.)
	$Fondo.material.set_shader_parameter("reloj", carga.estado.paso/60.)
	_actualizar_interfaz(carga.estado,carga.gestos)
	_recuperando = false
	_siguiente = carga.estado.paso + 120
	_fin_guardado = reloj.partida.terminada()
	_informe_guardado = _informe.listo
	if reloj.pausado: $Pausa.grab_focus()

func guardar() -> bool:
	if not _archivo or not reloj: return true
	if not campana_unica and reloj.partida.preparando() and reloj.partida.veterania_inicial==0 and not reloj.partida.despliegue.inicial: return true
	_siguiente = reloj.partida.paso_actual() + 120
	var vista: Dictionary = _escenario.registrar(_reposo)
	if campana_unica: vista.campamento = false
	var ok: bool = _archivo.guardar(reloj, vista)
	if ok and _ej_archivo and oleada == "expedicion_pinar" and (reloj.partida._ejercito_activo or reloj.partida.tranquilo):
		_ej_archivo.guardar(reloj.partida.guardar_ejercito(reloj.pausado))
	$Error.z_index = 9
	$Error.text = "" if ok else _archivo.aviso
	return ok

func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_CLOSE_REQUEST or que == NOTIFICATION_APPLICATION_FOCUS_OUT:
		guardar()

func pausa() -> void:
	if _consultando(): return
	super()
	if reloj and reloj.pausado: guardar()

func _ready() -> void:
	_rifle.name="Rifle"
	_rifle.z_index=2
	for clave in ["normal","disabled","focus","hover","pressed"]:
		var fondo:=StyleBoxFlat.new()
		fondo.bg_color=Color("172939") if clave in ["normal","disabled"] else Color("253e50")
		fondo.border_color=Color("89ceee") if clave=="disabled" else Color("84e7bf") if clave=="normal" else Color("fff3db")
		fondo.set_border_width_all(3)
		_rifle.add_theme_stylebox_override(clave,fondo)
	_rifle.add_theme_color_override("font_disabled_color",Color("bccddb"))
	_rifle.hide()
	_rifle.position=Vector2(1184,722)
	_rifle.size=Vector2(375,156)
	_rifle.add_theme_font_override("font",preload("res://fuentes/barlow-700.ttf"))
	_rifle.add_theme_font_size_override("font_size",29)
	_rifle.add_theme_color_override("font_color",Color("8af0c5"))
	_rifle.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	_rifle.pressed.connect(comprar.bind("exploradora"))
	add_child(_rifle)
	_regreso.name="Regreso"
	_regreso.z_index=2
	_regreso.position=Vector2(49,177)
	_regreso.size=Vector2(344,54)
	_regreso.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	_regreso.add_theme_font_override("font",preload("res://fuentes/barlow-700.ttf"))
	_regreso.add_theme_font_size_override("font_size",25)
	_regreso.add_theme_color_override("font_color",Color("ffbf54"))
	for clave in ["normal","focus","hover","pressed"]:
		_regreso.add_theme_stylebox_override(clave,_rifle.get_theme_stylebox(clave))
	_regreso.tooltip_text="V para cambiar de velocidad. El regreso frena al subir de nivel y en los duelos."
	_regreso.pressed.connect(_velocidad)
	_regreso.hide()
	add_child(_regreso)
	_btn_ejercito.name = "EjercitoBtn"
	_btn_ejercito.z_index = 11
	_btn_ejercito.position = Vector2(48, 172)
	_btn_ejercito.size = Vector2(276, 44)
	_btn_ejercito.text = "Centro de Mando   E"
	_btn_ejercito.tooltip_text = "Clases, Equipo (Monedas) y Campamento (solo Componentes)"
	_btn_ejercito.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_ejercito.add_theme_font_override("font", preload("res://fuentes/barlow-700.ttf"))
	_btn_ejercito.add_theme_font_size_override("font_size", 21)
	for clave in ["normal", "hover", "pressed", "focus"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color("132a3e") if clave == "normal" else Color("1f425e")
		st.border_color = Color("72dcff") if clave == "normal" else Color("fff3db")
		st.set_border_width_all(2)
		st.set_corner_radius_all(3)
		_btn_ejercito.add_theme_stylebox_override(clave, st)
	for clave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_btn_ejercito.add_theme_color_override(clave, Color("fff3db"))
	_btn_ejercito.pressed.connect(_abrir_ejercito)
	_btn_ejercito.hide()
	add_child(_btn_ejercito)
	if oleada == "expedicion_pinar":
		_ejercito = preload("res://partida/ejercito_panel.gd").new()
		add_child(_ejercito)
		_ejercito.cerrar.connect(_cerrar_ejercito)
		_ejercito.cambio_estado.connect(_cambio_ejercito)
		_ejercito.simular_ausencia.connect(_simular_ausencia_en_campana)
		_barra_tactica = preload("res://partida/barra_tactica.gd").new()
		add_child(_barra_tactica)
		_barra_tactica.reclutar_clase.connect(_reclutar_desde_barra)
		_barra_tactica.alternar_auto.connect(_auto_desde_barra)
		_barra_tactica.reparar_barricada.connect(_reparar_desde_barra)
		_barra_tactica.abrir_descubrimiento.connect(_abrir_ejercito.bind(0))
		_barra_tactica.cambio_tab.connect(_sincronizar_botones_barra)
		_barra_tactica.hide()
	if oleada in ["duelo_pinar","expedicion_pinar"]:
		$Fondo.material = $Fondo.material.duplicate()
		_escenario = preload("res://vista/aserradero.gd").new()
		_escenario._reducido = Ajustes.movimiento_reducido()
		add_child(_escenario)
		move_child(_escenario,$Frente.get_index())
		_informe = preload("res://partida/informe.gd").new()
		add_child(_informe)
		_informe.accion.connect(_accion_final)
		_consultas = preload("res://partida/consultas.gd").new()
		add_child(_consultas)
		_consultas.acercar.connect(_zoom)
		_consultas.aprender.connect(_aprender)
		_consultas.aprender_clase.connect(_aprender_clase)
		_consultas.abrir.connect(_abrir_consulta)
		_consultas.cerrar.connect(_cerrar_consulta)
	super()
	if _config.has("error"):
		if _consultas: _consultas.hide()
		$Comparar.hide()
		$Carabina.hide()
		$Refuerzo.hide()
		$Cambiar.hide()
		$Carta.hide()
		$Marcador.hide()
		$Pausa.hide()
		$Repetir.hide()

func cambiar() -> void:
	if not reloj or (not reloj.partida.preparando() and not reloj.partida.terminada()): return
	var id := "patrulla_pinar" if oleada == "asedio_pinar" else "asedio_pinar"
	var datos := Catalogo.cargar(id)
	if datos.has("error"):
		$Error.text = datos.error
		return
	oleada = id
	_config = datos
	reiniciar()

func _aprender(id: String) -> void:
	if not _consultando() or _consultas.pagina!=1: return
	if reloj.partida.terminada():
		if not reloj.partida.construir(id): return
		if not guardar() and not _archivo.principal_escrito:
			reloj.partida.obras.pop_back()
			_cerrar_consulta()
			return
		_informe.actualizar_base(reloj.partida.obras)
		_consultas.actualizar_arbol(reloj.partida.instantanea())
		return
	if id=="devolver":
		if not reloj.partida.devolver(): return
	elif not reloj.partida.invertir(id): return
	elif id in _consultas.arbol.actor.equipo.NOMBRES: _vista.equipar()
	_presentar(0.)
	_consultas.actualizar_arbol(reloj.partida.instantanea())
	guardar()

func _aprender_clase(clase: String, id: String) -> void:
	if not _consultando() or _consultas.pagina != 1 or reloj.partida.terminada():
		return
	if not reloj.partida.aprender_habilidad_clase(clase, id):
		return
	_presentar(0.)
	_consultas.actualizar_arbol(reloj.partida.instantanea())
	guardar()

func reiniciar() -> void:
	if _consultando() or _config.has("error"): return
	var reintento := oleada == "expedicion_pinar" and reloj != null and not _muestra_reclutas
	_banner_ausente = ""
	if _informe:
		_siguiente = 0
		_fin_guardado = false
		_informe_guardado = false
		_informe.reiniciar()
		_reposo = false
		$Marcador.show()
		$Inicio.show()
	$Cambiar.text = "Probar patrulla" if oleada == "asedio_pinar" else "Probar asedio"
	$Carabina.configurar(_config)
	$Refuerzo.configurar(_config)
	$Carta.configurar(_config)
	if oleada=="expedicion_pinar":
		if reintento:
			reloj.nueva_expedicion()
			if campana_unica: reloj.partida.aplicar_bonos_inicio_ronda()
		else:
			reloj = Reloj.new(_config, SEMILLA)
		if _informe:
			_informe.campana_extendida = reloj.partida.campana_extendida
		_vista.iniciar(reloj.semilla_inicial, reloj.partida.HZ, _config.ola.cantidad)
		_presentar(0.)
		if reintento: guardar()
	else:
		super()
	$Carta.grab_focus()

	if _atajo: _saltar_horda()
	elif _horda: ensayo_horda()
	elif _region: ensayo_region()
	elif _muestra_reclutas: ensayo_reclutas()
	elif _centinela: ensayo_centinela(_desde_inicio)

func ensayo_centinela(desde_inicio := false) -> void:
	# La portada usa una instancia sin archivo. Se recorren las mismas reglas de campaña.
	_centinela = true
	_desde_inicio = desde_inicio
	_consultas.arbol.s = {}
	reloj.partida.reclutar()
	for paso in [[550,"apoyo"],[550,"pulso"],[1360,"mira"],[1360,"fusil"],[1680,"refuerzo"],
		[1950,"temple"],[1950,"salva"],[2800,"vigor"],[2800,"blindaje"],[3300,"sacos"],[3300,"bastion"],[4040,"guardia"],[4040,"socorro"]]:
		if desde_inicio:
			reloj.actualizar(8.6)
			break
		reloj.actualizar((paso[0]-reloj.partida.paso_actual())/60.)
		reloj.partida.invertir(paso[1])
		reloj.partida.extraer_eventos()
	reloj.actualizar(.4)
	_escenario.detalle = true
	_consultas.zoom.text = "General   Z"
	_recuperando = true
	_presentar(0.)
	_recuperando = false
	_abrir_consulta(1)

func ensayo_reclutas() -> void:
	# La muestra usa una victoria reproducible, sin leer ni escribir la campaña.
	_muestra_reclutas = true
	_informe.muestra = true
	ensayo_centinela()
	_cerrar_consulta()
	reloj.partida.invertir("centinela")
	reloj.actualizar(55.)
	reloj.partida.extraer_eventos()
	_escenario.detalle = false
	_escenario.omitir()
	_presentar(0.)

func ensayo_region() -> void:
	_region=true
	$Inicio.text="Salir"
	ensayo_reclutas()
	_accion_final("Principal")
	_presentar(0.)
	if "--lenador" in OS.get_cmdline_user_args() or "--obras" in OS.get_cmdline_user_args():
		reloj.partida.alistar("descubrir")
		reloj.partida.alistar("exploradora")
		_avanzar_zona()
		reloj.actualizar(120.)
		reloj.partida.extraer_eventos()
		_escenario.omitir()
		_presentar(0.)
		if "--obras" in OS.get_cmdline_user_args():
			_visitar()
			return
		_accion_final("Principal")
		_presentar(0.)
		_avanzar_zona()
		reloj.actualizar(56.)
		$Marcador._monedas=-1
		$Marcador._tiempo=0.
		reloj.partida.extraer_eventos()
		_presentar(0.)
		pausa()

func _avanzar_zona() -> void:
	if not _reposo or not _informe.listo or not reloj.partida.siguiente(): return
	reloj.recuperar_fraccion(0.)
	reloj.pausado=false
	_reposo=false
	_fin_guardado=false
	_informe_guardado=false
	_informe.reiniciar()
	$Marcador.show()
	$Marcador._monedas=-1
	$Inicio.show()
	_consultas.zoom.text="Zoom   Z"
	_escenario.detalle=false
	_vista.iniciar(reloj.semilla_inicial,reloj.partida.HZ,reloj.partida.instantanea().total)
	_presentar(0.)
	guardar()
	$Pausa.grab_focus()

func ensayo_horda() -> void:
	# La demostración se abre sin vincular un archivo. R vuelve al segundo 47.
	_horda = true
	reloj.partida.reclutar()
	reloj.actualizar(45.)
	reloj.partida.extraer_eventos()
	reloj.actualizar(2.)
	_escenario.detalle = true
	_consultas.zoom.text = "General   Z"
	_recuperando = true
	_presentar(0.)
	_recuperando = false
	$Pausa.grab_focus()

func ensayo_duelo() -> void:
	if not reloj: return
	_atajo = true
	_saltar_horda()

func _saltar_horda() -> void:
	# La misma partida de Jugar con ambas compras al segundo 20.
	reloj.partida.reclutar()
	reloj.actualizar(20.)
	if not _ensayo_derrota: reloj.partida.invertir("carabina")
	reloj.partida.invertir("refuerzo")
	reloj.actualizar(78. if _ensayo_derrota else 38.)
	reloj.partida.extraer_eventos()
	_presentar(0.)
	$Pausa.grab_focus()

func reclutar() -> void:
	if _consultando(): return
	if reloj and reloj.partida.reclutar():
		_presentar(0.)
		if oleada=="expedicion_pinar": guardar()
		$Pausa.grab_focus()

func comprar(opcion: String) -> void:
	if _consultando(): return
	if oleada=="expedicion_pinar" and opcion=="carabina": opcion="reparar"
	if reloj.repeticion.is_empty() and reloj.partida.invertir(opcion):
		_presentar(0.)
		guardar()

func comparar() -> void:
	if not reloj or reloj.partida.en_marcha(): return
	for boton in [$Comparar,$Cambiar,$Repetir,$Inicio,$Carta]:
		boton.focus_mode = Control.FOCUS_NONE
	$Resultados.abrir(_config,SEMILLA)

func cerrar_tabla() -> void:
	$Resultados.hide()
	for boton in [$Comparar,$Cambiar,$Repetir,$Inicio,$Carta]:
		boton.focus_mode = Control.FOCUS_ALL
	$Comparar.grab_focus()

func reproducir(opcion: String, segundo: int) -> void:
	cerrar_tabla()
	reiniciar()
	if reloj.iniciar_repeticion(opcion,segundo):
		_presentar(0.)
		$Pausa.grab_focus()

func _probar_eras() -> void:
	var estado:=reloj.partida.instantanea()
	if not _reposo or estado.campana.reserva.is_empty() or has_node("Corredores"): return
	var ensayo:=preload("res://partida/incursion.gd").new()
	ensayo.incrustado=true
	ensayo.elegido=1
	ensayo.saldo=estado.parte.monedas
	ensayo.process_mode=Node.PROCESS_MODE_ALWAYS
	ensayo.salir.connect(func():
		ensayo.queue_free()
		_consultas.process_mode=Node.PROCESS_MODE_ALWAYS
		process_mode=Node.PROCESS_MODE_INHERIT
		_informe.get_node("Corredores").grab_focus())
	process_mode=Node.PROCESS_MODE_DISABLED
	_consultas.process_mode=Node.PROCESS_MODE_DISABLED
	add_child(ensayo)

func _velocidad() -> void:
	if not _regreso.visible or _consultando(): return
	reloj.rapido=not reloj.rapido
	reloj.freno=0
	_presentar(0.)
	guardar()

func _visitar() -> void:
	if has_node("Visita") or not _informe.listo or not reloj.partida.visitar(): return
	var visita:=preload("res://partida/visita.gd").new()
	visita.completa=reloj.partida.visitar()>=2
	visita.activa=reloj.partida.progreso.taller
	visita.guardada=visita.activa or reloj.partida.progreso.recogido
	visita.reducido=_escenario._reducido
	visita.process_mode=Node.PROCESS_MODE_ALWAYS
	visita.reclamar.connect(func():
		if not reloj.partida.recoger(): return
		if not guardar() and not _archivo.principal_escrito:
			reloj.partida.progreso.recogido=false
			visita.error=true
		else:
			visita.guardada=true
			_presentar(0.)
		visita.actualizar())
	visita.cerrar.connect(func():
		visita.queue_free()
		_consultas.process_mode=Node.PROCESS_MODE_ALWAYS
		process_mode=Node.PROCESS_MODE_INHERIT
		_informe.get_node("Visita").grab_focus())
	process_mode=Node.PROCESS_MODE_DISABLED
	_consultas.process_mode=Node.PROCESS_MODE_DISABLED
	add_child(visita)

func _accion_final(opcion: String) -> void:
	if _consultando(): return
	match opcion:
		"Visita": _visitar()
		"Avanzar": _avanzar_zona()
		"Corredores": _probar_eras()
		"Descubrir","Reclutar":
			if not _reposo or not _informe.listo: return
			if not reloj.partida.alistar("descubrir" if opcion=="Descubrir" else "exploradora"): return
			if not guardar() and not _archivo.principal_escrito:
				reloj.partida.cancelar_alistamiento()
			_presentar(0.)
		"Base": _abrir_consulta(1)
		"Principal":
			if campana_unica and _informe.parte.sellado and reloj.partida.zona < 11:
				abrir_campamento.emit(reloj.partida)
				return
			if not _informe.parte.sellado:
				reiniciar()
				return
			if reloj.partida.zona == 11 and reloj.partida.campana_extendida:
				guardar()
				abrir_final_campana.emit(reloj.partida)
				return
			reloj.partida.descansar()
			_reposo = true
			_escenario.descansar(true)
			guardar()
		"FinalCampana":
			guardar()
			abrir_final_campana.emit(reloj.partida)
		"Resumen":
			_reposo = false
			_escenario.descansar(false)
			guardar()
		"Revivir": _escenario.repetir_cierre()
		"Campamento":
			guardar()
			abrir_campamento.emit(reloj.partida)
		"Inicio": volver.emit()
		"Repetir": reiniciar()
		"Otra":
			_ensayo_derrota = not _ensayo_derrota
			reiniciar()

func _zoom() -> void:
	if not reloj or _consultando() or reloj.partida.terminada(): return
	_escenario.detalle = not _escenario.detalle
	_consultas.zoom.text = "General   Z" if _escenario.detalle else "Zoom   Z"
	if reloj.pausado or reloj.partida.preparando(): _presentar(0.)

func _input(e: InputEvent) -> void:
	# La tecla de reinicio de los ensayos no debe descartar una expedición en curso.
	if campana_unica and e is InputEventKey and e.pressed and e.keycode == KEY_R:
		if not e.echo and _barra_tactica.visible and _barra_tactica.tab == 1:
			_reparar_desde_barra()
		get_viewport().set_input_as_handled()
		return
	if oleada == "expedicion_pinar" and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_E:
		if not _consultando():
			_abrir_ejercito()
			get_viewport().set_input_as_handled()
			return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F9:
		if not _consultando():
			_abrir_ajustes()
			get_viewport().set_input_as_handled()
			return
	if _regreso.visible and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_V:
		_velocidad()
		get_viewport().set_input_as_handled()
		return
	if _escenario and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_Z:
		_zoom()
		get_viewport().set_input_as_handled()
		return
	if _informe and _informe.visible and not _informe.listo:
		var tecla: bool = e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER]
		if tecla or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			_escenario.omitir()
			get_viewport().set_input_as_handled()
			return
	if $Resultados.visible:
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_R]:
			cerrar_tabla()
			if e.keycode == KEY_R: reiniciar()
			get_viewport().set_input_as_handled()
		return
	super(e)

func _actualizar_interfaz(estado: Dictionary, eventos: Array) -> void:
	if _escenario: _escenario.presentar(estado,eventos,reloj.pausado,_recuperando)
	_regreso.visible = reloj.partida.recuperable() or (reloj.partida.preparando() and reloj.partida.progreso.derrotas>0)
	if _regreso.visible:
		_regreso.text="Normal ×1   ·   Acelerar   V" if not reloj.rapido else "Decide ×1   ·   Mantener   V" if reloj.freno else "Regreso ×12   ·   Frenar   V"
	var mostrar_ej: bool = oleada == "expedicion_pinar" and not _consultando() and (not _informe or not _informe.visible or bool(_informe.listo))
	if campana_unica:
		mostrar_ej = mostrar_ej and not estado.has("parte")
	_btn_ejercito.visible = mostrar_ej
	if mostrar_ej:
		_btn_ejercito.position.x = 405 if _regreso.visible else 48
		_btn_ejercito.position.y = 48 if (_informe and _informe.visible) else 174
	if oleada == "expedicion_pinar":
		var est_ej: Dictionary = reloj.partida.estado_ejercito()
		$Marcador.actualizar_ejercito(est_ej, _banner_ausente)
		$Puesto.fijar_era(int(est_ej.era.nivel), est_ej.era.color_acento)
		var pend: int = int(est_ej.get("pendientes", 0))
		_btn_ejercito.text = "Pelotón / Base (+%d)  E" % pend if pend > 0 else "Pelotón / Base   E"
		if campana_unica:
			_btn_ejercito.text = "Clases   C"
			_btn_ejercito.position = Vector2(48, 111)
			_btn_ejercito.size = Vector2(144, 50)
			_btn_ejercito.tooltip_text = "Clases, equipo y obras (C o E)"
		if _barra_tactica:
			_barra_tactica.actualizar(estado, est_ej)
	_rifle.visible = not campana_unica and estado.has("zona") and reloj.partida.en_marcha() and estado.campana.descubierta and estado.campana.reserva.is_empty()
	if _rifle.visible:
		var falta:int=reloj.partida.Despliegue.COSTE-estado.monedas
		_rifle.disabled=falta>0
		_rifle.text="Exploradora\nRifle contra corredores\n"+("Faltan %d monedas"%falta if falta>0 else "Reclutar  ·  160 monedas")
	if _archivo and not _recuperando and reloj.partida.en_marcha() and estado.paso >= _siguiente:
		guardar()
	if _informe and estado.has("parte"):
		if _barra_tactica: _barra_tactica.hide()
		if not _informe.visible:
			for boton in [$Carta,$Refuerzo,$Carabina,$Pausa,$Repetir,$Inicio,$Marcador]:
				boton.hide()
			$Puesto.actualizar(estado,eventos)
		if estado.has("obras"):
			_informe.actualizar_base(estado.obras)
			_informe.despliegue(estado.campana,estado.monedas)
		_informe.campana_extendida = reloj.partida.campana_extendida
		_informe.actualizar(estado.parte,_escenario._final,_atajo,_escenario._reducido,_reposo)
		_consultas.situacion(true,_informe.listo)
		if _archivo and not _recuperando and (not _fin_guardado or (_informe.listo and not _informe_guardado)):
			_fin_guardado = true
			_informe_guardado = _informe.listo
			guardar()
		return
	if _informe and _informe.visible:
		_informe.reiniciar()
		_reposo = false
		$Marcador.show()
		$Inicio.show()
	if _consultas:
		_consultas.situacion(false,false)
		if estado.has("puntos"): _consultas.indicar(estado)
	var espera := reloj.partida.preparando()
	var fin := reloj.partida.terminada()
	# Dejar terminar el gesto de reclutamiento antes de cambiar la superficie de compra.
	var opciones: bool = reloj.partida.en_marcha() and reloj.repeticion.is_empty() and estado.vida > 0 and (estado.has("zona") or estado.paso >= 36 or reloj.pausado)
	$Comparar.visible = (espera or fin) and not _config.ola.has("fases")
	$Carabina.visible = opciones
	$Refuerzo.visible = opciones
	$Carta.visible = not opciones
	$Carta.equipo(estado,_config)
	$Carta.actualizar(espera, estado.get("max_vida",_config.aliado.vida) if espera else estado.vida, estado.monedas)
	if opciones:
		$Carabina.actualizar(estado)
		$Refuerzo.actualizar(estado)
	if _barra_tactica:
		_barra_tactica.visible = opciones
		_sincronizar_botones_barra(_barra_tactica.tab)
	$Puesto.set_process(not reloj.pausado)
	$Puesto.actualizar(estado, eventos)
	$Cambiar.visible = $Comparar.visible
	$Marcador.actualizar(estado, estado.get("total",_config.ola.cantidad), reloj.pausado, oleada, reloj.repeticion, reloj.segundo_compra,
		opciones and not $Carabina.disabled, opciones and not $Refuerzo.disabled)
	$Pausa.visible = reloj.partida.en_marcha()
	$Pausa.text = "Continuar" if reloj.pausado else "Pausa"
	if fin and not $Repetir.visible:
		$Repetir.show()
		$Repetir.grab_focus()
	elif not fin:
		$Repetir.hide()
