extends Node2D
const Iconos := preload("res://partida/iconos.gd")
const TITULO := preload("res://fuentes/jersey-10-400.ttf")
const MONO := preload("res://fuentes/ibm-plex-mono-600.ttf")
const MARFIL := Color("fff3db")
const ORO := Color("ffbf54")
const MENTA := Color("84e7bf")
const ROJO := Color("ff7966")
const TEXTO := preload("res://fuentes/barlow-700.ttf")
var _tramos: Array = []
var _maximo := 0
var _ultimo := -1
var _modo := ""
var _duelo := {}
const Region=preload("res://datos/region.gd")
var _zona:=0
var _ofrece_rifle:=false
var _aserradero := false
var _expedicion := false
var _evolucion := false
var _puntos := 0
var _proxima := 0
var _nivel := 1
var _xp := 0
var _guia := ""
var _efecto := ""
var _paso_mejora := -1
var _aprendidas: Array = []
const Talentos=preload("res://datos/voluntario.gd")
const MandoD06 := preload("res://datos/mando.gd")
const Art := preload("res://datos/manifiesto_arte.gd")
const UiEra := preload("res://vista/ui_era.gd")
const JefesVista := preload("res://vista/jefes_vista.gd")
const GALONES_TEX := preload("res://arte/iconos/galones.png")
var _rango := 0
var _era_nivel := 0
var _rango_idx := 0
var _era_texto := ""
var _rango_texto := ""
var _era_color := Color("ffbf54")
var _tranquilo := false
var _banner_ausente := ""
var _taller := false
var _ofrece_arma := false
var _ofrece_refuerzo := false
var _segundos := 0
var _duracion := 0
const HZ := preload("res://simulacion/partida.gd").HZ
var _situacion := ""
var _repeticion := ""
var _espera := 0
var _contactos := 0
var _monedas := -1
var _bajas := 0
var _total := 0
var _bajas_escala := 0
var _total_escala := 0
var _zombis_seg := 0.0
var _perimetro := -1
var _apoyo := 0
var _evento_oleada := {}
var _prevision := {}
var _fase := ""
var _cambio := 0
var _tiempo := 0.

# El primer tirador enseña el ciclo de combate en la franja que ya usa el juego.
# La guía no abre menús ni detiene la partida. Los avisos de peligro tienen prioridad.
func _orientar(s:Dictionary)->String:
	if s.get("zona",0)!=0 or s.defensores.size()!=1 or s.estado!="en_curso" or s.has("duelo"):
		_aprendidas=[]
		_paso_mejora=-1
		return ""
	if s.talentos!=_aprendidas:
		_paso_mejora=-1
		if s.talentos.size()>_aprendidas.size() and s.reversible:
			_paso_mejora=s.paso
			_efecto=_resultado(s,s.talentos.back())
		_aprendidas=s.talentos.duplicate()
	if s.puntos>0:
		return "ELIGE TU MEJORA   ·   HABILIDADES [H]" if s.puntos==1 else "ELIGE TUS MEJORAS   ·   HABILIDADES [H]"
	if _paso_mejora>=0 and s.paso-_paso_mejora<4*HZ: return _efecto
	if s.nivel==1:
		if not s.xp: return "DISPARO AUTOMÁTICO   ·   EL DAÑO TE DA XP"
		return "FALTAN %d XP PARA ELEGIR TUS MEJORAS" % (s.proxima-s.xp)
	return ""

func _resultado(s:Dictionary,id:String)->String:
	var nombre:String=Talentos.NODOS[id][0].to_upper()
	if id=="fusil": return "CARABINA   ·   ATRAVIESAS UN ENEMIGO MÁS"
	if not Talentos.EFECTOS.has(id): return "MEJORA ACTIVA   ·   "+nombre
	var bono:Array=Talentos.EFECTOS[id]
	if bono[4]: return "%s   ·   %d PV POR TRAMO" % [nombre,s.resistencia]
	if bono[3]: return "%s   ·   %d PV MÁXIMOS" % [nombre,s.max_vida]
	if bono[2]: return "%s   ·   ATRAVIESAS UN ENEMIGO MÁS" % nombre
	if bono[0]: return "%s   ·   %d DE DAÑO POR BALA" % [nombre,s.arma.dano]
	return ("%s   ·   %.1f DISPAROS POR SEGUNDO" % [nombre,float(HZ)/s.arma.intervalo]).replace(".",",")

const ABR_CLASE := {
	"voluntario": "Vol.",
	"exploradora": "Expl.",
	"cazador": "Caz.",
	"soldado": "Sold.",
	"francotiradora": "Franc.",
	"comando": "Com.",
}

