extends SceneTree
## Ensayo pareado con las tres semillas de C20.5. Las reservas viven en memoria.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const SEMILLAS := [19026,20035,21044]
const MIXTA := [0,0,1,2,3,3,3]
const VOLUNTARIOS := [0,0,0,0,0,0,0]
var expediciones := 0

func _initialize() -> void:
	print("SERIE ruta, oro, escudo, frenado, victorias Pinar, victorias Piedralba, bajas Z2, brechas Z2, reclutamientos de escudero")
	var quinto := OS.get_cmdline_user_args().has("--quinto")
	if quinto or OS.get_cmdline_user_args().has("--torreta-iii"):
		# Contrastar la compra tras mejorar el arma, antes o después del quinto recluta.
		for ruta in ["mixta_iii","voluntarios_iii"]:
			for precio in [45,55,65]:
				if not _serie(ruta+"_5" if quinto else ruta,precio,300,25): return quit(1)
		print("C206 III OK · expediciones ",expediciones)
		return quit(0)
	for ruta in ["referencia","temprana","tardia","voluntarios","voluntarios_sacos"]:
		if ruta in ["referencia","voluntarios_sacos"]:
			if not _serie(ruta,65,300,25): return quit(1)
			continue
		for precio in [45,55,65]:
			for pv in [300,350,400]:
				if not _serie(ruta,precio,pv,25): return quit(1)
		# Especialización de control, aislando el efecto de la ralentización.
		for freno in [30,35]:
			if not _serie(ruta,45,300,freno): return quit(1)
	print("C206 OK · expediciones ",expediciones)
	quit(0)

func _serie(ruta: String, precio: int, pv: int, freno: int) -> bool:
	var victorias := [0,0]
	var bajas := 0
	var brechas := 0
	var contratos := 0
	var defensiva := ruta not in ["referencia","voluntarios_sacos"]
	var lista := VOLUNTARIOS if ruta.begins_with("voluntarios") else MIXTA
	var soldados := 5 if ruta.ends_with("_5") else (2 if ruta=="temprana" else 4)
	var nivel := 3 if "_iii" in ruta else (1 if ruta=="temprana" else 2)
	for semilla in SEMILLAS:
		var c := Campo.new()
		var r := Reservas.new()
		c.iniciar(semilla)
		if not c.ensayar_escuderos(precio,pv,freno): return false
		var compras := 0
		expediciones+=1
		for zona in [1,2]:
			if not r.iniciar(c): return false
			var piloto := Ordenes.new(semilla)
			while not c.fin and c.paso<10800:
				var listo := c.reclutas>=soldados and c.nivel>=nivel
				if defensiva and compras<3 and listo:
					if zona==1 and c.puede_adelantar: c.adelantar()
					if c.paso%60==0 and c.mejorar_defensa():
						compras+=1
						if compras==3: contratos+=1
					piloto.actuar(c,"apoyo")
				else:
					piloto.expedicion(c,lista)
				c.avanzar()
			if not c.fin or c.oro<0 or not r.resolver(c): return false
			print("ZONA ",[ruta,precio,pv,freno,semilla,zona,c.victoria,c.bajas,c.brechas,c.oro,c.nivel,c.reclutas,compras,c.escuderos,c.bajas_escuderos])
			if zona==2:
				bajas+=c.bajas
				brechas+=c.brechas
			if not c.victoria: break
			victorias[zona-1]+=1
			if zona==1:
				# Mismas decisiones de campamento que el piloto de referencia C20.5.
				r.comprar()
				r.adquirir("ejercito")
				r.adquirir("aserradero")
				if not c.piedralba(semilla+1): return false
	print("SERIE ",[ruta,precio,pv,freno,victorias[0],victorias[1],bajas,brechas,contratos])
	return true
