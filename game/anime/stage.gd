extends Node2D

const Actor = preload("res://anime/cast.gd")
var actors = {}
var backdrop = ColorRect.new()
var previous_clock = -1.0
var live = {}
var g
var shadows = []
var result = {}
var old_battle = []
var old_total = 0
var pulse_time = -10.
var pulse_world = Vector2.ZERO
var old_drops = []
var pulse_level = 0

func _ready():
	g = get_parent()
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.material = ShaderMaterial.new()
	backdrop.material.shader = preload("res://anime/gallery.gdshader")
	backdrop.material.set_shader_parameter("hall",preload("res://anime/gallery.png"))
	backdrop.show_behind_parent = true
	add_child(backdrop)
	y_sort_enabled = true

func actor(key,skin,pos,facing,mood,factor,dt,tint=Color.WHITE):
	if pos.x < -135 or pos.x > g.width+135: return
	var fresh = not actors.has(key)
	if fresh:
		var unit = Actor.new()
		unit.skin = skin
		add_child(unit)
		actors[key] = unit
		unit.clock = fposmod(float(key.hash()%100)*.131,8)
		unit.phase = fposmod(unit.clock,1)
	var a = actors[key]
	live[key] = true
	var world = pos.x+g.camera
	var vel = 0.0 if fresh or dt<=0 else abs(world-a.world_x)/dt
	a.world_x = world
	a.show()
	a.position = pos
	a.scale = Vector2(facing,1)*factor
	a.modulate = tint
	if key=="guard" and minf(abs(g.patrol_x-g.x),abs(g.patrol_x-g.target.x) if not g.target.is_empty() else 500)<84:
		a.modulate.a=.56
	if skin=="m" and key!="guard" and mood!="link" and g.mode!="free" and abs(world-g.target.x)<68:
		a.modulate.a=.48
	a.perform(dt,vel,mood)
	shadows.append([Vector2(pos.x,563 if skin=="b" else pos.y),factor,skin=="b" and pos.y<560])

func sync():
	if previous_clock>g.clock:
		for a in actors.values(): a.queue_free()
		actors.clear()
		result.clear()
		old_battle.clear()
		old_drops.clear()
		pulse_time=-10.
	var dt = clampf(g.clock-previous_clock,0,.1) if previous_clock>=0 else 0.
	previous_clock = g.clock
	for d in old_drops:
		if not d in g.drops and d.age>=g.cfg.landing_time and d.age<g.cfg.heart_lifetime:
			pulse_time=g.clock
			pulse_world=Vector2(d.x,566)
			pulse_level=d.level
	old_drops=g.drops.duplicate()
	backdrop.size = Vector2(g.width,720)
	backdrop.material.set_shader_parameter("scroll",g.camera)
	backdrop.material.set_shader_parameter("viewport_width",g.width)
	live.clear()
	shadows.clear()
	var face = g.face if g.target.is_empty() else sign(g.target.x-g.x)
	if face==0: face=1
	if g.engaged.is_empty() and not old_battle.is_empty():
		for id in old_battle: result[id]=[g.clock+.98,"defeat" if g.total>old_total else "victory"]
	old_total = g.total
	old_battle.clear()
	for r in g.rivals:
		var battle = r in g.engaged
		if battle: old_battle.append(r.id)
		var notice = battle or r.alert>0
		var look = (-1 if g.target.x<r.x else 1) if notice else r.dir
		var mood = "battle" if battle else ("notice" if notice else "")
		if result.has(r.id) and g.clock<result[r.id][0]: mood = result[r.id][1]
		actor("c%d"%r.id,"c",Vector2(r.x-g.camera,466),look,mood,.322,dt)
	for n in g.people:
		var mood = "link" if n==g.target else ("shock" if n.rest>1.42 else "")
		actor("m%d"%n.id,"m",Vector2(n.x-g.camera,n.y),-face if n==g.target else n.dir,mood,.356,dt)
	for i in g.followers.size():
		var n = g.followers[i]
		actor("m%d"%n.id,"m",Vector2(n.x-g.camera,489+i*4),g.face,"charmed",.322,dt,Color(1,.94,.98,.83))
	actor("guard","m",Vector2(g.patrol_x-g.camera,585),g.patrol_dir,"patrol",.38,dt,Color(.72,.77,.87))
	var pos = Vector2(g.x-g.camera,563)
	actor("b","b",pos,face,"casting" if g.mode!="free" else ("hurt" if g.stun>0 else ""),.346,dt)
	actors.b.jump_pose(g.dodge,g.cfg.dodge_duration)
	for key in actors.keys():
		if not live.has(key):
			actors[key].queue_free()
			actors.erase(key)
	queue_redraw()

