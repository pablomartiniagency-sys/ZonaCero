extends SceneTree
## C20.8 · Las 20 expediciones de cada cuenta son consecutivas, sin consultar perfiles.
## --precios genera un barrido corto independiente. --muestra verifica una cuenta sin escribir.
## --prudente repite el piloto automático sin solapar oleadas. No se pulsa ninguna orden de apoyo.
## Las primeras 5, 10 y 20 salidas se leen de la misma serie. El CSV conserva una fila
## por batalla alcanzada, con saldos después de la parada y usos realizados en esa zona.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const SEMILLAS := [19026,20035,21044]
const PLANTILLAS := {
	"voluntarios":[0,0,0,0,0,0,0],
	"mixta":[0,0,1,2,3,3,3],
	"especialistas":[0,0,0,0,4,5,0]
}
const PERFILES := ["automatico","ocasional","experto"]
const CABECERA := "semilla,ruta,perfil,expedicion,zona,semilla_zona,victoria,bajas,brechas,pasos,reclutas,vivos,torreta,bajas_torreta,bajas_granadas,bajas_minas,oro_inicial,oro_convoy,oro_gastado,oro,herramientas_ganadas,herramientas_gastadas,herramientas,meritos_ganados,meritos_gastados,meritos,motor,blindaje,capacidad,arma,ejercito,artilleria,botiquin,veteranos,rango_maximo,voluntario,exploradora,cazador,soldado,francotiradora,comando,plantilla,variante,disparos,granadas,minas,precio_francotiradora,precio_comando"

# Tarifas independientes de la versión jugable. La compra descuenta el coste
# mediante reclutar(), sin modificar el saldo del piloto desde el laboratorio.
class Ensayo extends Campo:
	var tarifas := [110,150]
	var solo_torreta := false

	func plantar(p: Vector2) -> bool:
		return not solo_torreta and super.plantar(p)

	func lanzar(p: Vector2) -> bool:
		return not solo_torreta and super.lanzar(p)

	func precio_clase(clase: int) -> int:
		var valor := super.precio_clase(clase)
		if valor>0 and clase in [4,5]: return tarifas[clase-4]
		return valor

class Piloto:
	var apoyo: Ordenes
	var lista: Array
	var perfil: String
	var gasto := 0

	func _init(semilla: int, ruta: String, estilo: String, variante: String) -> void:
		apoyo=Ordenes.new(semilla)
		lista=[0,0,4,0,0,5,0] if variante=="adelantada" else PLANTILLAS[ruta]
		perfil=estilo

	func actuar(c: Campo) -> void:
		# La gestión es común. Los pilotos sin apoyo ahorran el oro de la torre.
		# Solo prudente espera las oleadas completas, sin el bono por adelantar.
		if perfil!="prudente" and c.zona==1 and c.puede_adelantar: c.adelantar()
		if c.paso%60==0:
			var antes := c.oro
			if perfil not in ["automatico","prudente"] and ((c.reclutas>=2 and c.nivel==1) or (c.reclutas>=4 and c.nivel==2)):
				c.mejorar()
			elif c.reclutas<c.LIMITE:
				c.reclutar(lista[c.reclutas])
			elif c.nivel_defensa<3 or c.escuderos<1:
				c.mejorar_defensa()
			gasto+=antes-c.oro
		if perfil in ["automatico","prudente"]: return
		# Dos segundos de intervención con puntería media cada seis segundos.
		if perfil=="ocasional" and c.paso%360>=120:
			c.gatillo=false
			return
		# Los controles comparten la política de compras y el apuntado experto.
		# Ordenes en modo torreta también compra. Se bloquean solo los explosivos
		# con el método de la subclase del ensayo.
		apoyo.actuar(c,"apoyo",1,"media" if perfil=="ocasional" else "alta")
		if perfil=="sin_torreta": c.gatillo=false

	func campamento(r) -> void:
		# Decisiones simuladas en memoria, una de cada categoría por parada.
		r.comprar()
		if not r.adquirir("ejercito"): r.adquirir("artilleria")
		for rama in ["motor","blindaje","arma","capacidad"]:
			if r.mejorar_convoy(rama): break

var prudente := OS.get_cmdline_user_args().has("--prudente")
var precios := OS.get_cmdline_user_args().has("--precios")
var intentos := 3 if precios else 20
var cuentas: Array[Array] = []
var resultados: Array[PackedStringArray] = []

