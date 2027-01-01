extends SceneTree
## C20.10. Una cuenta aislada por semilla, piloto e inversión en Veteranía.
## --muestra ejecuta una salida por variante sin escribir. --rapido pide once hilos.
const Anterior := preload("res://../pruebas/c209_laboratorio.gd")
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const APOYO := {"experto":"siempre","ocasional":"selectivo","automatico":"moderado"}
const PLANES := ["control","aguante","guardia","dual"]
const TOTALES := [0,181,181,181,251,301]
const CABECERA := "semilla,ruta,perfil,expedicion,zona,semilla_zona,victoria,bajas,brechas,pasos,reclutas,vivos,torreta,bajas_torreta,bajas_granadas,bajas_minas,oro_inicial,oro_convoy,oro_gastado,oro,herramientas_ganadas,herramientas_gastadas,herramientas,meritos_ganados,meritos_gastados,meritos,motor,blindaje,capacidad,arma,ejercito,artilleria,botiquin,veteranos,rango_maximo,voluntario,exploradora,cazador,soldado,francotiradora,comando,plantilla,variante,disparos,granadas,minas,precio_francotiradora,precio_comando,adelanto,inversion,adelantos,bonus,oro_madera,aserradero,especializacion,logistica,etapa_base,habilidades,total,limite,plan,aguante,guardia,habilidades_entrada,pv_vivos,pv_muro"

# Se reutilizan las mismas órdenes y prioridades que C20.9. El único cambio
# entre planes de un mismo piloto es qué hacer con los méritos sobrantes.
class Piloto extends Anterior.Piloto:
	var plan: String

	func _init(semilla: int, ruta: String, estilo: String, politica: String, prioridad: String, veterania := "control") -> void:
		super(semilla,ruta,estilo,politica,prioridad)
		plan=veterania

	func campamento(r:Reservas) -> void:
		var saldo := r.meritos
		super.campamento(r)
		# Ahorrar para completar las mejoras comunes antes de gastar en veteranos.
		if r.liberadas<4 or r.meritos!=saldo or r.ejercito<4 or r.artilleria<4 or r.especializacion<3: return
		if plan=="dual":
			r.adquirir("aguante" if r.aguante<=r.guardia else "guardia")
		elif plan!="control":
			r.adquirir(plan)

var muestra := OS.get_cmdline_user_args().has("--muestra")
var intentos := 1 if muestra else 40
var cuentas: Array[Array] = []
var resultados: Array[PackedStringArray] = []

func _initialize() -> void:
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	if Reservas.ZONAS_RUTA!=5: return quit(1)
	for semilla in Anterior.SEMILLAS:
		for plan in PLANES:
			for estilo in APOYO:
				cuentas.append([semilla,"mixta",estilo,estilo+"_"+plan,APOYO[estilo],"convoy",plan])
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
		var destino := "c210.csv"
		var archivo := FileAccess.open("res://../plan/"+destino,FileAccess.WRITE)
		if archivo==null or not archivo.store_string("\n".join(salida)+"\n"): return quit(1)
		archivo.close()
	print("C210 OK · ",cuentas.size()," cuentas · ",cuentas.size()*intentos," expediciones · ",salida.size()-1," batallas · ",(Time.get_ticks_msec()-inicio)*.001," s")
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
		for zona in range(1,6):
			if zona>1:
				var saldo := c.oro
				var vivos := c.aliados
				if not c.continuar(semilla+zona-1): return
				if c.oro!=saldo or c.reclutas!=vivos: return
			if c.zona!=zona: return
			var oro_inicial := c.oro
			var h := r.herramientas
			var m := r.meritos
			var activos := 0
			for d in c.reclutas:
				if not c.habilidad(d).is_empty(): activos+=1
			if not r.iniciar(c): return
			var piloto := Piloto.new(semilla,perfil[1],perfil[2],perfil[4],perfil[5],perfil[6])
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
			if c.TOTAL!=TOTALES[zona] or c.reclutas>c.LIMITE: return
			if zona==5 and c.victoria: victorias+=1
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
			var pv := 0
			var muro := 0
			for d in c.reclutas: pv+=c.salud[d]
			for j in range(c.PRIMER_TRAMO,c.FIN_TRAMOS): muro+=c.muro[j]
			fila.append_array([perfil[6],r.aguante,r.guardia,activos,pv,muro])
			if fila.size()!=CABECERA.split(",").size(): return
			filas.append(",".join(PackedStringArray(fila)))
			if not c.victoria: break
		if muestra or expedicion in [5,10,20,40]:
			print("C210 · ",perfil[0]," · ",perfil[3]," · ",victorias,"/",expedicion," · ",filas.size()," batallas · ",Time.get_ticks_msec()," ms")
	resultados[i]=filas
