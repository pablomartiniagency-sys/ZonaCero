extends SceneTree
## El mismo recorrido funciona en el proyecto y en el ejecutable de Windows.
func _initialize() -> void:
	root.add_child.call_deferred(preload("res://pruebas/flujo07.gd").new())