func _initialize() -> void:
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	if precios and prudente:
		push_error("Elige un único ensayo entre --precios y --prudente")
		return quit(1)
	for semilla in SEMILLAS:
		if prudente:
			for ruta in PLANTILLAS:
				cuentas.append([semilla,ruta,"prudente","rebaja" if ruta=="especialistas" else "original"])
			continue
		if precios:
			for variante in ["original","adelantada","rebaja","economica"]:
				cuentas.append([semilla,"especialistas","experto",variante])
			continue
		for ruta in PLANTILLAS:
			for perfil in PERFILES:
				cuentas.append([semilla,ruta,perfil,"original"])
				if ruta=="especialistas":
					for variante in ["adelantada","rebaja"]:
						cuentas.append([semilla,ruta,perfil,variante])
		for perfil in ["sin_torreta","solo_torreta"]:
			cuentas.append([semilla,"mixta",perfil,"original"])
	resultados.resize(cuentas.size())
	if OS.get_cmdline_user_args().has("--muestra"):
		_cuenta(0)
		print(CABECERA)
		for fila in resultados[0]: print(fila)
		return quit(int(resultados[0].is_empty()))
	# Cada cuenta es independiente. Las expediciones de la misma cuenta
	# son consecutivas y conservan sus saldos y mejoras. El orden del CSV es fijo.
	var hilos := 8 if OS.get_cmdline_user_args().has("--rapido") else 4
	var grupo := WorkerThreadPool.add_group_task(_cuenta,cuentas.size(),hilos)
	WorkerThreadPool.wait_for_group_task_completion(grupo)
	var salida := PackedStringArray([CABECERA])
	for i in cuentas.size():
		if resultados[i].is_empty():
			push_error("Cuenta sin completar "+str(cuentas[i]))
			return quit(1)
		salida.append_array(resultados[i])
	var destino := "c208.csv"
	if precios: destino="c208_precios.csv"
	if prudente: destino="c208_prudente.csv"
	var archivo := FileAccess.open("res://../plan/"+destino,FileAccess.WRITE)
	if archivo==null or not archivo.store_string("\n".join(salida)+"\n"): return quit(1)
	archivo.close()
	print("C208 OK · ",cuentas.size()," cuentas · ",cuentas.size()*intentos," expediciones · ",salida.size()-1," batallas")
	quit(0)

func _cuenta(i: int) -> void:
	var perfil := cuentas[i]
	var r := Reservas.new()
	var filas := PackedStringArray()
	for expedicion in range(1,intentos+1):
		var semilla: int = perfil[0]+10007*(expedicion-1)
		var c := Ensayo.new()
		c.pasivas=false # Referencia de tres zonas anterior a C20.9.
		c.solo_torreta=perfil[2]=="solo_torreta"
		if perfil[3]=="rebaja": c.tarifas=[85,110]
		if perfil[3]=="economica": c.tarifas=[70,95]
		c.iniciar(semilla)
		for zona in range(1,4):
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
			var piloto := Piloto.new(semilla,perfil[1],perfil[2],perfil[3])
			while not c.fin and c.paso<10800:
				piloto.actuar(c)
				c.avanzar()
			if not c.fin or c.oro<0 or not r.resolver(c): return
			if c.total_apoyo()>c.bajas or c.propias.min()<0: return
			if perfil[2]=="prudente" and c.adelantos!=0: return
			var botin := mini(c.bajas,c.JEFE)+int(c.bajas==c.TOTAL)*30
			if c.oro!=oro_inicial+c.oro_convoy+botin+c.bonus+c.oro_madera-piloto.gasto:
				push_error("Descuadre de oro en %s, expedición %d, zona %d"%[perfil,expedicion,zona])
				return
			var ganadas_h := r.herramientas-h
			var ganados_m := r.meritos-m
			piloto.campamento(r)
			if r.herramientas<0 or r.meritos<0: return
			if perfil[2] in ["automatico","prudente","sin_torreta"] and (c.usos[0] or c.propias[0]): return
			if perfil[2] in ["automatico","prudente","solo_torreta"]:
				if c.usos[1] or c.usos[2] or c.propias[1] or c.propias[2]: return
			var fila := perfil.slice(0,3)+[expedicion,zona,semilla+zona-1,int(c.victoria),c.bajas,c.brechas,c.paso,
				c.reclutas,c.aliados,c.nivel,c.propias[0],c.propias[1],c.propias[2],oro_inicial,
				c.oro_convoy,piloto.gasto,c.oro,ganadas_h,h+ganadas_h-r.herramientas,r.herramientas,
				ganados_m,m+ganados_m-r.meritos,r.meritos,r.convoy.motor,r.convoy.blindaje,
				r.convoy.capacidad,r.convoy.arma,r.ejercito,r.artilleria,int(r.botiquin)]
			var veteranos := 0
			var maximo := 0
			var plantilla := PackedStringArray()
			for d in c.reclutas:
				var rango: int = c.rango(d)
				var vivo := int(c.salud[d]>0)
				if vivo and rango>0: veteranos+=1
				if vivo: maximo=maxi(maximo,rango)
				plantilla.append("%d:%d:%d:%d:%d"%[c.identidad[d],c.clases[d],c.xp[d],rango,vivo])
			fila.append_array([veteranos,maximo])
			for clase in 6: fila.append(c.clases.count(clase))
			fila.append_array(["|".join(plantilla),perfil[3],c.usos[0],c.usos[1],c.usos[2],c.tarifas[0],c.tarifas[1]])
			if fila.size()!=CABECERA.split(",").size(): return
			filas.append(",".join(PackedStringArray(fila)))
			if not c.victoria: break
	resultados[i]=filas
	print("Cuenta ",perfil," · ",filas.size()," batallas")
