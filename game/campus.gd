extends Node2D

const BG_CREAM := Color("#fff4d9")
const BG_SLATE := Color("#718fa1")
const BG_GLASS := Color("#99c5cf")

func bg_box(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func bg_line(x: float, y: float, u: float, v: float, c: Color, weight: float) -> void:
	draw_line(Vector2(x,y),Vector2(u,v),c,weight,true)

func bg_dot(x: float,y: float,r: float,c: Color) -> void:
	draw_circle(Vector2(x,y),r,c,true,-1,true)

func bg_roof(x: float,y: float,w: float,h: float,c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x-w,y),Vector2(x,y-h),Vector2(x+w,y)]),c)

func bg_arch(x: float,y: float,r: float,h: float,c: Color) -> void:
	bg_dot(x,y,r,c)
	bg_box(x-r,y,r*2,h,c)

func bg_window(x: float,y: float,r: float,h: float) -> void:
	bg_arch(x,y,r+6,h+4,BG_CREAM)
	bg_arch(x,y,r,h,BG_SLATE)
	bg_arch(x,y+4,r-2,h-4,BG_GLASS)
	bg_line(x-r+4,y+h*0.53,x+r-4,y+1,Color("bde0dc"),5)
	bg_box(x-1.5,y-r,3,h+r,BG_CREAM)
	bg_box(x-r,y+3,2*r,3,BG_CREAM)
	bg_box(x-r-9,y+h,2*r+18,6,BG_CREAM)

func bg_hall(x: float, concert: bool) -> void:
	var brick := Color("f6c2aa") if concert else Color("f4ceae")
	bg_box(x-545,223,1090,196,brick)
	bg_box(x-547,209,1094,22,BG_SLATE)
	bg_box(x-556,224,1112,11,BG_CREAM)
	bg_box(x-545,235,1090,7,Color("e5ac95"))
	for i in range(12):
		if i in [4,5,6,7]: continue
		var wx := x - 495 + 90*i
		bg_window(wx,281,20,34)
		bg_window(wx,366,20,45)
		bg_box(wx-39,252,17,5,Color("ffdfbe"))
		bg_box(wx+22,300,15,5,Color("eeb89d"))
	bg_box(x-545,324,1090,7,BG_CREAM)
	bg_box(x-191,230,382,185,Color("e9ac95"))
	if concert:
		bg_dot(x,263,137,BG_SLATE)
		bg_dot(x,263,126,brick)
		bg_dot(x,210,55,BG_CREAM)
		bg_dot(x,210,49,BG_GLASS)
		for a in [-1,1]:
			bg_dot(x+16*a-7,224-5*a,10,BG_SLATE)
			bg_box(x+16*a,189-5*a,4,35,BG_SLATE)
		bg_line(x-16,197,x+19,186,BG_SLATE,9)
	else:
		bg_roof(x,251,212,105,BG_SLATE)
		bg_roof(x,251,200,95,BG_CREAM)
		bg_roof(x,243,159,75,brick)
		bg_dot(x,211,27,BG_CREAM)
		bg_dot(x,211,22,BG_SLATE)
		for a in [-1,1]:
			bg_line(x+2*a,205,x+13*a,201,BG_CREAM,3)
			bg_line(x+2*a,211,x+13*a,207,BG_CREAM,3)
			bg_line(x+2*a,217,x+13*a,213,BG_CREAM,3)
			bg_box(x+12*a-1,202,3,12,BG_CREAM)
	var cornice := 264 if concert else 245
	bg_box(x-205,cornice,410,13,BG_CREAM)
	bg_box(x-189,cornice+13,378,8,Color("d79d8d"))
	for i in [-1,0,1]:
		bg_window(x+110*i,335,38,78)
	for i in [-165,-55,55,165]:
		bg_box(x+i-12,cornice+13,24,400-cornice-13,BG_CREAM)
		bg_box(x+i+6,cornice+13,6,400-cornice-13,Color("f2d6b8"))
		bg_box(x+i-18,cornice+13,36,10,BG_CREAM)
		bg_box(x+i-17,395,34,12,BG_CREAM)
	for i in range(4):
		bg_box(x-193-i*8,407+i*9,386+i*16,9,Color("e0b99e"))
		bg_box(x-193-i*8,407+i*9,386+i*16,4,BG_CREAM)

func bg_quad(x: float,t: float) -> void:
	bg_box(x-67,189,134,208,Color("eeb89f"))
	bg_roof(x,196,91,95,BG_SLATE)
	bg_box(x-81,191,162,10,BG_CREAM)
	bg_dot(x,235,31,BG_CREAM)
	bg_line(x,235,x+15,224,BG_SLATE,4)
	bg_line(x,235,x-8,220,BG_SLATE,4)
	bg_box(x-70,272,140,7,BG_CREAM)
	bg_window(x,318,28,64)
	for side in [-1,1]:
		for i in range(1,6):
			var u: float = x+side*(45+83*i)
			bg_box(u-43,298,86,105,Color("f7d6b9"))
			bg_box(u-43,288,86,12,BG_SLATE)
			bg_window(u,347,27,55)
	for side in [-1,1]:
		for i in range(21):
			var a := i/20.0
			bg_dot(x+side*a*104,357-157*a+203*a*a,3.5,Color("f4ffff"))
		for i in range(9):
			var f := fposmod(t*0.8+i/9.0,1.0)
			bg_dot(x+side*(96+20*f),394+19*f*f-14*sin(f*PI),3,Color("b1e6e4"))
	bg_box(x-16,347,32,73,BG_CREAM)
	bg_box(x-53,348,106,13,BG_GLASS)
	bg_box(x-60,342,120,9,BG_CREAM)
	bg_box(x-143,411,286,27,BG_GLASS)
	bg_box(x-153,409,306,8,BG_CREAM)
	bg_box(x-147,434,294,8,BG_CREAM)

