extends "res://actors.gd"

const Tuning = preload("res://tuning.gd")
@export var cfg: Tuning
const MAP := 4800.0
var record_path := "user://cupid_record.cfg"
var x := 355.0
var speed := 0.0
var camera := 0.0
var width := 1280.0
var clock := 0.0
var phase_player := 0.0
var steering := false
var movement_keys := {}
var turn_left := 0.0
var success_left := 0.0
var pose_phase := 0.0
var started := false
var ended := false
var resting := false
var remaining := 0.0
var energy := 100.0
var score := 0
var best := 0
var new_record := false
var save_results := true
var combo := 0
var longest := 0
var chain := 0.0
var total := 0
var charge := 0
var fever := 0.0
var people := []
var rivals := []
var followers := []
var serial := 0
var respawn := 0.0
var patrol_x := 1470.0
var patrol_dir := -1.0
var knocked_down := false
var stun := 0.0
var shield := 0.0
var dodge := 0.0
var cooldown := 0.0
var mode := "free"
var target := {}
var engaged := []
var drops := []
var warmup := 0.0
var join_wait := 0.0
var progress := 0.0
var notice := ""
var flash := 0.0
var good := false
var sparks := []
var held := -2
var point := Vector2.ZERO
var hover := Vector2(-200,-200)
var last_tap := -1.0
var rng := RandomNumberGenerator.new()

var modern = true
var gallery

func _ready():
	gallery = preload("res://anime/stage.gd").new()
	gallery.show_behind_parent = true
	add_child(gallery)
	$Campus.hide()
	var record = ConfigFile.new()
	if record.load(record_path)==OK:
		best = int(record.get_value("local","best",0))
	$Campus.draw.connect(func(): $Campus.campus(camera,width,clock))
	width = get_viewport_rect().size.x
	reset()
	gallery.sync()

func reset():
	movement_keys.clear()
	started = false
	ended = false
	resting = false
	new_record = false
	remaining = cfg.round_duration
	energy = 100
	score = 0
	total = 0
	longest = 0
	combo = 0
	charge = 0
	chain = 0
	fever = 0
	knocked_down = false
	stun = 0
	shield = 0
	dodge = 0
	cooldown = 0
	x = 355
	speed = 0
	camera = 0
	phase_player = 0
	pose_phase = 0
	turn_left = 0
	success_left = 0
	clock = 0
	face = 1
	clear_input()
	flash = 0
	last_tap = -1
	patrol_x = 1470
	patrol_dir = -1
	people.clear()
	rivals.clear()
	sparks.clear()
	drops.clear()
	followers.clear()
	serial = 0
	respawn = cfg.spawn_interval
	for i in cfg.npc_count:
		var pos = fposmod(575.0 + i*(MAP-140)/cfg.npc_count, MAP-140)
		spawn(185.0 if abs(pos-x)<105 else pos)
	for i in cfg.rival_count:
		var stations = [1040,1910,2090,3660,3810,3930]
		var start = stations[i] if i<stations.size() else fposmod(370+i*MAP/cfg.rival_count,MAP)
		rivals.append({"x":start,"home":start,"dir":1 if i%2 else -1,"alert":0.0,"power":1.0+0.23*(i%3),"id":i,"rest":0.0})

func spawn(pos):
	var kind = 1 if serial%3==1 else 0
	if people.all(func(n): return n.kind!=2) and (pos>3550 or cfg.npc_count==1 or serial>=cfg.npc_count):
		kind = 2
	var home = clampf(pos,90,MAP-90)
	people.append({"home":home,"x":home,"y":515.0+32*(serial%2),"id":serial,"kind":kind,
		"dir":1 if serial%2 else -1,"rate":rng.randf_range(0.65,1.25),"rest":0.0,"waiting":false,"bank":0.0})
	serial += 1

func screen(n):
	return Vector2(n.x-camera,n.y-128)

func dodge_pos():
	return Vector2(width-105,656)

func restart_pos():
	return Vector2(width/2,495)

func clear_input():
	steering = false
	held = -2
	mode = "free"
	target = {}
	engaged.clear()
	for r in rivals: r.alert = 0.0
	join_wait = 0
	warmup = 0
	progress = 0

