extends "res://simulacion/partida.gd"
## Dos copias del mismo frente permiten observar la misma oleada con distintas compras.
const Eras=preload("res://datos/eras.gd")
var prioridad:=true
var alcanzaron:Dictionary={}
var bajas_rapidas:=0
var aciertos:=0
var llegadas:=0
var asequible:=-1
var especial:=false

func _init(saldo:int,semilla:=Eras.SEMILLA) -> void:
	super(Eras.datos(saldo),semilla)
	# Los dos puestos, sus carabinas y los sacos son comunes a las dos defensas.
	_estado=MARCHA
	_mejorada=true
	_incorporar()
	_incorporar()
	_defensores[1].siguiente=19
	if saldo>=Despliegue.COSTE: asequible=0

func contratar() -> bool:
	if especial or not en_marcha() or _saldo<Despliegue.COSTE: return false
	_saldo-=Despliegue.COSTE
	especial=true
	_incorporar()
	var d:=_defensores.back() as Dictionary
	d.exploradora=true
	d.vida=24
	d.arma=Eras.RIFLE
	d.prioridad=prioridad
	_anotar("recluta",3,0)
	return true

func _entrada() -> void:
	var antes:=_salidos
	super()
	if antes==_salidos or _salidos<Eras.AVANZADILLA: return
	var n:=_salidos-Eras.AVANZADILLA
	var fila:=Eras.FILA
	if n>0 and (n-1)%fila>=Eras.LENTOS:
		var z:=_enemigos.back() as Dictionary
		z.corredor=true
		z.vida=Eras.CORREDOR.vida
		z.vida_max=z.vida
		z.tipo=Eras.CORREDOR
		_eventos.back().corredor=true
	_proxima_entrada=Eras.INICIO+floori(float(n)/fila)*Eras.CICLO+(n%fila)*Eras.PAUSA

func avanzar() -> void:
	var antes:=_eventos.size()
	super()
	if asequible<0 and _saldo>=Despliegue.COSTE: asequible=_paso
	for i in range(antes,_eventos.size()):
		var e:=_eventos[i]
		if not e.get("corredor",false): continue
		if e.tipo=="baja": bajas_rapidas+=1
		if e.tipo=="impacto" and e.get("exploradora",false): aciertos+=1
		if e.tipo in ["golpe_muro","contacto"]:
			alcanzaron[e.id]=true
			llegadas+=1

func instantanea() -> Dictionary:
	var s:=super()
	s.eras=true
	s.arma=_datos.mejora
	s.rapidos=bajas_rapidas
	s.contactos=alcanzaron.size()
	s.aciertos=aciertos
	s.golpes=llegadas
	return s
