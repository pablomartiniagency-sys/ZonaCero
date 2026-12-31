extends SceneTree
## Ensayos de precio, blindaje y especialización. Sin perfil ni persistencia.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

func _initialize() -> void:
	var c := Campo.new()
	for precio in [45,55,65]:
		for pv in [300,350,400]:
			for freno in [25,30,35]:
				if not _caso(c,precio,pv,freno):
					push_error("C206 fallo en %d oro, %d PV, %d de frenado"%[precio,pv,freno])
					return quit(1)
	print("C206 OK · 27 combinaciones, 2 zonas, reinicio aislado y control de saldo")
	quit(0)

func _caso(c: Campo, precio: int, pv: int, freno: int) -> bool:
	c.iniciar(19026)
	if not c.ensayar_escuderos(precio,pv,freno): return false
	if c.ensayar_escuderos(-1,pv,freno) or c.ensayar_escuderos(precio,0,freno): return false
	if c.ensayar_escuderos(precio,pv,100): return false
	if c.oro!=36 or c.herramientas or c.meritos: return false
	c.oro=55+precio-1
	if not c.mejorar_defensa() or not c.mejorar_defensa(): return false
	if c.precio_defensa!=precio or c.mejorar_defensa(10) or c.oro!=precio-1: return false
	c.oro+=1
	if not c.mejorar_defensa(10) or c.oro!=0 or c.muro[10]!=pv+120: return false
	if c.ensayar_escuderos(45,300): return false
	c._golpear_tramo(10,pv+10)
	if c.vida_escudero[10]!=110: return false
	c.salidos=1
	c.vida[0]=100
	c.pos[0]=c.estacas[10]+Vector2(70,0)
	c.ultimo[0]=0
	c._fuego()
	if c.vida[0]!=88 or c.lento_hasta[0]!=90: return false
	if not is_equal_approx(c._escala_paso(0)*60.,1.-freno*.01): return false
	c.paso=91
	if not is_equal_approx(c._escala_paso(0)*60.,1.): return false
	# Cierre sintético para comprobar únicamente la transferencia.
	c.fin=true
	c.victoria=true
	if not c.piedralba(19027) or c.ensayar_escuderos(45,300): return false
	if c.escuderos!=1 or c.muro[10]!=pv+120 or c.precio_defensa!=precio: return false
	c.iniciar(19026)
	c.oro=120
	for i in 3:
		if not c.mejorar_defensa(): return false
	c.lento_hasta[0]=90
	return c.oro==0 and c.muro[10]==420 and is_equal_approx(c._escala_paso(0)*60.,.75)
