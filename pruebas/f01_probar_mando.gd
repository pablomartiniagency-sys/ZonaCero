extends SceneTree
## Ensayos aislados del apoyo de campaña. Sin archivos de jugador.
const Mando := preload("res://../pruebas/f01_mando_v2.gd")
const Partida := preload("res://simulacion/partida.gd")
const Catalogo := preload("res://datos/catalogo.gd")
const Jugador := preload("res://pruebas/jugador07.gd")
var fallos := 0

func _init() -> void:
	_compras()
	_fuego()
	for estilo in ["pasivo", "ocasional", "activo", "especialista"]:
		_el_pinar(estilo)
	print("F01 mando · %d fallos" % fallos)
	quit(1 if fallos else 0)

func _comprobar(bien: bool, mensaje: String) -> void:
	if bien: return
	fallos += 1
	push_error(mensaje)

func _partida() -> Partida:
	var p := Partida.new(Catalogo.cargar("expedicion_pinar"), 19026)
	p.campana_extendida = true
	p.aplicar_bonos_inicio_ronda()
	_comprobar(p.reclutar(), "Falta el Voluntario inicial.")
	return p

func _compras() -> void:
	var p := _partida()
	var m := Mando.new()
	for region in 4:
		p.zona = region * 3
		m.iniciar_zona(p, "especialista")
		p._saldo = 0
		_comprobar(m.comprar(p) == 0, "Compra sin fondos.")
		p._saldo = Mando.COSTES[region] + Mando.LOTE[region]
		_comprobar(m.comprar(p) == (0 if region == 0 else 2) and p._saldo == 0, "Pago o cantidad incorrectos.")
		p._saldo = 10000
		m.iniciar_zona(p, "especialista")
		_comprobar(m.comprar(p) == 0 and p._saldo == 10000, "Doble cobro en la misma zona.")
		_comprobar(m.resumen().nivel_torreta == region+1, "Nivel de torreta incorrecto.")
		_comprobar(m._minas == m._granadas and m._minas == mini(2, region+1), "Cantidad de suministros incorrecta.")
	_comprobar(p.maestria.componentes_gastados() == 0 and p.maestria.meritos_gastados() == 0, "Gastó recursos permanentes.")

func _fuego() -> void:
	var p := _partida()
	var m := Mando.new()
	p.zona = 11
	p._perimetro = Partida.Perimetro.new(19026)
	m.iniciar_zona(p, "activo")
	var inicial := p._saldo
	for i in 12:
		p._enemigos.append({"id":i+1, "vida":5, "vida_max":5, "tramo":0, "distancia":620, "origen":1100,
			"golpe":-1, "objetivo":""})
	# Ráfaga sostenida. Comprobar bloqueo y que repetir la orden sea inocuo.
	for paso in range(120,240):
		p._paso = paso
		m.intervenir(p)
		m.intervenir(p)
	_comprobar(m._bloqueada and m.resumen().sobrecalentamientos == 1, "No se activó la protección por calor.")
	_comprobar(p._bajas == m.resumen().disparos_torreta and p._bajas < 12, "Disparos duplicados.")
	# Se colocan ambas cargas en el mismo lugar. Solo una puede reclamar cada baja.
	for paso in range(240,500):
		p._paso = paso
		m.intervenir(p)
	var r := m.resumen()
	_comprobar(not m._bloqueada and m._calor == 0, "La torreta no se enfrió.")
	_comprobar(r.granadas == 1 and r.minas == 1 and r.bajas_granadas > 0, "No se usaron las cargas.")
	_comprobar(r.bajas_mando == 12 and p._bajas == 12 and p._enemigos.is_empty(), "Bajas duplicadas o pendientes.")
	_comprobar(p._saldo == inicial + 12 and p._dano_util == 60 and r.dano_mando == 60, "Premio o XP incorrectos.")
	_comprobar(p._perimetro.bajas == 0 and p._perimetro.bajas_apoyo == 0, "Se alteró el perímetro.")
	_comprobar(p._detalle.size() == 1 and p._defensores.size() == 1 and p._defensores[0].dano == 0, "Estadísticas del pelotón alteradas.")

func _el_pinar(estilo: String) -> void:
	var p := _partida()
	var m := Mando.new()
	m.iniciar_zona(p, estilo)
	var al_duelo := {}
	while p.en_marcha() and p.paso_actual() < 18000:
		if p.paso_actual() % 60 == 0:
			_comprobar(m.comprar(p) == 0, "No corresponde comprar en El Pinar.")
			Jugador.decidir(p, false)
		if p._duelo and al_duelo.is_empty(): al_duelo = m.resumen()
		m.intervenir(p)
		p.avanzar()
		p.extraer_eventos()
	var r := m.resumen()
	print(estilo, " El Pinar · ", r)
	_comprobar(p.terminada() and p._parte.sellado and p._parte.vivos > 0 and p._parte.lider == 0, "Victoria inválida.")
	_comprobar(al_duelo == r, "Intervención en duelo.")
	_comprobar((r.disparos_torreta > 0) == (estilo != "pasivo"), "Activación incorrecta de la torreta.")
	var bajas: int = r.bajas_mando
	var dano: int = r.dano_mando
	for fila in p._detalle:
		bajas += fila.horda.bajas
		dano += fila.horda.dano + fila.lider.dano
	_comprobar(bajas == p._bajas and dano == p._dano_util, "Descuadre del daño o las bajas en El Pinar.")
