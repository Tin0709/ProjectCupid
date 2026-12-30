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

func _courtyard(offset: float, width: float, t: float) -> void:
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

# The library bridge opens onto the existing quad at the last pier.
const BRIDGE_END := 1620.0
const METAL := Color("526477")
const LIT := Color("fff3cd")

func campus(offset: float, width: float, t: float) -> void:
	if offset + width > BRIDGE_END:
		_courtyard(offset, width, t)
	if offset >= BRIDGE_END: return
	draw_set_transform(Vector2(-offset,0))
	_bridge_view(offset)
	_bridge_floor(offset)
	for bay in 3:
		_window_bay(24 + bay * 522)
	_bridge_ceiling()
	for pier in 4:
		_pier(24 + pier * 522)
	_direction_board()
	for i in 24:
		var px := fposmod(181.0*i + t*8, 1450) + 70
		var py := 202 + fposmod(i*79.0 + 8*t + 12*sin(t+i), 227)
		bg_dot(px, py, 1.2 if i%4 else 1.9, Color("fffad5a8"))
	draw_set_transform(Vector2.ZERO)

func _quad(ax: float,ay: float,bx: float,by: float,cx: float,cy: float,dx: float,dy: float,col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(ax,ay),Vector2(bx,by),Vector2(cx,cy),Vector2(dx,dy)]),col)

func _wash(y: float, h: float, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(0,y),Vector2(BRIDGE_END,y),Vector2(BRIDGE_END,y+h),Vector2(0,y+h)]),PackedColorArray([top,top,bottom,bottom]))

func _bridge_view(offset: float) -> void:
	_wash(0,347,Color("548cc0"),Color("ffefcb"))
	var drift := offset*0.63
	for i in range(-6,10):
		var x := 199.0*i+drift
		if x<66 or x>1485: continue
		var y := 218+30*sin(17*i)
		for j in 6:
			var radius := 12+16*absf(sin(3.8*j+i))
			bg_dot(x+j*19,y-radius*0.62,radius,Color("fbf6e6"))
		bg_box(x-29,y-4,154,11,Color("fbf6e6"))
		bg_line(x-61,y+6,x+126,y+6,Color("fbf6e6"),3)
	# Sunlit lecture wing, rooftop rail and the clock over the reading rooms.
	bg_box(0,278,1610,110,Color("ddd4bd"))
	bg_box(0,267,1610,1,Color("859cab"))
	for i in range(-20,54):
		var x := i*30.0+drift
		if x<0 or x>1588: continue
		bg_box(x,268,1.5,10,Color("869eb0"))
		for y in [294,337]:
			bg_box(x,y,22,31,Color("8faabd"))
			bg_box(x,y,22,6,Color("7c97ad"))
			bg_box(x+10,y,2,31,Color("d4d5c8"))
	bg_box(0,277,1610,5,Color("fff1d0"))
	bg_box(0,282,1610,5,Color("abaeae"))
	var tower := 753.0 + drift
	if tower < 1535:
		bg_box(tower-51,210,102,138,Color("b48270"))
		bg_box(tower-47,210,73,138,Color("dfab88"))
		bg_box(tower+29,210,20,138,Color("a87d72"))
		bg_roof(tower,210,62,57,Color("627f8d"))
		_quad(tower-62,210,tower,153,tower+24,210,tower-28,210,Color("749b9f"))
		bg_line(tower,138,tower,164,METAL,2)
		bg_dot(tower,145,3,LIT)
		for y in [206,270]:
			bg_box(tower-57,y,114,6,LIT)
			bg_box(tower-51,y+6,102,4,Color("9b7770"))
		for i in 4:
			bg_box(tower-43+24*i,286,13,38,METAL)
		var cx := tower-10
		bg_dot(cx,243,24,Color("946d65"))
		bg_dot(cx,243,21,LIT)
		for i in 12:
			var a := TAU*i/12
			bg_line(cx+16*cos(a),243+16*sin(a),cx+19*cos(a),243+19*sin(a),METAL,1.5)
		bg_line(cx,243,cx-10,235,METAL,2.5)
		bg_line(cx,243,cx+13,237,METAL,2)
		bg_dot(cx,243,2,METAL)
	for i in range(-6,12):
		var x := i*135.0+offset*0.34+55
		if x<0 or x>1600: continue
		var y := 308-48*cos(i*2.55)
		_canopy(clampf(x,100,1510),maxf(y,322.0-absf(x-tower)*0.32),i)

