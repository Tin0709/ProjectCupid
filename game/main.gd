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
var stun := 0.0
var shield := 0.0
var dodge := 0.0
var cooldown := 0.0
var mode := "free"
var target := {}
var rival := {}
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

func _ready():
	var record = ConfigFile.new()
	if record.load(record_path)==OK:
		best = int(record.get_value("local","best",0))
	$Campus.draw.connect(func(): $Campus.campus(camera,width,clock))
	width = get_viewport_rect().size.x
	reset()

func reset():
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
	stun = 0
	shield = 0
	dodge = 0
	cooldown = 0
	x = 355
	speed = 0
	camera = 0
	phase_player = 0
	face = 1
	clear_input()
	flash = 0
	last_tap = -1
	patrol_x = 1470
	patrol_dir = -1
	people.clear()
	rivals.clear()
	sparks.clear()
	followers.clear()
	serial = 0
	respawn = cfg.spawn_interval
	for i in cfg.npc_count:
		var pos = fposmod(575.0 + i*(MAP-140)/cfg.npc_count, MAP-140)
		spawn(185.0 if abs(pos-x)<105 else pos)
	for i in cfg.rival_count:
		var start = fposmod(1040+i*MAP/cfg.rival_count,MAP)
		rivals.append({"x":start,"home":start,"dir":1 if i%2 else -1,"power":1.0+0.23*(i%3),"id":i,"rest":0.0})

func spawn(pos):
	var kind = 1 if serial%3==1 else 0
	if people.all(func(n): return n.kind!=2) and (pos>3550 or cfg.npc_count==1 or serial>=cfg.npc_count):
		kind = 2
	var home = clampf(pos,90,MAP-90)
	people.append({"home":home,"x":home,"y":515.0+32*(serial%2),"id":serial,"kind":kind,
		"dir":1 if serial%2 else -1,"rate":rng.randf_range(0.65,1.25),"rest":0.0,"waiting":false})
	serial += 1

func screen(n):
	return Vector2(n.x-camera,n.y-78)

func dodge_pos():
	return Vector2(width-105,656)

func restart_pos():
	return Vector2(width/2,495)

func clear_input():
	held = -2
	mode = "free"
	target = {}
	rival = {}
	progress = 0

func pick(p):
	var nearest = {}
	var dist = INF
	for n in people:
		var delta = p-screen(n)
		var d = delta.length_squared()
		var tag_y = n.y-183
		if abs(n.x-x)<95 and mode=="free" and dodge<=0: tag_y = 322
		var on_tag = abs(p.y-tag_y)<20 and abs(delta.x)<48
		if (on_tag or (abs(delta.x)<52 and abs(delta.y)<83)) and d<dist:
			nearest = n
			dist = d
	return nearest

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and started and not ended:
		resting = true
		clear_input()
		speed = 0

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if ended and e.keycode in [KEY_R,KEY_ENTER]:
			reset()
		elif e.keycode==KEY_ESCAPE and not ended:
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
		if held==id: point = e.position
		return
	if not touch and e.button_index!=MOUSE_BUTTON_LEFT: return
	if not e.pressed or e.canceled:
		if held==id:
			held = -2
			if mode=="link":
				clear_input()
				say("Đã ngắt kết nối")
		return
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
			clear_input()
			speed = 0
		return
	if stun>0: return
	started = true
	if p.y>614 and p.x>width-200:
		evade()
		return
	if mode=="duel":
		if clock-last_tap>=0.09:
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
			say("Lại gần hơn • Giữ trên nền để đi")
			return
		target = chosen
		mode = "link"
		speed = 0
		progress = 0
		for other in rivals:
			if other.rest<=0 and abs(other.x-target.x)<cfg.rival_range:
				if rival.is_empty() or abs(other.x-target.x)<abs(rival.x-target.x):
					rival = other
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

