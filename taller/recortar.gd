extends SceneTree
func _initialize():
	var catalogo = preload("res://atlas.gd").new()
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path(): quit(1)
	else: quit(0 if catalogo.exportar(args[0]) else 1)
