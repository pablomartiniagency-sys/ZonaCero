extends SceneTree
## C20.8 · Último impacto, bajas por zona y traslado por identidad.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Lab := preload("res://../pruebas/c207_laboratorio.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
var errores := 0

func comprobar(ok:bool, mensaje:String) -> void:
	if not ok:
		errores += 1
		push_error(mensaje)

func _initialize() -> void:
	_autoria()
	_ruta()
	print("C20.8 · Nombres, autoría, bajas de zona y expedición · ", errores, " fallos")
	quit(int(errores>0))

func _autoria() -> void:
	var c := Campo.new()
	c.pasivas=false # Referencia de tres zonas anterior a C20.9.
	c.oro=500
	comprobar(c.reclutar(5),"Falta el Comando")
	c.salidos=5
	for i in c.salidos:
		c.vida[i]=10
		c.pos[i]=Vector2(810+i*10,700)
	c.pos[0]=Vector2(722,700)
	c.pos[4]=Vector2(1050,700)
	c._indexar()
	# El Comando apunta 88 píxeles por delante del primer objetivo.
	c.paso=10
	c.proximo[0]=100
	c._fuego()
	comprobar(c.bombas.size()==1 and c.bajas==0,"El lanzamiento aún no debe sumar")
	c.salud[1]=0
	c.aliados=1
	c._impacto_soldado(0,0,0,Vector2.RIGHT)
	c._impacto_soldado(0,0,0,Vector2.RIGHT)
	c.paso+=22
	c._fuego()
	comprobar(c.bajas_zona==PackedInt32Array([1,3]),"Autoría del disparo y del mortero en vuelo")
	c._detonar(c.pos[4],1,c.RADIO_G)
	comprobar(c.propias[1]==1 and c.bajas_acumuladas==c.bajas_zona,"Granada atribuida a un recluta")
	comprobar(c.mejorar_defensa() and c.mejorar_defensa() and c.mejorar_defensa(8),"Falta escudero")
	c.salidos+=1
	c.pos[5]=c.estacas[8]+Vector2(60,0)
	c.vida[5]=10
	c._fuego()
	comprobar(c.bajas_escuderos==1 and c.bajas_zona==PackedInt32Array([1,3]),"Escudero atribuido a un recluta")

func _ruta() -> void:
	var c := Campo.new()
	c.pasivas=false # Referencia de tres zonas anterior a C20.9.
	var r := Reservas.new()
	c.iniciar(19026)
	var nombres := {}
	var previas := {}
	for zona in range(1,4):
		if zona>1:
			comprobar(c.continuar(19025+zona),"Fallo de traslado")
			for d in c.reclutas:
				comprobar(c.bajas_zona[d]==0,"Se arrastran bajas de la zona anterior")
				comprobar(c.bajas_acumuladas[d]==previas[c.identidad[d]],"Se perdió el historial")
		comprobar(r.iniciar(c),"No se pudo iniciar la zona")
		var piloto := Lab.Piloto.new(19026,"mixta","alta")
		while not c.fin and c.paso<10800:
			piloto.actuar(c)
			c.avanzar()
		comprobar(c.victoria and r.resolver(c),"Fallo al resolver la zona")
		# Referencia de C20.7 para la primera expedición mixta de 19026.
		comprobar(c.paso==[0,3504,4549,4443][zona],"Cambió la simulación de referencia")
		var total := c.total_apoyo()+c.bajas_escuderos
		var estado := c.azar.state
		for d in c.reclutas:
			var id := c.identidad[d]
			var nombre := c.nombre_soldado(d)
			if nombres.has(id):
				comprobar(nombres[id]==nombre,"El nombre cambió al recolocar a un superviviente")
			else:
				comprobar(not nombres.values().has(nombre) and nombre.length() in range(1,6),"Nombre repetido o fuera de ficha")
				nombres[id]=nombre
			comprobar(c.bajas_acumuladas[d]==previas.get(id,0)+c.bajas_zona[d],"Bajas acumuladas erróneas")
			previas[id]=c.bajas_acumuladas[d]
			total+=c.bajas_zona[d]
		comprobar(estado==c.azar.state,"La lectura de nombres cambia la secuencia de combate")
		comprobar(total==c.bajas,"Descuadre entre bajas, apoyo y pelotón")
		piloto.campamento(r)
	c.iniciar(19026)
	comprobar(c.nombre_soldado(0)==nombres[1],"La misma expedición cambió de nombre")
	comprobar(c.bajas_zona==PackedInt32Array([0]) and c.bajas_acumuladas==c.bajas_zona,"Bajas heredadas al reiniciar")
