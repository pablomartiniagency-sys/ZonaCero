extends "res://../pruebas/f03_fortificacion.gd"
## La suspensión y el arma comparten el eje de la caja. Las posiciones se
## calculan por paso, también en pausa y a distintas velocidades de vídeo.
const EJE := Vector2(768,200)
var vehiculos: Array[Texture2D] = []
var armas: Array[Texture2D] = []
var fase := 1
# En C20 el chasis permanente se separa de la torreta de la expedición.
var chasis := 0
var escala_auto := .49
var _huella := PackedVector2Array()

func _init() -> void:
	_huella.resize(24)
	for i in _huella.size():
		_huella[i] = Vector2.from_angle(i*TAU/_huella.size())*Vector2(425,65)
	for i in range(1,5):
		var carpeta := "c204_arte" if i in [1,4] else "c205_arte"
		var ruta := ProjectSettings.globalize_path("res://../taller/%s/camioneta_%d.png"%[carpeta,i])
		var tex: Texture2D
		if FileAccess.file_exists(ruta):
			var img := Image.load_from_file(ruta)
			if img and img.get_size()==Vector2i(1024,640) and img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().has_area():
				tex=ImageTexture.create_from_image(img)
		vehiculos.append(tex)
		var arma := Image.load_from_file(ProjectSettings.globalize_path("res://../taller/c205_arte/torreta_%d.png"%i))
		armas.append(ImageTexture.create_from_image(arma))

func iluminar(fondo: CanvasItem) -> void:
	var luz := ShaderMaterial.new()
	luz.shader = Shader.new()
	luz.shader.code = """
shader_type canvas_item;
void fragment(){
	float sol = smoothstep(.08,.98,1.-UV.y)*(.9-.42*UV.x);
	COLOR.rgb *= mix(vec3(.92,.94,1.),vec3(1.18,1.04,.93),sol);
}
"""
	fondo.material = luz

func _suspension(a: RefCounted) -> Vector2:
	var edad: int = a.paso-a.rafaga
	var golpe := maxf(0.,1.-edad/13.)
	return Vector2(-4.*golpe, sin(a.paso*.32)*.65+sin(edad*.63)*golpe*4.)*(escala_auto/.49)

func carroceria(c: CanvasItem,a: RefCounted) -> void:
	var i := (chasis if chasis else fase)-1
	while i>0 and not vehiculos[i]: i-=1
	if not vehiculos[i]: return
	var origen := pivote_torre-EJE*escala_auto
	c.draw_set_transform(origen+Vector2(524,575)*escala_auto,-.055,Vector2.ONE*escala_auto)
	c.draw_colored_polygon(_huella, Color("0d1218a8"))
	c.draw_set_transform(Vector2.ZERO)
	var p := origen+_suspension(a)
	c.draw_texture_rect(vehiculos[i],Rect2(p,Vector2(1024,640)*escala_auto),false)
	for faro in [Vector2(165,396),Vector2(354,399)]:
		_brillo(c,p+faro*escala_auto,72*escala_auto,Color("ffb64f66"))

func torreta(c: CanvasItem,a: RefCounted) -> void:
	var tipo := clampi(fase-1,0,3)
	var edad: int = a.paso-a.rafaga
	var activo := edad<3
	var meta: Vector2 = a.destino if activo else a.objetivo
	var eje := pivote_torre+_suspension(a)
	var escala := .96*escala_auto
	var extremo := Vector2(307,-105)*escala
	var angulo := clampf((meta-eje).angle()-extremo.angle(),-.85,1.1)
	var origen := eje-Vector2(maxf(0.,1.-edad/7.)*16.*escala_auto,0).rotated(angulo)
	c.draw_set_transform(origen,angulo)
	c.draw_texture_rect(armas[tipo],Rect2(-Vector2(176,208)*escala,Vector2(512,256)*escala),false)
	if activo:
		_brillo(c,extremo,96.,Color("ffb64faf"))
		Vfx.fogonazo(c,extremo,3,95.+tipo*18.)
	c.draw_set_transform(Vector2.ZERO)
	if a.enfriando: _brillo(c,eje,87.,Color("ff42187d"))
	if activo:
		var boca := origen+extremo.rotated(angulo)
		c.draw_line(boca,meta,Color("ffb53562"),5.)
		c.draw_line(boca,meta,Color("fff3c8"),1.8)
		_brillo(c,meta,52.,Color("ffaf48bd"))
