extends SceneTree
## Ensayo de dos zonas, precios manuales y cuentas en memoria.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")

func _initialize() -> void:
	for lista in [[0,0,1,2,3,3,3],[0,0,0,0,0,0,0],[0,0,1,2,0,0,0],[0,0,3,3,1,0,0]]:
		var victorias := [0,0]
		for semilla in [19026,20035,21044]:
			var c := Campo.new()
			var r := Reservas.new()
			c.iniciar(semilla)
			for zona in [1,2]:
				if not r.iniciar(c): return quit(1)
				var piloto := Ordenes.new(semilla)
				while not c.fin and c.paso<10800:
					piloto.expedicion(c,lista)
					c.avanzar()
				if not r.resolver(c): return quit(1)
				if semilla==19026: print("Z",zona," bajas ",c.bajas," oro ",c.oro," clases ",c.clases)
				if not c.victoria: break
				victorias[zona-1]+=1
				if zona==1:
					r.comprar()
					r.adquirir("ejercito")
					r.adquirir("aserradero")
					if not c.piedralba(semilla+1): return quit(1)
		print(lista," victorias por zona sobre 3 expediciones ",victorias)
	quit(0)
