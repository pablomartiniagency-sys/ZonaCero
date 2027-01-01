extends SceneTree
## C20.7 · Cinco semillas, tres plantillas, tres punterías y tres expediciones.
## Sin cargar perfiles. --muestra ejecuta una sola cuenta sin escribir el CSV.
## --rapido reparte las cuentas entre hasta ocho hilos, sin saltarse pasos.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const SEMILLAS := [19026,20035,21044,22053,23062]
const PLANTILLAS := {
	"voluntarios":[0,0,0,0,0,0,0],
	"mixta":[0,0,1,2,3,3,3],
	"especialistas":[0,0,0,0,4,5,0]
}
const PUNTERIAS := ["alta","media","baja"]
const CABECERA := "semilla,ruta,punteria,expedicion,zona,semilla_zona,victoria,bajas,brechas,pasos,reclutas,vivos,torreta,bajas_torreta,bajas_granadas,bajas_minas,oro_inicial,oro_convoy,oro_gastado,oro,herramientas_ganadas,herramientas_gastadas,herramientas,meritos_ganados,meritos_gastados,meritos,motor,blindaje,capacidad,arma,ejercito,artilleria,botiquin,veteranos,rango_maximo,voluntario,exploradora,cazador,soldado,francotiradora,comando,plantilla"

# Conserva la referencia histórica tras ajustar los precios en C20.8.
class Referencia extends Campo:
	func precio_clase(clase:int) -> int:
		var valor := super.precio_clase(clase)
		if valor>0 and clase in [4,5]: return 110 if clase==4 else 150
		return valor

class Piloto:
	var apoyo: Ordenes
	var lista: Array
	var punteria: String
	var gasto := 0

	func _init(semilla: int, ruta: String, precision: String) -> void:
		apoyo=Ordenes.new(semilla)
		lista=PLANTILLAS[ruta]
		punteria=precision

	func actuar(c: Campo) -> void:
		if c.zona==1 and c.puede_adelantar: c.adelantar()
		if c.paso%60==0:
			var antes := c.oro
			if (c.reclutas>=2 and c.nivel==1) or (c.reclutas>=4 and c.nivel==2):
				c.mejorar()
			elif c.reclutas<c.LIMITE:
				c.reclutar(lista[c.reclutas])
			elif c.nivel_defensa<3 or c.escuderos<1:
				c.mejorar_defensa()
			gasto+=antes-c.oro
		apoyo.actuar(c,"apoyo",1,punteria)

	func campamento(r) -> void:
		# Decisiones simuladas en memoria, una de cada categoría por parada.
		r.comprar()
		if not r.adquirir("ejercito"): r.adquirir("artilleria")
		for rama in ["motor","blindaje","arma","capacidad"]:
			if r.mejorar_convoy(rama): break

var control := OS.get_cmdline_user_args().has("--sin-legado")
var cuentas: Array[Array] = []
var resultados: Array[PackedStringArray] = []

func _initialize() -> void:
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	for semilla in SEMILLAS:
		for ruta in PLANTILLAS:
			for precision in PUNTERIAS:
				cuentas.append([semilla,ruta,precision])
	resultados.resize(cuentas.size())
	if OS.get_cmdline_user_args().has("--muestra"):
		_cuenta(0)
		print(CABECERA)
		for fila in resultados[0]: print(fila)
		return quit(int(resultados[0].is_empty()))
	# Cada cuenta es independiente. Las tres expediciones de la misma cuenta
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
	var archivo := FileAccess.open("res://../plan/c207_control.csv" if control else "res://../plan/c207.csv",FileAccess.WRITE)
	if archivo==null or not archivo.store_string("\n".join(salida)+"\n"): return quit(1)
	archivo.close()
	print("C207 OK · ",cuentas.size()," cuentas · ",cuentas.size()*3," expediciones · ",salida.size()-1," batallas")
	quit(0)

func _cuenta(i: int) -> void:
	var perfil := cuentas[i]
	var r := Reservas.new()
	var filas := PackedStringArray()
	for expedicion in range(1,4):
		if control: r=Reservas.new()
		var semilla: int = perfil[0]+10007*(expedicion-1)
		var c := Referencia.new()
		c.pasivas=false # Referencia de tres zonas anterior a C20.9.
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
			var piloto := Piloto.new(semilla,perfil[1],perfil[2])
			while not c.fin and c.paso<10800:
				piloto.actuar(c)
				c.avanzar()
			if not c.fin or c.oro<0 or not r.resolver(c): return
			var botin := mini(c.bajas,c.JEFE)+int(c.bajas==c.TOTAL)*30
			if c.oro!=oro_inicial+c.oro_convoy+botin+c.bonus+c.oro_madera-piloto.gasto:
				push_error("Descuadre de oro en %s, expedición %d, zona %d"%[perfil,expedicion,zona])
				return
			var ganadas_h := r.herramientas-h
			var ganados_m := r.meritos-m
			piloto.campamento(r)
			if r.herramientas<0 or r.meritos<0: return
			var fila := perfil+[expedicion,zona,semilla+zona-1,int(c.victoria),c.bajas,c.brechas,c.paso,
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
			fila.append("|".join(plantilla))
			if fila.size()!=CABECERA.split(",").size(): return
			filas.append(",".join(PackedStringArray(fila)))
			if not c.victoria: break
	resultados[i]=filas
	print("Cuenta ",perfil," · ",filas.size()," batallas")
