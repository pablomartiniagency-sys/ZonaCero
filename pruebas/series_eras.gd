extends SceneTree
const Suite=preload("res://pruebas/corredores.gd")
func _initialize():
	var carpeta:=ProjectSettings.globalize_path("res://../capturas")
	DirAccess.make_dir_recursive_absolute(carpeta)
	var archivo:=FileAccess.open(carpeta.path_join("C02-mediciones.csv"),FileAccess.WRITE)
	if not archivo:
		push_error("No se pudo escribir la serie de Las Eras")
		quit(1)
		return
	var campos=["semilla","inicio","tipo","primer_corredor","rifle","golpes","contactos","muro","vida","bajas","rapidos","saldo","fin"]
	archivo.store_csv_line(campos)
	for modo in 3:
		var golpes=0
		var victorias=0
		var tarde=0
		var tope=0
		for i in 24:
			var r=Suite.medir(127,19028+i,modo)
			golpes+=r.golpes
			if r.fin=="despejado": victorias+=1
			if modo and (r.rifle<0 or r.rifle>=r.primer_corredor): tarde+=1
			tope=maxi(tope,r.rifle)
			archivo.store_csv_line(campos.map(func(c):return str(r[c])))
		print(modo,"     golpes ",golpes,"     victorias ",victorias,"    tarde ",tarde,"   tope ",tope)
	archivo.close()
	quit()
