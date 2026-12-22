extends RefCounted
## El saldo se deriva de las derrotas anteriores y del desenlace actual.
## Cargar el mismo resumen nunca incrementa un contador.
var derrotas:=0
var componentes:=0
var zona:=-1
var paso:=0
var taller:=false
var recogido:=false

func inicio() -> Dictionary:
	return {"derrotas":derrotas,"componentes":componentes,"zona":zona,"paso":paso,"taller":taller}

func cargar(datos:Variant,record:int,max_zona:int=2) -> bool:
	if not datos is Dictionary or not datos.get("taller") is bool: return false
	for k in ["derrotas","componentes","zona","paso"]:
		var v:Variant=datos.get(k)
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v) or v<(-1 if k=="zona" else 0) or v>2147483647 or int(v)!=v: return false
	if datos.derrotas>datos.componentes or datos.componentes>(max_zona+1)*datos.derrotas: return false
	if datos.zona>mini(record,max_zona) or datos.paso>18000: return false
	if datos.derrotas==0 and (datos.zona!=-1 or datos.paso!=0): return false
	if datos.derrotas>0 and (datos.zona<0 or datos.paso<=0): return false
	if datos.taller and record<2: return false
	derrotas=int(datos.derrotas)
	componentes=int(datos.componentes)
	zona=int(datos.zona)
	paso=int(datos.paso)
	taller=datos.taller
	return true

func siguiente(parte:Dictionary) -> Dictionary:
	var datos:=inicio()
	datos.taller=taller or recogido
	if not parte.is_empty() and not parte.sellado:
		datos.zona=parte.get("zona",0)
		datos.paso=parte.paso
		datos.derrotas+=1
		datos.componentes+=datos.zona+1
	return datos

func elegible(actual:int,tiempo:int) -> bool:
	return actual<zona or (actual==zona and tiempo<paso)

func umbral(meta:int) -> int:
	return ceili(meta*.95) if taller else meta