func pick(p):
	var nearest = {}
	var dist = INF
	for n in people:
		var delta = p-screen(n)
		var d = delta.length_squared()
		if abs(delta.x)<48 and abs(delta.y)<128 and d<dist:
			nearest = n
			dist = d
	return nearest

func _notification(what):
	if what==NOTIFICATION_WM_MOUSE_EXIT:
		steering = false
		hover = Vector2(-200,-200)
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and started and not ended:
		resting = true
		movement_keys.clear()
		clear_input()
		speed = 0

func keyboard_moving():
	return movement_keys.has(KEY_A) or movement_keys.has(KEY_D)

func _input(e):
	if e is InputEventKey and not e.echo:
		var code = e.physical_keycode if e.physical_keycode else e.keycode
		if code in [KEY_A,KEY_D,KEY_S,KEY_W]:
			if not e.pressed:
				movement_keys.erase(code)
			elif not resting and not ended:
				if code==KEY_W:
					evade()
				else:
					movement_keys[code] = true
					if code!=KEY_S:
						started = true
						steering = false
			return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_M:
			modern = not modern
			gallery.visible = modern
			$Campus.visible = not modern
			if modern: gallery.sync()
			queue_redraw()
		elif ended and e.keycode in [KEY_R,KEY_ENTER]:
			reset()
		elif e.keycode==KEY_ESCAPE and not ended:
			movement_keys.clear()
			resting = not resting
			clear_input()
			speed = 0
		elif e.keycode==KEY_SPACE and not resting and not ended:
			evade()
		return
	var touch = e is InputEventScreenTouch or e is InputEventScreenDrag
	if not touch and not (e is InputEventMouseMotion or e is InputEventMouseButton): return
	var id = e.index if touch else -1
	if not touch: hover = e.position
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		if held==id:
			point = e.position
		elif not touch and held==-2 and mode=="free" and not keyboard_moving():
			steering = cfg.mouse_follow and started and not resting and not ended and stun<=0 and e.position.y>=98 and e.position.y<652
			if steering: point = e.position
		return
	if not touch and e.button_index!=MOUSE_BUTTON_LEFT: return
	if not e.pressed or e.canceled:
		if held==id:
			steering = false
			held = -2
			if mode=="link":
				clear_input()
				say("Đã lưu tiến trình")
		return
	steering = false
	var p = e.position
	if ended:
		if Rect2(restart_pos()-Vector2(142,40),Vector2(284,80)).has_point(p): reset()
		return
	if resting:
		resting = false
		return
	if p.y<98:
		if p.x>width-92:
			resting = true
			movement_keys.clear()
			clear_input()
			speed = 0
		return
	if stun>0: return
	started = true
	if p.y>=652:
		if p.x>width-200: evade()
		return
	if mode=="duel":
		if clock-last_tap>=cfg.tap_interval:
			last_tap = clock
			progress += cfg.tap_power
			burst(screen(target),3)
			if progress>=1: win()
		return
	if held!=-2: return
	var chosen = pick(p)
	if not chosen.is_empty():
		if chosen.rest>0:
			say("Chờ bạn ấy hồi sức")
			return
		if abs(chosen.x-x)>cfg.interaction_range:
			say("Lại gần hơn để kết nối")
			return
		target = chosen
		mode = "link"
		speed = 0
		progress = chosen.bank
		warmup = cfg.resume_delay if progress>0 else 0.0
		flash = 0
	held = id
	point = p

func evade():
	if cooldown>0 or stun>0: return
	started = true
	dodge = cfg.dodge_duration
	cooldown = cfg.dodge_cooldown

func say(s, positive=false):
	notice = s
	good = positive
	flash = 1.15

func burst(p,count):
	for i in count:
		sparks.append({"pos":p,"v":Vector2(rng.randf_range(-155,155),rng.randf_range(-260,-100)),"life":0.85})

# Alert time is continuous exposure, independent of the student's saved progress.
func competition(dt):
	if fever>0: return
	join_wait = maxf(0,join_wait-dt)
	for r in rivals:
		if r in engaged or engaged.size()>=cfg.max_contenders: continue
		if r.rest>0 or abs(r.x-target.x)>cfg.rival_range:
			r.alert = 0.0
			continue
		r.alert += dt
		if r.alert+0.00001<cfg.reaction_time or join_wait>0: continue
		if engaged.is_empty():
			mode = "duel"
			held = -2
			flash = 0
			last_tap = -1
			progress = clampf(cfg.duel_base+target.bank*cfg.prep_bonus,0.32,0.82)
		engaged.append(r)
		join_wait = cfg.join_delay

