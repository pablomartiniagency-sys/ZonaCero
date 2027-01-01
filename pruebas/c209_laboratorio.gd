extends SceneTree
## C20.9 · Cada cuenta conserva las compras a lo largo de 40 expediciones.
## Pilotos en memoria sin perfiles. --muestra ejecuta una salida por variante.
## --moderado genera una serie adicional automática aceptando riesgo medio.
## --rapido utiliza hasta once trabajadores. No se saltan pasos de la simulación.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const SEMILLAS := [19026,20035,21044,22053,23062]
const PLANTILLAS := {
	"mixta":[0,0,1,2,3,3,3,1,2,3],
	"especialistas":[0,0,0,0,4,5,0,1,2,3],
	"alternativa":[0,0,1,2,4,5,3,1,2,3]
}
# Mismo orden de compras de refuerzos en Z4 para aislar el arranque.
# Los pares cambian una sola política. El experto sirve de referencia alta.
const SERIES := [
	["experto","mixta","experto","siempre","convoy"],
	["mixta_convoy","mixta","ocasional","selectivo","convoy"],
	["mixta_aserradero","mixta","ocasional","selectivo","aserradero"],
	["mixta_logistica","mixta","ocasional","selectivo","logistica"],
	["esp_ocasional","especialistas","ocasional","nunca","aserradero"],
	["alt_ocasional","alternativa","ocasional","nunca","aserradero"],
	["esp_formacion","especialistas","ocasional","nunca","formacion"],
	["esp_auto","especialistas","automatico","nunca","aserradero"],
	["alt_auto","alternativa","automatico","nunca","aserradero"],
	["auto_espera","mixta","automatico","nunca","convoy"],
	["auto_selectivo","mixta","automatico","selectivo","convoy"],
	["auto_siempre","mixta","automatico","siempre","convoy"]
]
const CABECERA := "semilla,ruta,perfil,expedicion,zona,semilla_zona,victoria,bajas,brechas,pasos,reclutas,vivos,torreta,bajas_torreta,bajas_granadas,bajas_minas,oro_inicial,oro_convoy,oro_gastado,oro,herramientas_ganadas,herramientas_gastadas,herramientas,meritos_ganados,meritos_gastados,meritos,motor,blindaje,capacidad,arma,ejercito,artilleria,botiquin,veteranos,rango_maximo,voluntario,exploradora,cazador,soldado,francotiradora,comando,plantilla,variante,disparos,granadas,minas,precio_francotiradora,precio_comando,adelanto,inversion,adelantos,bonus,oro_madera,aserradero,especializacion,logistica,etapa_base,habilidades,total,limite"

class Piloto:
	const HERRAMIENTAS := {
		"convoy":["motor","blindaje","arma","capacidad","aserradero","logistica"],
		"aserradero":["aserradero","motor","blindaje","arma","capacidad","logistica"],
		"logistica":["logistica","motor","blindaje","arma","capacidad","aserradero"]
	}
	var apoyo: Ordenes
	var lista: Array
	var perfil: String
	var adelanto: String
	var inversion: String
	var gasto := 0

	func _init(semilla: int, ruta: String, estilo: String, politica: String, prioridad: String) -> void:
		apoyo=Ordenes.new(semilla)
		lista=PLANTILLAS[ruta]
		perfil=estilo
		adelanto=politica
		inversion=prioridad

	func actuar(c: Campo) -> void:
		if c.zona==1 and adelanto!="nunca" and c.puede_adelantar:
			if adelanto=="siempre" or c.riesgo_adelanto()<=int(adelanto=="moderado"): c.adelantar()
		if c.paso%60==0:
			var antes := c.oro
			if perfil!="automatico" and ((c.reclutas>=2 and c.nivel==1) or (c.reclutas>=4 and c.nivel==2)):
				c.mejorar()
			elif c.reclutas<c.LIMITE:
				c.reclutar(lista[c.reclutas])
			elif c.nivel_defensa<3 or c.escuderos<1:
				c.mejorar_defensa()
			gasto+=antes-c.oro
		if perfil=="automatico": return
		if perfil=="ocasional" and c.paso%360>=120:
			c.gatillo=false
			return
		apoyo.actuar(c,"apoyo",1,"media" if perfil=="ocasional" else "alta")

	func campamento(r:Reservas) -> void:
		# Botiquín y primera opción asequible de cada moneda, una por parada.
		r.comprar()
		var formacion := inversion=="formacion"
		var meritos := ["especializacion","ejercito","artilleria"] if formacion else ["ejercito","artilleria","especializacion"]
		for rama in meritos:
			if r.adquirir(rama): break
		for rama in HERRAMIENTAS["aserradero" if formacion else inversion]:
			if rama in ["logistica","aserradero"]:
				if r.adquirir(rama): break
			elif r.mejorar_convoy(rama): break

var muestra := OS.get_cmdline_user_args().has("--muestra")
var intentos := 1 if muestra else 40
var cuentas: Array[Array] = []
var resultados: Array[PackedStringArray] = []

