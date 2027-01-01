extends "res://../pruebas/c209_video.gd"
## Repeticiones de C20.10 con los mismos cortes para las capturas y el vídeo.
## Solo cuentas en memoria. Una salida nueva en cada película.

func _mostrar(nombre:String, pasos:int) -> void:
	_presentar()
	await _vista(nombre)
	await _pausa_video(pasos)

func _mapa(z:int) -> void:
	_accion("tab4")
	await _mostrar("ruta%d"%z,230)

func _ruta(_progreso:bool) -> void:
	var convoy_video := opciones.has("--convoy")
	var veteranos := opciones.has("--veteranos")
	var valle := not convoy_video and not veteranos
	campamento.atlas.preparar()
	_reiniciar()
	for z in range(1,6):
		if z>1: _accion("avanzar")
		if campo.zona!=z: return quit(1)
		piloto=Laboratorio.Piloto.new(semilla,"mixta","experto","siempre","convoy")
		if z==5 and valle: await _mostrar("mina",115)
		_accion("jugar")
		if convoy_video and z==1:
			await _tramo(60)
			_accion("clases")
			await _mostrar("contratos",192)
			_accion("pausa")
			await _tramo(425,true)
		if z==5 and valle:
			await _tramo(540)
			await _tramo(1070,true)
			await _tramo(2370)
			await _vista("valle")
			await _tramo(2890,true)
			await _tramo(3530)
			var avisos:=0
			while not campo.fin and campo.paso<10800:
				await _paso_video(true)
				if campo.aviso_carga==52:
					avisos+=1
					await _vista("acechador%d"%avisos)
		elif z==5:
			# Usar el oro de la ruta para cubrir más tramos sin cambiar el saldo inicial.
			await _tramo(1670)
			for j in 4:
				if campo.precio_defensa>0 and campo.oro>=campo.precio_defensa:
					_comprar_defensa()
					piloto.gasto=gasto_ronda
			await _tramo(1740)
			if convoy_video:
				_accion("habilidades")
				await _mostrar("habilidades",172)
				_accion("pausa")
			else:
				_accion("defensa")
				await _mostrar("tramos",175)
				_accion("pausa")
			await _tramo(2180,true)
			await _tramo(3290)
			while campo.precio_defensa>0 and campo.oro>=campo.precio_defensa:
				var gasto_defensa := campo.precio_defensa
				if not campo.mejorar_defensa(): break
				piloto.gasto+=gasto_defensa
			await _tramo(3510,true)
		elif convoy_video and z in [2,4] or veteranos and z==3:
			await _tramo(2240)
			await _tramo(2520,true)
		await _tramo(10800)
		if not campo.fin or not campo.victoria:
			push_error("No se completó Z%d en paso %d"%[z,campo.paso])
			return quit(1)
		await _cerrar(z==5 and valle)
		print("Saldo H/M ",reservas.herramientas,"/",reservas.meritos," | escuderos ",campo.escuderos)
		if z==5 and depositados!=301: return quit(1)
		if valle and z==5: await _mostrar("resultado",153)
		_accion("campamento")
		if not campamento.atlas.listo:
			while not campamento.atlas.listo: await process_frame
		if not campamento.atlas.completo(): return quit(1)
		if valle:
			if z==4: await _mapa(z)
			if z==5: await _mostrar("regreso",171)
			piloto.campamento(reservas)
		elif veteranos:
			if z in [1,3,4,5]:
				_accion("tab2")
				await _mostrar("grupo%d"%z,173)
			if z==3: await _mapa(z)
			if z==4:
				_accion("tab3")
				await _mostrar("ramas",160)
				_accion("aguante")
				if not reservas.aguante: return quit(1)
				await _mostrar("aguante",150)
				if reservas.meritos>=5:
					_accion("guardia")
					await _mostrar("guardia",143)
			if z==5:
				_accion("tab3")
				if not reservas.guardia: _accion("guardia")
				await _mostrar("escuela",150)
		else:
			_accion("tab1")
			await _mostrar("antes%d"%z,92)
			for pieza in ["motor","blindaje","arma","capacidad"]:
				if reservas.coste_convoy(pieza)>0 and reservas.coste_convoy(pieza)<=reservas.herramientas:
					_accion(pieza)
					await _mostrar(pieza,131)
			if z==5:
				await _mostrar("guardias",190)
				await _mapa(z)
	print("Cierre · chasis ",reservas.chasis," arma ",reservas.arma_reforzada," · aguante ",reservas.aguante," guardia ",reservas.guardia)
	quit(0)
