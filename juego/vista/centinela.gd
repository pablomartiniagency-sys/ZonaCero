extends RefCounted
## Pixel art por piezas. Las coordenadas de cada anclaje corresponden al atlas del Voluntario.
const COLORES := {
	"#":"090f1c","d":"16233a","b":"304764","s":"57768e","l":"91b6c4",
	"i":"d3e2d9","w":"fff5cc","g":"e48c31","y":"ffce5c","m":"854126",
	"a":"20c8dc","c":"a5ffff","r":"cd342d","R":"ff6936","v":"7c2032"
}
const PIEZAS := {
	"pelo":[190,-20,150,132,[
		".......##########.......",
		".....##illiiiiiii##.....",
		"....#liiiwwwwwwwwii#....",
		"...#sliiiiyggyiiiiii#...",
		"..#bslliiiyggyiwwwwii#..",
		"..#bsslillggggliiiiiil#.",
		".#dbbssllsbbbbssllllll##",
		".#dbbbssdd##############",
		".#d####d##aacccccccca#..",
		"##d#ssb##daaaacccaaa#...",
		"#bd#bls#dddbaaaaaabb#...",
		"#dd#bbb#dsbdddddddd#....",
		".###ddd#bbbl######s#....",
		"..######dbslis#dds#.....",
		"...#bdbddblils#dbs#.....",
		"....#bd###slii#dd#......",
		".....##vrv#sllsb#.......",
		".....#vrrrv#####........",
		"......#vrrrvv#..........",
		".......######..........."]],
	"brazo":[181,90,90,83,[
		"....########....",
		"..##lliiwwwi##..",
		".#lsliiwwwwiil#.",
		"#bslliiilllllsb#",
		"#bssbbbbbbbbbsb#",
		"#bbyyddddddyybb#",
		"#dbbgyyyyyygbbd#",
		"#dbbbdgyygdbbbd#",
		"#dbbyyddddyybbd#",
		".#dbbgyyyygbbd#.",
		".#ddbbdggdbbdd#.",
		"..#dsbbbbbbsd#..",
		"...##ssbbss##...",
		".....######....."]],
	"cuerpo":[164,110,122,147,[
		"..###########...",
		".#bllssbbbssl#..",
		".#sliisbsllli#..",
		"#sslilbbllllis#.",
		"#dbssdbbbsssbdb#",
		"#bdddbbbbbdddbb#",
		"#slllbbbbllllsb#",
		"#bsssbdddbsssb#.",
		"#dbbbdllldbbbd#.",
		".#sssdsssdsss#..",
		".#bbbdsssdabb#..",
		".#ddd#####ddd#..",
		".#sbl#yyy#lbs#..",
		".#bdb#ggg#bdb#..",
		"#sbsb#####bsbs#.",
		"#sbdbdbbbdbdbs#.",
		"#bbdbdbbbdbdbb#.",
		".#############.."]],
	"antebrazo":[288,119,63,48,[
		"..#########",
		".#bsllilii#",
		"#bsslllbbb#",
		"#dbbbdaaab#",
		"#ddsbdbbb#.",
		"#bbsbbsbd#.",
		".########.."]],
	"muslo":[149,315,65,58,[
		"..#######..",
		".#lliliil#.",
		"#bssllllsb#",
		"#dbbbbbbbd#",
		"#ddssbbssd#",
		".#dbsggsd#.",
		"..#bbbbd#..",
		"...#####..."]]
}
static var texturas := {}
func _init() -> void:
	if not texturas.is_empty(): return
	for id in PIEZAS:
		var filas: Array = PIEZAS[id][4]
		var imagen := Image.create(filas[0].length(),filas.size(),false,Image.FORMAT_RGBA8)
		for y in filas.size():
			for x in filas[y].length():
				var clave: String = filas[y][x]
				if clave!=".": imagen.set_pixel(x,y,Color(COLORES[clave]))
		imagen.resize(imagen.get_width()*6,imagen.get_height()*6,Image.INTERPOLATE_NEAREST)
		imagen.generate_mipmaps()
		texturas[id] = ImageTexture.create_from_image(imagen)

func pintar(c: CanvasItem, id: String, tinta: Color) -> void:
	var r: Array = PIEZAS[id]
	c.draw_texture_rect(texturas[id],Rect2(r[0],r[1],r[2],r[3]),false,tinta)

func capa(c: CanvasItem, tinta: Color) -> void:
	for pieza in [
		["#", [222,78,194,61,141,95,108,159,51,221,68,227,29,270,90,252,116,260,157,221,183,163,227,107]],
		["v", [214,80,170,104,121,172,46,259,92,241,114,252,147,206,190,145]],
		["r", [210,81,192,68,144,99,114,164,64,218,87,212,51,251,119,201,156,143]],
		["R", [195,69,146,101,109,170,151,119,211,79]],
		["r", [177,133,109,242,135,222,159,186]],
		["g", [63,236,100,221,114,229,144,200,138,215,115,239,99,231,51,249]]]:
		var puntos := PackedVector2Array()
		for i in range(0,pieza[1].size(),2):
			puntos.append(Vector2(pieza[1][i],pieza[1][i+1]))
		c.draw_colored_polygon(puntos,Color(COLORES[pieza[0]])*tinta)