func _initialize() -> void:
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	var moderado := OS.get_cmdline_user_args().has("--moderado")
	for semilla in SEMILLAS:
		if moderado:
			cuentas.append([semilla,"mixta","automatico","auto_moderado","moderado","convoy"])
		else:
			for serie in SERIES:
				cuentas.append([semilla,serie[1],serie[2],serie[0],serie[3],serie[4]])
		if muestra: break
	var inicio := Time.get_ticks_msec()
	resultados.resize(cuentas.size())
	var hilos := 11 if OS.get_cmdline_user_args().has("--rapido") else 4
	var grupo := WorkerThreadPool.add_group_task(_cuenta,cuentas.size(),hilos,true)
	WorkerThreadPool.wait_for_group_task_completion(grupo)
	var salida := PackedStringArray([CABECERA])
	for i in cuentas.size():
		if resultados[i].is_empty():
			push_error("Cuenta sin completar "+str(cuentas[i]))
			return quit(1)
		salida.append_array(resultados[i])
	if muestra:
		for linea in salida: print(linea)
	else:
		var destino := "c209_moderado.csv" if moderado else "c209.csv"
		var archivo := FileAccess.open("res://../plan/"+destino,FileAccess.WRITE)
		if archivo==null or not archivo.store_string("\n".join(salida)+"\n"): return quit(1)
		archivo.close()
	print("C209 OK · ",cuentas.size()," cuentas · ",cuentas.size()*intentos," expediciones · ",salida.size()-1," batallas · ",(Time.get_ticks_msec()-inicio)*.001," s")
	quit(0)

func _cuenta(i: int) -> void:
	var perfil := cuentas[i]
	var r := Reservas.new()
	var filas := PackedStringArray()
	var victorias := 0
	for expedicion in range(1,intentos+1):
		var semilla: int = perfil[0]+10007*(expedicion-1)
		var c := Campo.new()
		c.iniciar(semilla)
		for zona in range(1,5):
			if zona>1:
				var saldo := c.oro
				var vivos := c.aliados
				if not c.continuar(semilla+zona-1): return
				if c.oro!=saldo or c.reclutas!=vivos: return
			if c.zona!=zona: return
			var oro_inicial := c.oro
			var h := r.herramientas
			var m := r.meritos
			if not r.iniciar(c): return
			var piloto := Piloto.new(semilla,perfil[1],perfil[2],perfil[4],perfil[5])
			while not c.fin and c.paso<10800:
				piloto.actuar(c)
				c.avanzar()
			if not c.fin or c.oro<0 or not r.resolver(c): return
			if c.total_apoyo()>c.bajas or c.propias.min()<0: return
			if (perfil[4]=="nunca" or zona>1) and c.adelantos!=0: return
			var botin := mini(c.bajas,c.JEFE)+int(c.bajas==c.TOTAL)*30
			if c.oro!=oro_inicial+c.oro_convoy+botin+c.bonus+c.oro_madera-piloto.gasto:
				push_error("Descuadre de oro en %s, expedición %d, zona %d"%[perfil,expedicion,zona])
				return
			var ganadas_h := r.herramientas-h
			var ganados_m := r.meritos-m
			piloto.campamento(r)
			if r.herramientas<0 or r.meritos<0: return
			if perfil[2]=="automatico" and (c.usos.max()>0 or c.total_apoyo()!=0): return
			if c.TOTAL!=(181 if zona<4 else 251) or c.reclutas>c.LIMITE: return
			if zona==4 and c.victoria: victorias+=1
			var fila := perfil.slice(0,3)+[expedicion,zona,semilla+zona-1,int(c.victoria),c.bajas,c.brechas,c.paso,
				c.reclutas,c.aliados,c.nivel,c.propias[0],c.propias[1],c.propias[2],oro_inicial,
				c.oro_convoy,piloto.gasto,c.oro,ganadas_h,h+ganadas_h-r.herramientas,r.herramientas,
				ganados_m,m+ganados_m-r.meritos,r.meritos,r.convoy.motor,r.convoy.blindaje,
				r.convoy.capacidad,r.convoy.arma,r.ejercito,r.artilleria,int(r.botiquin)]
			var veteranos := 0
			var habilidades := 0
			var maximo := 0
			var plantilla := PackedStringArray()
			for d in c.reclutas:
				var rango: int = c.rango(d)
				var vivo := int(c.salud[d]>0)
				if vivo and rango>0: veteranos+=1
				if vivo:
					maximo=maxi(maximo,rango)
					if not c.habilidad(d).is_empty(): habilidades+=1
				plantilla.append("%d:%d:%d:%d:%d"%[c.identidad[d],c.clases[d],c.xp[d],rango,vivo])
			fila.append_array([veteranos,maximo])
			for clase in 6: fila.append(c.clases.count(clase))
			fila.append_array(["|".join(plantilla),perfil[3],c.usos[0],c.usos[1],c.usos[2],c.COSTES_CLASE[4],c.COSTES_CLASE[5]])
			fila.append_array([perfil[4],perfil[5],c.adelantos,c.bonus,c.oro_madera,r.aserradero,r.especializacion,r.logistica,r.etapa_base,habilidades,c.TOTAL,c.LIMITE])
			if fila.size()!=CABECERA.split(",").size(): return
			filas.append(",".join(PackedStringArray(fila)))
			if not c.victoria: break
		if muestra or expedicion in [5,10,20,40]:
			print("C209 · ",perfil[0]," · ",perfil[3]," · ",victorias,"/",expedicion," · ",filas.size()," batallas · ",Time.get_ticks_msec()," ms")
	resultados[i]=filas