func drop_position(d):
	var fall = clampf(d.age/cfg.landing_time,0,1)
	return Vector2(d.x-camera,lerpf(413,569,fall*fall)+sin(d.age*5)*4)

func pickups(dt):
	for i in range(drops.size()-1,-1,-1):
		var d = drops[i]
		d.age += dt
		if d.age>=cfg.heart_lifetime:
			drops.remove_at(i)
			continue
		if d.age<cfg.landing_time or abs(x-d.x)>cfg.pickup_radius: continue
		drops.remove_at(i)
		var idx = d.level-1
		var points = cfg.heart_points[idx] if idx<cfg.heart_points.size() else 0
		var heal = cfg.heart_energy[idx] if idx<cfg.heart_energy.size() else 0
		score += points
		var before = energy
		energy = minf(100,energy+heal)
		burst(drop_position(d),6+d.level)
		if fever<=0 and d.level>=cfg.early_fever_tier and charge==cfg.fever_links-1 and mode=="free":
			charge = 0
			fever = cfg.fever_duration
			say("Tim lớn kích hoạt FEVER!   +%d" % points,true)
		else:
			say("Tim %d   +%d điểm   +%d năng lượng" % [d.level,points,roundi(energy-before)],true)

func win():
	success_left = 0.54
	var n = target
	total += 1
	combo += 1
	longest = maxi(longest,combo)
	chain = cfg.combo_window
	var gain = roundi(reward(n)*(1+min(combo-1,6)*cfg.combo_multiplier)*(2 if fever>0 else 1))
	score += gain
	drops.append({"x":n.x,"level":1+engaged.size(),"age":0.0})
	for r in engaged: r.rest = 4.0
	burst(screen(n),16)
	say("+%d   •   Chuỗi ×%d" % [gain,combo],true)
	people.erase(n)
	followers.push_front(n)
	if followers.size()>5: followers.pop_back()
	if fever<=0:
		charge += 1
		if charge>=cfg.fever_links:
			charge = 0
			fever = cfg.fever_duration
			say("FEVER!   ×2 điểm   +%d" % gain,true)
	clear_input()

func reward(n):
	return cfg.rewards[n.kind] if cfg.rewards.size()>n.kind else 100

func lose(hit):
	success_left = 0
	if not target.is_empty():
		target.rest = 2.0
		if not hit: target.bank = 0.0
	for r in engaged: r.rest = 2.5
	clear_input()
	speed = 0
	combo = 0
	energy = maxf(0,energy-cfg.energy_penalty)
	knocked_down = hit
	stun = cfg.penalty_duration
	shield = stun+cfg.immunity
	say(("Va chạm" if hit else "Thua tranh đấu")+"   −%d năng lượng" % cfg.energy_penalty)

func finish():
	ended = true
	clear_input()
	speed = 0
	new_record = score>best
	if new_record:
		best = score
		if save_results:
			var record = ConfigFile.new()
			record.set_value("local","best",best)
			if record.save(record_path)!=OK: push_warning("Cannot save local best")

func _process(delta):
	width = get_viewport_rect().size.x
	step(minf(delta,0.1))
	if modern: gallery.sync()
	queue_redraw()
	$Campus.queue_redraw()

