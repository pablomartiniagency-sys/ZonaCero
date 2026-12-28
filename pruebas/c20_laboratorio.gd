extends SceneTree
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")

func _init() -> void:
	_ejecutar()

func _ejecutar() -> void:
	var filas := []
	for semilla in [19026,20261,7741]:
		for perfil in ["testigo","peloton","apoyo","torreta","mixto"]:
			var c := Campo.new()
			c.iniciar(semilla)
			var bot := Ordenes.new()
			var gasto := 0
			var ms := PackedFloat64Array()
			var muertos := {}
			var inicio_jefe := -1
			var pico := 0
			while not c.fin and c.paso<10800:
				var antes := c.oro
				bot.actuar(c,perfil)
				gasto += antes-c.oro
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
			if c.oro<0 or c.oro+gasto!=36+mini(c.bajas,c.JEFE)+30*int(muertos.has(c.JEFE)): return _error("Caja descuadrada")
			var saldo := c.oro
			var premio := [c.herramientas,c.meritos]
			for j in 60: c.avanzar()
			if c.reclutar() or c.mejorar() or saldo!=c.oro or premio!=[c.herramientas,c.meritos]: return _error("Cambio tras el cierre")
			ms.sort()
			var f := {"perfil":perfil,"semilla":semilla,"victoria":c.victoria,"segundos":ms.size()/60.,
				"pico":pico,"bajas":c.bajas,"armas":c.propias,"peloton":c.bajas-c.total_apoyo(),
				"reclutas":c.reclutas,"vivos":c.aliados,"brechas":c.brechas,"nivel":c.nivel,"oro":saldo,
				"gasto":gasto,"herramientas":c.herramientas,"meritos":c.meritos,"jefe":inicio_jefe,
				"p95":ms[ceili(.95*ms.size())-1]}
			filas.append(f)
			print(semilla," ",perfil," ",c.victoria," ",c.bajas," ",c.propias," ",f.segundos," s · jefe ",inicio_jefe," · p95 ",f.p95)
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