func bg_tree(x: float,y: float,s: float,t: float) -> void:
	var bark := Color("ad8276")
	var cy := y-177*s
	bg_line(x,y,x,cy,bark,19*s)
	for a in [-1,1]:
		bg_line(x,cy+91*s,x+57*a*s,cy+25*s,bark,10*s)
	var u := x+sin(t*0.9+x)*2
	for i in range(8):
		var angle := i*TAU/8
		var px := u+cos(angle)*63*s
		var py := cy+sin(angle)*59*s
		var r := (55+8*sin(i*11.0+x))*s
		bg_dot(px,py,r,Color("69b69b"))
	bg_dot(u,cy-15*s,95*s,Color("8ad1a4"))
	for i in range(5):
		var a := PI+i*PI/4
		bg_dot(u+cos(a)*64*s,cy+sin(a)*65*s-11*s,50*s,Color("9eda9f"))
	for i in range(11):
		var px := u+sin(i*48.0+x)*79*s
		var py := cy+(cos(i*12.0+x)*52-25)*s
		bg_line(px,py,px+7*s,py-6*s,Color("c9ebac"),5*s)

func campus(offset: float, width: float, t: float) -> void:
	for i in range(44):
		bg_box(0,i*10,width,11,Color("91d5f4").lerp(Color("fff4d9"),i/44.0))
	for i in range(8):
		var cx := fposmod(i*394.0+t*5-offset*0.17,width+450)-220
		var cy := 130.0+51*sin(i*7.9)
		var cloud := Color("fffbeb")
		bg_dot(cx,cy,37,cloud)
		bg_dot(cx-49,cy+14,23,cloud)
		bg_dot(cx+39,cy+12,26,cloud)
		bg_box(cx-86,cy+19,177,19,cloud)
	for i in range(-1,30):
		var x := 176*i-offset*0.57
		if x < -220 or x > width+100: continue
		var y := 291+49*sin(i*7.2)
		bg_box(x,y,166,418-y,Color("bcd4d3"))
		bg_box(x-6,y-6,178,9,Color("aac8ce"))
		for j in range(5):
			bg_box(x+12+j*31,y+15,17,57,Color("d8e5db"))
	for i in range(-1,66):
		var u := i*70-offset*0.82
		if u > -100 and u < width+100:
			bg_dot(u,395,61+19*sin(i*16.0),Color("9ecfb0"))
	bg_box(0,392,width,55,Color("b6db91"))
	if offset < 1230: bg_hall(637-offset,false)
	if offset < 2940 and offset+width > 1860: bg_quad(2400-offset,t)
	if offset+width > 3520: bg_hall(4100-offset,true)
	for x in [61,291,1001,1225,1505,1730,1980,2790,3040,3295,3520,3790,4420,4670]:
		if x-offset > -160 and x-offset < width+160:
			bg_tree(x-offset,426,0.85+0.23*sin(x*4.0),t)
	for i in range(-1,122):
		var x := i*40.0-offset
		if x < -60 or x > width+60: continue
		if absf(x+offset-637)<205 or absf(x+offset-2400)<160 or absf(x+offset-4100)<205: continue
		bg_dot(x,433,29+8*sin(i*5.0),Color("76bd91"))
		bg_dot(x-8,428,19+7*cos(i*4.0),Color("93d69e"))
		bg_dot(x,422+7*sin(i*34.0),4,BG_CREAM)
	bg_box(0,445,width,275,Color("f9e4c9"))
	bg_box(0,445,width,6,BG_CREAM)
	bg_box(0,451,width,8,Color("e9c8ad"))
	for i in range(-2,38):
		var x := i*160.0-offset
		if x < -230 or x > width+230: continue
		bg_line(x,459,x+30,544,Color("eed4bc"),2)
		bg_line(x+110,544,x+147,646,Color("eed4bc"),2)
	bg_box(0,543,width,2,Color("eed4bc"))
	bg_box(0,630,width,8,BG_CREAM)
	bg_box(0,638,width,14,Color("deaf99"))
	bg_box(0,652,width,68,Color("9ecf92"))
	for i in range(-2,106):
		var x := i*55.0-offset*1.09
		if x < -80 or x > width+80: continue
		bg_dot(x,723,52+18*sin(i*7.0),Color("60af91"))
		bg_dot(x+21,731,43+12*cos(i*9.0),Color("458f80"))
		if i%3 == 0:
			for j in range(5):
				bg_dot(x+cos(j*TAU/5)*7,687+sin(j*TAU/5)*7,6,Color("ffdbbc"))
			bg_dot(x,687,5,Color("ffae5d"))
