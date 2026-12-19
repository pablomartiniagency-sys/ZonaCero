extends RefCounted
## Píxeles enteros para que un mismo icono se reconozca en la ficha y en el saldo.
const MONEDA := [
	"    kkkkk    ","  kklllllkk  "," kllyyyyyylk "," klyooooyyyk ",
	"klyoyyyyoyyok","klyoyllyoyyok","klyoylyyoyyok","klyoyyyyoyyok",
	" kyyooooyyok "," koyyyyyyook ","  kkoooookk  ","    kkkkk    "]
const CORAZON := [
	" kkkkk kkkkk ","krwrrrkrrrrrk",
	"krwrrrrrrrrrk","krrrrrrrrrrrk","krrrrrrrrrrdk"," krrrrrrrrdk ",
	"  krrrrrrdk  ","   krrrrdk   ","    krrdk    ","     kdk     ","      k      "]
const BALA := [
	"    kkk    ","   kylyk   ","   kylyk   ","   kylyk   ","  kkkkkkk  ",
	"  koylyok  ","  koylyok  ","  koylyok  ","  koylyok  ","  kkkkkkk  ","  koooook  "]
const MARCA := ["          aa","         aaa","        aaa ","       aaa  ","aa    aaa   ","aaa  aaa    "," aaaaaa     ","  aaaa      ","   aa       "]
const PALETA := {"k":Color("241925"), "l":Color("fff9ad"), "y":Color("ffcd42"), "o":Color("c67820"),
	"r":Color("fa6262"), "d":Color("a33345"), "w":Color("ffceaf"), "a":Color("86f7cd")}

static func pintar(lienzo: CanvasItem, matriz: Array, centro: Vector2, escala: int) -> void:
	var inicio := (centro - Vector2(matriz[0].length(), matriz.size()) * escala * .5).round()
	for y in matriz.size():
		for x in matriz[y].length():
			var pixel: String = matriz[y][x]
			if pixel != " ":
				lienzo.draw_rect(Rect2(inicio + Vector2(x, y)*escala, Vector2.ONE*escala), PALETA[pixel])

static func fusil(lienzo: CanvasItem, origen: Vector2, escala: float) -> void:
	# La culata, el cajón y el cañón se dibujan también en la carta.
	var partes := [
		[0,0,31,16,"171725"],[2,2,25,11,"93502c"],[3,2,23,3,"e8a152"],
		[22,-4,45,17,"111722"],[31,8,11,15,"101623"],[34,11,5,9,"586477"],
		[62,0,23,7,"131823"],[64,1,18,2,"b1c2ce"],[74,-5,4,8,"18202a"],
		[25,-2,36,6,"657586"],[29,-2,29,2,"e3daca"],[43,5,20,6,"b45f31"],
		[31,-10,17,6,"141d27"],[32,-9,14,2,"a0c9d6"],[45,-9,4,4,"ffe9a8"]]
	for p in partes:
		lienzo.draw_rect(Rect2(origen+Vector2(p[0],p[1])*escala,Vector2(p[2],p[3])*escala),Color(p[4]))
