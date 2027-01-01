extends RefCounted
## Las demostraciones y las cuentas del laboratorio solo emiten órdenes legales.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const DESVIO := {"alta":0., "media":65., "baja":120.}
var foco := -1
var siguiente := 0
var _mira := RandomNumberGenerator.new()
var _error := Vector2.ZERO

func _init(semilla := 19026) -> void:
	_mira.seed = semilla

# C20.4 usa las mismas compras que los seis retratos. C20.3 conserva su
# secuencia histórica para que sus resultados sigan siendo reproducibles.
func expedicion(c: Campo, plantilla := [0,0,1,2,3,3,3,1,2,3]) -> void:
	if c.zona==1 and c.puede_adelantar: c.adelantar()
	if c.paso%60==0:
		if c.reclutas>=2 and c.nivel==1: c.mejorar()
		elif c.reclutas>=4 and c.nivel==2: c.mejorar()
		elif c.reclutas<c.LIMITE: c.reclutar(plantilla[c.reclutas] if c.reclutas<plantilla.size() else 0)
	actuar(c,"apoyo")

func actuar(c: Campo, perfil: String, demora := 1, punteria := "alta") -> void:
	var t := c.paso
	# El primer intento de compra es en preparación, antes de arrancar el reloj.
	if perfil == "mixto" and c.dinamica and c.puede_adelantar:
		c.adelantar()
	if t % (60 * demora) == 0:
		match perfil:
			"peloton": c.reclutar()
			"torreta":
				if c.nivel < c.NIVEL_MAX: c.mejorar()
				else: c.reclutar()
			"mixto":
				if c.reclutas >= 2 and c.nivel == 1: c.mejorar()
				elif c.reclutas >= 4 and c.nivel == 2: c.mejorar()
				else: c.reclutar()
	if perfil not in ["torreta","mixto","apoyo"]: return
	# Mismo error base a igual semilla y paso aunque cambien el foco o las bajas.
	# El desvío solo afecta a la mira de la torreta, nunca al azar de la horda.
	if t % 25 == 0:
		_error = Vector2.from_angle(_mira.randf() * TAU) * _mira.randf() * DESVIO[punteria]
	if foco<0 or c.vida[foco]<=0 or t>=siguiente:
		foco = -1
		siguiente = t+25
		var mejor := INF
		for i in c.salidos:
			if c.vida[i]<=0 or c.pos[i].x>1730: continue
			var coste := c.pos[i].x + c.objetivo.distance_to(c.pos[i])*.28
			if coste<mejor:
				mejor=coste
				foco=i
	c.gatillo=false
	if foco<0: return
	var p := c.pos[foco]
	var meta := p - Vector2(0,29) + _error
	c.objetivo=c.objetivo.move_toward(meta,19.)
	c.gatillo=c.objetivo.distance_to(meta)<31 and (c.jefe_activo or (t%245<105 and p.x<1460))
	if perfil=="torreta": return
	if t >= c.siguiente_m and t%90==0:
		c.plantar(Vector2(clampf(p.x-390,725,1140),p.y))
	if t >= c.siguiente_g and t%24==0 and p.x < 1310:
		var cerca := 0
		for i in c.salidos:
			if c.vida[i]>0 and c.pos[i].distance_to(p)<150: cerca+=1
		if cerca>=4 or c.jefe_activo: c.lanzar(p+Vector2(-45,0))