func step(dt):
	camera = clampf(camera,0,maxf(0,MAP-width))
	if resting or ended: return
	clock += dt
	if not started: return
	remaining = maxf(0,remaining-dt)
	if remaining<=0 or energy<=0:
		finish()
		return
	for key in ["turn_left","success_left","stun","shield","dodge","cooldown","chain","fever","flash"]:
		set(key,maxf(0,get(key)-dt))
	if stun<=0: knocked_down = false
	if chain<=0: combo = 0
	for particle in sparks:
		particle.pos += particle.v*dt
		particle.v.y += 310*dt
		particle.life -= dt
	while not sparks.is_empty() and sparks[0].life<=0: sparks.pop_front()
	var gap = point.x+camera-x
	var wanted = 0.0
	# Use the same speed, braking and camera thresholds as pointer travel.
	if keyboard_moving() and mode=="free" and stun<=0:
		var axis = int(movement_keys.has(KEY_D))-int(movement_keys.has(KEY_A))
		var walking = movement_keys.has(KEY_S)
		gap = axis*(cfg.run_distance if walking else cfg.run_distance+1.)
		wanted = axis*(cfg.walk_speed if walking else cfg.run_speed)
	elif (held!=-2 or steering) and mode=="free" and stun<=0 and abs(gap)>cfg.idle_radius:
		wanted = sign(gap)*(cfg.run_speed if abs(gap)>cfg.run_distance else cfg.walk_speed)
	var brake = abs(wanted)<abs(speed) or speed*wanted<0
	speed = move_toward(speed,wanted,dt*(cfg.braking if brake else cfg.acceleration))
	x = clampf(x+speed*dt,65,MAP-65)
	if x<=65 or x>=MAP-65: speed = 0
	phase_player += dt*abs(speed)*0.036
	if floori(clock*cfg.pose_fps)!=floori((clock-dt)*cfg.pose_fps):
		pose_phase = phase_player
	if abs(speed)>1 and face!=sign(speed):
		face = sign(speed)
		turn_left = 0.11
	# Pan only during travel. Avoid pulling a stationary actor away from the pointer.
	if abs(speed)>1:
		var anchor = 0.5-face*cfg.camera_lead
		var goal = clampf(x-width*anchor,0,maxf(0,MAP-width))
		var pan = (goal-camera)*(1-exp(-cfg.camera_response*dt))
		var limit = abs(speed)*dt*(1.7 if abs(gap)>cfg.run_distance else 0.75)
		camera += clampf(pan,-limit,limit)
	var lead = x
	for n in followers:
		var desired = lead-face*61
		n.x = lerpf(n.x,desired,1-exp(-11*dt))
		lead = n.x
	for n in people:
		n.rest = maxf(0,n.rest-dt)
		if n==target: continue
		# Some students stop to chat. The performer lingers for a longer beat.
		n.waiting = (n.kind==1 and fposmod(clock+n.id,6.0)<1.3) or (n.kind==2 and fposmod(clock,5.0)<2.5)
		if n.waiting: continue
		n.x += n.dir*n.rate*cfg.npc_speed*dt
		if n.x>=minf(MAP-60,n.home+95): n.dir = -1
		if n.x<=maxf(60,n.home-95): n.dir = 1
	for r in rivals:
		r.rest = maxf(0,r.rest-dt)
		if r in engaged:
			var slot = engaged.find(r)
			var side = -1 if target.x>MAP-270 else 1
			r.x = move_toward(r.x,target.x+side*(103+slot*92),dt*320)
		elif r.alert>0:
			continue
		else:
			r.x += r.dir*dt*55
			if r.x>=minf(MAP-60,r.home+145): r.dir = -1
			if r.x<=maxf(60,r.home-145): r.dir = 1
	if people.size()<cfg.npc_count:
		respawn -= dt
		if respawn<=0:
			var spot = 90.0
			var space = -1.0
			for candidate in range(100,MAP,145):
				var room = abs(candidate-x)*0.5
				for n in people: room = minf(room,abs(n.x-candidate))
				if room>space:
					space = room
					spot = candidate
			spawn(spot)
			respawn = cfg.spawn_interval
	patrol_x += patrol_dir*cfg.patrol_speed*dt
	if patrol_x<55: patrol_dir = 1
	if patrol_x>MAP-55: patrol_dir = -1
	if abs(patrol_x-x)<55 and shield<=0 and fever<=0:
		if dodge>0:
			shield = maxf(cfg.immunity,1.0)
			say("Né thành công!",true)
		else:
			lose(true)
	pickups(dt)
	if mode=="link":
		var effort = cfg.effort[target.kind] if target.kind<cfg.effort.size() else 1.0
		var active = maxf(0,dt-warmup)
		warmup = maxf(0,warmup-dt)
		target.bank = minf(1,target.bank+active*(cfg.fever_speed if fever>0 else 1.0)/maxf(0.1,effort*cfg.interaction_duration))
		progress = target.bank
		if progress>=1: win()
		else: competition(dt)
	elif mode=="duel":
		competition(dt)
		var pressure = engaged[0].power
		for i in range(1,engaged.size()): pressure += cfg.extra_pressure*engaged[i].power
		progress -= dt*cfg.duel_drain*cfg.rival_difficulty*pressure
		if progress<=0: lose(false)
	if mode!="free" and fever<=0:
		energy = maxf(0,energy-cfg.energy_consumption*dt)
	elif stun<=0:
		energy = minf(100,energy+cfg.energy_regeneration*dt)
	if energy<=0: finish()