func win():
	var n = target
	total += 1
	combo += 1
	longest = maxi(longest,combo)
	chain = cfg.combo_window
	var gain = roundi(reward(n)*(1+min(combo-1,6)*cfg.combo_multiplier)*(2 if fever>0 else 1))
	score += gain
	energy = minf(100,energy+cfg.energy_reward)
	if not rival.is_empty(): rival.rest = 4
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
	if not target.is_empty(): target.rest = 2.0
	if not rival.is_empty(): rival.rest = 2.5
	clear_input()
	speed = 0
	combo = 0
	energy = maxf(0,energy-cfg.energy_penalty)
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
	queue_redraw()
	$Campus.queue_redraw()

func step(dt):
	if resting or ended: return
	clock += dt
	if not started: return
	remaining = maxf(0,remaining-dt)
	if remaining<=0 or energy<=0:
		finish()
		return
	for key in ["stun","shield","dodge","cooldown","chain","fever","flash"]:
		set(key,maxf(0,get(key)-dt))
	if chain<=0: combo = 0
	for particle in sparks:
		particle.pos += particle.v*dt
		particle.v.y += 310*dt
		particle.life -= dt
	while not sparks.is_empty() and sparks[0].life<=0: sparks.pop_front()
	var gap = point.x+camera-x
	var wanted = 0.0
	if held!=-2 and mode=="free" and abs(gap)>20:
		wanted = sign(gap)*(cfg.run_speed if abs(gap)>cfg.run_distance else cfg.walk_speed)
	speed = move_toward(speed,wanted,dt*2250)
	x = clampf(x+speed*dt,65,MAP-65)
	if x<=65 or x>=MAP-65: speed = 0
	phase_player += dt*abs(speed)*0.042
	camera = lerpf(camera,clampf(x-width*0.46,0,maxf(0,MAP-width)),1-exp(-6*dt))
	if abs(speed)>1: face = sign(speed)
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
		if r==rival:
			r.x = move_toward(r.x,target.x+sign(r.x-target.x)*100,dt*150)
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
	if mode=="link":
		var effort = cfg.effort[target.kind] if target.kind<cfg.effort.size() else 1.0
		progress += dt*(1.8 if fever>0 else 1.0)/maxf(0.1,effort*cfg.interaction_duration)
		if not rival.is_empty() and progress>=0.42 and fever<=0:
			mode = "duel"
			progress = 0.48
			held = -2
			flash = 0
		elif progress>=1: win()
	elif mode=="duel":
		progress -= dt*0.245*cfg.rival_difficulty*rival.power
		if progress<=0: lose(false)
	if mode!="free" and fever<=0:
		energy = maxf(0,energy-cfg.energy_consumption*dt)
	elif stun<=0:
		energy = minf(100,energy+cfg.energy_regeneration*dt)
	if energy<=0: finish()

# Canvas presentation. The actor renderer is replaceable independently of round logic.
const INK = Color("292542")
const ROSE = Color("f13e68")
const PURPLE = Color("7745bd")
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
	var pts = PackedVector2Array()
	for i in 32:
		var u = TAU*i/32
		pts.append(p+Vector2(16*pow(sin(u),3),-13*cos(u)+5*cos(2*u)+2*cos(3*u)+cos(4*u))*r/16)
	draw_colored_polygon(pts,color)

func meter(cx,cy,w,h,value,color,base=Color("e7deeb")):
	box(cx,cy,w,h,base,h/2)
	var size = w*clampf(value,0,1)
	if size>1: box(cx-(w-size)/2,cy,size,h,color,h/2)

