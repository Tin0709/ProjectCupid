extends Node2D

const AC_INK := Color("302442")
const AC_IVORY := Color("fff6e7")
const AC_NAVY := Color("354165")

func ac_shape(points: Array, fill: Color, weight := 2.2) -> void:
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

func ac_path(p: PackedVector2Array, color: Color, width: float) -> void:
	draw_polyline(p, color, width, true)
	for pt in p:
		draw_circle(pt, width * 0.5, color, true, -1, true)

func ac_limb(a: Vector2, b: Vector2, c: Vector2, fill: Color, width: float) -> void:
	ac_path([a,b,c], AC_INK, width + 4)
	ac_path([a,b,c], fill, width)

func ac_star(x: float, y: float, rad: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(Vector2(x,y) + Vector2.from_angle(i * PI / 5.0 - PI/2) * rad * (1.0 if i%2 == 0 else 0.52))
	draw_colored_polygon(points, Color("ffef78"))
	points.append(points[0])
	draw_polyline(points, AC_INK, 1.2, true)

func person(at: Vector2, role: String, variant: int, facing: float, gait: float, phase: float, mood: String) -> void:
	var hero := role == "player"
	var punk := role == "rival"
	var gold := role == "special"
	var guard := role == "patrol"
	var n := posmod(variant,6)
	var skin: Color = [Color("ffc4a1"),Color("b86a4b"),Color("f0a474"),Color("ffdbb6"),Color("8f513f"),Color("db895f")][n]
	var hair: Color = [Color("593342"),Color("342c48"),Color("9d4931"),Color("333250"),Color("30243a"),Color("513242")][n]
	var coat: Color = [Color("26bcae"),Color("418bef"),Color("31b8de"),Color("5575d9"),Color("399e94"),Color("68c7ca")][n]
	if hero:
		skin = Color("ffcdad")
		coat = Color("ef365c")
		hair = Color("ff5883")
	elif punk:
		hair = Color("8143bc")
		coat = Color("6934a7")
	elif gold:
		hair = Color("ffb839")
		coat = Color("ffab24")
	elif guard:
		coat = Color("ff762e")
		hair = AC_NAVY
	var size_factor := 0.65 if role=="follower" else 1.0
	var scale_dir := Vector2(facing,1)*size_factor
	draw_set_transform(at,0,scale_dir)
	ac_oval(0,-2,29,5,Color("36244238"))
	var swing := sin(phase)*gait
	var bob := -absf(swing)*2.6 + sin(phase)*0.8
	var lean := gait*3.0
	var pants := AC_NAVY if not punk else Color("402958")
	for side: float in [1.0,-1.0]:
		var step := side*swing
		var lift := maxf(0, -side*cos(phase))*gait*9
		var hip := Vector2(side*7,-57+bob)
		var foot := Vector2(side*8 + step*11,-9-lift)
		var knee := (hip+foot)*0.5 + Vector2(3 + lift*0.77,1)
		var trouser := pants.darkened(0.22) if side>0 else pants
		ac_limb(hip,knee,foot,trouser,12)
		if hero:
			ac_path([hip,knee],skin.darkened(0.10 if side>0 else 0),11.5)
			draw_line(knee+Vector2(-5,4),knee+Vector2(5,4),AC_IVORY,2,true)
		var x := foot.x
		var y := foot.y
		ac_shape([x-7,y-3,x+5,y-3,x+14,y+1,x+15,y+6,x-7,y+6],AC_IVORY)
		draw_line(foot+Vector2(-6,2),foot+Vector2(5,2),coat,3,true)
	draw_set_transform(at+Vector2(0,bob),0,scale_dir)
	var sleeve := AC_IVORY if hero or gold else (AC_NAVY if guard else coat)
	if hero or punk or (not guard and not gold and n%3 == 2):
		ac_oval(lean-7,-106,22,27,hair.darkened(0.25),2.4)
	if hero:
		var tail := sin(phase)*3
		ac_shape([lean-17,-133,-33,-137,-43,-128,-48,-107+tail,-56,-100+tail,-44,-99+tail,-39,-94+tail,-29,-103,-25,-119],hair)
		ac_oval(-34,-125,4,6,Color("ff96ad"))
		ac_oval(lean-22,-128,5,7,Color("ffdc5b"),2)
	if guard or (not hero and not gold and not punk and n%2 == 1):
		ac_oval(-17,-75,11,19,AC_NAVY,2.3)
	for side: float in [1.0,-1.0]:
		var shoulder := Vector2(lean+side*13,-90)
		var elbow := Vector2(side*17-side*swing*7,-72-absf(swing)*2)
		var hand := Vector2(side*17-side*swing*13+gait*6,-58-gait*8-absf(swing)*3)
		if mood == "shock" or (mood == "happy" and gait < 0.5):
			elbow = Vector2(side*27,-81)
			hand = Vector2(side*32,-103)
		ac_limb(shoulder,elbow,hand,sleeve.darkened(0.12 if side>0 else 0.0),11)
		var cuff := hand.lerp(elbow,0.22)
		draw_circle(cuff,6,coat.darkened(0.16))
		ac_oval(hand.x,hand.y,5.9,6.5,skin,2)
		if side>0:
			if hero:
				ac_shape([-14,-64,14,-64,21,-45,6,-43,-22,-45],pants)
				draw_line(Vector2(-16,-48),Vector2(16,-48),Color("ed7493"),2,true)
			ac_shape([lean-17,-92,lean-8,-99,lean+9,-99,lean+17,-92,16,-57,11,-54,-15,-55,-18,-61],coat)
			ac_shape([lean-6,-98,lean+9,-98,lean+6,-86],skin,1.6)
			draw_line(Vector2(lean+6,-86),Vector2(6,-56),AC_IVORY,2,true)
			draw_line(Vector2(-15,-60),Vector2(15,-59),AC_IVORY,3,true)
			if guard:
				for row in [-76,-66]:
					draw_line(Vector2(-15,row),Vector2(15,row),Color("ecf473"),5,true)
			elif gold:
				ac_star(lean-5,-80,9)
			elif hero:
				ac_oval(lean-9,-81,3,3,AC_IVORY)
				ac_oval(lean-4,-81,3,3,AC_IVORY)
				ac_shape([lean-12,-81,lean-1,-81,lean-6,-74],AC_IVORY,0)
			elif punk:
				ac_shape([lean-14,-95,lean+7,-86,lean+15,-96,lean+9,-78,lean-7,-84],AC_INK,0)
			else:
				draw_line(Vector2(lean-9,-94),Vector2(10,-57),AC_NAVY,5,true)
	draw_set_transform(at+Vector2(facing*lean,-121+bob)*size_factor,-0.045*facing*gait,scale_dir)
	ac_oval(-1,-3,24,23,hair,2.5)
	ac_oval(3,3,20.5,20,skin,2.4)
	ac_oval(-16,7,5.5,6,skin,2)
	if punk:
		ac_shape([-17,3,-26,-12,-21,-12,-26,-24,-12,-20,-6,-33,5,-25,17,-31,15,-23,27,-21,19,-12,6,-6,-6,5,-7,-5],hair)
	elif guard:
		ac_shape([-24,-8,-20,-23,-8,-27,13,-25,21,-18,22,-10,31,-6,28,-3,0,-7],AC_NAVY)
		ac_star(8,-16,6)
	elif not hero and not gold and n%3 == 1:
		for i in 5:
			ac_oval(-18+i*9,-12-6*sin(PI*i/4),8,9,hair)
	else:
		ac_shape([-20,-7,-14,-19,2,-24,16,-19,23,-7,14,-9,7,-15,3,-8,-8,-2,-7,-7,-15,6,-19,3],hair,0)
		ac_path([Vector2(-15,5),Vector2(-7,-7),Vector2(-8,-2),Vector2(3,-8),Vector2(7,-15),Vector2(14,-9),Vector2(22,-7)],AC_INK,2)
		ac_path([Vector2(-13,-15),Vector2(-8,-18),Vector2(-4,-19)],hair.lightened(0.44),3)
	if gold:
		ac_star(-15,-10,9)
	elif hero:
		ac_path([Vector2(-19,-8),Vector2(-13,-5)],Color("fff39b"),3)
		ac_oval(-17,13,2.5,3,Color("ffdc56"),1)
	for x: float in [0.0,16.0]:
		if mood == "happy":
			ac_path([Vector2(x-3,5),Vector2(x,2),Vector2(x+3,5)],AC_INK,2.4)
		else:
			ac_oval(x,4,3.2,4.8 if mood=="shock" else 4,AC_INK)
			ac_oval(x+1,2,1.1,1.2,Color.WHITE)
			if mood == "focus" or punk:
				var slope := 2.0 if x==0 else -2.0
				draw_line(Vector2(x-4,-3-slope),Vector2(x+3,-3+slope),AC_INK,2.4,true)
		if hero or mood=="happy":
			ac_oval(x-2,10,4,2,Color("f549666e"))
	if mood=="shock":
		ac_oval(8,14,3,4,AC_INK)
	elif mood=="focus" or punk:
		draw_line(Vector2(6,14),Vector2(12,13),AC_INK,2,true)
	else:
		ac_path([Vector2(4,13),Vector2(8,15),Vector2(12,13)],AC_INK,2)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
