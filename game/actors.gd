extends Node2D

const AC_INK := Color("221c32")
const AC_IVORY := Color("fff6e7")
const AC_NAVY := Color("354165")

func ac_shape(points: Array, fill: Color, weight := 1.45) -> void:
	var p := PackedVector2Array()
	for i in range(0, points.size(), 2):
		p.append(Vector2(points[i], points[i+1]))
	draw_colored_polygon(p, fill)
	if weight > 0:
		p.append(p[0])
		draw_polyline(p, AC_INK, weight, true)

func ac_oval(x: float, y: float, rx: float, ry: float, fill: Color, weight := 0.0) -> void:
	var p := PackedVector2Array()
	for i in 24:
		p.append(Vector2(x, y) + Vector2.from_angle(TAU * i / 24.0) * Vector2(rx, ry))
	draw_colored_polygon(p, fill)
	if weight > 0:
		p.append(p[0])
		draw_polyline(p, AC_INK, weight, true)

func ac_star(x: float, y: float, rad: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(Vector2(x,y) + Vector2.from_angle(i * PI / 5.0 - PI/2) * rad * (1.0 if i%2 == 0 else 0.52))
	draw_colored_polygon(points, Color("ffef78"))
	points.append(points[0])
	draw_polyline(points, AC_INK, 1.2, true)

const AC_GOLD := Color("ffc65e")
const AC_PANTS := Color("393852")

# Draw tapered panels along the bone. The inside strip is the shadow plane.
func ac_panel(a: Vector2, b: Vector2, r: float, s: float, cloth: Color) -> void:
	var v := a.direction_to(b)
	var u := Vector2(v.y,-v.x)
	var m := a.lerp(b,0.35)
	var p := PackedVector2Array([a-u*r*.82-v*2,a-v*r*.55,a+u*r*.8-v*2,m+u*r,b+u*s,b+v*2,b-u*s,m-u*r])
	draw_colored_polygon(p,cloth)
	draw_colored_polygon([p[0],m-u*r*.35,b-u*s*.4,p[6],p[7]],cloth.darkened(.26))
	p.append(p[0])
	draw_polyline(p,AC_INK,1.4,true)

func ac_leg(side: float, skirt: bool, skin: Color, swing: float, lift: float, bob: float, run: float) -> void:
	var far := side > 0
	var pants := AC_PANTS.darkened(.26 if far else 0)
	var hip := Vector2(side*6,0)
	var ankle := Vector2(side*8+side*swing-lift*.42,116-lift-bob)
	var knee := hip.lerp(ankle,.5)+Vector2(2+lift*1.05,-2-absf(swing)*.12)
	var x := ankle.x
	var y := ankle.y
	if skirt:
		var flesh := skin.darkened(.16 if far else .02)
		ac_panel(hip,knee,10,6.3,flesh)
		ac_panel(knee-Vector2(0,2),ankle,6.8,4.2,pants)
		var hem := knee.lerp(ankle,.12)
		draw_line(hem+Vector2(-6,-.6),hem+Vector2(6,.6),Color("938eaa"),1.4,true)
	else:
		ac_panel(hip,knee,11.8,9.3,pants)
		ac_panel(knee-Vector2(0,3),ankle+Vector2(0,3),10.3,9.5,pants)
		draw_line(knee+Vector2(-7,5),knee+Vector2(6,1),AC_INK,1.25,true)
	var toe := lift*run*.2
	ac_shape([x-6,y-2,x+5,y-1,x+10,y+3+toe,x+17,y+5+toe,x+19,y+9+toe,x+15,y+11+toe,x-6,y+10],Color("553644"))
	ac_shape([x-6,y+7,x+18,y+8+toe,x+18,y+10+toe,x+13,y+11+toe,x-6,y+10],AC_INK,0)
	draw_line(Vector2(x+5,y+3+toe),Vector2(x+11,y+4+toe),Color("c59278"),1.5,true)

func ac_arm(side: float, coat: Color, skin: Color, action: String, wave: float, run: float, guard: bool) -> void:
	var far := side > 0
	var shoulder := Vector2(12*side,-64)
	var elbow := Vector2(16*side-wave*side*19,-33-absf(wave)*6)
	var hand := Vector2(14*side+5-wave*side*32+run*17,-3-absf(wave)*10-run*28)
	if action in ["battle","focus"]:
		elbow = Vector2(32,-38) if far else Vector2(-21,-32)
		hand = Vector2(58,-54) if far else Vector2(7,-49)
		if action == "focus": hand = Vector2(46,-63) if far else Vector2(12,-74)
	elif action in ["shock","success","fail"]:
		elbow = Vector2(33*side,-45)
		hand = Vector2(30*side,-76) if action != "fail" else Vector2(9,-80)
	elif guard:
		elbow = Vector2(16*side,-31)
		hand = Vector2(16,-46) if not far else Vector2(26,-12)
	var sleeve := coat.darkened(.2 if far else .0)
	ac_panel(shoulder,elbow,8.8,6.8,sleeve)
	ac_panel(elbow,hand,7.4,5.1,sleeve)
	var d := elbow.direction_to(hand)
	var u := Vector2(d.y,-d.x)
	draw_line(hand-d*3-u*5,hand-d*3+u*5,AC_IVORY,3,true)
	draw_circle(hand-d*8-u*3,1.3,AC_GOLD)
	var palm := hand+d*5
	ac_oval(palm.x,palm.y,4.6,5.9,skin,1.25)
	draw_line(palm-u*3,palm-u*1.3+d*2,Color("b6736b"),1.2,true)

func ac_jacket(coat: Color, skin: Color, skirt: bool, guard: bool, accent: Color, wind: float) -> void:
	if skirt:
		ac_shape([-17,-8,16,-8,28,31,9,35,-9,36,-31-wind,31],AC_PANTS)
		for i in range(-2,3):
			var x := i*10.0
			ac_shape([x*.55,1,x-4-wind*.45,31,x+2-wind*.45,32],AC_INK,0)
		draw_polyline([Vector2(-29-wind,27),Vector2(-7,32),Vector2(10,31),Vector2(26,27)],accent,1.6,true)
	ac_shape([-7,-88,6,-85,7,-73,15,-68,5,-52,-11,-70,-6,-75],skin.darkened(.12))
	ac_shape([-18,-67,-7,-75,8,-73,17,-67,21,-51,16,-41,14,-24,19,6,9,10,4,5,0,10,-21,7,-15,-23],coat)
	ac_shape([-17,-63,-9,-48,-5,-45,-13,-26,-5,-29,-10,-22,-9,1,-18,6,-14,-22],coat.darkened(.3),0)
	ac_shape([1,-46,19,-50,14,-42,14,-35],coat.darkened(.22),0)
	ac_shape([-7,-74,6,-67,10,-75,14,-64,8,-40],AC_IVORY,1)
	ac_shape([3,-66,10,-67,8,-61,11,-53,8,-43,4,-53,6,-61],accent,1)
	ac_shape([-9,-74,-15,-65,-8,-63,-11,-59,8,-39,-3,-65],coat.lightened(.24),1)
	ac_shape([10,-74,17,-65,14,-63,17,-60,8,-39,13,-63],coat.lightened(.14),1)
	draw_line(Vector2(8,-39),Vector2(5,5),AC_INK,1.2,true)
	for y in [-32,-19,-6]:
		draw_circle(Vector2(3,y),1.7,AC_GOLD)
	draw_line(Vector2(-13,-11),Vector2(-3,-14),AC_INK,2,true)
	if guard:
		for y in [-42,-20]:
			draw_line(Vector2(-14,y),Vector2(15,y),Color("ffea94"),5,true)
	elif skirt:
		ac_shape([-5,-68,5,-65,13,-69,14,-59,6,-62,-4,-58],accent,1)
		ac_oval(5,-64,2.7,3.4,AC_GOLD,1)
	else:
		ac_shape([-10,-52,-2,-52,-3,-45,-6,-43,-10,-46],accent,1)
		draw_line(Vector2(-9,-50),Vector2(-3,-50),AC_IVORY,1,true)

func ac_hair_back(hero: bool, rival: bool, hair: Color, wind: float) -> void:
	if hero:
		ac_shape([-13,-10,-25,-17,-34,-15,-42,-8,-46-wind,12,-53-wind,28,-61-wind,32,-52-wind,34,-43-wind,30,-50-wind,43,-36-wind,35,-29-wind,21,-26,3,-18,-4],hair)
		ac_shape([-24,-10,-33,-3,-36-wind,19,-45-wind,35,-36-wind,32,-30-wind,20,-25,2],hair.darkened(.34),0)
		ac_shape([-31,-13,-38,-8,-41-wind*.4,4,-35-wind*.23,-5],hair.lightened(.32),0)
		ac_shape([-16,-11,-28,-21,-28,-11,-19,-7,-27,3,-18,1],AC_GOLD,1.2)
	elif rival:
		ac_shape([-15,-8,-18,14,-28-wind,51,-35-wind,62,-23-wind,57,-27-wind,68,-11,58,-3,48,1,54,11,36,14,9,12,-9],hair.darkened(.15))
		ac_shape([-12,-4,-14,29,-22-wind,54,-10,43,-3,13],hair.lightened(.12),0)

func ac_face(hair: Color, skin: Color, iris: Color, skirt: bool, guard: bool, mood: String) -> void:
	var glad := mood in ["happy","success"]
	var upset := mood in ["shock","fail"]
	var keen := mood in ["battle","focus"]
	ac_shape([-12,-12,5,-15,14,-9,14,2,17,6,14,7,13,12,9,17,4,16,-7,10,-14,3],skin,1.35)
	ac_shape([-11,1,1,11,9,16,4,15,-8,10],skin.darkened(.16),0)
	ac_shape([-11,-2,-3,-7,13,-9,14,-3,7,-5,2,2,-4,6],skin.darkened(.15),0)
	ac_oval(-7,5,3.6,4.1,skin,1)
	if glad or skirt:
		ac_oval(3,8,3.6,1.5,Color("ee79737a"))
	if glad:
		draw_polyline([Vector2(2,4),Vector2(5,1),Vector2(9,3)],AC_INK,1.8,true)
	else:
		var top := -1 if upset else 1
		ac_shape([2,top,6,top-1,10,top,9,5,6,6,3,5],Color.WHITE,.6)
		ac_oval(7,2.5,2.5,3.6 if upset else 3,iris,.9)
		ac_oval(7.6,2,1.25,2.3,AC_INK)
		ac_oval(6.3,1,1,1,Color.WHITE)
		ac_shape([-1,top-2,4,top-2,9,top-1,11,top+1,5,top,2,top+2],AC_INK,0)
		draw_line(Vector2(2,-5 if keen else -3),Vector2(10,-2 if keen else -5),AC_INK,1.25,true)
	if upset or glad or mood=="battle":
		ac_shape([7,10,13,9,11,13,9,13],Color("ad4657"),.8)
	else:
		draw_line(Vector2(9,10),Vector2(13,11),Color("803d45"),1,true)
	if skirt:
		ac_shape([-8,15,-16,9,-19,-1,-17,-12,-10,-19,-2,-21,9,-19,16,-13,19,-3,12,-9,13,-4,8,-9,1,-3,4,-9,-3,1,-4,15,-8,1,-13,7],hair,1.3)
		ac_shape([-17,-5,-12,1,-11,-5,-7,-1,-8,-13,-6,-4,-9,5,-12,9,-16,5],hair.darkened(.26),0)
		ac_oval(-7,10,1.65,2.5,AC_GOLD,.75)
		draw_line(Vector2(-12,-7),Vector2(-6,-4),AC_GOLD,1.6,true)
	else:
		ac_shape([-9,14,-17,11,-14,8,-21,5,-17,0,-21,-6,-15,-6,-19,-13,-11,-13,-13,-20,-4,-18,1,-23,9,-19,17,-19,15,-15,21,-9,17,-9,18,-1,12,-8,11,-3,8,-10,0,-2,2,-9,-5,5,-8,0,-10,1],hair,1.3)
		ac_shape([-17,-8,-13,-4,-15,-7,-9,-6,-12,7,-16,0,-19,3],hair.darkened(.23),0)
	ac_shape([-15,-9,-10,-15,-4,-17,-7,-13,0,-16,-3,-12,-9,-10,-8,-13],hair.lightened(.38),0)
	ac_shape([2,-16,8,-16,13,-12,7,-14,8,-12],hair.lightened(.32),0)
	if guard:
		ac_shape([-17,-7,-21,-17,-8,-23,10,-22,18,-17,15,-9,25,-5,21,-3,10,-7],AC_NAVY)
		draw_line(Vector2(-16,-11),Vector2(15,-12),AC_GOLD,2,true)
		ac_star(9,-16,4)
		ac_shape([1,0,12,0,11,5,5,6,2,4],Color("424059"))
		draw_line(Vector2(-7,1),Vector2(2,1),AC_INK,1.6,true)

func person(at: Vector2, role: String, variant: int, facing: float, gait: float, phase: float, mood: String) -> void:
	var hero := role=="player"
	var rival := role=="rival"
	var skirt := hero or rival
	var guard := role=="patrol"
	var rare := role=="special"
	var n := posmod(variant,3)
	var skin: Color = [Color("ffd3b1"),Color("ecad82"),Color("ffc59b")][n]
	var hair: Color = [Color("614037"),Color("37354d"),Color("783f31")][n]
	var coat := Color("385577")
	var accent := Color("48b6ae")
	if hero:
		coat = Color("b52d49")
		hair = Color("8c3640")
		accent = AC_GOLD
	elif rival:
		coat = Color("634486")
		hair = Color("49345e")
		accent = Color("e78ba9")
	elif guard:
		coat = Color("d46b2c")
		hair = AC_INK
	elif rare:
		coat = Color("d4b377")
		hair = Color("bf7538")
		accent = Color("8a343d")
	var size_factor := .65 if role=="follower" else 1.0
	var axis := Vector2(facing,1)*size_factor
	draw_set_transform(at,0,axis)
	ac_oval(0,-2,34,5,Color("271c4144"))
	var run := clampf((gait-.64)/.36,0,1)
	var wave := sin(phase)*minf(1,gait*1.45)
	var bob := absf(wave)*4-run*3+sin(phase)*.85
	var stride := wave*(22+run*18)
	var wind := gait*15+sin(phase-.7)*3
	var down := mood=="down"
	if down: mood = "fail"
	var pivot := at+Vector2(0,(-54 if down else -127)+bob)*axis
	var lean := .025+run*.19
	match mood:
		"focus": lean = .085
		"battle": lean = .17
		"turn","shock","success": lean = -.12
		"fail": lean = .29
	draw_set_transform(pivot,0,axis)
	for side: float in [1.,-1.]:
		var lift := maxf(0,-side*cos(phase))*minf(gait,1)*(15+run*20)
		if down:
			var knee := Vector2(39+side*9,6)
			var heel := Vector2(-14+side*10,46)
			ac_panel(Vector2(side*5,0),knee,10,7,skin)
			ac_panel(knee,heel,7,5,AC_NAVY)
			ac_oval(heel.x-5,heel.y,12,5,AC_INK)
		else:
			ac_leg(side,skirt,skin,stride,lift,bob,run)
	var head := pivot+Vector2(1,-94).rotated(lean)*axis
	draw_set_transform(head,lean*facing,axis)
	ac_hair_back(hero,rival,hair,wind)
	draw_set_transform(pivot,lean*facing,axis)
	var sleeve := AC_NAVY if guard else coat
	ac_arm(1,sleeve,skin,mood,wave,run,guard)
	ac_jacket(coat,skin,skirt,guard,accent,wind*.32)
	ac_arm(-1,sleeve,skin,mood,wave,run,guard)
	draw_set_transform(head,(lean*.5+(.25 if mood=="fail" else 0.0))*facing,axis)
	ac_face(hair,skin,Color("8b5034") if hero else Color("497994"),skirt,guard,mood)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
