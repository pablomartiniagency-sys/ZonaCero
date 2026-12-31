extends SceneTree
## Ensayo de dos zonas, precios manuales y cuentas en memoria.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")

func _initialize() -> void:
	print("Ruta, semilla, zona, compras de defensa, victoria, bajas, brechas, oro, bajas de escuderos y escuderos vivos")
	for ruta in [0,1,2,3,4]:
		var objetivo := mini(ruta,3)
		for semilla in [19026,20035,21044]:
			var c := Campo.new()
			var r := Reservas.new()
			c.iniciar(semilla)
			var compras := 0
			for zona in [1,2]:
				if not r.iniciar(c): return quit(1)
				var piloto := Ordenes.new(semilla)
				while not c.fin and c.paso<10800:
					var listo := c.reclutas>=4 and c.nivel>=2 if ruta==4 else c.reclutas>=2
					if compras<objetivo and listo:
						if c.puede_adelantar and zona==1: c.adelantar()
						if c.paso%60==0 and c.mejorar_defensa(): compras+=1
						piloto.actuar(c,"apoyo")
					else:
						piloto.expedicion(c)
					c.avanzar()
				if not r.resolver(c): return quit(1)
				print([ruta,semilla,zona,compras,c.victoria,c.bajas,c.brechas,c.oro,c.bajas_escuderos,c.escuderos])
				if not c.victoria: break
				if zona==1:
					r.comprar()
					r.adquirir("ejercito")
					r.adquirir("aserradero")
					if not c.piedralba(semilla+1): return quit(1)
					if c.escuderos>0 and c.nivel_defensa!=3: return quit(1)
	quit(0)
