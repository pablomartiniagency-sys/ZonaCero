extends SceneTree
## Proyección de estrés. Los catálogos y los hitos son de Godot. El combate es agregado.
const V := preload("res://../pruebas/f01_v21.gd")
const D := preload("res://simulacion/descubrimiento.gd")
const C := preload("res://datos/mejoras_campamento.gd")
const T := preload("res://datos/tecnologia.gd")
const Vet := preload("res://datos/veterania.gd")
const PERFILES := ["reclutar","equipar","fortificar","ordenes","reserva","especialista"]
var filas := []
var m
var clases
var camp
var niveles: int

func herramientas() -> int:
	return m.componentes_disponibles(clases.componentes_gastados() + camp.componentes_gastados())

func invertir(perfil: String, zona: int) -> void:
	# Políticas de compra de cuentas sintéticas, sin acceso a guardados.
	if perfil == "fortificar":
		for obra in C.OBRAS_ORDEN: camp.construir_obra(obra, herramientas())
	clases.descubrir_siguiente(herramientas(), zona * 60)
	for id in T.NODOS:
		if m.investigar(id, clases.componentes_gastados()+camp.componentes_gastados()).ok: break
	for obra in C.OBRAS_ORDEN:
		if camp.construir_obra(obra, herramientas()).ok: break
	for clase in clases.conocidas:
		for rama in Vet.RAMAS[clase]:
			if m.comprar_veterania(clase,rama.id,maxi(zona,m.zonas_liberadas)).ok: niveles += 1

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var base = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	for semilla in [19026,20261,7741]:
		for perfil in PERFILES:
			m = V.Hitos.new()
			clases = D.new()
			camp = C.new()
			niveles = 0
			for i in range(1,21): simular(perfil,semilla,i,base[str(semilla)])
	var salida := FileAccess.open(args[1],FileAccess.WRITE)
	salida.store_string(JSON.stringify(filas))
	salida.close()
	quit()

func simular(perfil: String, semilla: int, i: int, base: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla+i-1
	var h := herramientas()
	var v := int(m.meritos_disponibles())
	var hc := int(m.componentes_totales())
	var vc := int(m.meritos_totales())
	var f := {"perfil":perfil,"semilla":semilla,"intento":i,"victoria":false,"gasto":0,"ingresos":0,
		"gasto_reclutas":0,"gasto_equipo":0,"gasto_mando":0,"ordenes":0,"gasto_ordenes":0,"golpes":0,
		"caidos":0,"duracion_s":0,"decisiones":0,"hueco_s":0,"bajas_frente":0,"bajas_mando":0,"monedas":30,"perdidas":0}
	var inversion := 0.0
	var id := str(i)
	for j in 12:
		var z := j+1
		f.zona = z
		var b: Dictionary = base[j]
		if i>1 or j>0: invertir(perfil,z)
		var botin := int(b.ingresos-b.premio_lider)
		f.ingresos += botin
		f.monedas += botin
		var segundos := roundi(b.duracion_s)
		f.duracion_s += segundos
		var coste := 0
		if perfil in ["especialista","reserva"]:
			if j in [3,6,9]: coste += [0,160,420,950][j/3]
			coste += [0,40,90,180][j/3]
			coste = mini(coste,f.monedas)
			f.gasto_mando += coste
		f.monedas -= coste
		var presupuesto := mini(f.monedas,roundi((b.gasto_reclutas+b.gasto_equipo)*1.04))
		var equipo := roundi(presupuesto * (0.44 if perfil=="equipar" else 0.22))
		f.gasto_equipo += equipo
		f.gasto_reclutas += presupuesto-equipo
		f.monedas -= presupuesto
		inversion += presupuesto
		var pausa := ceili(b.hueco_s)
		var ordenes := 0
		if perfil=="ordenes":
			ordenes = mini(pausa/30,int(f.monedas)/20)
			f.ordenes += ordenes
			f.gasto_ordenes += ordenes*20
			f.monedas -= ordenes*20
		f.hueco_s = maxi(f.hueco_s,ceili(float(pausa)/(ordenes+1)))
		f.decisiones += int(b.decisiones)+ordenes
		var presion := [0.87,1.08,1.28,1.51][j/3] as float
		presion += 0.045*(j%3) + rng.randf_range(-0.09,0.09)
		var fuerza: float = 0.94 + 0.014*m.tecnologias.size()+0.013*niveles+0.013*camp.obras.size()+0.012*clases.conocidas.size()
		fuerza += 0.1*minf(1,inversion/maxf(1,b.acumulado))
		if perfil=="equipar": fuerza += 0.04 if j%3==2 else -0.02
		if perfil=="fortificar": fuerza += 0.035
		fuerza += 0.018*ordenes
		var riesgo := presion-fuerza
		var apoyo := rng.randf()<0.7 and perfil=="especialista" and coste>0
		if apoyo: riesgo -= 0.06
		f.golpes += maxi(0,roundi(10+riesgo*65))
		f.caidos += maxi(0,roundi(1+riesgo*6))
		f.bajas_frente += int(b.bajas_frente)
		if perfil=="especialista": f.bajas_mando += roundi(b.bajas_frente*0.10)
		if riesgo>0.0:
			m.registrar_derrota(z,id)
			f.perdidas = f.monedas
			f.monedas = 0
			break
		f.ingresos += int(b.premio_lider)
		f.monedas += int(b.premio_lider)
		if m.zonas_liberadas==12: m.registrar_jefe_postcampana(z%3==0,id+"_"+str(z))
		m.registrar_liberacion(z)
		if z==12:
			m.registrar_victoria_final(id)
			f.victoria = true
	f.gasto = f.gasto_reclutas+f.gasto_equipo+f.gasto_mando+f.gasto_ordenes
	f.componentes = herramientas()
	f.meritos = m.meritos_disponibles()
	f.gana_componentes = m.componentes_totales()-hc
	f.gana_meritos = m.meritos_totales()-vc
	f.gasto_componentes = h+f.gana_componentes-f.componentes
	f.gasto_meritos = v+f.gana_meritos-f.meritos
	f.tecnologias = m.tecnologias.size()
	f.obras = camp.obras.size()
	f.clases = clases.conocidas.size()
	f.veterania = niveles
	filas.append(f)