# Canvas presentation. The actor renderer is replaceable independently of round logic.
const INK = Color("20243c")
const ROSE = Color("c72f57")
const PURPLE = Color("693e82")
const MINT = Color("007a78")
const GOLD = Color("ffc653")
const PAPER = Color("fffaf0")
var face := 1.0
var styles := {}
var font_bold := FontVariation.new()

func box(cx,cy,w,h,color,r=20):
	var rect = Rect2(cx-w*0.5,cy-h*0.5,w,h)
	var radius = int(minf(r,minf(w,h)/2))
	var key = Vector2i(color.to_rgba32(),radius)
	if not styles.has(key):
		var style = StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(radius)
		styles[key] = style
	draw_style_box(styles[key],rect)

func panel(cx,cy,w,h,color=PAPER,r=20):
	box(cx,cy+4,w+4,h+4,Color("37294844"),r+2)
	box(cx,cy,w+4,h+4,PAPER,r+2)
	box(cx,cy,w,h,color,r)

func label(s,cx,cy,size=20,color=INK):
	var length = font_bold.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font_bold,Vector2(round(cx-length/2),round(cy+size*0.34)),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func heart(p,r,color):
	# Avoid degenerate triangulation at the end of a particle's life.
	if r<0.8: return
	draw_circle(p+Vector2(-0.43,-0.29)*r,r*0.57,color,true,-1,true)
	draw_circle(p+Vector2(0.43,-0.29)*r,r*0.57,color,true,-1,true)
	draw_colored_polygon([p+Vector2(-0.91,0.02)*r,p+Vector2(0,-0.31)*r,
		p+Vector2(0.91,0.02)*r,p+Vector2(0,1)*r],color)

func meter(cx,cy,w,h,value,color,base=Color("e7deeb")):
	box(cx,cy,w,h,base,h/2)
	var size = w*clampf(value,0,1)
	if size>1: box(cx-(w-size)/2,cy,size,h,color,h/2)

