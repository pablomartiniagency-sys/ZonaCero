extends SceneTree
## Una cuenta aislada por pareja perfil/semilla, sin acceder a guardados.
const Campo := preload("res://../pruebas/c20_pinar_campo.gd")
const Ordenes := preload("res://../pruebas/c20_ordenes.gd")
const Reservas := preload("res://../pruebas/c20_reservas.gd")
const PERFILES := {
	"ejercito":["peloton",6,"alta"],
	"artilleria":["torreta",1,"alta"],
	"mixto":["mixto",6,"media"],
	"control":["mixto",6,"media"],
	"pausado":["mixto",12,"baja"],
	"novato":["peloton",12,"alta"],
	"novato_control":["peloton",12,"alta"]
}

func _init() -> void:
	_ejecutar()

func _ejecutar() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or not PERFILES.has(args[1]): return _error("Se espera archivo, perfil y semilla")
	var perfil := args[1]
	var base := int(args[2])
	var r := Reservas.new()
	var filas := []
	for i in 20:
		# La semilla de la expedición depende del intento, nunca del resultado anterior.
		var semilla := base + i * 1009
		var c := Campo.new()
		c.iniciar(semilla)
		var h := r.herramientas
		var v := r.meritos
		var zonas := []
		for zona in [1,2]:
			if zona==2:
				semilla+=1
				var saldo := c.oro
				var vivos := c.aliados
				var torre := c.nivel
				if not c.piedralba(semilla) or saldo!=c.oro or vivos!=c.aliados or torre!=c.nivel:
					return _error("Se rompió el enlace entre zonas")
			if c.zona!=zona or not r.iniciar(c): return _error("Inicio inválido")
			var defensa := _defensa(c,semilla,PERFILES[perfil])
			if defensa.is_empty() or not r.resolver(c): return _error("Defensa inválida %s %d Z%d" % [perfil,semilla,zona])
			h+=c.herramientas
			v+=c.meritos
			if r.herramientas!=h or r.meritos!=v: return _error("Descuadre de premios")
			zonas.append(defensa)
			if not c.victoria: break
		# El bot toma sus decisiones en el campamento, después de la expedición.
		# Una compra por moneda como máximo, aplicable a partir del intento siguiente.
		if perfil not in ["control","novato_control"]:
			if perfil!="novato": _comprar(r,"aserradero",r.herramientas)
			var rama := "ejercito" if perfil=="novato" else perfil
			if perfil in ["mixto","pausado"]:
				rama="ejercito" if r.ejercito<=r.artilleria else "artilleria"
			_comprar(r,rama,r.meritos)
		filas.append({"zonas":zonas,"herramientas":r.herramientas,"veterania":r.meritos,
			"gasto_h":h-r.herramientas,"gasto_v":v-r.meritos,
			"ejercito":r.ejercito,"artilleria":r.artilleria,"aserradero":r.aserradero})
	var salida := FileAccess.open(args[0],FileAccess.WRITE)
	if not salida: return _error("No se pudo escribir la muestra")
	salida.store_string(JSON.stringify({"perfil":perfil,"semilla":base,"intentos":filas}))
	salida.close()
	quit()

func _comprar(r:Reservas,rama:String,saldo:int) -> void:
	var coste := r.coste(rama)
	if coste<=0 or coste>saldo: return
	if not r.adquirir(rama): return _error("Compra rechazada "+rama)
	var restante := r.herramientas if rama=="aserradero" else r.meritos
	if saldo-restante!=coste: _error("Precio incorrecto "+rama)

func _defensa(c:Campo,semilla:int,perfil:Array) -> Dictionary:
	var bot := Ordenes.new(semilla)
	var inicial := c.oro
	var gasto := 0
	var periodo:int=perfil[1]*60
	while not c.fin and c.paso<10800:
		if c.paso%periodo==0:
			var tropas := c.reclutas
			var nivel := c.nivel
			var precio := c.precio
			var mejora := c.precio_torreta
			bot.actuar(c,perfil[0],perfil[1],perfil[2])
			if c.reclutas>tropas: gasto+=precio
			if c.nivel>nivel: gasto+=mejora
		elif perfil[0]!="peloton":
			bot.actuar(c,perfil[0],perfil[1],perfil[2])
		c.avanzar()
	if not c.fin or c.victoria!=(c.aliados>0 and c.bajas==c.TOTAL): return {}
	if c.oro<0 or c.oro+gasto!=inicial+c.bonus+c.oro_madera+mini(c.bajas,c.JEFE)+30*int(c.bajas==c.TOTAL): return {}
	return {"victoria":c.victoria,"bajas":c.bajas,"pasos":c.paso,"vivos":c.aliados,"brechas":c.brechas,
		"oro":c.oro,"gasto":gasto,"madera":c.oro_madera,"bonus":c.bonus,"apoyo":c.total_apoyo()}

func _error(texto:String) -> void:
	push_error(texto)
	quit(1)
