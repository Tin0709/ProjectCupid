extends Node2D

const SPEED = [.25,.5,1.0,2.0]
const NAMES = ["Idle","Walk","Run","Flirt"]
@onready var hero = $Hero
var speed = 2
var hold = false
var light = true
var small = false
var magnify = 1.0
var buttons = []
var ink: Color
var accent: Color

func _ready():
	layout()

func layout():
	var width = get_viewport_rect().size.x
	var factor = 243.0/710 if small else .788*magnify
	hero.scale = Vector2(hero.direction,1)*factor
	hero.position = Vector2(width*.5,616+maxf(0,factor-.788)*560)
	queue_redraw()

func _process(delta):
	if not hold:
		hero.advance(delta*SPEED[speed])
	layout()

func action(i):
	match i:
		0,1,2,3:
			if i==3:
				hero.interaction = 0
			hero.state = i
		4: hold = not hold
		5:
			hold = false
			hero.reset()
		6,7,8,9: speed = i-6
		10,11:
			magnify = clampf((.436 if small else magnify)+(-.15 if i==10 else .15),.3,2.2)
			small = false
		12: hero.direction *= -1
		13: light = not light
		14: small = not small
		15:
			hero.rig = not hero.rig
			hero.queue_redraw()
	layout()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [4,5]:
			action(11 if event.button_index==4 else 10)
		elif event.button_index == 1:
			for i in buttons.size():
				if buttons[i].has_point(event.position):
					action(i)
					break
	if event is InputEventKey and event.pressed and not event.echo:
		var key = [KEY_1,KEY_2,KEY_3,KEY_4,KEY_SPACE,KEY_R,KEY_5,KEY_6,KEY_7,KEY_8,KEY_MINUS,KEY_EQUAL,KEY_F,KEY_B,KEY_G,KEY_S].find(event.keycode)
		if key>=0:
			action(key)

func label_at(text,pos,size,color):
	draw_string(ThemeDB.fallback_font,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func button(text,x,y,w,active):
	var box = Rect2(x,y,w,35)
	buttons.append(box)
	var style = StyleBoxFlat.new()
	style.set_corner_radius_all(8)
	style.bg_color = accent if active else Color(ink,.13 if box.has_point(get_local_mouse_position()) else .064)
	draw_style_box(style,box)
	draw_string(ThemeDB.fallback_font,Vector2(x,y+23),text,HORIZONTAL_ALIGNMENT_CENTER,w,14,Color.WHITE if active else ink)

func _draw():
	var w = get_viewport_rect().size.x
	ink = Color("#352439") if light else Color("#fff4ef")
	accent = Color("#b33354") if light else Color("#b83560")
	draw_rect(Rect2(0,0,w,720),Color("#f6efe9") if light else Color("#211e30"))
	draw_line(Vector2(0,616),Vector2(w,616),Color(ink,.26),1)
	for j in range(-1,int(w/48)+2):
		var x = j*48-fposmod(hero.distance_run*abs(hero.scale.x),48)
		draw_line(Vector2(x,617),Vector2(x,626),Color(ink,.3),1)
	draw_set_transform(Vector2(w*.5,615),0,Vector2(abs(hero.scale.x),.065))
	draw_circle(Vector2.ZERO,126,Color(ink,.09))
	draw_set_transform(Vector2.ZERO)
	label_at("PROJECT  CUPID",Vector2(32,40),19,ink)
	label_at("B    /    CHARMING HEROINE",Vector2(32,65),12,ink)
	buttons.clear()
	for i in 4:
		button(str(i+1)+"    "+NAMES[i],32,116+i*44,119,i==hero.state)
	button("Play" if hold else "Pause",32,660,78,hold)
	button("Replay",118,660,78,false)
	for i in 4:
		button(str(SPEED[i])+"×",w/2-132+i*68,660,61,i==speed)
	button("−",w-151,116,56,false)
	button("+",w-88,116,56,false)
	button("Flip   F",w-151,160,119,hero.direction<0)
	button("Light   B" if not light else "Dark   B",w-151,204,119,not light)
	button("243 px   G",w-151,248,119,small)
	button("Rig   S",w-151,292,119,hero.rig)
	label_at("MOTION    /    "+NAMES[hero.state].to_upper(),Vector2(w-154,683),14,ink)
