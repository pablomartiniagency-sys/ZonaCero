extends "res://../pruebas/c20_pinar.gd"
## Ensayo aislado de capacidad de la vista. Los recursos y cierres sintéticos
## sirven para llenar las 30 plazas, nunca para medir la economía.
var errores := 0

func _exigir(ok:bool,detalle:String) -> void:
	if not ok:
		push_error(detalle)
		errores+=1

func _capturar(nombre:String) -> void:
	if capturas_flujo.is_empty(): return
	_presentar()
	for ancho in [800,1280]:
		await _snap_flujo(nombre+"_"+str(ancho),Vector2i(ancho,ancho*9/16))

func _cerrar_prueba() -> void:
	campo.fin=true
	campo.victoria=true
	campo.bajas=campo.TOTAL
	campo.salidos=campo.TOTAL
	_registrar_cierre()
	estado="fin"

func _ejecutar() -> void:
	ensayo=true
	for op in opciones:
		if op.begins_with("--fotos="):
			capturas_flujo=op.trim_prefix("--fotos=")
			DirAccess.make_dir_recursive_absolute(capturas_flujo)
	_montar_convoy()
	if not arte.cargar(): return quit(1)
	arte.pivote_torre=bosque.PIVOTE
	hud.torretas=arte.torretas
	arte.era=0
	s=campo
	a=campo
	_montar()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_reiniciar()
	for z in range(1,6):
		_cerrar_prueba()
		_accion("campamento")
		_accion("tab5")
		_exigir(campamento.pestana==0,"Operaciones antes del muelle")
		_accion("avanzar")
	_exigir(campo.zona==6 and campo.LIMITE==20,"Escala de Puerto Viejo")
	campo.oro=5000
	for i in 12: _comprar_defensa()
	_exigir(campo.escuderos==10 and not campo.mejorar_defensa(),"Diez escuderos independientes")
	var pies:=PackedVector2Array()
	for d in 20:
		if d>0: _exigir(campo.reclutar(d%6),"Reclutamiento de la plaza %d"%d)
		campo.xp[d]=d%4
		var semilla_previa:=campo.azar.state
		peloton._preparar(campo)
		_exigir(peloton._orden.size()==d+1,"Puesto oculto o duplicado")
		for i in d:
			_exigir(pies[i]==peloton._pies[i],"Reclutar desplaza los puestos")
			_exigir(pies[i].distance_to(peloton._pies[d])>60.,"Puestos demasiado próximos")
		pies.append(peloton._pies[d])
		_exigir(campo.puestos[d]==pies[d],"Anclaje de combate")
		var boca:=peloton.origen(campo,d)
		_exigir(boca.x>pies[d].x and boca.y<pies[d].y,"Origen del disparo")
		_exigir(semilla_previa==campo.azar.state,"La presentación consume azar")
	_exigir(not campo.reclutar(0),"Límite de veinte reclutas")
	_exigir(not campamento._lider_abatido(campo),"Líder sin aparecer")
	_accion("jugar")
	await _capturar("formacion")
	campo.salidos=campo.TOTAL
	campo.vida[campo.JEFE]=0
	_exigir(campamento._lider_abatido(campo),"El líder puede caer antes que su escolta")
	_cerrar_prueba()
	_exigir(reservas.liberadas==6 and reservas.etapa_base==2,"Hito de Operaciones")
	await _capturar("resultado")
	_accion("campamento")
	var saldo:=Vector3i(campo.oro,reservas.herramientas,reservas.meritos)
	_accion("tab5")
	_exigir(campamento.pestana==5,"Parte de Operaciones")
	await _capturar("operaciones")
	var parte:=campamento.hit(campamento._ficha(2).get_center()*campamento.ESCALA_HUD,estado,campo)
	_exigir(parte=="bajas","Desglose desde Operaciones")
	_accion(parte)
	_exigir(estado=="bajas","Abrir el desglose de bajas")
	_accion("campamento")
	_accion("tab5")
	var tecla:=InputEventKey.new()
	tecla.keycode=KEY_B
	tecla.pressed=true
	_orden(tecla)
	_exigir(estado=="bajas","Atajo B desde Operaciones")
	_accion("campamento")
	_accion("tab2")
	_exigir(campamento.pagina==0,"Primera página")
	await _capturar("grupo1")
	var id:=campamento.hit(campamento.CAMBIO_FICHAS.get_center()*campamento.ESCALA_HUD,estado,campo)
	_exigir(id=="tab2","Acceso a la segunda página")
	_accion(id)
	_exigir(campamento.pagina==1,"Segunda página")
	await _capturar("grupo2")
	_accion("tab2")
	_exigir(campamento.pagina==0,"Volver al primer grupo")
	_exigir(saldo==Vector3i(campo.oro,reservas.herramientas,reservas.meritos),"El parte no compra mejoras")
	_exigir(campamento.FOGATA_MUELLE.size()==20 and campamento.SITIOS_MUELLE.size()==20,"Todos descansan")
	for d in 20: _exigir(campamento.FOGATA_MUELLE.count(d)==1,"Descanso duplicado")
	print("C20.11 · 20 soldados y 10 escuderos · Operaciones · ",errores," fallos")
	quit(int(errores>0))
