extends RefCounted
## Pixel art por piezas. Las coordenadas de cada anclaje corresponden al atlas del Voluntario.
const COLORES := {
	"#":"090f1c","d":"16233a","b":"304764","s":"57768e","l":"91b6c4",
	"i":"d3e2d9","w":"fff5cc","g":"e48c31","y":"ffce5c","m":"854126",
	"a":"20c8dc","c":"a5ffff","r":"cd342d","R":"ff6936","v":"7c2032"
}
const NOMBRES := {
	"pulso":"Muñequera de tiro", "fusil":"Carabina con mira", "ritmo":"Brazal de cadencia",
	"blindaje":"Chaleco y cinturón", "bastion":"Mochila blindada", "placas":"Hombrera y rodilleras",
	"punta":"Cartuchera de muslo", "letal":"Caja de munición", "tungsteno":"Cañón reforzado",
	"centinela":"Casco, visor y capa"
}
const PIEZAS := {
	"pulso":[280,114,84,59,[
		"...###########",
		"..#wsliwwiisb#",
		".#ylbbsssbbbd#",
		"#gybd#ddd###b#",
		"#yyb#daaccc#b#",
		"#ggb#daaabb#b#",
		"#mybd######bd#",
		"#bgylbssbbbd#.",
		".#bbgdbbbdd#..",
		"..#########..."]],
	"ritmo":[250,108,38,63,[
		".######",
		"#RRRRr#",
		"#Rrrrv#",
		"#RRRrv#",
		"#rgggr#",
		"#ywyyg#",
		"#yggrr#",
		"#rrrvv#",
		"#rrrv#.",
		"#vvvr#.",
		".####.."]],
	"mira":[293,66,74,40,[
		"###########..",
		"#gwwyyyygs##.",
		"#bbbbbbbasl##",
		"#dsssbbbaccc#",
		"#gddddddaaa##",
		"###b##b#####.",
		"..#ssss#.....",
		"..######....."]],
	"cinturon":[171,224,116,53,[
		"###################",
		"#sslsllliiillllsls#",
		"#dbbdbbb###bbbbdbb#",
		"#dssdbb#ygy#bbsdsb#",
		"#bllsdb#yby#dlsslb#",
		"#bssbdb#ggg#dbbsbb#",
		"#bddbdbb###bbdddbb#",
		".#################."]],
	"bastion":[87,65,99,194,[
		"....##..........",
		"....#c#.........",
		"....#a#.........",
		"....#d#.........",
		"....#d#.........",
		"....#d#.........",
		"....#d#..#####..",
		"...######sllss#.",
		"..#lliiwwiilllb#",
		".#lsbbbbbbbbbbb#",
		"#llbaaccaaabssb#",
		"#sbbddddddddbbb#",
		"#b############d#",
		"#b#bsllliilsb#d#",
		"#b#bbssslssbb#d#",
		"#b#bddddddddb#d#",
		"#s#sbbbacbbbs#d#",
		"#s#sbbbacbbbs#d#",
		"#s#saaccccaas#d#",
		"#s#sbbbacbbbs#d#",
		"#s#sbbbabbbbs#d#",
		"#b#bddddddddb#d#",
		"#b#bbbsssssbb#d#",
		"#b############d#",
		"#dssssslyyylsb##",
		".#blllsbbbbbbb#.",
		".#bbbbbbbbbbbd#.",
		"..############.."]],
	"punta":[144,256,88,58,[
		"..#..#..#..#..#..",
		".#w##w##w##w##w#.",
		".#y##y##y##y##y#.",
		"#igiigiigiigiigi#",
		"#mggmggmggmggmgg#",
		"#bbbbbbbbbbbbbbb#",
		"#ddbddbddbddbddb#",
		"#bggbggbggbggbgg#",
		"#byybyybyybyybyy#",
		".###############."]],
	"letal":[74,183,87,82,[
		"..############..",
		".#RggRRRRRRggR#.",
		"#RyggrrrrrrggyR#",
		"#Rgggrrrrrrgggr#",
		"#r############v#",
		"#r#drrrwwrrrd#v#",
		"#r#drrwyywrrd#v#",
		"#v#drrryyrrrd#v#",
		"#v#drrwyywrrd#v#",
		"#v#drrryyrrrd#v#",
		"#v############v#",
		".#ggvvvvvvvvgg#.",
		".##############."]],
	"tungsteno":[382,72,56,36,[
		".#############",
		"#lllililliiss#",
		"#bbbbbbbbdbdb#",
		"#daaacaac#c#c#",
		"#baaaabbb#a#a#",
		"#dbbbbbbdbdbd#",
		".#############"]],
	"canal":[371,98,86,36,[
		".#################",
		"#iiliiillssllllls#",
		"#sbbbbbbbbbdbdbdb#",
		"#baacccccca#c#c#c#",
		"#baaaaaaaab#a#a#a#",
		"#dbbbbbbbbdbdbdbd#",
		".#################"]],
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
	"rodilla":[285,316,61,58,[
		"..#######..",
		".#lliliil#.",
		"#bssllllsb#",
		"#dbbbbbbbd#",
		"#ddssbbssd#",
		".#dbsggsd#.",
		"..#bbbbd#..",
		"...#####..."]],
	"greba":[132,353,68,79,[
		"....########",
		"...#blllisb#",
		"..#bsllibbd#",
		"..#dbbsbbd#.",
		"..#dbgwybd#.",
		".#bssggbd#..",
		".#sibbbdd#..",
		".#sbbbdb#...",
		"#bdbbbbd#...",
		"#sliissb#...",
		"#ddbbbd#....",
		".######....."]],
	"greba2":[280,350,62,77,[
		"########..",
		"#bliiils#.",
		"#bbsills#.",
		"#dbbsbbd#.",
		".#dgywgb#.",
		".#dbggbb#.",
		".#dbbsll#.",
		".#dbbbbs#.",
		".#dbbbbbs#",
		".#bssills#",
		"..#bbbbbd#",
		"...######."]],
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
		var imagen := Image.create(filas[0].length()*4,filas.size()*4,false,Image.FORMAT_RGBA8)
		for y in filas.size():
			for x in filas[y].length():
				var clave: String = filas[y][x]
				if clave==".": continue
				# Biselado y pequeños reflejos fijos, sin tocar el generador aleatorio de la partida.
				var tono := Color(COLORES[clave])
				var borde: bool = y==0 or filas[y-1][x]!=clave
				var sombra: bool = y==filas.size()-1 or filas[y+1][x]!=clave
				for dy in 4:
					for dx in 4:
						var col: int = x*4+dx
						var fila := y*4+dy
						var grano: int = (col*137+fila*79+col*fila*3)%29
						var luz := .01*(grano%9-5)
						if borde and dy==0: luz+=.17 if dx>0 else .06
						if sombra and dy==3: luz-=.26
						if (col+fila*2)%43<2 and clave in ["s","i","l","b","g"]: luz+=.14
						if clave=="#": luz=0.
						var punto := tono.lightened(luz) if luz>0 else tono.darkened(-luz)
						imagen.set_pixel(col,fila,punto)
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
		["v", [193,92,137,135,90,201,133,164,108,196,159,153]],
		["R", [121,187,94,200,58,247,110,211,82,222]],
		["g", [63,236,100,221,114,229,144,200,138,215,115,239,99,231,51,249]]]:
		var puntos := PackedVector2Array()
		for i in range(0,pieza[1].size(),2):
			puntos.append(Vector2(pieza[1][i],pieza[1][i+1]))
		c.draw_colored_polygon(puntos,Color(COLORES[pieza[0]])*tinta)
