extends Node2D

var square: bool = false
var logo_font: Font

func _draw() -> void:
	if square:
		draw_rect(Rect2(0,0,1024,1024),Color("0b1517"))
		draw_circle(Vector2(512,512),438,Color("102126"))
		draw_circle(Vector2(512,512),360,Color("0d1b1f"))
		draw_set_transform(Vector2(512,512),0.0,Vector2(1.62,1.62))
	else:
		draw_set_transform(Vector2(256,256),0.0,Vector2.ONE)
	_draw_mark()

func _draw_mark() -> void:
	var gold := Color("e5b451")
	var pale_gold := Color("f6dda0")
	var dark := Color("0b1517")
	var forest := Color("17312e")
	var olive := Color("35564a")
	var tan := Color("d9bd86")
	var shadow := Color(0,0,0,0.32)
	draw_circle(Vector2(0,6),248,shadow)
	draw_circle(Vector2.ZERO,242,dark)
	draw_circle(Vector2.ZERO,232,gold)
	draw_circle(Vector2.ZERO,216,forest)
	draw_circle(Vector2.ZERO,204,Color("102422"))
	draw_arc(Vector2.ZERO,196,0.0,TAU,64,Color(gold.r,gold.g,gold.b,0.38),2.0)
	# subtle compass ticks
	for i in 12:
		var angle: float = TAU*float(i)/12.0
		var inner: Vector2 = Vector2(cos(angle),sin(angle))*184.0
		var outer: Vector2 = Vector2(cos(angle),sin(angle))*192.0
		draw_line(inner,outer,Color(gold.r,gold.g,gold.b,0.28),2.0)
	# crossed ranger batons behind the helmet
	draw_line(Vector2(-112,126),Vector2(112,74),Color("9a7432"),12.0)
	draw_line(Vector2(112,126),Vector2(-112,74),Color("9a7432"),12.0)
	draw_line(Vector2(-112,126),Vector2(112,74),pale_gold,5.0)
	draw_line(Vector2(112,126),Vector2(-112,74),pale_gold,5.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-112,126),Vector2(-76,108),Vector2(-82,140)]),pale_gold)
	draw_colored_polygon(PackedVector2Array([Vector2(112,126),Vector2(76,108),Vector2(82,140)]),pale_gold)
	# laurel wings
	for side in [-1.0,1.0]:
		draw_arc(Vector2(side*168,34),46,(-0.9 if side<0 else 2.25),(-0.1 if side<0 else 0.9),12,gold,3.0)
		for leaf in 4:
			var leaf_angle: float = (-0.72+leaf*0.19) if side<0 else (2.42-leaf*0.19)
			var leaf_center: Vector2 = Vector2(side*168,34)+Vector2(cos(leaf_angle),sin(leaf_angle))*46.0
			draw_circle(leaf_center,5.0,gold)
	# tactical ranger helmet
	var dome_center := Vector2(0,-12)
	var dome_radius: float = 88.0
	var dome := PackedVector2Array()
	for i in 25:
		var angle: float = PI+PI*float(i)/24.0
		dome.append(dome_center+Vector2(cos(angle),sin(angle))*dome_radius)
	dome.append(dome_center+Vector2(dome_radius,18))
	dome.append(dome_center+Vector2(-dome_radius,18))
	draw_colored_polygon(dome,tan)
	draw_circle(dome_center,88.0,tan)
	draw_rect(Rect2(-104,4,208,20),tan,true)
	draw_circle(Vector2(-104,14),10,tan)
	draw_circle(Vector2(104,14),10,tan)
	draw_rect(Rect2(-106,19,212,7),Color("b28d58"),true)
	# face opening and visor
	draw_colored_polygon(PackedVector2Array([Vector2(-58,10),Vector2(58,10),Vector2(50,76),Vector2(0,92),Vector2(-50,76)]),Color("101d20"))
	draw_colored_polygon(PackedVector2Array([Vector2(-52,18),Vector2(52,18),Vector2(44,32),Vector2(-44,32)]),Color("7de0c0"))
	draw_line(Vector2(-44,33),Vector2(44,33),Color("2d8c79"),2.0)
	draw_line(Vector2(-38,62),Vector2(38,62),Color(gold.r,gold.g,gold.b,0.6),2.0)
	draw_line(Vector2(-30,74),Vector2(30,74),Color(gold.r,gold.g,gold.b,0.3),2.0)
	# helmet crest and star
	draw_line(Vector2(0,-98),Vector2(0,-78),pale_gold,6.0)
	_draw_star(Vector2(0,-54),18.0,8.0,pale_gold)
	# shoulder chevrons
	for i in 3:
		var y: float = 116.0+float(i)*14.0
		draw_colored_polygon(PackedVector2Array([Vector2(-70,y),Vector2(0,y-20),Vector2(70,y),Vector2(52,y+8),Vector2(0,y-8),Vector2(-52,y+8)]),Color(gold.r,gold.g,gold.b,0.75-float(i)*0.16))
	# wordmark
	if logo_font != null:
		draw_string(logo_font,Vector2(-220,176),"RANGER",HORIZONTAL_ALIGNMENT_CENTER,440,32,pale_gold)
		draw_string(logo_font,Vector2(-200,198),"BATTLE RUSH",HORIZONTAL_ALIGNMENT_CENTER,400,14,Color(gold.r,gold.g,gold.b,0.8))

func _draw_star(center: Vector2, outer: float, inner: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var radius: float = outer if i%2 == 0 else inner
		var angle: float = -PI*0.5+float(i)*PI/5.0
		points.append(center+Vector2(cos(angle),sin(angle))*radius)
	draw_colored_polygon(points,color)
