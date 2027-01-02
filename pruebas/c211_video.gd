extends "res://../pruebas/c210_video.gd"
## Tres recorridos desde una cuenta vacía. Se recorta el dibujo, nunca los pasos de combate.
const Puerto := preload("res://../pruebas/c211_laboratorio.gd")
const Escudos := preload("res://../pruebas/c211_escudos.gd")
var parte := ""

func _ruta(_progreso:bool) -> void:
	campamento.atlas.preparar()
	parte="escudos" if opciones.has("--escudos") else ("base" if opciones.has("--base") else "puerto")
	for meta in ([1,5,10] if parte=="escudos" else [5]):
		if not await _expedicion(meta):
			push_error("No se pudo completar "+parte+" con objetivo "+str(meta))
			return quit(1)
	quit(0)

func _expedicion(meta:int) -> bool:
	reservas=Cuenta.new()
	aserradero_recuperado=false
	intentos=0
	victorias=0
	_reiniciar()
	for z in range(1,7):
		if z>1: _accion("avanzar")
		if campo.zona!=z: return false
		if meta==10:
			piloto=Escudos.PrimeraLinea.new(semilla,"mixta","experto","siempre","convoy",meta)
		else:
			piloto=Puerto.Piloto.new(semilla,"mixta","experto","siempre","convoy",meta)
		if z==6 and parte=="puerto": await _mostrar("preparar",98)
		_accion("jugar")
		if z==6:
			match parte:
				"puerto": await _batalla()
				"escudos": await _linea(meta)
				"base":
					await _tramo(2990)
					await _tramo(3380,true)
		await _tramo(10800)
		if not campo.fin: return false
		await _cerrar(z==6 and parte=="puerto")
		if z==6:
			print("Puerto · ",campo.escolta_inicial," escoltas · ",campo.escuderos," escudos · ",campo.brechas," brechas · ",depositados," cuerpos")
			if depositados!=campo.bajas: return false
			if parte!="escudos": await _mostrar("resultado",145)
			else:
				await _mostrar("balance%d"%meta,148)
				return true
		if not campo.victoria: return false
		_accion("campamento")
		while not campamento.atlas.listo: await process_frame
		if not campamento.atlas.completo(): return false
		if z==5 and parte=="puerto": await _mapa(z)
		if parte=="base":
			if z in [1,3,5]: await _mostrar("alto%d"%z,159)
			if z==6:
				await _mostrar("operaciones",207)
				_accion("tab5")
				await _mostrar("parte",238)
				for pagina in 2:
					_accion("tab2")
					if campamento.pagina!=pagina: return false
					await _mostrar("peloton%d"%pagina,184)
				_accion("tab1")
				await _mostrar("convoy",130)
				await _mapa(z)
		if z<6: piloto.campamento(reservas)
	return reservas.etapa_base==2

func _batalla() -> void:
	await _tramo(472)
	await _tramo(934,true)
	await _tramo(2130)
	await _tramo(2550,true)
	await _tramo(3050)
	var fase:=-1
	var fuego:=false
	while not campo.fin and campo.paso<10800:
		await _paso_video(true)
		if campo.jefe_activo and fase!=campo.fase_jefe:
			fase=campo.fase_jefe
			await _vista("fase%d"%fase)
		if campo.cargando and not fuego:
			fuego=true
			await _vista("llamas")
		if campo.paso==3420: await _vista("escolta")
		if campo.paso==3800: await _vista("aviso")

func _linea(meta:int) -> void:
	await _tramo(2730)
	_accion("defensa")
	await _mostrar("defensa%d"%meta,108)
	_accion("pausa")
	aviso="Prioridad defensiva  ·  10 escuderos" if meta==10 else "Objetivo  ·  %d %s"%[meta,"escudero" if meta==1 else "escuderos"]
	await _tramo(3220,true)
	await _vista("linea%d"%meta)
	aviso=""
