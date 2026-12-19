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
