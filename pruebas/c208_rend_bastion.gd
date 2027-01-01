extends "res://../pruebas/c204_bastion.gd"
## Reutiliza el ensayo de 80 contra 3000 con su recuento de bajas únicas.
func _initialize() -> void:
	if DisplayServer.get_name() == "headless" or not medir:
		push_error("Usa --disable-vsync y -- --medir --camara=tactica.")
		return quit(1)
	super()

func _resumen(etiqueta: String, serie: PackedFloat64Array) -> void:
	if etiqueta == "total":
		var otros := PackedFloat64Array()
		for i in serie.size(): otros.append(serie[i] - simulacion[i])
		super("bastion_resto", otros)
	super("bastion_" + etiqueta, serie)
