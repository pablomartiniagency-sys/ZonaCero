extends SceneTree
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const SEMILLAS := [19026,20261,7741]

func _init() -> void:
	_ejecutar()

func _casos() -> Array:
	var casos := []
	for semilla in SEMILLAS:
		for perfil in ["testigo","peloton","apoyo","torreta","mixto"]:
			casos.append([semilla,perfil,1,"alta",true])
	for semilla in SEMILLAS:
		for demora in [1,6,12]:
			for punteria in ["alta","media","baja"]:
				for dinamica in [false,true]:
					if demora==1 and punteria=="alta" and dinamica: continue
					casos.append([semilla,"mixto",demora,punteria,dinamica])
	return casos

func _ejecutar() -> void:
	var filas := []
	for caso in _casos():
		var semilla:int=caso[0]
		var perfil:String=caso[1]
		var c := Campo.new()
		c.iniciar(semilla)
		var reservas := Reservas.new()
		reservas.iniciar(c)
		c.dinamica=caso[4]
		var bot := Ordenes.new(semilla)
		var gasto := 0
		var ms := PackedFloat64Array()
		var muertos := {}
		var inicio_jefe := -1
		var pico := 0
		while not c.fin and c.paso<10800:
			# Cada compra se valora a su precio anterior, incluso si hay premio en el mismo paso.
			var tropas := c.reclutas
			var nivel := c.nivel
			var precio := c.precio
			var mejora := c.precio_torreta
			bot.actuar(c,perfil,caso[2],caso[3])
			if c.reclutas>tropas: gasto+=precio
			if c.nivel>nivel: gasto+=mejora
			var reloj := Time.get_ticks_usec()
			c.avanzar()
			ms.append((Time.get_ticks_usec()-reloj)*.001)
			pico=maxi(pico,c.salidos-c.bajas)
			if c.jefe_activo and inicio_jefe<0: inicio_jefe=c.paso
			for baja in c.bajas_paso:
				if muertos.has(baja.id): return _error("Baja repetida")
				muertos[baja.id]=true
		if not c.fin or c.bajas!=muertos.size() or c.bajas<c.total_apoyo(): return _error("Cierre o atribución incorrectos")
		if c.victoria != (c.aliados>0 and muertos.has(c.JEFE) and c.bajas==c.TOTAL): return _error("Victoria incoherente")
		if c.adelantos>3 or (not c.dinamica and c.adelantos>0) or c.bonus!=c.adelantos*c.ORO_ADELANTO: return _error("Adelanto inválido")
		if c.oro<0 or c.oro+gasto!=36+c.bonus+mini(c.bajas,c.JEFE)+30*int(muertos.has(c.JEFE)): return _error("Caja descuadrada")
		if not reservas.resolver(c): return _error("Defensa sin resolver")
		var saldo := c.oro
		var premio := [c.herramientas,c.meritos]
		for j in 60: c.avanzar()
		if c.reclutar() or c.mejorar() or c.adelantar() or reservas.resolver(c) or saldo!=c.oro or premio!=[c.herramientas,c.meritos]: return _error("Cambio tras el cierre")
		ms.sort()
		var f := {"perfil":perfil,"semilla":semilla,"victoria":c.victoria,"segundos":ms.size()/60.,
			"demora":caso[2],"punteria":caso[3],"dinamica":c.dinamica,"bonus":c.bonus,"adelantos":c.adelantos,
			"pico":pico,"bajas":c.bajas,"armas":c.propias,"peloton":c.bajas-c.total_apoyo(),
			"reclutas":c.reclutas,"vivos":c.aliados,"brechas":c.brechas,"nivel":c.nivel,"oro":saldo,
			"gasto":gasto,"herramientas":c.herramientas,"meritos":c.meritos,"jefe":inicio_jefe,
			"p95":ms[ceili(.95*ms.size())-1]}
		filas.append(f)
		print(caso," ",c.victoria," ",c.bajas," ",c.propias," ",f.segundos," s · jefe ",inicio_jefe," · p95 ",f.p95)
	if filas.size()!=66: return _error("Muestra incompleta")
	var args := OS.get_cmdline_user_args()
	if args.size()>0:
		var archivo := FileAccess.open(args[0],FileAccess.WRITE)
		if not archivo: return _error("No se pudo guardar la medición")
		archivo.store_string(JSON.stringify(filas))
		archivo.close()
	quit()

func _error(texto:String) -> void:
	push_error(texto)
	quit(1)
