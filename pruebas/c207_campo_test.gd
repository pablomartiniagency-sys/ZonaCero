extends SceneTree
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Lab := preload("res://../pruebas/c207_laboratorio.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
var errores := 0

func comprobar(condicion:bool,mensaje:String) -> void:
	if not condicion:
		errores+=1
		push_error(mensaje)

func _initialize() -> void:
	var c := Campo.new()
	var r := Reservas.new()
	c.iniciar(19026)
	comprobar(not c.continuar(19027),"Avance antes del líder")
	var veteranos := {}
	for zona in range(1,4):
		if zona>1 and not c.continuar(19025+zona): return quit(1)
		comprobar(c.reclutas==veteranos.size() if zona>1 else c.reclutas==1,"Cantidad al reagruparse")
		for d in c.reclutas:
			if zona==1: continue
			comprobar(veteranos.get(c.identidad[d])==[c.clases[d],c.xp[d]],"Identidad perdida")
		if not r.iniciar(c): return quit(1)
		var piloto := Lab.Piloto.new(19026,"mixta","alta")
		while not c.fin and c.paso<10800:
			piloto.actuar(c)
			c.avanzar()
		if not c.victoria or not r.resolver(c): return quit(1)
		c.avanzar()
		veteranos.clear()
		for d in c.reclutas:
			var id := c.identidad[d]
			if c.salud[d]<=0: continue
			comprobar(not veteranos.has(id) and c.rango(d)>0 and c.xp[d]<=zona,"Galones repetidos o ID duplicado")
			veteranos[id]=[c.clases[d],c.xp[d]]
		piloto.campamento(r)
	comprobar(c.zona==3 and c.xp.has(3) and c.continuar(19029) and c.zona==4,"Cierre de Las Eras")
	c.iniciar(19026)
	comprobar(c.xp==PackedInt32Array([0]) and c.identidad[0]==1 and c.oro==36,"Reinicio")
	c.aplicar_convoy(1,1,1,1)
	c.aplicar_convoy(1,1,1,1)
	comprobar(c.oro==36 and c.muro[8]==180,"Bono duplicado")
	comprobar(c.lanzar(Vector2(900,600)) and c.siguiente_g==156,"Motor")
	c.pasivas=false # Aísla los multiplicadores originales. C209 prueba el segundo galón.
	for clase in [0,1,2,3,4]:
		var blanco:int = c.JEFE if clase==4 else 0
		c.ritmo[blanco]=190.
		c.pos[blanco]=Vector2(710,600)
		c.vida[blanco]=1000
		c.xp[0]=2
		c.salidos=12
		c.proximo[0]=40
		c._impacto_soldado(0,blanco,clase,Vector2.RIGHT)
		var base := roundi(c.POTENCIA[clase]*float([1.,1.6,1.65,1.,1.55][clase]))
		comprobar(1000-c.vida[blanco]==roundi(base*1.06),"Daño de clase %d"%clase)
		if clase==3: comprobar(c.proximo[0]==36,"Cadencia de soldado")
	print("C207 · Identidad, convoy, galones y clases · ",errores," fallos")
	quit(int(errores>0))
