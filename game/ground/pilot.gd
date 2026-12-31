extends "res://main.gd"

var hero=preload("res://ground/player.gd").new()
var cast=preload("res://ground/cast.gd").new()
var reactions={}
var contact=0.
var ticks=0.
# 233 px in a 1200-wide reference fitted to the 1280-wide pilot.
const CAST_SCALE=249./280.
const NPC_SCALE=.98*CAST_SCALE
const RIVAL_DEPTH=.925*NPC_SCALE
const ROSTER=[0,4,2,3,5,1,6,7,8,9,10,11]
const RIVALS=[12,13,14,15,16,13]

func _ready():
	modern=false
	record_path="user://ground_floor.cfg"
	cfg=cfg.duplicate()
	cfg.round_duration=90
	cfg.interaction_duration=1.25
	cfg.combo_multiplier=0
	cfg.heart_points=PackedInt32Array([500,1500,3000,25000])
	cfg.rewards=PackedInt32Array([0,0,0])
	hero.display_scale=CAST_SCALE
	hero.load_costume("")
	$Campus.draw.connect(func(): $Campus.campus(camera,width,clock))
	width=get_viewport_rect().size.x
	var record=ConfigFile.new()
	if record.load(record_path)==OK: best=int(record.get_value("local","best",0))
	reset()

func reset():
	super()
	hero.reset_motion()
	cast.steps.clear()
	reactions.clear()
	contact=0.
	ticks=0.

func spawn(pos):
	super(pos)
	var n=people.back()
	n.skin=ROSTER[n.id%ROSTER.size()]
	n.kind=0 if n.skin<4 else (1 if n.skin<8 else 2)
	n.y=544+39*(n.id%2)

func _input(e):
	if e is InputEventKey and e.keycode==KEY_M:
		if e.pressed and not e.echo and not started: get_tree().change_scene_to_file("res://main.tscn")
		return
	super(e)

func lose(hit):
	if not hit:
		for r in engaged: reactions[r.id]=[clock,"victory"]
	super(hit)

func win():
	for r in engaged: reactions[r.id]=[clock,"defeat"]
	target.joined=clock
	super()
	say("Đi qua tim để nhặt",true)

func step(dt):
	if resting or ended: return
	var linking=mode!="free"
	super(dt)
	if linking and not ended:
		ticks+=dt*16.
		score+=int(ticks)
		ticks-=int(ticks)
	contact=contact+dt if mode!="free" else 0.
	hero.advance(dt,x/CAST_SCALE,face if target.is_empty() else (1 if target.x>=x else -1),speed,contact,dodge/cfg.dodge_duration)
	if clock>20 and cast.steps.size()>70:
		for key in cast.steps.keys():
			if clock-cast.steps[key].last_time>10: cast.steps.erase(key)

func strike(p):
	for layer in 3:
		var poly=PackedVector2Array()
		for i in 32:
			var theta=TAU*i/32.
			var size=(1. if i%2 else .7)*(1.-layer*.055)*(.96+.045*sin(i+floor(clock*28)))
			poly.append(p+Vector2(113*cos(theta),186*sin(theta))*size*NPC_SCALE)
		draw_colored_polygon(poly,Color(["ff44aecc","fff2fa","ff98e0cd"][layer]))

func laser(a,b,c):
	for radius in [15,7,3]:
		draw_line(a,b,Color(c,.22) if radius==15 else (c if radius==7 else Color.WHITE),radius,true)
	for i in 4:
		var v=a.lerp(b,fposmod(clock*1.9+i*.25,1.))
		ac_star(v.x,v.y,5)

