extends SceneTree
## C20.9 · Recorrido con recursos ganados y ensayos unitarios de bonificaciones.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
var errores := 0

func comprobar(ok:bool,detalle:String) -> void:
	if not ok:
		push_error(detalle)
		errores+=1

func _initialize() -> void:
	_pasivas()
	_riesgo()
	_ruta()
	print("C20.9 · Cuatro zonas, veteranos, adelanto y tecnología · ",errores," fallos")
	quit(int(errores>0))

func _pasivas() -> void:
	var c := Campo.new()
	c.oro=500
	c.aplicar_logistica(2)
	c.aplicar_logistica(3)
	c.aplicar_logistica(3)
	c.aplicar_especializacion(3)
	c.aplicar_especializacion(3)
	comprobar(c.reclutar(4) and c.salud[0]==115 and c.salud[1]==115, "Logística en tropas nuevas y existentes")
	comprobar(c.dano_clase(4)==roundi(280*1.24) and c.dano_clase(5)==roundi(230*1.24),"Daño de especialistas")
	comprobar(c.dano_clase(0)==69,"El Voluntario no consume especialización")
	c.paso=1
	c.aplicar_logistica(0)
	c.aplicar_especializacion(0)
	comprobar(c.salud[0]==115 and c.dano_clase(4)==roundi(280*1.24),"Tecnología alterada tras comenzar")
	for clase in 6:
		c.clases[0]=clase
		c.xp[0]=1
		comprobar(c.habilidad(0)=="","Pasiva prematura")
		c.xp[0]=2
		comprobar(c.habilidad(0)==Campo.HABILIDADES[clase],"Sin pasiva al segundo galón")
		var blanco:int=c.JEFE if clase==4 else 0
		c.ritmo[blanco]=190
		c.pos[blanco]=Vector2(720,650)
		c.vida[blanco]=1000
		c.salidos=12
		c.proximo[0]=50
		if clase==5:
			c._indexar()
			c._mortero({"d":0,"p":c.pos[0]})
		else:
			c._impacto_soldado(0,blanco,clase,Vector2.RIGHT)
		var base := roundi(c.POTENCIA[clase]*float([1.,1.72,1.77,1.,1.67,1.][clase])) if clase!=5 else 230
		var resultado := roundi(base*(1.06+(.24 if clase>=4 else 0.)+(.08 if clase==5 else 0.)))
		comprobar(1000-c.vida[blanco]==resultado,"Daño del veterano %d"%clase)
		if clase==3: comprobar(c.proximo[0]==44,"Recarga de Soldado")
	c.iniciar(19026)
	comprobar(c.salud[0]==100 and c.dano_clase(4)==280,"Tecnología heredada sin iniciar la cuenta")
	for zona in 2:
		c.xp[0]+=1
		c.fin=true
		c.victoria=true
		comprobar(c.continuar(19027+zona),"Traslado del Voluntario")
		comprobar(c.salud[0]==[100,112][zona],"PV del Voluntario")
	c.aplicar_logistica(3)
	c.aplicar_mejoras(0,0,4)
	comprobar(c.salud[0]==147,"Acumulación de PV")

func _riesgo() -> void:
	var c := Campo.new()
	c.paso=c._plan[29].paso
	c._entradas()
	c.aliados=4
	c.bajas=c.salidos-2
	for i in c.bajas: c.vida[i]=0
	var antes := c.azar.state
	comprobar(c.puede_adelantar and c.riesgo_adelanto()==0,"Riesgo bajo")
	c.aliados=2
	comprobar(c.riesgo_adelanto()==1,"Riesgo medio")
	c.pos[c.salidos-1].x=640.
	comprobar(c.riesgo_adelanto()==2 and c.azar.state==antes,"Riesgo alto sin tocar el azar")
	comprobar(c.adelantar() and not c.adelantar() and c.oro==41,"El aviso no bloquea el bono ni permite cobrarlo dos veces")

func _ruta() -> void:
	var c := Campo.new()
	var r := Reservas.new()
	const PLANTILLA := [0,0,1,2,3,3,3,0,0,0]
	for zona in range(1,5):
		if zona>1:
			var saldo:=c.oro
			var cantidad:=c.aliados
			comprobar(c.continuar(19025+zona) and c.oro==saldo and c.reclutas==cantidad,"Continuidad del pelotón")
		comprobar(c.TOTAL==(251 if zona==4 else 181) and c.LIMITE==(10 if zona==4 else 7),"Escala por zona")
		comprobar(c._plan.size()==c.JEFE and r.iniciar(c),"Plan de entradas y cuenta")
		var piloto := Ordenes.new(19026)
		var jefe:=false
		while not c.fin and c.paso<10800:
			piloto.expedicion(c,PLANTILLA)
			if c.reclutas==c.LIMITE and c.paso%60==0 and (c.nivel_defensa<3 or c.escuderos<1):
				c.mejorar_defensa()
			c.avanzar()
			if c.jefe_activo and not jefe:
				jefe=true
				comprobar(c.bajas==c.JEFE and c.vida[c.JEFE]>0 and c.salidos==c.TOTAL, "Líder tras la horda")
		print("Z",zona," · paso ",c.paso," · ",c.bajas," bajas · ",c.aliados,"/",c.reclutas," vivos · oro ",c.oro," · apoyo ",c.propias)
		comprobar(c.fin and c.victoria and jefe and c.bajas==c.TOTAL and r.resolver(c),"Resolver zona %d"%zona)
		if not c.victoria: return
		r.comprar()
		if not r.adquirir("ejercito"): r.adquirir("artilleria")
		for rama in ["motor","blindaje","arma","capacidad"]:
			if r.mejorar_convoy(rama): break
	comprobar(c.reclutas==10 and not c.reclutar(0),"Límite de San Román")
	for d in c.reclutas:
		for j in d:
			comprobar(c.puestos[d].distance_to(c.puestos[j])>=100.,"Posiciones superpuestas")
	comprobar(c.continuar(19030) and c.zona==5,"Viaje desde San Román")
	c.iniciar(19026)
	comprobar(c.TOTAL==181 and c.LIMITE==7 and c.reclutas==1 and c.bajas==0,"Reinicio desde Valle Verde")