func _draw():
	# Structural mullions mask the joins between repeating glass bays.
	for j in 5:
		var x=1320*j-g.camera*.79
		if x < -55 or x>g.width+55: continue
		draw_rect(Rect2(x-31,0,62,449),Color("37405944"))
		draw_rect(Rect2(x-22,0,44,445),Color("7f8caa"))
		draw_rect(Rect2(x-19,0,36,440),Color("d4c8bb"))
		draw_rect(Rect2(x-17,0,5,440),Color("fff2d5"))
		draw_rect(Rect2(x+9,0,8,440),Color("b2a9a7"))
		draw_rect(Rect2(x-24,425,48,20),Color("707386"))
	for sh in shadows:
		for k in 4:
			draw_set_transform(sh[0]+Vector2(-3*k,0),0,Vector2(1,.15))
			draw_circle(Vector2.ZERO,sh[1]*(83+31*k),Color(.19,.12,.29,.033 if sh[2] else .092),true,-1,true)
	draw_set_transform(Vector2.ZERO)
	for i in 48:
		var p=Vector2(fposmod(i*241-g.camera*.89+sin(i+g.clock*.46)*23,g.width),110+fposmod(i*79-g.clock*9,425))
		draw_circle(p,1.45+.6*sin(i),Color(1,.98,.79,.48+.28*sin(i+g.clock*2)),true,-1,true)

func sparkle(p,size,color):
	if size<.5: return
	var ps=PackedVector2Array()
	for i in 8:
		ps.append(p+Vector2.UP.rotated(i*PI/4)*size*(.28 if i%2 else 1.0))
	g.draw_colored_polygon(ps,color)

func halo(p,r,color):
	for i in 6:
		g.draw_circle(p,r*(1.-.13*i),Color(color,.045+i*.01),true,-1,true)

func beam(a,b,col):
	if a.distance_to(b)<22: return
	var path = PackedVector2Array()
	var bend = clampf(abs(b.x-a.x)*.14,8,42)
	for j in 37:
		var f=j/36.
		path.append(a.lerp(b,f)+Vector2(0,-sin(f*PI)*bend))
	for i in 4:
		g.draw_polyline(path,Color(col,[.085,.23,.59,.96][i]),[24,14,7,4][i],true)
	g.draw_polyline(path,Color("fff9ec"),1.9,true)
	for j in 14:
		var f = fposmod(j*.618+g.clock*.94,1.)
		var p=a.lerp(b,f)+Vector2(0,-sin(f*PI)*bend)
		if j%5==0:
			g.heart(p,7,Color.WHITE)
			g.heart(p,5,col)
		else: sparkle(p+Vector2(0,14*sin(6*g.clock+j*17)),5*sin(f*PI),Color("fff9ce"))
	halo(a,18,col)
	sparkle(a,10,Color.WHITE)

func jewel(p,r,col):
	halo(p,r*1.72,col)
	g.heart(p+Vector2.DOWN*2,r+2,Color("a82f6499"))
	g.heart(p,r+1.5,Color("fff4d8"))
	g.heart(p,r,col)
	g.draw_circle(p+Vector2(-.44,-.45)*r,r*.17,Color("fffce9"),true,-1,true)
	sparkle(p+Vector2(.68,-.69)*r,r*.39,Color.WHITE)