func _draw():
	if not is_node_ready(): return
	if font_bold.base_font==null:
		font_bold.base_font = ThemeDB.fallback_font
		font_bold.variation_embolden = 0.65
	var px = x-camera
	var look = face if target.is_empty() else (1 if target.x>=x else -1)
	var jump = 85*sin(PI*dodge/maxf(cfg.dodge_duration,0.01))
	var hero = Vector2(px,563-jump)
	for i in range(followers.size()-1,-1,-1):
		var n = followers[i]
		var p = Vector2(n.x-camera,506+sin(clock*4+i)*6)
		if p.x<-80 or p.x>width+80: continue
		person(p,"follower",n.id,face,0.3,clock*6+i,"happy")
		heart(p-Vector2(0,112),8,ROSE)
	for r in rivals:
		var rx = r.x-camera
		if rx<-80 or rx>width+80: continue
		person(Vector2(rx,465),"rival",r.id,r.dir,0.8,clock*6,"focus" if r==rival else "normal")
		if r.rest<=0:
			panel(rx,285,86,29,PURPLE,13)
			label("ĐỐI THỦ",rx,285,14,PAPER)
	var ox = patrol_x-camera
	if ox>=-70 and ox<width+70:
		person(Vector2(ox,585),"patrol",3,patrol_dir,1,clock*7,"normal")
		draw_arc(Vector2(ox,570),38,0,TAU,40,Color("f26b23"),4,true)
	var hot = pick(hover) if mode=="free" else {}
	for n in people:
		var nx = n.x-camera
		if nx<-75 or nx>width+75: continue
		var sel = n==target
		var near = abs(n.x-x)<=cfg.interaction_range and n.rest<=0
		if (hot==n and near) or sel:
			draw_circle(Vector2(nx,n.y-74),84,Color("fffbe378"))
			draw_arc(Vector2(nx,n.y-74),85,0,TAU,60,ROSE,4,true)
		person(Vector2(nx,n.y),"special" if n.kind==2 else "npc",n.id,n.dir,
			0 if sel or not started or n.waiting else 0.85,clock*5*n.rate+n.id,"happy" if sel else ("shock" if n.rest>0 else "normal"))
		if not sel:
			var col = Color("ba6400") if n.kind==2 else MINT
			var yy = n.y-183
			if abs(nx-px)<95 and mode=="free" and dodge<=0: yy = hero.y-241
			panel(nx,yy,89,32,col if near else Color("635d74"),15)
			heart(Vector2(nx-25,yy),9,GOLD if n.kind==2 else Color("ffb2c6"))
			label("+"+str(reward(n)) if n.rest<=0 else "...",nx+11,yy,17,PAPER)
	if ox>=0 and ox<=width:
		panel(ox,403,40,36,Color("d74a17"))
		label("!",ox,402,25,PAPER)
	if fever>0 or shield>0:
		draw_circle(hero-Vector2(0,78),92,Color("ffd34755") if fever>0 else Color("6efff954"))
		draw_arc(hero-Vector2(0,78),92,0,TAU,56,GOLD if fever>0 else MINT,4,true)
	person(hero,"player",0,look,0 if speed==0 else (1.7 if abs(speed)>cfg.walk_speed else 1.0),
		phase_player if speed!=0 else clock*3,"shock" if stun>0 else ("focus" if mode!="free" else ("happy" if flash>0 and good else "normal")))
	if mode=="free" and dodge<=0 and stun<=0:
		draw_colored_polygon([hero+Vector2(-10,-171),hero+Vector2(10,-171),hero+Vector2(0,-159)],ROSE)
		panel(px,hero.y-188,72,31,ROSE)
		label("BẠN",px,hero.y-188,16,PAPER)
	elif mode!="free":
		var dest = screen(target)
		var source = hero+Vector2(look*26,-89)
		var duel = mode=="duel"
		if duel: draw_line(Vector2(rival.x-camera,378),dest,PURPLE,8,true)
		draw_line(source,dest,Color("fb509780"),17,true)
		draw_line(source,dest,PAPER,7,true)
		for i in 5:
			heart(source.lerp(dest,fposmod(clock*0.9+i*0.2,1.0)),10,ROSE)
		var center = clampf(dest.x,165,width-165)
		panel(center,230,312,81,INK)
		label("CHẠM LIÊN TỤC!" if duel else ("ĐỐI THỦ ĐANG ĐẾN!" if not rival.is_empty() and fever<=0 else "GIỮ ĐỂ KẾT NỐI"),center,213,20,PAPER)
		meter(center,247,274,16,progress,ROSE,PURPLE if duel else Color("5e5775"))
		if duel: draw_circle(Vector2(center-137+274*progress,247),10,PAPER)
	for s in sparks:
		heart(s.pos,12*s.life,Color(1,0.15,0.36,s.life))
	hud()
	if resting or ended: overlay()

