extends RefCounted
## Las cuatro extremidades ocupan un bit cada una. La cabeza tiene su propio bit.
const BRAZO_I:=1
const BRAZO_D:=2
const PIERNA_I:=4
const PIERNA_D:=8
const BRAZOS:=3
const PIERNAS:=12
const CABEZA:=16
const TORSO:=32
const PARTES:=[BRAZO_I,BRAZO_D,PIERNA_I,PIERNA_D,CABEZA,TORSO]

static func iniciar(z:Dictionary):
	z.faltan=0
	z.heridas=0
	z.toques=0
	z.derribo=-1

static func muerto(mask:int)->bool:
	return (mask&CABEZA)!=0 or (mask&15)==15

static func arrastra(mask:int)->bool:
	return (mask&PIERNAS)==PIERNAS

static func cojea(mask:int)->bool:
	return (mask&PIERNAS)!=0 and not arrastra(mask)

static func sin_brazos(mask:int)->bool:
	return (mask&BRAZOS)==BRAZOS

static func un_brazo(mask:int)->bool:
	return (mask&BRAZOS)!=0 and not sin_brazos(mask)

# Dispersión reproducible por caminante. Cada fila termina en remate o inmovilización.
# Se alternan ambos lados y se cambia la distribución entre sectores.
const PATRONES:=[
	[PIERNA_I,CABEZA],[CABEZA],[BRAZO_D,BRAZO_I,CABEZA],[PIERNA_D,CABEZA],
	[CABEZA],[PIERNA_D,PIERNA_I,CABEZA],[BRAZO_I,CABEZA],[CABEZA],
	[PIERNA_I,PIERNA_D,BRAZO_I,BRAZO_D],[CABEZA],[TORSO,CABEZA],[BRAZO_D,CABEZA]]
static func apuntar(z:Dictionary,potencia:int)->int:
	if potencia>=z.vida_max: return CABEZA
	var i:int=(z.id-1+int(z.origen)%3*4)%PATRONES.size()
	var ruta:Array=PATRONES[i]
	for parte in ruta:
		if parte==TORSO:
			if (z.heridas&TORSO)==0: return TORSO
		elif (z.faltan&parte)==0:
			return parte
	return CABEZA

static func golpear(z:Dictionary,parte:int,potencia:int,paso:int)->bool:
	if muerto(z.faltan) or (z.faltan&parte)!=0 or not parte in PARTES or potencia<=0: return false
	var antes:int=z.faltan
	z.toques+=1
	if parte==CABEZA:
		z.faltan|=CABEZA
	elif parte==TORSO:
		z.heridas|=TORSO
	elif (z.heridas&parte)!=0 or potencia>=umbral(z,parte):
		z.faltan|=parte
		z.heridas&=~parte
	else:
		z.heridas|=parte
	if arrastra(z.faltan) and not arrastra(antes): z.derribo=paso
	return z.faltan!=antes

static func umbral(z:Dictionary,parte:int)->int:
	var umbral_base:=8 if z.get("corredor",false) else 6
	# Algunos impactos iniciales solo hieren. El segundo en esa extremidad la separa.
	return umbral_base+2 if z.toques==1 and z.id%6==1 else umbral_base

static func avance(z:Dictionary,velocidad:int,paso:int)->int:
	var rotas:int=z.faltan&PIERNAS
	var escala:=100
	if rotas==PIERNAS: escala=32 if not z.faltan&BRAZOS else 19
	elif rotas: escala=54
	elif z.heridas&PIERNAS: escala=76
	if escala==100: return velocidad
	# Mantener distancias enteras y la misma velocidad media a cualquier frecuencia.
	var tasa:=velocidad*escala
	return floori(paso*tasa*.01)-floori((paso-1)*tasa*.01)

static func golpe(z:Dictionary,base:int)->int:
	if (z.faltan&BRAZOS)==BRAZOS: return maxi(1,base>>1)
	if (z.faltan|z.heridas)&BRAZOS: return maxi(1,base-1)
	return base
