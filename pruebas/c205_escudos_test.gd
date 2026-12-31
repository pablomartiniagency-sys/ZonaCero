extends SceneTree
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")

func _initialize() -> void:
	var c := Campo.new()
	c.iniciar(19026)
	if not c.mejorar_defensa() or c.mejorar_defensa() or c.oro!=16: return quit(1)
	c.oro=750
	c.bonificar_muro(10)
	if not c.mejorar_defensa() or c.maximo_muro(5)!=280: return quit(1)
	if c.mejorar_defensa(4) or not c.mejorar_defensa(5) or c.mejorar_defensa(5): return quit(1)
	c.salidos=1
	c.vida[0]=100
	c.pos[0]=c.estacas[5]+Vector2(70,0)
	c.ultimo[0]=0
	c._fuego()
	if c.vida[0]!=88 or not is_equal_approx(c._escala_paso(0),.75/60.): return quit(1)
	c.paso=53
	c.ultimo[0]=53
	c._fuego()
	if c.vida[0]!=88: return quit(1)
	c.paso=54
	c._fuego()
	if c.vida[0]!=76 or c.lento_hasta[0]!=144: return quit(1)
	c.paso=145
	if not is_equal_approx(c._escala_paso(0),1./60.): return quit(1)
	for i in 9:
		if not c.mejorar_defensa(): return quit(1)
	if c.mejorar_defensa() or c.oro!=65 or c.escuderos!=10: return quit(1)
	c._golpear_tramo(5,300)
	if c.vida_escudero[5]!=120 or c.muro[5]!=120: return quit(1)
	c._golpear_tramo(5,120)
	c._golpear_tramo(5,120)
	if c.brechas!=1 or c.escuderos!=9 or c.muro[5]!=0: return quit(1)
	if not c.mejorar_defensa(5) or c.oro!=0: return quit(1)
	c.iniciar(19026)
	if c.nivel_defensa!=1 or c.escuderos or c.oro!=36: return quit(1)
	print("C205 OK · precios, escudo, vida, cadencia, frenado, brecha, relevo y reinicio")
	quit(0)