func _canopy(x: float,y: float,index: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9654 + index
	var colors := [Color("577e7c"),Color("709884"),Color("92b47c"),Color("b8c982"),Color("dfda8a")]
	if index in [3,8]:
		colors = [Color("a07b86"),Color("bf8484"),Color("d99890"),Color("ebb09c"),Color("ffdbb3")]
	bg_line(x,382,x-9,y+15,Color("796f70"),8)
	for j in 8:
		var u := x+rng.randf_range(-62,62)
		var v := y+absf(x-u)*0.42+rng.randf_range(-17,27)
		bg_line(x-5,357,u,v,Color("796f70"),4)
		bg_line(x-4,357,u+1,v,Color("af9280"),1.4)
		for k in 4:
			var points := PackedVector2Array()
			for n in 22:
				var a := TAU*n/22.0
				var r := rng.randf_range(0.72,1.19)
				points.append(Vector2(u+cos(a)*r*(32-k*4)+k*2,v+sin(a)*r*(24-k*4)-k*6))
			draw_colored_polygon(points,colors[k])
		for k in 8:
			var a := u+rng.randf_range(-25,24)
			var b := v+rng.randf_range(-32,-8)
			bg_line(a,b,a+5,b-2,colors[4],2.6)

func _window_bay(x: float) -> void:
	bg_box(x,348,522,108,Color("b9b6a8"))
	bg_box(x,375,522,69,Color("e1cfae"))
	for i in 6:
		bg_box(x+i*87,374,2,66,Color("b9ae9e"))
		bg_box(x+i*87+2,374,1,66,Color("fae8c6"))
	# Reflections stay attached to the glass while the trees slide behind it.
	_quad(x+185,140,x+244,140,x+131,346,x+72,346,Color("fffce82c"))
	_quad(x+256,140,x+276,140,x+163,346,x+143,346,Color("fffce81d"))
	_quad(x+444,140,x+506,140,x+393,346,x+331,346,Color("fffce819"))
	bg_box(x,145,522,205,Color("ffffef14"))
	bg_box(x,325,522,4,Color("66727f"))
	bg_box(x,325,522,1,LIT)
	for i in range(1,4):
		var u := x+130.5*i
		bg_box(u-6,143,12,210,METAL)
		bg_box(u-4,144,7,205,Color("c0c5bc"))
		bg_box(u-4,144,2,205,LIT)
		bg_box(u+5,147,4,200,Color("5868834d"))
		bg_box(u-7,285,6,13,METAL)
		bg_box(u-8,285,5,3,LIT)
	bg_box(x,199,522,9,METAL)
	bg_box(x,200,522,4,Color("d1d1be"))
	bg_box(x,200,522,1,LIT)
	bg_box(x,347,522,16,METAL)
	bg_box(x,348,522,4,LIT)
	bg_box(x,354,522,6,Color("a17657"))
	bg_box(x,363,522,8,Color("817d803d"))
	bg_box(x,436,522,19,Color("726568"))
	bg_box(x,438,522,4,Color("a1775c"))
	bg_box(x,453,522,5,Color("45475c"))
	_quad(x,360,x+50,360,x+113,451,x,451,Color("53638352"))

func _bridge_floor(offset: float) -> void:
	_wash(455,265,Color("948c92"),Color("606c83"))
	for bay in 3:
		var x := 24+bay*522
		for i in 4:
			var left := x+95+i*121
			var right := minf(left+110,1554)
			if left>=right: continue
			_quad(left,458,right,458,minf(1618,right+158),635,minf(1600,left+158),635,Color("ffdfaaad"))
			_quad(left+6,464,right+5,464,minf(1618,right+60),524,minf(1600,left+60),524,Color("fff3c658"))
	for y in [469,492,526,578,653]:
		bg_box(0,y,1620,1.6,Color("45455566"))
		bg_box(0,y+2,1620,1.4,Color("fff0cd4f"))
	var vanish := offset+608
	for i in range(17):
		var x := i*100.0
		var u := x+(x-vanish)*1.28
		var f := 1.0
		if u>1620: f = (1620-x)/(u-x)
		if u<0: f = -x/(u-x)
		bg_line(x,456,lerpf(x,u,f),456+264*f,Color("51485b58"),1.7)
		bg_line(x+2,456,lerpf(x,u,f)+2,456+264*f,Color("fff7dc42"),1)
	bg_box(0,617,1620,3,Color("f1dcc268"))
	bg_box(0,635,1620,85,Color("44486255"))
	bg_box(0,649,1620,8,Color("433e52a3"))
	bg_box(0,658,1620,2,Color("dfbf9299"))

func _bridge_ceiling() -> void:
	_wash(0,140,Color("34394d"),Color("74788a"))
	for i in 15:
		var u := i*110.0
		bg_line(clampf(u+(u-640)*0.3,0,1620),0,u,120,Color("48475d"),2)
	bg_box(0,113,1620,33,Color("4c5166"))
	bg_box(0,115,1620,20,Color("777989"))
	bg_box(0,135,1620,4,Color("b6b4ae"))
	bg_box(0,145,1620,6,Color("ebd9b6"))
	bg_box(0,151,1620,10,Color("5a607a57"))
	for i in 3:
		var x := 218.0+522*i
		_quad(x,81,x+198,81,x+207,98,x-9,98,Color("454b60"))
		bg_box(x-8,95,214,7,Color("acaea9"))
		bg_box(x,94,198,5,Color("fff6d4"))

func _pier(x: float) -> void:
	bg_box(x-24,111,54,353,Color("585e71"))
	bg_box(x-23,115,42,342,Color("b0a89f"))
	bg_box(x-22,133,36,307,Color("d3c6af"))
	bg_box(x-22,133,5,307,LIT)
	bg_box(x+15,136,4,304,Color("989698"))
	_quad(x-23,127,x+19,127,x+19,225,x-23,170,Color("61637965"))
	bg_box(x-24,111,54,17,Color("8b8990"))
	bg_box(x-24,127,54,4,Color("55576a"))
	bg_box(x-24,433,54,28,Color("685b5d"))
	bg_box(x-24,435,45,4,Color("b18a6a"))
	bg_box(x-24,457,54,6,Color("454458"))
	if x>1500: return
	_quad(x-24,463,x+29,463,x+107,539,x+54,539,Color("534d624a"))

func _direction_board() -> void:
	for x in [92,265]:
		bg_box(x,83,4,54,Color("464353"))
		bg_box(x+1,83,1,54,Color("bdb6a9"))
	bg_box(58,131,248,65,Color("3d3b50"))
	bg_box(59,131,245,61,Color("ebd3a3"))
	bg_box(62,134,239,55,Color("395464"))
	bg_box(65,137,233,49,Color("4c6771"))
	for side in [-1,1]:
		_quad(101,154,101+side*17,149,101+side*17,170,101,175,LIT)
		bg_line(101,154,101,175,METAL,2)
		for n in 3:
			bg_line(104 if side==1 else 98,159+n*4,101+side*13,156+n*4,Color("b1a48b"),1)
	draw_string(ThemeDB.fallback_font,Vector2(132,169),"LIBRARY",HORIZONTAL_ALIGNMENT_LEFT,-1,22,LIT)
	bg_line(251,161,278,161,LIT,2.5)
	bg_line(251,161,259,153,LIT,2.5)
	bg_line(251,161,259,169,LIT,2.5)
