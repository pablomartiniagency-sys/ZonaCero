extends RefCounted
## Índices comunes al generador y a la batalla. Pivote en el punto de apoyo.
const CELDA=Vector2(200,176)
const ESCALA=.21
const COLUMNAS=20
const PASOS=48
const ANDAR=56
const TOTAL=6*PASOS+3*ANDAR

static func region(i:int)->Rect2:
	return Rect2(Vector2(i%COLUMNAS,floori(i/float(COLUMNAS)))*CELDA,CELDA)

const DETALLE=1.5
const POR_HOJA=3*PASOS

static func detalle(i:int)->Rect2:
	var n:=i%POR_HOJA
	return Rect2(Vector2(n%12,floori(n/12.))*CELDA*DETALLE,CELDA*DETALLE)

static func pie(i:int)->Vector2:
	if i<6*PASOS: return Vector2(108 if i%PASOS>=32 else 88,149)
	return Vector2(55 if (i-6*PASOS)%ANDAR>=39 else 97,149)

static func soldado(h:int,t:int,edad:int,carga:bool,duracion:int,fin:int)->int:
	var i:=h*PASOS
	if fin>=0: return i+32+mini(15,floori(fin/4.))
	if carga: return i+12+clampi(floori(20.*edad/duracion),0,19)
	if edad<24: return i+4+floori(edad/3.)
	return i+floori(t/12.)%4

## La misma pose se usa para hornear el cuerpo y ubicar los rasgos móviles.
static func preparar(a,h:int,j:int,rodilla:bool):
	var duracion:float=preload("res://datos/clases.gd").RECARGA[h]/60.
	var tiro:=3. if j<4 or j>=32 else (j-4)*.05 if j<12 else duracion*(j-12)/20.
	var muerte:float=(j-32)/15. if j>=32 and j<48 else -1.
	a.preparar(h,j*PI/4. if j<4 else 0.,tiro,j>=12 and j<32,duracion,-.25 if h==5 else 0.,5.,muerte)
	if rodilla:
		a.p.apoyar()
		if h!=4: a.p.cubrir(a.p.gesto)
	if j>=48: a.p.vigilar(1 if j<56 else 2,((j-48)%8+1)/8.)

static func reposo(h:int,rodilla:bool,j:int)->int:
	return (6+floori(h/2.) if rodilla else h)*16+j-48

static func infectado(h:int,avance:float,ataque:int,fin:int)->int:
	var i:=6*PASOS+h*ANDAR
	if fin>=0: return i+36+mini(19,floori(fin/3.3))
	if ataque>=0: return i+24+mini(11,floori(ataque/4.))
	return i+floori(avance*12.)%24
