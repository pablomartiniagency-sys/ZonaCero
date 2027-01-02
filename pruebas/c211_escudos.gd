extends SceneTree
## Control adicional. Mismo piloto y semilla, cambiando solo el orden de compra en el puerto.
const Lab := preload("res://../pruebas/c211_laboratorio.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")

class PrimeraLinea extends Lab.Piloto:
	func actuar(c:Campo) -> void:
		if c.zona==6 and c.paso%60==0 and c.escuderos<meta and c.nivel_defensa==3:
			# Esperar a tener oro suficiente para cubrir el siguiente tramo.
			var precio:=c.precio_defensa
			if c.mejorar_defensa():
				contratos+=1
				gasto+=precio
				gasto_escudos+=precio
				pico_escudos=maxi(pico_escudos,c.escuderos)
			_apoyar(c)
		else:
			super.actuar(c)

func _initialize() -> void:
	for semilla in [19026,20035,21044]:
		for prioridad in [false,true]:
			if not _expedicion(semilla,prioridad): return quit(1)
	quit(0)

func _expedicion(semilla:int,prioridad:bool) -> bool:
	var c:=Campo.new()
	var r:=Reservas.new()
	c.iniciar(semilla)
	for z in range(1,7):
		if z>1 and not c.continuar(semilla+z-1): return false
		if not r.iniciar(c): return false
		var saldo:=c.oro
		var piloto:Lab.Piloto
		if prioridad: piloto=PrimeraLinea.new(semilla,"mixta","experto","siempre","convoy",10)
		else: piloto=Lab.Piloto.new(semilla,"mixta","experto","siempre","convoy",10)
		var completa:=-1
		while not c.fin and c.paso<10800:
			piloto.actuar(c)
			if c.escuderos==10 and completa<0: completa=c.paso
			c.avanzar()
		if not c.fin or not r.resolver(c): return false
		var lider:=c.salidos==c.TOTAL and c.vida[c.JEFE]<=0
		if c.oro!=saldo+c.oro_madera+c.bonus+c.bajas+29*int(lider)-piloto.gasto: return false
		if z==6:
			print(semilla," prioridad ",prioridad," · paso línea completa ",completa," · pico ",piloto.pico_escudos," · en pie ",c.escuderos," · contratos ",piloto.contratos," · soldados ",c.aliados,"/",c.reclutas," · brechas ",c.brechas," · oro ",c.oro," · bajas ",c.bajas)
			return not prioridad or completa>=0
		if not c.victoria: return false
		piloto.campamento(r)
	return false
