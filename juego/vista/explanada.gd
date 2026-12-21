extends Node2D
## Terreno estático. El lienzo conserva las órdenes incluso al mover la cámara.
const ALDEA=preload("res://arte/aldeas.png")
const PALETA=[Color("483934"),Color("57453b"),Color("644c3b"),Color("53463a"),Color("594137"),Color("463632")]
const HIERBA=[Color("82713b"),Color("989050"),Color("635f37"),Color("535231")]
var rng:=RandomNumberGenerator.new()

func _draw():
	rng.seed=401
	draw_rect(Rect2(0,0,1600,900),Color("383134"))
	draw_texture_rect_region(ALDEA,Rect2(0,72,1600,144),Rect2(0,0,1536,334),Color("f7ceac"))
	for i in 32:
		draw_rect(Rect2(0,180+2*i,1600,3),Color("ffb564",.23*(1.-i/32.)))
	for i in 1470:
		var x:=rng.randi_range(-100,1600)
		var y:=rng.randi_range(212,840)
		var w:=rng.randi_range(23,140)
		var c:Color=PALETA[rng.randi_range(0,5)]
		draw_rect(Rect2(x,y,w,12),c)
		draw_rect(Rect2(x+10,y-4,w-20,20 if y>240 else 6),c)
	for i in 3000:
		var x:=rng.randi_range(0,1600)
		var y:=rng.randi_range(215,835)
		draw_rect(Rect2(x,y,rng.randi_range(2,27),rng.randi_range(1,4)),Color("ffb26a32") if i%3==0 else Color("210e163c"))
	for x in [584,650,1234,1305]:
		for i in 95:
			var y:=217+i*7
			draw_rect(Rect2(x+sin(i*.1)*11,y,16,5),Color("301f2266"))
			draw_rect(Rect2(x+sin(i*.1)*11+3,y,10,2),Color("c79a5a43"))
	for i in 540:
		var x:=rng.randi_range(0,1600)
		var y:=rng.randi_range(216,826)
		if i<200: y=rng.randi_range(205,219)
		if i%4==0:
			draw_rect(Rect2(x-3,y,13,4),Color("271f25"))
			draw_rect(Rect2(x,y-2,9,4),Color("736157"))
			draw_rect(Rect2(x,y-3,6,2),Color("b09069"))
		else:
			draw_rect(Rect2(x-6,y,16,3),Color("18142677"))
			for j in 4:
				var h:=rng.randi_range(3,10)
				draw_rect(Rect2(x+j*3-5,y-h,3,h),HIERBA[j])
				draw_rect(Rect2(x+j*4-7,y-h-2,2,3),HIERBA[(j+1)%4])
	for i in 64:
		draw_rect(Rect2(0,205+10*i,1600,10),Color("101829",.15+i*.004))
		draw_rect(Rect2(0,70+12*i,1600,12),Color("30191e",.075))
		if i>=12:
			draw_rect(Rect2(0,70+12*i,538,12),Color("163351",minf(.38,(i-11)*.08)))
	for x in [0,1587]:
		for i in 24:
			draw_rect(Rect2(x+(i*4 if x==0 else -i*4),74,14,760),Color("0c121f",.085*(1.-i/24.)))
	for i in 18:
		draw_rect(Rect2(0,780+i*3,1600,3),Color("0c1421",i*.035))
	# Los travesaños separan el puesto fortificado del camino.
	for x in [526,571]:
		draw_rect(Rect2(x,236,4,559),Color("211d21"))
		draw_rect(Rect2(x,235,1,559),Color("e3985e"))
	for i in 10:
		var y:=265+i*56
		for j in 4:
			draw_rect(Rect2(515-j*3,y-12+j*4,4,4),Color("fbc07a5f"))
			draw_rect(Rect2(515-j*3,y+12-j*4,4,4),Color("fbc07a5f"))