func _draw():
	if not is_node_ready(): return
	if font_bold.base_font==null:
		font_bold.base_font = ThemeDB.fallback_font
		font_bold.variation_embolden = 0.65
	if modern:
		gallery.effects()
		hud()
		if resting or ended: overlay()
		return
	var px = x-camera
	var beat = floor(clock*cfg.pose_fps)/cfg.pose_fps
	var look = face if target.is_empty() else (1 if target.x>=x else -1)
	var hero = Vector2(px,563-85*sin(PI*dodge/maxf(cfg.dodge_duration,0.01)))
	var duel = mode=="duel"
	for i in range(followers.size()-1,-1,-1):
		var n = followers[i]
		var p = Vector2(n.x-camera,486+sin(beat*4+i)*5)
		if p.x<-80 or p.x>width+80: continue
		person(p,"follower",n.id,face,0.5 if abs(speed)>1 else 0,beat*8+i,"happy")
		heart(p-Vector2(0,170),7,ROSE)
	for r in rivals:
		var rx = r.x-camera
		if rx<-80 or rx>width+80: continue
		var fighting = r in engaged
		var watching = r.alert>0 and not fighting and engaged.size()<cfg.max_contenders
		var facing = (-1 if target.x<r.x else 1) if fighting or watching else r.dir
		person(Vector2(rx,466),"rival",r.id,facing,0 if watching or fighting or not started else 0.46,beat*5+r.id,"battle" if fighting else ("focus" if watching else "normal"))
		if watching:
			box(rx,200,54,24,INK,3)
			label("!",rx,196,16,GOLD)
			meter(rx,207,46,4,r.alert/cfg.reaction_time,GOLD,PURPLE)
	var hot = pick(hover) if mode=="free" else {}
	for n in people:
		var nx = n.x-camera
		if nx<-75 or nx>width+75: continue
		var sel = n==target
		var near = abs(n.x-x)<=cfg.interaction_range and n.rest<=0
		if (hot==n and near) or sel:
			draw_circle(Vector2(nx,n.y-142),64,Color("fff1b84a"))
		person(Vector2(nx,n.y),"special" if n.kind==2 else "npc",n.id,(-look if sel else n.dir),
			0 if sel or not started or n.waiting else 0.48,beat*4*n.rate+n.id,"happy" if sel else ("shock" if n.rest>0 else "normal"))
		if not sel and (n.bank>0 or n.kind==2 or hot==n):
			var yy = n.y-267
			if abs(nx-px)<65: yy = minf(yy,hero.y-268)
			if n.bank>0 or hot==n:
				box(nx,yy,70,24,INK,3)
				heart(Vector2(nx-22,yy),7,GOLD if n.kind==2 else Color("ff95ac"))
				var value = ("%d%%" % floori(n.bank*100)) if n.bank>0 else "+"+str(reward(n))
				label(value if n.rest<=0 else "...",nx+9,yy,14,PAPER if near else Color("c8bfbd"))
				if n.bank>0: meter(nx,yy+12,68,4,n.bank,GOLD,INK)
			else: ac_star(nx,yy,11)
	var ox = patrol_x-camera
	if ox>=-70 and ox<width+70:
		person(Vector2(ox,585),"patrol",3,patrol_dir,0.55 if started else 0,beat*6,"normal")
		if abs(patrol_x-x)<330 and fever<=0:
			label("!",ox,313,26,ROSE)
	if fever>0 or shield>0:
		for i in 8:
			var angle = beat*3+i*TAU/8
			ac_star(px+sin(angle)*67,hero.y-115+cos(angle)*136,6)
	var mood = "normal"
	if knocked_down and stun>0.2: mood="down"
	elif stun>0: mood="fail"
	elif duel: mood="battle"
	elif mode=="link": mood="focus"
	elif success_left>0: mood="success"
	elif turn_left>0: mood="turn"
	var gait = 0 if abs(speed)<1 else (1.0 if abs(speed)>cfg.walk_speed else 0.58)
	person(hero,"player",0,look,gait,pose_phase if gait>0 else beat*3,mood)
	if mode!="free":
		var dest = Vector2(target.x-camera,target.y-207)
		var source = hero+Vector2(look*(24 if duel else 16),-219)
		for opponent in engaged:
			var start = Vector2(opponent.x-camera+24*sign(target.x-opponent.x),247)
			draw_line(start,dest,PURPLE,6,true)
			draw_line(start,dest,Color("e3bfff"),2,true)
		draw_line(source,dest,Color("cf214c99"),10,true)
		draw_line(source,dest,PAPER,3,true)
		for i in 3: heart(source.lerp(dest,fposmod(beat*1.45+i/3.0,1.0)),7,ROSE)
		var center = clampf(dest.x,160,width-160)
		box(center,139,290,48,INK,5)
		var msg = "KẾT NỐI    %d%%" % floori(progress*100)
		if warmup>0: msg="NỐI LẠI"
		if duel: msg = "%d ĐỐI THỦ     •     TIM CẤP %d" % [engaged.size(),1+engaged.size()]
		label(msg,center,130,15,PAPER)
		meter(center,150,264,10,progress,ROSE,PURPLE if duel else Color("51556a"))
		if duel: draw_circle(Vector2(center-132+264*progress,150),6,PAPER)
	for d in drops:
		var pos = drop_position(d)
		var rad = 15+d.level*5
		if d.age>cfg.heart_lifetime-2: rad *= 0.9+0.1*sin(clock*14)
		heart(pos,rad+3,PAPER)
		heart(pos,rad,ROSE if d.level<3 else Color("cf4d10"))
		label(d.level,pos.x,pos.y-2,17,PAPER)
	for s in sparks:
		heart(s.pos,12*s.life,Color(1,0.15,0.36,s.life))
	hud()
	if resting or ended: overlay()

