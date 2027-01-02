extends "res://../pruebas/c20_pinar.gd"
## Comprueba el controlador real sin cargar perfiles ni modificar compras guardadas.
var errores := 0

func _exigir(ok: bool, mensaje: String) -> void:
	if not ok:
		push_error(mensaje)
		errores+=1

func _clic(p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=root.get_final_transform()*p
	e.pressed=true
	_orden(e)
	e.pressed=false
	_orden(e)

func _ejecutar() -> void:
	arte=convoy
	if not arte.cargar(): return quit(1)
	s=campo
	a=campo
	_montar()
	_reiniciar()
	_accion("jugar")
	for modo in ["jugar","pausa"]:
		if modo!=estado: _accion("pausa")
		for boton in [hud.FICHAS,hud.HABILIDADES,hud.DEFENSA]:
			_clic(boton.get_center())
			_exigir(estado in hud.PANELES and not dedo,"Panel sin pausa")
			_clic(hud.CERRAR.get_center())
			_exigir(estado==modo,"El cierre no restauró el estado")
	_clic(hud._tarjeta(1).get_center())
	_exigir(campo.oro==36 and campo.reclutas==1,"Compra sin saldo")
	_clic(hud._tarjeta(0).get_center())
	_exigir(campo.oro==5 and campo.clases[1]==0 and gasto_ronda==31,"Reclutamiento en pausa")
	_clic(hud.PAUSA.get_center())
	_clic(hud.VELOCIDAD.get_center())
	_exigir(Engine.physics_ticks_per_second==120 and hud.velocidad==2,"Velocidad doble")
	_clic(hud.VELOCIDAD.get_center())
	_exigir(Engine.physics_ticks_per_second==60 and hud.velocidad==1,"Velocidad normal")
	for boton in [hud.GRANADA,hud.PLANTAR]:
		_clic(boton.get_center())
		_clic(Vector2(960,410))
	_exigir(campo.usos==[0,1,1] and not pulsado and hud.arma_activa=="","Apoyo manual")
	_exigir(vivos.multimesh.instance_count==501 and restos.multimesh.instance_count==501 and vivos.multimesh.visible_instance_count==180,"Reserva del puerto y límite de El Pinar")
	campo.oro=185
	_clic(hud.DEFENSA.get_center())
	_clic(hud.COMPRA.get_center())
	_clic(hud.COMPRA.get_center())
	_clic(Vector2(312,400))
	_clic(Vector2(312,400))
	_exigir(campo.escuderos==1 and campo.vida_escudero[5]==120 and campo.oro==65 and gasto_ronda==151,"Compra duplicada")
	_clic(hud.CERRAR.get_center())
	_exigir(estado=="jugar" and not dedo,"Salir de defensa")
	estado="campamento"
	var saldo := Vector3i(campo.oro,reservas.herramientas,reservas.meritos)
	_clic(Campamento.ENSAYO.get_center()*Campamento.ESCALA_HUD)
	_exigir(escudos==1 and campo.precio_defensa==65,"Cambió la expedición actual")
	_exigir(saldo==Vector3i(campo.oro,reservas.herramientas,reservas.meritos),"El ensayo gastó recursos")
	for i in Campamento.ESCUDOS.size()-1: _accion("escudos")
	_exigir(escudos==0,"Restaurar referencia de escudos")
	_clic(campamento._tab(1).get_center()*Campamento.ESCALA_HUD)
	_exigir(campamento.pestana==1,"Abrir Convoy")
	for i in 4:
		var p := campamento._ficha(i).get_center()*Campamento.ESCALA_HUD
		_exigir(campamento.hit(p,estado,campo)==campamento.CONVOY[i],"Pieza de convoy")
	_clic(campamento._tab(2).get_center()*Campamento.ESCALA_HUD)
	_exigir(campamento.pestana==2,"Abrir Pelotón")
	_exigir(campamento.hit(campamento._ficha(0).get_center()*Campamento.ESCALA_HUD,estado,campo)=="","Compra sobre pelotón")
	_clic(campamento._tab(3).get_center()*Campamento.ESCALA_HUD)
	_exigir(campamento.pestana==3,"Abrir Progreso")
	for i in Campamento.PROGRESO.size():
		var p := campamento._ficha(i).get_center()*Campamento.ESCALA_HUD
		_exigir(campamento.hit(p,estado,campo)==campamento.PROGRESO[i],"Rama de progreso")
		_clic(p)
	_exigir(saldo==Vector3i(campo.oro,reservas.herramientas,reservas.meritos),"Compra sin desbloquear")
	_clic(campamento._tab(4).get_center()*Campamento.ESCALA_HUD)
	_exigir(campamento.pestana==4 and campamento.hit(campamento._ficha(0).get_center()*Campamento.ESCALA_HUD,estado,campo)=="","El atlas no gasta recursos")
	_exigir(hud.contratos!=null and hud.lideres!=null,"Retratos y contratos")
	print("C20.10 · Controlador · ",errores," fallos")
	quit(int(errores>0))
