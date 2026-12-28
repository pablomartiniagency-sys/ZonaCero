extends SceneTree
## Proyección de estrés. Los catálogos y los hitos son de Godot. El combate es agregado.
const V := preload("res://../pruebas/f01_v21.gd")
const D := preload("res://simulacion/descubrimiento.gd")
const C := preload("res://datos/mejoras_campamento.gd")
const T := preload("res://datos/tecnologia.gd")
const Vet := preload("res://datos/veterania.gd")
const Estrellas := preload("res://datos/constelacion_campamento.gd")
const Base := preload("res://datos/base.gd")
const COSTE_DISTINTIVO := 24
const PERFILES := ["reclutar","equipar","fortificar","ordenes","reserva","especialista","excedente"]
var filas := []
var m: V.Hitos
var clases: D
var camp: C
var cielo: Estrellas
var niveles: int
var distintivos: int

func otros_gastos() -> int:
	# Las doctrinas de tecnología ya son nodos. Las del Campamento se cobran con sus obras.
	return clases.componentes_gastados() + camp.componentes_gastados() + cielo.componentes_gastados() + distintivos * COSTE_DISTINTIVO

func herramientas() -> int:
	return m.componentes_disponibles(otros_gastos())

func meritos() -> int:
	return m.meritos_disponibles() - cielo.meritos_gastados()

func comprar_distintivo() -> bool:
	# Colección opcional sin ventaja de combate. Preservar todas las compras futuras.
	if m.tecnologias.size() != T.NODOS.size() or clases.conocidas.size() != D.ORDEN.size(): return false
	if camp.doctrinas.size() != C.DOCTRINAS.size(): return false
	var reserva := 0
	for id in Estrellas.ESTRELLAS:
		if not cielo.esta_encendida(id): reserva += int(Estrellas.ESTRELLAS[id].componentes)
	for id in C.OBRAS_ORDEN:
		var era := int(C.OBRAS[id].era_otorga)
		if id not in camp.obras and (era <= 0 or era > m.zonas_liberadas / 3):
			reserva += int(C.OBRAS[id].coste)
	if herramientas() < COSTE_DISTINTIVO + reserva: return false
	distintivos += 1
	return true

func invertir(perfil: String, zona: int) -> void:
	# Políticas de compra de cuentas sintéticas, sin acceso a guardados.
	var era := maxi(camp.nivel_era(), mini(3, m.zonas_liberadas / 3))
	if perfil == "fortificar":
		for obra in C.OBRAS_ORDEN:
			if obra not in camp.obras: camp.construir_obra(obra, herramientas(), era)
	clases.descubrir_siguiente(herramientas(), zona * 60)
	if m.tecnologias.size() < T.NODOS.size():
		var externos := otros_gastos()
		for id in T.NODOS:
			if m.investigar(id, externos).ok: break
	var disponible_h := herramientas()
	for obra in C.OBRAS_ORDEN:
		if camp.construir_obra(obra, disponible_h, era).ok: break
	disponible_h = herramientas()
	for id in C.DOCTRINAS_ORDEN:
		if camp.desbloquear_doctrina(id, disponible_h).ok: break
	# Las obras históricas usan puntos de obra propios, ajenos a los tres saldos.
	for obra in Base.ORDEN:
		if m.construir_obra(obra).ok: break
	# Dividir los méritos ganados en dos presupuestos y reservar el sobrante de
	# cada rama entre visitas. Al completar una rama, liberar el presupuesto.
	var para_estrellas := m.meritos_totales() / 2
	var limite := meritos()
	if niveles < Vet.CLASES.size() * 3 * Vet.COSTES.size():
		limite = mini(limite, para_estrellas - cielo.meritos_gastados())
	if limite > 0:
		disponible_h = herramientas()
		for id in Estrellas.ESTRELLAS:
			if cielo.comprar(id, limite, disponible_h).ok: break
	var disponible := meritos()
	if cielo.encendidas.size() < Estrellas.ESTRELLAS.size():
		disponible -= para_estrellas - cielo.meritos_gastados()
	if disponible <= 0: return
	for clase in clases.conocidas:
		for rama in Vet.RAMAS[clase]:
			var nivel := m.nivel_veterania(clase, rama.id)
			if nivel >= Vet.COSTES.size() or Vet.coste_nivel(nivel) > disponible: continue
			var compra := m.comprar_veterania(clase,rama.id,maxi(zona,m.zonas_liberadas))
			if compra.ok:
				niveles += 1
				disponible -= int(compra.coste)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var base = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	for semilla in [19026,20261,7741]:
		for perfil in PERFILES:
			m = V.Hitos.new()
			clases = D.new()
			camp = C.new()
			cielo = Estrellas.new()
			niveles = 0
			distintivos = 0
			for i in range(1,21): simular(perfil,semilla,i,base[str(semilla)])
	var salida := FileAccess.open(args[1],FileAccess.WRITE)
	salida.store_string(JSON.stringify(filas))
	salida.close()
	quit()

func simular(perfil: String, semilla: int, i: int, base: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla+i-1
	var h := herramientas()
	var v := meritos()
	var hc := int(m.componentes_totales())
	var vc := int(m.meritos_totales())
	var f := {"perfil":perfil,"semilla":semilla,"intento":i,"victoria":false,"gasto":0,"ingresos":0,
		"gasto_reclutas":0,"gasto_equipo":0,"gasto_mando":0,"ordenes":0,"gasto_ordenes":0,"golpes":0,
		"caidos":0,"duracion_s":0,"decisiones":0,"hueco_s":0,"bajas_frente":0,"bajas_mando":0,"monedas":30,"perdidas":0,
		"gasto_excedente":0}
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
		# Aproximación agregada. Una mejora táctica activa y cada estrella comprada
		# pesan como un nivel de Veteranía. Las doctrinas de tecnología ya cuentan.
		var mejoras := niveles + cielo.encendidas.size() - 1 + int(not camp.doctrina_activa.is_empty())
		var fuerza: float = 0.94 + 0.014*m.tecnologias.size()+0.013*mejoras+0.013*camp.obras.size()+0.012*clases.conocidas.size()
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
	if perfil == "excedente" and f.victoria and comprar_distintivo():
		f.gasto_excedente = COSTE_DISTINTIVO
	f.gasto = f.gasto_reclutas+f.gasto_equipo+f.gasto_mando+f.gasto_ordenes
	f.componentes = herramientas()
	f.meritos = meritos()
	f.gana_componentes = m.componentes_totales()-hc
	f.gana_meritos = m.meritos_totales()-vc
	f.gasto_componentes = h+f.gana_componentes-f.componentes
	f.gasto_meritos = v+f.gana_meritos-f.meritos
	f.tecnologias = m.tecnologias.size()
	f.obras = camp.obras.size()
	f.clases = clases.conocidas.size()
	f.veterania = niveles
	f.estrellas = cielo.encendidas.size() - 1
	f.doctrinas = camp.doctrinas.size()
	f.doctrinas_tecnologia = m.doctrinas_investigadas().size()
	f.obras_base = m.obras_base.size()
	f.distintivos = distintivos
	filas.append(f)