func effects():
	var pink = Color("f42b74")
	var violet = Color("9551ef")
	var hot = g.pick(g.hover)
	var px = g.x-g.camera
	var t = g.clock
	var duel = g.mode=="duel"
	for n in g.followers:
		if live.has("m%d"%n.id):
			var a=actors["m%d"%n.id]
			g.heart(a.position+Vector2(0,-239+3*sin(t*4+n.id)),8,pink)
	for n in g.people:
		if n==g.target: continue
		var p = Vector2(n.x-g.camera,n.y-272)
		if p.x<0 or p.x>g.width: continue
		if n.bank>0 or hot==n:
			g.box(p.x,p.y,82,26,g.INK,12)
			g.heart(p-Vector2(26,0),7,pink)
			g.label(("%d%%"%floori(n.bank*100)) if n.bank>0 else "+%d"%g.reward(n),p.x+8,p.y,14,g.PAPER if abs(g.x-n.x)<=g.cfg.interaction_range else Color("aba6bd"))
			if n.bank>0: g.meter(p.x,p.y+13,68,5,n.bank,pink,g.INK)
		elif n.kind==2: sparkle(p,15,g.GOLD)
	for r in g.rivals:
		if r.alert>0 and not r in g.engaged:
			g.box(r.x-g.camera,210,48,25,g.INK,10)
			g.label("!",r.x-g.camera,208,16,g.GOLD)
			g.meter(r.x-g.camera,222,41,4,r.alert/g.cfg.reaction_time,g.GOLD,g.PURPLE)
	if live.has("guard"):
		var ox=g.patrol_x-g.camera
		g.box(ox,612,106,26,g.INK,11)
		g.label("!  TUẦN TRA",ox,612,14,g.GOLD)
	if g.mode!="free" and not g.target.is_empty():
		var dest=Vector2(g.target.x-g.camera,g.target.y-178)
		var a=actors.b
		var source=a.position+a.scale*a.emitter
		for r in g.engaged:
			var actor_key="c%d"%r.id
			if not live.has(actor_key): continue
			var rival=actors[actor_key]
			beam(rival.position+rival.emitter*rival.scale,dest,violet)
		beam(source,dest,pink)
		halo(dest,21,pink)
		var anchor=dest+Vector2(0,-105)
		var value=clampf(g.progress,0,1)
		jewel(anchor,25,violet if duel else Color("58324d"))
		if value>.02: g.heart(anchor+Vector2(0,4*(1-value)),23*sqrt(value),pink)
		g.label("%d%%"%floori(value*100),anchor.x,anchor.y,14,Color.WHITE)
		var x=clampf(dest.x,160,g.width-160)
		g.box(x,135,298,55,g.INK,19)
		var msg="GIỮ ĐỂ KẾT NỐI" if g.warmup<=0 else "NỐI LẠI"
		if duel: msg="%d ĐỐI THỦ    •    TIM CẤP %d"%[g.engaged.size(),g.engaged.size()+1]
		g.label(msg,x,125,14,g.PAPER)
		g.meter(x,146,256,10,value,pink,violet if duel else Color("575979"))
		g.draw_circle(Vector2(x-128+256*value,146),5.5,Color.WHITE)
	if g.shield>0 or g.fever>0:
		for i in 9:
			var a=i*TAU/9+t*2
			sparkle(Vector2(px+68*cos(a),440+131*sin(a)),6,g.GOLD)
	for d in g.drops:
		var p=g.drop_position(d)
		var r=13+d.level*6+sin(t*5)*1.4
		if d.age>g.cfg.heart_lifetime-2: r*=.85+.15*sin(15*t)
		jewel(p,r,[pink,Color("e534a0"),Color("ff7031"),Color("ffaa13")][mini(d.level-1,3)])
		g.label(d.level,p.x,p.y-1,16,Color.WHITE)
	var elapsed = (t-pulse_time)/.6
	if elapsed>=0 and elapsed<1:
		var p=pulse_world-Vector2(g.camera,elapsed*78)
		g.draw_arc(p,12+56*elapsed,0,TAU,48,Color(1,.79,.26,1-elapsed),3,true)
		for k in 10:
			sparkle(p+Vector2.UP.rotated(k*TAU/10+elapsed)*elapsed*83,10*(1-elapsed),Color("ffdc5a"))
		g.label("+%d"%g.cfg.heart_points[pulse_level-1] if pulse_level<=g.cfg.heart_points.size() else "♥",p.x,p.y,19,g.INK)
	if g.success_left>0 and not g.drops.is_empty():
		var p=Vector2(g.drops.back().x-g.camera,360)
		var f=1.-g.success_left/.54
		for j in 8:
			var reach=Vector2.UP.rotated(j*TAU/8+.4*f)
			sparkle(p+reach*(14+f*85),11*(1-f),Color("ffe8a1"))
	for i in g.sparks.size():
		var s=g.sparks[i]
		if i%3: sparkle(s.pos,10*s.life,Color(1,.91,.5,s.life))
		else: g.heart(s.pos,10*s.life,Color(1,.13,.39,s.life))