func hud():
	var mid = width/2
	var rose = Color("ff8197")
	var brass = Color("dcba76")
	box(mid,42,width,84,INK,0)
	box(mid,83,width,2,brass,0)
	label("NĂNG LƯỢNG",89,23,15,PAPER)
	label(ceili(energy),235,23,16,rose)
	meter(140,48,224,12,energy/100.0,rose,Color("454960"))
	label("FEVER",303,23,15,GOLD if fever>0 else PAPER)
	if fever>0:
		meter(307,48,80,10,fever/cfg.fever_duration,GOLD)
	else:
		for i in cfg.fever_links:
			heart(Vector2(270+(i+0.5)*78/cfg.fever_links,48),minf(9,34.0/cfg.fever_links),rose if i<charge else Color("686b80"))
	label("%02d:%02d" % [ceili(remaining)/60,ceili(remaining)%60],mid,35,35,GOLD if remaining<15 else PAPER)
	var zone = ["Thư viện","Sân trường","Nhạc viện"][mini(2,int(x/1600))]
	label(zone,mid,66,14,brass)
	for side in [-1,1]:
		var origin = mid+side*90
		box(origin,37,36,1,brass,0)
		ac_star(origin+side*20,37,5)
	label("ĐIỂM",width-292,24,14,brass)
	label("%07d" % score,width-292,51,24,PAPER)
	heart(Vector2(width-196,39),11,rose)
	label(total,width-169,39,19,PAPER)
	if combo>1: label("×%d" % combo,width-116,39,18,GOLD)
	for offset in [-5,5]: box(width-49+offset,40,5,21,PAPER,1)
	if flash>0 and mode=="free":
		box(mid,126,410,38,INK,4)
		label(notice,mid,126,17,brass if good else PAPER)
	if not started:
		box(width-115,116,186,32,INK,12)
		label("M   /   "+("ANIME" if modern else "CLASSIC"),width-115,116,14,PAPER)
	var closing = (speed-patrol_dir*cfg.patrol_speed)*sign(patrol_x-x)
	var danger = closing>0 and abs(patrol_x-x)<minf(410,55+closing*cfg.dodge_duration*0.95) and shield<=0 and dodge<=0 and fever<=0
	var hint = "A/D chạy  •  Giữ S đi bộ  •  W hoặc Space né  •  Giữ để kết nối"
	if danger: hint = "Tuần tra đang gần!   Nhấn NÉ hoặc phím cách"
	elif mode=="duel": hint = "Chạm nhanh để đẩy thanh hồng sang phải!"
	elif mode=="link": hint = "Nhả để lưu   •   Giữ tiếp để tranh tim lớn"
	elif fever>0: hint = "FEVER   •   ×2 điểm   •   Miễn va chạm"
	elif charge==cfg.fever_links-1 and drops.any(func(d): return d.level>=cfg.early_fever_tier):
		hint = "Nhặt tim lớn để bật FEVER sớm"
	elif not drops.is_empty(): hint = "Đi qua tim để lấy điểm và hồi năng lượng"
	elif started: hint = "Đưa trỏ ra xa để chạy   •   Nhả sớm để lưu tiến trình"
	box(mid,686,width,68,INK,0)
	box(mid,652,width,2,brass,0)
	box(107,686,154,3,Color("77788a"))
	for student in people:
		if student.kind==2: ac_star(30+154*student.x/MAP,686,8)
	draw_circle(Vector2(30+154*x/MAP,686),5,rose,true,-1,true)
	label(hint,mid+14,686,minf(18,(width-390)/29),GOLD if danger else PAPER)
	box(width-100,686,130,38,Color("454960") if cooldown>0 else ROSE,5)
	label("NÉ" if cooldown<=0 else "%.1f s" % cooldown,width-100,686,18,PAPER)

func overlay():
	var mid = width/2
	draw_rect(Rect2(0,0,width,720),Color("201936a6"))
	panel(mid,354,540,420,PAPER,39)
	heart(Vector2(mid,187),23,ROSE)
	label(("HẾT GIỜ" if remaining<=0 else "HẾT NĂNG LƯỢNG") if ended else "TẠM DỪNG",mid,240,32)
	if ended:
		label("%d điểm" % score,mid,305,44,ROSE)
		label("Kết nối %d     •     Chuỗi tốt nhất ×%d" % [total,longest],mid,368,21)
		label(("Kỷ lục mới!  " if new_record else "Kỷ lục  ")+str(best),mid,416,22,MINT)
	else:
		label("Giữ mục tiêu để kết nối",mid,306,22)
		label("Chạm nhanh khi bị tranh giành",mid,353,22,PURPLE)
		label("Né tuần tra để bảo vệ chuỗi",mid,400,22)
	panel(mid,495,278,65,ROSE,31)
	label("CHƠI LẠI" if ended else "TIẾP TỤC",mid,495,23,PAPER)