func hud():
	var mid = width/2
	var slim = width<1090
	var left = 143 if slim else 177
	panel(left,57,left*2-48,68)
	heart(Vector2(58,54),21,ROSE)
	label("NĂNG LƯỢNG",left+5,43,15)
	label(str(ceili(energy)),left*2-58,43,16,ROSE)
	meter(left+29,68,left*2-156,13,energy/100.0,ROSE)
	panel(mid,58,163,72,INK,32)
	label("%02d:%02d" % [ceili(remaining)/60,ceili(remaining)%60],mid,57,36,GOLD if remaining<15 else PAPER)
	panel(width-217,57,235,68)
	label("ĐIỂM",width-273,43,14,MINT)
	label(str(score),width-273,70,24)
	draw_line(Vector2(width-211,38),Vector2(width-211,77),Color("ded5d7"),2)
	heart(Vector2(width-184,56),12,ROSE)
	label(str(total),width-141,57,23)
	panel(width-55,57,58,60,INK)
	for d in [-5,5]: box(width-55+d,57,6,23,PAPER,3)
	panel(124,121,195,37,ROSE if fever>0 else INK)
	label("FEVER",70,121,15,PAPER)
	meter(158,121,100,11,fever/maxf(0.01,cfg.fever_duration) if fever>0 else float(charge)/cfg.fever_links,GOLD,Color("645774"))
	if combo>1: label("×%d" % combo,251,121,24,INK)
	var zone = ["Thư viện","Sân trường","Nhạc viện"][mini(2,int(x/1600))]
	panel(width-134,121,212,37,INK)
	label(zone,width-184,121,15,PAPER)
	var origin = width-126
	box(origin+40,121,80,4,Color("9489a1"))
	for student in people:
		if student.kind==2: ac_star(origin+80*student.x/MAP,121,9)
	draw_circle(Vector2(origin+80*x/MAP,121),6,ROSE,true,-1,true)
	if flash>0 and mode=="free":
		panel(mid,185,410,48,MINT if good else INK)
		label(notice,mid,185,18,PAPER)
	var closing = (speed-patrol_dir*cfg.patrol_speed)*sign(patrol_x-x)
	var danger = closing>0 and abs(patrol_x-x)<minf(410,55+closing*cfg.dodge_duration*0.95) and shield<=0 and dodge<=0 and fever<=0
	var hint = "Giữ trên nền để đi  •  Giữ vào sinh viên để kết nối"
	if danger: hint = "Tuần tra đang gần!   Nhấn NÉ hoặc phím cách"
	elif mode=="duel": hint = "Chạm nhanh để đẩy thanh hồng sang phải!"
	elif mode=="link": hint = "Đừng thả tay!   •   Thanh đầy sẽ kết nối"
	elif fever>0: hint = "FEVER   •   ×2 điểm   •   Miễn va chạm"
	elif started: hint = "Giữ xa để chạy   •   Tiếp cận mục tiêu màu xám"
	var bw = minf(width-260,594)
	panel((width-166)/2,656,bw,54,Color("bc401d") if danger and mode=="free" else INK,26)
	label(hint,(width-166)/2,656,minf(20,bw/29),PAPER)
	panel(width-105,656,154,60,Color("756d88") if cooldown>0 else ROSE,29)
	label("NÉ" if cooldown<=0 else "%.1f s" % cooldown,width-105,655,24,PAPER)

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
