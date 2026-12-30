extends Node2D

const SPEED = [.25,.5,1.0,2.0]
const NAMES = ["Idle","Walk","Run","Flirt"]
@onready var hero = $Hero
@onready var classic = preload("res://showcase/hero.gd").new()
@onready var hall = preload("res://campus.gd").new()
var corridor = false
var pressing = false
var return_state = 0
var compare = false
var version = 2
var speed = 2
var hold = false
var light = true
var small = false
var magnify = 1.0
var buttons = []
var ink: Color
var accent: Color

func _ready():
	add_child(classic)
	classic.hide()
	add_child(hall)
	hall.z_index = -1
	hall.draw.connect(func(): hall.campus(130,get_viewport_rect().size.x,hero.clock))
	hall.hide()
	layout()

func layout():
	var width = get_viewport_rect().size.x
	var factor = 243.0/(710 if version==1 else 703) if small or corridor else .788*magnify
	hall.visible = corridor
	if corridor: hall.queue_redraw()
	hero.scale = Vector2(hero.direction,1)*factor
	hero.position = Vector2(width*.5,616+maxf(0,factor-.788)*560)
	if corridor: hero.position.y = 563
	if compare:
		hero.position.x = width*.71
		classic.position = Vector2(width*.29,hero.position.y)
		classic.scale = Vector2(classic.direction,1)*factor
	queue_redraw()

func press_flirt():
	if pressing: return
	pressing = true
	return_state = hero.state if hero.state!=3 else 0
	hero.state = 3
	hero.interaction = 0

func release_flirt():
	if pressing:
		pressing = false
		hero.state = return_state

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and pressing: release_flirt()

func _process(delta):
	if not hold:
		hero.advance(delta*SPEED[speed])
		if compare:
			classic.state = hero.state
			classic.advance(delta*SPEED[speed])
	layout()

func action(i):
	match i:
		0,1,2,3:
			pressing = false
			if i==3:
				hero.interaction = 0
			hero.state = i
		4: hold = not hold
		5:
			hold = false
			hero.reset()
		6,7,8,9: speed = i-6
		10,11:
			corridor = false
			magnify = clampf((.436 if small else magnify)+(-.15 if i==10 else .15),.3,2.2)
			small = false
		12:
			if version==2 and not hold and hero.state in [1,2]:
				if hero.turn<=0: hero.turn = .26
			else: hero.direction *= -1
		13: light = not light
		14:
			corridor = false
			small = not small
		15:
			hero.rig = not hero.rig
			hero.queue_redraw()
		16:
			var old = hero
			version = 3-version
			hero = classic if version==1 else $Hero
			hero.state = old.state
			hero.reset()
			for field in ["phase","clock","interaction","direction","distance_run","rig","mix_pose"]:
				hero.set(field,old.get(field))
			if version==2:
				hero.previous_state = hero.state
				hero.wind = hero.mix_pose.z+.32*hero.mix_pose.y
				if hero.state==3:
					hero.gesture = smoothstep(.065,.375,hero.interaction)
					hero.release = smoothstep(.41,.695,hero.interaction)
			hero.show()
			old.hide()
			hero.queue_redraw()
		17: corridor = not corridor
	layout()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index==1 and not event.pressed:
		release_flirt()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [4,5]:
			action(11 if event.button_index==4 else 10)
		elif event.button_index == 1:
			for i in buttons.size():
				if buttons[i].has_point(event.position):
					action(i)
					return
			press_flirt()
	if event is InputEventKey and event.pressed and not event.echo:
		var key = [KEY_1,KEY_2,KEY_3,KEY_4,KEY_SPACE,KEY_R,KEY_5,KEY_6,KEY_7,KEY_8,KEY_MINUS,KEY_EQUAL,KEY_F,KEY_B,KEY_G,KEY_S,KEY_V,KEY_H].find(event.keycode)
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
	if corridor:
		for left in [19,w-164]:
			draw_rect(Rect2(left,87,158,354),Color("#fff7efe6"))
		draw_rect(Rect2(0,0,w,79),Color("#fff7efed"))
		draw_rect(Rect2(0,641,w,79),Color("#fff7efed"))
		ink = Color("#352439")
	else:
		draw_rect(Rect2(0,0,w,720),Color("#f6efe9") if light else Color("#211e30"))
		draw_line(Vector2(0,616),Vector2(w,616),Color(ink,.26),1)
		for j in range(-1,int(w/48)+2):
			var x = j*48-fposmod(hero.distance_run*abs(hero.scale.x),48)
			draw_line(Vector2(x,617),Vector2(x,626),Color(ink,.3),1)
	draw_set_transform(Vector2(w*(.71 if compare else .5),562 if corridor else 615),0,Vector2(abs(hero.scale.x),.065))
	var flight = 0.0
	if version==2:
		flight = clampf((-maxf(hero.foot(0).y,hero.foot(1).y)-60)/64,0,1)
	draw_circle(Vector2.ZERO,126-22*flight,Color(ink,.1-.055*flight))
	if compare:
		draw_set_transform(Vector2(w*.29,615),0,Vector2(abs(hero.scale.x),.065))
		draw_circle(Vector2.ZERO,126,Color(ink,.09))
	draw_set_transform(Vector2.ZERO)
	if compare:
		label_at("V1   /   ORIGINAL",Vector2(w*.29-71,676),17,ink)
		label_at("V2   /   POLISH",Vector2(w*.71-61,676),17,accent)
		label_at(NAMES[hero.state].to_upper()+"    ·    "+str(SPEED[speed])+"×",Vector2(w*.5-51,677),16,ink)
		return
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
	button("V"+str(version)+"    /    V",w-151,336,119,version==2)
	button("Hall   H",w-151,380,119,corridor)
	label_at("Hold to flirt",Vector2(34,333),15,ink)
	label_at("Release to return",Vector2(34,355),13,ink)
	label_at("MOTION    /    "+NAMES[hero.state].to_upper(),Vector2(w-154,683),14,ink)