func _draw():
	if not is_node_ready(): return
	font_bold.base_font=ThemeDB.fallback_font
	var hot=pick(hover)
	var teacher=Vector2(patrol_x-camera,604)
	var beams=[]
	var rival_heads=[]
	var dest=Vector2.ZERO
	var look=face
	var px=x-camera
	for r in rivals:
		var p=Vector2(r.x-camera,517)
		if p.x < -140 or p.x>width+140: continue
		var fight=r in engaged
		if fight:
			var side=-1. if target.x>MAP-270 else 1.
			p.x+=side*64.*smoothstep(0.,.22,contact-cfg.reaction_time)
		var alert=r.alert>0 and not fight
		var dir=r.dir if not (fight or alert) else (1 if target.x>r.x else -1)
		var pose="battle" if fight else ("alert" if alert else "idle")
		if reactions.has(r.id) and clock-reactions[r.id][0]<.6:
			pose=reactions[r.id][1]
		var eye=cast.draw(self,RIVALS[r.id],-r.id-2,p,dir,clock,r.x,pose,0.,RIVAL_DEPTH)
		rival_heads.append(cast.crown)
		if fight: beams.append(eye)
		elif alert:
			label("!",cast.crown.x,cast.crown.y-43,30,ROSE)
			meter(cast.crown.x,cast.crown.y-17,62,6,r.alert/cfg.reaction_time,GOLD,INK)
	for n in followers:
		var p=Vector2(n.x-camera,556)
		cast.draw(self,n.skin,n.id,p,face,clock,n.x,"follow",clock-n.joined,.95*NPC_SCALE)
	for n in people:
		var p=Vector2(n.x-camera,n.y)
		var depth=NPC_SCALE*lerpf(.92,.97,clampf((n.y-544.)/39.,0.,1.))
		if p.x < -130 or p.x>width+130: continue
		if n==target:
			look=1 if n.x>=x else -1
			strike(p-Vector2(0,173*NPC_SCALE))
			dest=cast.draw(self,n.skin,n.id,p,-look,clock,n.x,"shock",0.,depth)
		else:
			cast.draw(self,n.skin,n.id,p,n.dir,clock,n.x,"idle",0.,depth)
			if (hot==n and mode=="free") or n.bank>0:
				var marker=cast.crown-Vector2(0,17)
				for other in rival_heads:
					var clear=1.-smoothstep(67.,99.,absf(marker.x-other.x))
					marker.y=lerpf(marker.y,minf(marker.y,other.y-14.),clear)
				meter(marker.x,marker.y,75,8,n.bank,ROSE,INK)
				heart(marker-Vector2(0,18),10,ROSE if abs(x-n.x)<=cfg.interaction_range else INK)
	var impact=cfg.penalty_duration-stun if knocked_down else -1.
	if teacher.x>-140 and teacher.x<width+140:
		var alert=abs(patrol_x-x)<200 and shield<=0 and dodge<=0
		cast.draw(self,17,-1,teacher,patrol_dir,clock,patrol_x,"warn" if alert else "idle",impact,.98*NPC_SCALE)
		if abs(patrol_x-x)<335: label("!",cast.crown.x,cast.crown.y-20,28,ROSE)
	var at=Vector2(px,625)
	cast.shadow(self,at,60*CAST_SCALE)
	hero.allow_blink=not knocked_down and mode=="free"
	var source=hero.tumble(self,at,look,1.-stun/cfg.penalty_duration) if knocked_down else hero.paint(self,at,look)
	cast.finish_swing(self,impact)
	if knocked_down:
		for j in 3: ac_star(source.x+44*cos(clock*8+j*TAU/3.),source.y-76+8*sin(clock*8+j*TAU/3.),8)
	if mode!="free":
		for v in beams:
			laser(v,dest,Color("ffac26"))
			heart(v-Vector2(0,92),12,GOLD)
		for i in 3:
			var path=PackedVector2Array()
			for j in 7:
				path.append(dest+Vector2(j*12+8,sin(j*4+floor(clock*18))*9).rotated(i*TAU/3.+.5))
			draw_polyline(path,Color("be48dc"),5,true)
			draw_polyline(path,Color.WHITE,2,true)
		laser(source,dest,Color("ff2ca6"))
		ac_star(dest.x,dest.y,20+5*sin(clock*28))
		var center=Vector2(clampf(target.x-camera,100,width-100),155)
		heart(center,35,Color("a9286b"))
		heart(center,31,PAPER)
		heart(center,30*progress,Color("ff62a2"))
		meter(center.x,202,150,10,progress,ROSE,PURPLE)
	for d in drops:
		var pos=drop_position(d)
		heart(pos,18+d.level*5,PAPER)
		heart(pos,15+d.level*5,ROSE)
		ac_star(pos.x-9,pos.y-10,5)
	for spark in sparks: heart(spark.pos,spark.life*11,ROSE)
	hud()
	if resting or ended: overlay()

func hud():
	var mid=width*.5
	box(mid,40,width,80,Color("284f51"),0)
	label("TẦNG 1",74,40,19,PAPER)
	for i in 10:
		heart(Vector2(154+i*25,38),10,Color("ffa1cb") if i*10<energy else Color("547472"))
	label("%02d:%02d"%[ceili(remaining)/60,ceili(remaining)%60],mid,39,31,PAPER)
	label("%08d"%score,width-188,39,26,PAPER)
	label("Ⅱ",width-47,39,23,PAPER)
	meter(mid,78,width,4,remaining/cfg.round_duration,GOLD,INK)
	if fever>0: meter(mid,94,210,9,fever/cfg.fever_duration,ROSE,PAPER)
	else:
		for i in cfg.fever_links: heart(Vector2(mid-98+i*19,39),7,GOLD if i<charge else Color("588181"))
	var hint="A/D chạy    •    Giữ S đi bộ    •    Giữ chuột trên nam sinh để phát tia"
	if not started: hint="A/D di chuyển   •   Giữ chuột trên nam sinh   •   M mở bản cũ"
	if flash>0: hint=notice
	if mode=="duel": hint="Nhấp liên tục để thắng tranh giành"
	elif mode=="link": hint="Giữ để phát tia   •   Nhả để lưu tiến trình"
	elif abs(patrol_x-x)<335 and shield<=0: hint="Giám thị đến gần!    Space để né"
	box(mid,686,width,68,Color("fff8efef"),0)
	label(hint,mid-45,686,17,INK)
	box(width-101,686,146,40,ROSE if cooldown<=0 else PURPLE,18)
	label("NÉ   SPACE" if cooldown<=0 else "%.1f s"%cooldown,width-101,686,16,PAPER)
