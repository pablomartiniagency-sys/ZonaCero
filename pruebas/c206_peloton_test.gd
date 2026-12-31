extends SceneTree
## Los grupos visuales conservan los centros de colisión, los anclajes y el azar de combate.
const Bastion := preload("res://../pruebas/f03_campo.gd")
const Pinar := preload("res://../pruebas/c20_pinar_campo.gd")
const Peloton := preload("res://../pruebas/c204_peloton.gd")
var equipo := Peloton.new()

func _comprobar(s: Bastion, cantidad: int) -> bool:
	var original := s.puestos.duplicate()
	var estado := s.azar.state
	equipo._preparar(s)
	if equipo._orden.size()!=cantidad: return false
	var minimo := INF
	for d in cantidad:
		var pie := equipo._pies[d]
		if pie.distance_to(original[d]) > 30.001: return false
		for j in d:
			minimo=minf(minimo,pie.distance_to(equipo._pies[j]))
		var inicio := equipo.origen(s,d)
		s.ultimo[d]=s.paso
		var tiro := equipo.origen(s,d)
		if tiro.x>=inicio.x or tiro.y>=inicio.y or equipo._pies[d]!=pie: return false
		s.paso+=8
		if not equipo.origen(s,d).is_equal_approx(inicio): return false
	if cantidad>1: print(cantidad," tropas · distancia mínima ",minimo)
	return minimo>42. and original==s.puestos and estado==s.azar.state

func _initialize() -> void:
	var bosque := preload("res://../pruebas/c20_pinar_terreno.gd").new()
	var convoy := preload("res://../pruebas/c205_convoy.gd").new()
	for grupo in [bosque.poses,bosque.madera,bosque.metal,bosque.sacos,equipo.rodillas,convoy.vehiculos,convoy.armas]:
		for tex in grupo:
			if not tex:
				push_error("Falta arte del convoy")
				return quit(1)
	for tex in equipo.rodillas:
		if tex.get_size()!=Vector2(256,256): return quit(1)
	equipo.altura=98.
	if not _comprobar(Bastion.new(),80): return quit(1)
	var s := Pinar.new()
	s.iniciar(19026)
	equipo.altura=165.
	if not _comprobar(s,1): return quit(1)
	var fundador := equipo._pies[0]
	s.oro=1000
	for clase in 6:
		if not s.reclutar(clase) or not _comprobar(s,clase+2): return quit(1)
		if equipo._pies[0]!=fundador: return quit(1)
	s.iniciar(19026)
	if not _comprobar(s,1): return quit(1)
	print("C20.6 · Formación y disparos OK")
	quit(0)