static func _etiqueta_defensor(d: Dictionary, idx_clase: int, total_clase: int) -> String:
	var cl := str(d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario"))
	var abr: String = str(ABR_CLASE.get(cl, "Def."))
	return ("%s %d" % [abr, idx_clase]) if total_clase > 1 else abr

static func resumen_peloton(estado: Dictionary) -> String:
	var defs: Array = estado.get("defensores", [])
	if defs.is_empty():
		return ""
	var totales := {}
	for d in defs:
		var cl := str(d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario"))
		totales[cl] = int(totales.get(cl, 0)) + 1
	var vistos := {}
	var vivos := []
	var caidos := []
	var vida_total := 0
	for d in defs:
		var cl := str(d.get("clase", "exploradora" if d.get("exploradora", false) else "voluntario"))
		var idx := int(vistos.get(cl, 0)) + 1
		vistos[cl] = idx
		var etiq := _etiqueta_defensor(d, idx, int(totales[cl]))
		var pv := maxi(0, int(d.get("vida", 0)))
		if pv > 0:
			vivos.append({"etiq": etiq, "vida": pv})
			vida_total += pv
		else:
			caidos.append({"etiq": etiq})
	var n_bajas := caidos.size()
	if vivos.is_empty():
		return "Sin supervivientes (%d baja%s)" % [n_bajas, "" if n_bajas == 1 else "s"]
	if defs.size() == 1:
		var arma_txt := "Carabina" if bool(estado.get("mejorada", false)) else "Pistola"
		return "%s  ·  %s: %d PV" % [arma_txt, str(vivos[0].etiq), int(vivos[0].vida)]
	if defs.size() == 2:
		if n_bajas == 0:
			return "%s: %d PV · %s: %d PV" % [str(vivos[0].etiq), int(vivos[0].vida), str(vivos[1].etiq), int(vivos[1].vida)]
		return "En pie: %s (%d PV) · %s caído" % [str(vivos[0].etiq), int(vivos[0].vida), str(caidos[0].etiq)]
	if n_bajas == 0:
		return "Pelotón %d/%d · %d PV" % [vivos.size(), defs.size(), vida_total]
	if vivos.size() == 1:
		return "En pie: %s (%d PV) · %d baja%s" % [str(vivos[0].etiq), int(vivos[0].vida), n_bajas, "" if n_bajas == 1 else "s"]
	return "En pie %d/%d (%d PV) · %d baja%s" % [vivos.size(), defs.size(), vida_total, n_bajas, "" if n_bajas == 1 else "s"]

func actualizar(estado: Dictionary, total: int, pausa: bool, oleada: String, repeticion: String, segundo: int,
		arma: bool, refuerzo: bool) -> void:
	var fase: String = "pausa" if pausa else estado.estado
	var contactos := 0
	for z in estado.enemigos:
		if not z.objetivo.is_empty(): contactos += 1
	var situacion := resumen_peloton(estado)
	var espera := maxi(0,segundo-floori(estado.paso/60.)) if repeticion in ["carabina","refuerzo"] else 0
	var segundos := floori(float(estado.paso)/HZ) if estado.has("fase") else 0
	var modo: String = estado.get("fase", "Asedio" if oleada == "asedio_pinar" else "Patrulla")
	_expedicion = estado.has("puntos")
	var cambio: bool = _expedicion and (_puntos!=estado.puntos or _proxima!=estado.proxima or _rango!=estado.veterania)
	if _expedicion:
		var guia:=_orientar(estado)
		cambio = cambio or _guia!=guia
		_guia=guia
		var lista := Talentos.disponible("centinela",estado.talentos)
		cambio = cambio or lista!=_evolucion or _xp!=estado.xp or _nivel!=estado.nivel
		_nivel=estado.nivel
		_xp=estado.xp
		_evolucion = lista
		_puntos = estado.puntos
		_proxima = estado.proxima
		_rango = estado.veterania
		_taller = estado.campana.get("descuento",false)
	_zona=estado.get("zona",0)
	_ofrece_rifle=_zona>0 and not estado.has("limite_reparaciones") and estado.campana.descubierta and estado.campana.reserva.is_empty()
	_aserradero = estado.get("aserradero",false)
	_duelo = estado.get("duelo",{})
	if estado.has("limite_reparaciones"):
		arma = false
		refuerzo = false
		var pronostico: Dictionary = estado.get("prevision", {})
		cambio = cambio or pronostico != _prevision
		_prevision = pronostico
	var ev_actual: Dictionary = Dictionary(estado.get("evento_oleada", {}))
	if not cambio and _duelo.is_empty() and ev_actual == _evento_oleada and _ofrece_arma == arma and _ofrece_refuerzo == refuerzo and _segundos == segundos and modo == _modo and _espera == espera and _repeticion == repeticion and _situacion == situacion and fase == _fase and estado.monedas == _monedas and estado.bajas == _bajas and _total == total and _tramos == estado.tramos and _ultimo == estado.ultimo_golpe and contactos == _contactos: return
	_ofrece_arma = arma
	_ofrece_refuerzo = refuerzo
	_espera = espera
	_repeticion = repeticion
	_situacion = situacion
	_contactos = contactos
	_ultimo = estado.ultimo_golpe
	_modo = modo
	_segundos = segundos
	_duracion = floori(float(estado.get("duracion", 0))/HZ)
	_tramos = estado.tramos
	_maximo = estado.resistencia
	if _monedas >= 0 and _monedas != estado.monedas and fase != "preparacion":
		_cambio = estado.monedas - _monedas
		_tiempo = 1.15
	elif fase == "preparacion":
		_tiempo = 0.
	_monedas = estado.monedas
	_bajas = estado.bajas
	_total = total
	_bajas_escala = int(estado.get("bajas_escala", estado.bajas))
	_total_escala = int(estado.get("total_escala", total))
	_zombis_seg = float(estado.get("zombis_seg", 0.0))
	_perimetro = int(estado.get("bajas_perimetro", -1))
	_apoyo = int(estado.get("bajas_apoyo", 0))
	_evento_oleada = Dictionary(estado.get("evento_oleada", {}))
	_fase = fase
	queue_redraw()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	if _tiempo > 0. and _fase != "pausa":
		_tiempo = maxf(0.,_tiempo-delta)
		queue_redraw()

func _draw() -> void:
	if _fase.is_empty(): return
	for i in 48:
		draw_rect(Rect2(0,i*4,1600,4),Color(.018,.04,.07,.98*pow(1.-i/48.,1.22)))
	draw_rect(Rect2(48,31,5,64),ORO)
	var reg_nom: String = str(Region.Mundo.region_info(_zona).nombre).to_upper()
	draw_string(MONO,Vector2(70,46),"%02d  /  %s" % [_zona+1, reg_nom],HORIZONTAL_ALIGNMENT_LEFT,-1,20,ORO)
	var nom_z: String = Region.NOMBRES[_zona]
	var tam_z := 51 if _zona==2 else 60
	while tam_z > 32 and TITULO.get_string_size(nom_z, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_z).x > 228.0:
		tam_z -= 2
	draw_string(TITULO,Vector2(67,94),nom_z,HORIZONTAL_ALIGNMENT_LEFT,232,tam_z,MARFIL)
	if _duracion:
		UiEra.icono_hud(self, Rect2(310, 27, 22, 22), UiEra.HUD_RELOJ)
		draw_string(MONO,Vector2(336,46),"TIEMPO" if _zona >= 3 or not _duelo.is_empty() else "OLEADA  /  %d s" % _duracion,HORIZONTAL_ALIGNMENT_LEFT,-1,19,ORO)
		draw_string(TITULO,Vector2(310,96),"%02d:%02d" % [floori(_segundos/60.),_segundos%60],HORIZONTAL_ALIGNMENT_LEFT,-1,58,MARFIL)
	if not _duelo.is_empty():
		var jefe: Dictionary = _duelo.jefe
		var reg_j := JefesVista.indice_regional(_zona)
		var col_j: Color = JefesVista.color_jefe_zona(_zona)
		UiEra.panel(self, Rect2(442, 20, 540, 84), _era_nivel, UiEra.PELIGRO, 10.0)
		if not JefesVista.dibujar_retrato_zona(self, Rect2(452, 30, 64, 64), _zona):
			UiEra.panel(self, Rect2(454, 32, 60, 60), _era_nivel, UiEra.SECUNDARIA, 6.0)
			UiEra.icono_hud(self, Rect2(466, 44, 36, 36), UiEra.HUD_CALAVERA, ROJO)
		var bx := 526.0
		var bw := 442.0
		var hp_f := float(jefe.vida) / float(maxi(1, jefe.vida_max))
		var fase_tag := ""
		if reg_j >= 0:
			var f_num := 1 + int(_duelo.get("etapa", 2 if hp_f <= 0.34 else (1 if hp_f <= 0.67 else 0)))
			fase_tag = " · F%d/3" % f_num
		var cabecera: String = jefe.nombre.to_upper() + fase_tag
		var tam_j := mini(22, floori(222. / (0.61 * cabecera.length())))
		draw_string(MONO,Vector2(bx,49),cabecera,HORIZONTAL_ALIGNMENT_LEFT,226,tam_j,col_j)
		draw_string(TITULO,Vector2(bx + 232.0,54),"%d / %d PV" % [jefe.vida,jefe.vida_max],HORIZONTAL_ALIGNMENT_RIGHT,210,29 if jefe.vida_max >= 10000 else 34,MARFIL)
		draw_rect(Rect2(bx,64,bw,28),Color("190e1c"))
		var ancho: float = (bw - 8.0) * hp_f
		draw_rect(Rect2(bx + 4.0,68,bw - 8.0,20),Color("461d2b"))
		draw_rect(Rect2(bx + 4.0,68,ancho,20),col_j.darkened(0.15) if reg_j >= 0 else Color("e43930"))
		draw_rect(Rect2(bx + 4.0,68,ancho,5),col_j.lightened(0.25) if reg_j >= 0 else ROJO)
		if reg_j >= 0:
			for umbral in [33,66]:
				draw_rect(Rect2(bx + 4.0 + (bw - 8.0) * float(umbral) / 100.0 - 2.0, 64, 4, 28), MARFIL)
		else:
			for i in range(1,10): draw_rect(Rect2(bx + 4.0 + (bw - 8.0) * 0.1 * float(i), 68, 2, 20), Color("1a0a1788"))
	else:
		_oleada()
	_saldo_y_cartas()
	if _expedicion and _duelo.is_empty():
		_experiencia()
	elif _perimetro > 0 and _bajas == _total:
		UiEra.panel(self, Rect2(700, 106, 446, 51), _era_nivel, UiEra.PRINCIPAL, 8.)
		var cierre := "HORDA DESPEJADA · %s" % Region.Mundo.formato_horda_exacto(_bajas)
		draw_string(MONO, Vector2(700, 128), cierre, HORIZONTAL_ALIGNMENT_CENTER, 446, 20, MENTA)
		draw_string(MONO, Vector2(700, 149), _reparto(), HORIZONTAL_ALIGNMENT_CENTER, 446, 16, MARFIL)
	if _duelo.is_empty(): _dibujar_banner_evento()

func actualizar_ejercito(est: Dictionary, banner_ausente: String = "") -> void:
	if est.is_empty():
		return
	var era: Dictionary = est.era
	var rg: Dictionary = est.rango
	var nt := "%s · %d/24" % [str(era.nombre).to_upper(), int(est.lugares)]
	var nr := "%s · %d C · %d M" % [str(rg.nombre), int(est.componentes), int(est.meritos)]
	var tr: bool = bool(est.tranquilo)
	var eniv := clampi(int(era.get("nivel", 0)), 0, 3)
	var ridx := clampi(int(rg.get("indice", 0)), 0, 7)
	if int(est.lugares) == 0 and int(est.componentes) + int(est.meritos) == 0:
		nt = ""
	if nt != _era_texto or nr != _rango_texto or tr != _tranquilo or banner_ausente != _banner_ausente or eniv != _era_nivel or ridx != _rango_idx:
		_era_texto = nt
		_rango_texto = nr
		_era_nivel = eniv
		_rango_idx = ridx
		_era_color = era.color_acento
		_tranquilo = tr
		_banner_ausente = banner_ausente
		queue_redraw()

func _experiencia() -> void:
	UiEra.panel(self, Rect2(700, 102, 446, 55), _era_nivel, UiEra.PRINCIPAL, 10.0)
	UiEra.icono_xp(self, Rect2(709, 109, 24, 24))
	draw_string(MONO,Vector2(736,130),"NV. %d" % _nivel,HORIZONTAL_ALIGNMENT_LEFT,80,20,ORO)
	var rotulo := "%d / %d XP" % [_xp,_proxima] if _proxima else "NIVEL MÁXIMO"
	draw_string(MONO,Vector2(816,130),rotulo,HORIZONTAL_ALIGNMENT_RIGHT,172,19,MARFIL)
	draw_string(MONO,Vector2(996,130),"%d PT" % _puntos,HORIZONTAL_ALIGNMENT_RIGHT,130,20,ORO if _puntos else MENTA)
	draw_rect(Rect2(717,140,408,6),Color("405679"))
	draw_rect(Rect2(717,140,408.*_xp/_proxima if _proxima else 408.,6),ORO)
	if not _era_texto.is_empty():
		UiEra.panel(self, Rect2(1160, 102, 394, 55), _era_nivel, UiEra.ACTIVA if _tranquilo else UiEra.PRINCIPAL, 10.0)
		draw_texture_rect_region(GALONES_TEX, Rect2(1168, 109, 40, 40), Art.rect_galon(GALONES_TEX, _rango_idx))
		var tx_era := _era_texto + (" · PAZ" if _tranquilo else "")
		draw_string(MONO,Vector2(1214,126),tx_era,HORIZONTAL_ALIGNMENT_LEFT,306,18,_era_color)
		if _tranquilo:
			UiEra.icono_hud(self, Rect2(1524, 110, 20, 20), UiEra.HUD_ESCUDO_PAZ)
		draw_string(MONO,Vector2(1214,148),_rango_texto,HORIZONTAL_ALIGNMENT_LEFT,330,17,MARFIL)
	if not _banner_ausente.is_empty():
		UiEra.panel(self, Rect2(340, 164, 920, 34), _era_nivel, UiEra.SECUNDARIA, 8.0)
		draw_rect(Rect2(344,166,912,2),MENTA)
		draw_string(MONO,Vector2(354,187),_banner_ausente,HORIZONTAL_ALIGNMENT_LEFT,892,15,MENTA)

func _dibujar_banner_evento() -> void:
	if _evento_oleada.is_empty():
		return
	var tipo: String = str(_evento_oleada.get("tipo", ""))
	var titulo: String = str(_evento_oleada.get("titulo", ""))
	var sub: String = str(_evento_oleada.get("sub", ""))
	var dur: float = maxf(1.0, float(_evento_oleada.get("duracion", 600)))
	var rest: float = clampf(float(_evento_oleada.get("restante", 0)) / dur, 0.0, 1.0)
	var col := Color("ff9c42") if tipo == "avalancha" else (Color("ff4f5e") if tipo == "estampida" else Color("72ff6e"))
	var rx := 574.0
	var ry := 206.0 if not _banner_ausente.is_empty() else 170.0
	var rw := 452.0
	var rh := 72.0
	UiEra.panel(self, Rect2(rx, ry, rw, rh), _era_nivel, UiEra.PELIGRO if tipo == "estampida" else UiEra.ACTIVA, 12.0)
	draw_rect(Rect2(rx + 6.0, ry + 3.0, rw - 12.0, 3.0), col)
	draw_rect(Rect2(rx + 6.0, ry + rh - 7.0, (rw - 12.0) * rest, 4.0), col)
	# Emblema pixel-art dedicado de evento (Fase 6)
	UiEra.icono_evento(self, Rect2(rx + 18.0, ry + 11.0, 50.0, 50.0), tipo)
	draw_string(TITULO, Vector2(rx + 78.0, ry + 41.0), titulo, HORIZONTAL_ALIGNMENT_CENTER, rw - 96.0, 40, col)
	draw_string(TEXTO, Vector2(rx + 78.0, ry + 62.0), sub, HORIZONTAL_ALIGNMENT_CENTER, rw - 96.0, 20, MARFIL)

func _reparto() -> String:
	var frente := _bajas - _perimetro - _apoyo
	return "APOYO %s  ·  FRENTE %s" % [Region.Mundo.formato_horda_exacto(_apoyo), Region.Mundo.formato_horda_exacto(frente)]

func _oleada() -> void:
	var es_masiva := _total_escala >= 1000
	if _perimetro >= 0:
		var cifras := "PERÍMETRO %s  ·  %s" % [Region.Mundo.formato_horda_exacto(_perimetro), _reparto()]
		draw_string(MONO, Vector2(428, 26), cifras, HORIZONTAL_ALIGNMENT_CENTER, 614, 16, MENTA)
	UiEra.icono_hud(self, Rect2(562 if es_masiva else 570, 34, 22, 22), UiEra.HUD_CALAVERA)
	draw_string(MONO,Vector2(588 if es_masiva else 598,53),"HORDA" if es_masiva else ("BAJAS" if _duracion else "OLEADA  01"),HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("ff88c8") if _total_escala >= 1000000 else MARFIL)
	var txt_b := "%s / %s" % [Region.Mundo.formato_horda(_bajas_escala), Region.Mundo.formato_horda(_total_escala)] if es_masiva else "%d / %d" % [_bajas,_total]
	if _perimetro >= 0:
		txt_b = "%s / %s" % [Region.Mundo.formato_horda_exacto(_bajas), Region.Mundo.formato_horda(_total)]
		draw_string(TITULO, Vector2(672, 59), txt_b, HORIZONTAL_ALIGNMENT_RIGHT, 228, 29, MARFIL)
	else:
		draw_string(TITULO,Vector2(674 if es_masiva else 712,59),txt_b,HORIZONTAL_ALIGNMENT_RIGHT,226 if es_masiva else 188,36 if es_masiva else 39,MARFIL)
	UiEra.panel(self, Rect2(592, 68, 312, 26), _era_nivel, UiEra.SECUNDARIA, 6.0)
	if _duracion:
		draw_rect(Rect2(598,75,300,12),Color("506173"))
		draw_rect(Rect2(598,75,300.*_bajas/maxi(1,_total),12),Color("e06cff") if _total_escala >= 1000000 else MENTA)
		if _perimetro < 0 and es_masiva and _zombis_seg > 0.1:
			var ritmo := ("%.1f zombis/s" % _zombis_seg).replace(".", ",") if _zombis_seg < 1000.0 else ("%s z/s" % Region.Mundo.formato_horda(int(round(_zombis_seg))))
			draw_string(MONO, Vector2(576, 26), ritmo, HORIZONTAL_ALIGNMENT_RIGHT, 324, 14, MENTA)
	else:
		var w := 300. / _total
		for i in _total:
			draw_rect(Rect2(599+i*w,75,w-3,12),MENTA if i < _bajas else Color("506173"))

func _saldo_y_cartas() -> void:
	Iconos.pintar(self,Iconos.MONEDA,Vector2(1046,63),4)
	draw_string(MONO,Vector2(1088,46),"MONEDAS",HORIZONTAL_ALIGNMENT_LEFT,-1,19,ORO)
	var saldo := str(_monedas)
	var tam := 58
	while tam > 26 and TITULO.get_string_size(saldo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > 142.:
		tam -= 2
	draw_string(TITULO,Vector2(1086,96),saldo,HORIZONTAL_ALIGNMENT_LEFT,145,tam,MARFIL)
	if _tiempo > 0.:
		var color := ORO if _cambio < 0 else MENTA
		draw_string(TITULO,Vector2(1168,39+7*_tiempo),"%+d" % _cambio,HORIZONTAL_ALIGNMENT_RIGHT,62,26,Color(color,minf(1.,_tiempo*3.)))
	# La franja inferior conserva la misma posición antes y después de comprar.
	draw_rect(Rect2(0,672,1600,228),Color("0c1724"))
	draw_rect(Rect2(0,672,1600,3),Color("49505a"))
	_proteccion()
	_parte()
	var texto := "RECLUTA PARA INICIAR LA DEFENSA"
	var tono := ORO
	match _fase:
		"en_curso":
			texto = "DEFENSA EN CURSO"
			if _duracion and _segundos >= _duracion and _zona < 3: texto = "ÚLTIMOS CAMINANTES"
			tono = MENTA
			if _tramos.has(0):
				texto = "BRECHA EN LA BARRICADA"
				tono = ROJO
		"pausa": texto = "EN PAUSA"
		"despejado":
			texto = "OLEADA DESPEJADA"
			tono = MENTA
		"derrota":
			texto = "DEFENSA PERDIDA"
			tono = ROJO
	if _fase == "en_curso" and _repeticion != "":
		texto = "REPETICIÓN  /  " + str({"base":"SIN COMPRA EXTRA","refuerzo":"DOS VOLUNTARIOS","carabina":"CARABINA"}[_repeticion])
		if _espera > 0: texto += " EN %d s" % _espera
	if _duracion and (_ofrece_arma or _ofrece_refuerzo) and not _tramos.has(0):
		tono = ORO
		texto = "PULSA UNA CARTA PARA COMPRAR"
		if not _ofrece_arma: texto = "PUEDES RECLUTAR OTRO VOLUNTARIO"
		if not _ofrece_refuerzo: texto = "PUEDES REPARAR LA BARRICADA" if _expedicion else "PUEDES COMPRAR LA CARABINA"
		if _fase == "pausa": texto = "PAUSA  ·  " + texto
		if _ofrece_arma and (not _expedicion or not _puntos): _flecha(483,ORO)
		if _ofrece_refuerzo and (not _expedicion or not _puntos): _flecha(1117,Color("89ceee"))
	if not _duelo.is_empty():
		if _fase == "despejado": texto = _duelo.jefe.nombre.to_upper()+" HA CAÍDO"
		if _fase == "en_curso" and (_duelo.jefe.vida == 0 or _tramos.has(0) or not (_ofrece_arma or _ofrece_refuerzo)):
			texto = "DUELO  /  "+_duelo.jefe.nombre.to_upper() if not _tramos.has(0) else "BRECHA %02d  /  PELOTÓN EXPUESTO" % (_tramos.find(0) + 1)
			tono = ORO
			if _duelo.jefe.vida == 0:
				texto = "¡CUIDADO CON EL ÚLTIMO GOLPE!"
				tono = ROJO
	if _expedicion:
		if _fase=="preparacion":
			texto = "RECLUTA AL VOLUNTARIO   ·   INTRO" if not _rango else "RECLUTA PARA EMPEZAR   ·   VETERANÍA %d" % _rango
			if _taller: texto = "RECLUTA  ·  VETERANÍA %d  ·  TALLER −5 %% XP" % _rango
		elif not _prevision.is_empty():
			var aviso := "LÍDER  ·  TRAMO %02d" % (_prevision.tramo + 1)
			if _prevision.vivos == 0:
				texto = aviso + "  ·  RIESGO LETAL  ·  REFUERZA [C]"
				tono = ROJO
			elif _prevision.caidos > 0:
				var pv: int = _tramos[_prevision.tramo]
				var opcion := "MEJORA [H]" if _puntos > 0 else "EQUIPO [C]"
				if pv > 0 and pv < _maximo: opcion = "DEFENSAS [B]"
				texto = aviso + "  ·  POSIBLES BAJAS  ·  " + opcion
				tono = ORO
			else:
				texto = aviso + "  ·  BUEN PRONÓSTICO"
				tono = MENTA
		elif _fase=="en_curso" and _duelo.is_empty() and _tramos.has(0):
			texto="BRECHA   ·   REFUERZA AL PELOTÓN [H]" if _puntos else "BRECHA   ·   EL PELOTÓN ESTÁ EXPUESTO"
			tono=ROJO
		elif _evolucion and _duelo.is_empty() and _fase in ["pausa","en_curso"]:
			texto = "CENTINELA DISPONIBLE  ·  HABILIDADES  [H]"
			tono = ORO
		elif not _guia.is_empty() and _fase=="en_curso" and (_puntos>0 or not (_ofrece_arma or _ofrece_refuerzo)):
			texto=_guia
			tono=ORO if _puntos>0 else MENTA
		elif _puntos>0 and _duelo.is_empty():
			texto = "NIVEL %d  ·  HABILIDADES [H]  ·  %d PUNTO%s" % [_nivel,_puntos,"S" if _puntos>1 else ""]
			tono = ORO
		elif _proxima>0 and _fase=="en_curso" and _duelo.is_empty() and not (_ofrece_refuerzo or _ofrece_arma) and not _tramos.has(0):
			texto = "DAÑO ÚTIL = XP   ·   2 PUNTOS POR NIVEL"
	var ancho := MONO.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	var extremo := 291 if _duracion and (_ofrece_arma or _ofrece_refuerzo) else 343
	for lado in [-1,1]:
		if ancho * .5 + 32. >= extremo: break
		var borde: float = 800.+lado*(ancho*.5+22.)
		draw_line(Vector2(borde,699),Vector2(800+lado*extremo,699),Color(tono,.55),2)
		draw_rect(Rect2(borde-3,696,6,6),tono)
	draw_string(MONO,Vector2(0,706),texto,HORIZONTAL_ALIGNMENT_CENTER,1600,21,tono)

func _flecha(x: int, color: Color) -> void:
	draw_rect(Rect2(x-16,680,32,38),Color("0c1724"))
	draw_rect(Rect2(x-4,685,8,15),color)
	draw_colored_polygon(PackedVector2Array([Vector2(x-13,698),Vector2(x+13,698),Vector2(x,712)]),color)

func _proteccion() -> void:
	var n_tr := maxi(1, _tramos.size())
	var suma := 0
	for pv in _tramos: suma += pv
	draw_string(MONO,Vector2(48,747),"BARRICADA",HORIZONTAL_ALIGNMENT_LEFT,-1,22,ORO)
	draw_string(TITULO,Vector2(244,750),"%d / %d" % [suma,_maximo*n_tr],HORIZONTAL_ALIGNMENT_RIGHT,154,40,MARFIL)
	if n_tr <= 3:
		for i in n_tr:
			var x := 48+i*120
			var pv: int = _tramos[i]
			var salud := float(pv)/_maximo
			var tono := MENTA if salud>.6 else ORO if salud>.3 else ROJO
			UiEra.panel(self, Rect2(x, 769, 110, 102), _era_nivel, UiEra.SECUNDARIA if pv else UiEra.PELIGRO, 8.0)
			draw_rect(Rect2(x + 5, 773, 100, 4), tono)
			draw_string(MONO,Vector2(x,805),"0%d" % (i+1),HORIZONTAL_ALIGNMENT_CENTER,110,21,Color("c4d2df"))
			draw_string(TITULO,Vector2(x,850),str(pv) if pv else "Brecha",HORIZONTAL_ALIGNMENT_CENTER,110,44 if pv else 33,tono)
	else:
		var cols := 4 if n_tr != 6 else 3
		var filas := ceili(float(n_tr) / float(cols))
		var cw := floori(356.0 / float(cols)) - 6
		var ch := 102 if filas == 1 else 48
		for i in n_tr:
			var cx := 48 + (i % cols) * (cw + 6)
			var cy := 769 + floori(float(i) / float(cols)) * (ch + 6)
			var pv: int = _tramos[i]
			var salud := float(pv) / float(maxi(1, _maximo))
			var tono := MENTA if salud > .6 else ORO if salud > .3 else ROJO
			UiEra.panel(self, Rect2(cx, cy, cw, ch), _era_nivel, UiEra.SECUNDARIA if pv else UiEra.PELIGRO, 7.0)
			draw_rect(Rect2(cx + 4, cy + 3, cw - 8, 3), tono)
			if filas == 1:
				draw_string(MONO, Vector2(cx, cy + 32), "%02d" % (i + 1), HORIZONTAL_ALIGNMENT_CENTER, cw, 18, Color("c4d2df"))
				draw_string(TITULO, Vector2(cx, cy + 78), str(pv) if pv else "!", HORIZONTAL_ALIGNMENT_CENTER, cw, 36, tono)
			else:
				draw_string(MONO, Vector2(cx + 6, cy + 31), "%02d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, 32, 15, Color("c4d2df"))
				draw_string(TITULO, Vector2(cx + 34, cy + 35), str(pv) if pv else "!", HORIZONTAL_ALIGNMENT_RIGHT, cw - 40, 28, tono)

func _parte() -> void:
	if _ofrece_rifle: return
	if _duracion and _fase in ["preparacion","derrota","despejado"]:
		var inicio := _fase == "preparacion"
		var perdido := _fase == "derrota"
		var tono := ORO if inicio else ROJO if perdido else MENTA
		var titulo := "Resiste %d s" % _duracion if inicio else "Brecha %02d" % (_ultimo+1) if perdido else "Puesto a salvo"
		var detalle := "%d caminantes" % _total if inicio else "%d de %d eliminados" % [_bajas,_total]
		var consejo := "El pelotón dispara solo" if inicio else "Refuerza antes la línea" if perdido else _situacion
		if _aserradero and inicio: detalle += " + minijefe"
		if not _duelo.is_empty():
			detalle = _duelo.jefe.nombre+" derrotado" if not perdido else _duelo.ataque
			if perdido: consejo = "Refuerza antes del duelo"
		var tam_c := 24
		while tam_c > 16 and TEXTO.get_string_size(consejo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_c).x > 360.0:
			tam_c -= 1
		draw_string(MONO,Vector2(1200,738),"OBJETIVO" if inicio else "RESULTADO",HORIZONTAL_ALIGNMENT_LEFT,-1,21,tono)
		draw_string(TITULO,Vector2(1199,785),titulo,HORIZONTAL_ALIGNMENT_LEFT,360,50,MARFIL)
		draw_string(TEXTO,Vector2(1200,826),detalle,HORIZONTAL_ALIGNMENT_LEFT,360,28,tono)
		draw_string(TEXTO,Vector2(1200,862),consejo,HORIZONTAL_ALIGNMENT_LEFT,360,tam_c,MARFIL)
		return
	var n_car := Region.carriles(_zona)
	var car_lbl := "CARRIL  01" if n_car == 1 else "CARRILES  0%d" % n_car
	draw_string(MONO,Vector2(1200,738),car_lbl + "  /  " + _modo.to_upper() if _fase in ["derrota","despejado"] else car_lbl,HORIZONTAL_ALIGNMENT_LEFT,-1,21,ORO)
	if _fase not in ["derrota","despejado"]:
		draw_string(TITULO,Vector2(1199,785),_modo,HORIZONTAL_ALIGNMENT_LEFT,-1,53,MARFIL)
	if _fase == "preparacion": return
	if _fase in ["derrota","despejado"]:
		var motivo := "Golpe final · brecha %02d" % (_ultimo+1) if _fase == "derrota" else "Puesto defendido"
		draw_string(TEXTO,Vector2(1200,780),motivo,HORIZONTAL_ALIGNMENT_LEFT,360,26,ROJO if _fase == "derrota" else MENTA)
		return
	var texto := "%d en contacto" % _contactos if _contactos else "En pausa" if _fase == "pausa" else "En marcha"
	if _expedicion and _fase=="en_curso" and not _contactos and not _zona:
		texto="Brecha abierta" if _tramos.has(0) else "A cubierto"
	if not _duelo.is_empty():
		var lid_z: Dictionary = Region.lider_de_zona(_zona)
		var tot_atq: int = lid_z.ataques.size()
		texto = "Ataque %d de %d" % [_duelo.indice+1, tot_atq] if _duelo.indice >= 0 else "Entrada del líder"
		if bool(lid_z.get("es_regional", _zona == 2)) and _duelo.indice >= 0:
			var fases_l: Array = lid_z.get("fases", Region.FASES)
			var etapa := int(_duelo.get("etapa", clampi(3 * int(_duelo.indice) / tot_atq, 0, 2)))
			texto = "Fase %d de %d   ·   %s" % [etapa + 1, fases_l.size(), str(fases_l[etapa])]
	var tam_s := 24
	while tam_s > 16 and TEXTO.get_string_size(_situacion, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_s).x > 360.0:
		tam_s -= 1
	draw_string(TEXTO,Vector2(1200,826),texto,HORIZONTAL_ALIGNMENT_LEFT,360,28,ROJO if _contactos or _tramos.has(0) else MENTA)
	draw_string(TEXTO,Vector2(1200,862),_situacion,HORIZONTAL_ALIGNMENT_LEFT,360,tam_s,MARFIL)
