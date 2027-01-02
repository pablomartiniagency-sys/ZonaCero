extends "res://../pruebas/c209_reservas_test.gd"
## Puerto Viejo. El combate de campaña usa la misma cuenta aislada que la prueba de migración.
const Laboratorio := preload("res://../pruebas/c211_laboratorio.gd")

func _aforo() -> void:
	var c:=Campo.new()
	for z in range(1,7):
		if z>1: _exigir(c.continuar(19025+z),"Traslado con un superviviente")
		c.oro=9999
		while c.reclutas<c.LIMITE:
			if not c.reclutar(0): return _exigir(false,"No puede llenar el pelotón")
		for d in c.reclutas-1: c.salud[d]=0
		c.aliados=1
		c.fin=true
		c.victoria=true
		c.bajas=c.TOTAL
	_exigir(c.identidad[-1]==56,"Hasta 56 identidades contando todos los relevos")
	for lista in Campo.NOMBRES:
		var unicos:Dictionary={}
		for nombre in lista:
			_exigir(not unicos.has(nombre) and nombre.length()<=5,"Nombre único y legible")
			unicos[nombre]=true
		_exigir(unicos.size()>=c.identidad[-1],"Nombres para todas las bajas posibles")
	c.iniciar(19026)
	c._preparar(19031,6,9999,20,1)
	var posiciones:Dictionary={}
	for d in c.reclutas:
		posiciones[c.puestos[d]]=true
	for i in 12: _exigir(c.mejorar_defensa(),"Mejora de escudos")
	_exigir(c.escuderos==10 and c.aliados==20 and posiciones.size()==20,"Diez escudos y veinte puestos")
	_exigir(not c.mejorar_defensa() and not c.reclutar(),"Topes de la defensa")

func _escolta() -> void:
	var c:=Campo.new()
	c._preparar(19031,6,0,1,1)
	c.salidos=c.JEFE-1
	c.bajas=c.salidos
	c.paso=4000
	c._entradas()
	var ultimo:=c.JEFE-1
	_exigir(c.escolta_inicial==1 and c.jefe_activo and c.salidos==501,"Entrada con escolta")
	c.pos[c.JEFE]=Vector2(1030,718)
	var x:=c.pos[ultimo].x
	c.avanzar()
	_exigir(c.pos[ultimo].x<x and c.aviso_carga>0,"Escolta móvil durante el aviso")
	for i in c.INCENDIARIO.ataques.size():
		var ataque:Dictionary=c.INCENDIARIO.ataques[i]
		if i>0:
			c.vida[c.JEFE]=c.vida_jefe_max*int(ataque.umbral)/100
			for j in 21:
				c.paso+=1
				c._incendiario()
		_exigir(c.aviso_carga==ataque.aviso and c.fase_jefe==i/2,"Cambio de fase y aviso")
		_exigir(c.ataque_jefe==ataque.nombre and (c.objetivo_doble!=Vector2.ZERO)==bool(ataque.get("doble",false)),"Aviso del objetivo")
		var antes:=c.impactos.size()
		for j in ataque.aviso:
			c.paso+=1
			c._incendiario()
		_exigir(c.cargando and c.impactos.size()==antes+(2 if ataque.get("doble",false) else 1),"Fuego anunciado")
	c._herir(c.JEFE,99999,0,Vector2.RIGHT)
	c.avanzar()
	_exigir(not c.fin and not c.jefe_activo and c.bajas==500 and c.oro==30,"Todavía queda escolta")
	c._entradas()
	c._herir(c.JEFE,99999,0,Vector2.RIGHT)
	_exigir(c.vida[c.JEFE]<=0 and c.oro==30 and not c.jefe_activo,"Líder sin reaparición ni premio duplicado")
	c._herir(ultimo,99999,0,Vector2.RIGHT)
	c.avanzar()
	_exigir(c.victoria and c.oro==31 and c.bajas==501,"Ganar al abatir al último escolta")
	c.iniciar(19026)
	_exigir(c.fase_jefe==0 and c.escolta_inicial==-1 and c.ataque_jefe.is_empty(),"Reinicio limpio")

func _ruta_puerto() -> void:
	var c:=Campo.new()
	var r:=Temporal.new(carpeta)
	_exigir(r.cargar(1),"Perfil temporal")
	for z in range(1,7):
		if z>1: _exigir(c.continuar(19025+z),"Viaje")
		_exigir(r.iniciar(c),"Preparación")
		var piloto:=Laboratorio.Piloto.new(19026,"mixta","experto","siempre","convoy",1)
		var ids:Dictionary={}
		var fases:Dictionary={}
		while not c.fin and c.paso<10800:
			piloto.actuar(c)
			c.avanzar()
			if c.jefe_activo and not fases.has(c.fase_jefe): fases[c.fase_jefe]=c.paso
			for baja in c.bajas_paso:
				_exigir(not ids.has(baja.id),"Baja única")
				ids[baja.id]=true
		print("Z",z," · ",c.bajas," bajas · ",c.aliados,"/",c.reclutas," vivos · oro ",c.oro," · pasos ",c.paso," · escolta ",c.escolta_inicial," · fases ",fases)
		_exigir(c.victoria and c.aliados>0 and ids.size()==c.TOTAL and r.resolver(c),"Victoria de campaña")
		if not c.victoria: return
		if z==6:
			_exigir(c.escolta_inicial>0 and fases.size()==3 and c.vida[c.JEFE]<=0,"Líder con escolta y tres fases")
			_exigir(r.etapa_base==2 and r.liberadas==6 and not c.continuar(19032),"Operaciones, fin de ruta")
		piloto.campamento(r)
	var guardado:=r._datos(1)
	for i in 2:
		r=Temporal.new(carpeta)
		_exigir(r.cargar(1) and r.etapa_base==2 and r._datos(1)==guardado,"Doble carga de Operaciones")

func _initialize() -> void:
	carpeta=ProjectSettings.globalize_path("res://../capturas/c211/puerto_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	_aforo()
	_escolta()
	_ruta_puerto()
	if fallos==0:
		var r:=Temporal.new(carpeta)
		for sufijo in ["",".bak"]: DirAccess.remove_absolute(r._ruta(1)+sufijo)
		DirAccess.remove_absolute(carpeta)
	print("C20.11 · Puerto Viejo · ",fallos," fallos")
	quit(int(fallos>0))
