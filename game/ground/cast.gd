extends RefCounted
const Joint=preload("res://ground/joint.gd")
# Last clothing row, in source coordinates normalized to 360 px.
const HEM=[204,207,207,205,228,226,220,219,207,207,210,204,235,235,237,237,237,275]
const Blink=preload("res://ground/blink.gd")

# Artwork faces left. Each entry registers the load-bearing leg, eye and hem.
const ANKLE=[.50,.52,.51,.53,.55,.53,.53,.54,.51,.50,.55,.48,.48,.43,.49,.42,.47,.38]
# Pupil offset within each blink registration tile, shared by beam and heart.
const PUPIL_OFFSET=[
	Vector2(-42,0),Vector2(-8,19),Vector2(0,20),Vector2(-8,10),
	Vector2(5,-4),Vector2(-6,-5),Vector2(-31,-24),Vector2(-3,-13),
	Vector2(-6,-49),Vector2(4,-34),Vector2(7,-37),Vector2(3,-65),
	Vector2(0,-50),Vector2(-3,-24),Vector2(-6,-28),Vector2(2,-50),
	Vector2(8,-39),Vector2(-8,7)]
const EYE=[.37,.31,.30,.31,.31,.32,.37,.28,.32,.26,.29,.27,.24,.25,.23,.21,.26,.17]
# Pixel heights in the pilot. Keep faces isotropic and register each collar
# against its own source image. WIDTH controls costume and limb breadth.
const HEIGHT=[288,296,292,295,287,291,300,302,298,301,303,305,266,277,274,271,275,298]
const COLLAR=[197,202,206,199,192,186,208,189,293,275,341,312,221,243,234,210,228,366]
const HEAD=[72,73,73,72,69,69,73,70,70,68,68,66,63,66,66,62,64,69]
const WIDTH=[.36,.365,.36,.37,.35,.36,.36,.37,.24,.24,.195,.20,.27,.27,.27,.27,.27,.18]
const LEG=[129,133,131,133,121,123,126,128,128,130,134,134,99,103,102,101,102,82]
# Each male sheet has two overlapping shoes. Register only the near shoe:
# toe x, heel x, distance from sole to clean trouser cuff (source pixels).
const SHOE=[
	Vector3i(76,155,40),Vector3i(86,164,40),Vector3i(81,160,40),Vector3i(87,165,40),
	Vector3i(97,171,39),Vector3i(85,159,39),Vector3i(90,168,40),Vector3i(76,152,40),
	Vector3i(123,237,57),Vector3i(105,217,57),Vector3i(137,269,69),Vector3i(127,261,69)]
const TOE_EDGE=[Vector2(0.,.65),Vector2(.06,.54),Vector2(.33,.28),
	Vector2(.38,.17),Vector2(.94,.17),Vector2(1.,.54),Vector2(1.,1.),Vector2(.04,1.),Vector2(0.,.88)]
var art=[]
var loafer=[]
var arms=[]
var foreground=Transform2D.IDENTITY
var forearm=PackedVector2Array()

func finish_swing(node,age):
	if age<0. or age>=.24: return
	node.draw_polyline(forearm,Color("71384d"),11.,true)
	ruler_prop(node,foreground)
	node.draw_set_transform(Vector2.ZERO)
	var contact=foreground*Vector2(-21,0)
	if age>.06: node.ac_star(contact.x,contact.y,13.*(1.-smoothstep(.12,.24,age)))

var steps={}
var crown=Vector2.ZERO
# Reuse Koharu's heel/toe contact curve without changing the player rig.
var gait_curve=preload("res://koharu_brown/brown.gd").new()

class Motion:
	var x=0.
	var last_time=0.
	var face=0.
	var phase=0.
	var gait=0.
	var run=0.
	var turn=0.
	var state=""
	var since=0.
	var lean=0.
	var direction=1.
	var stride=108.
	var drift=0.
	var tail=0.
	var velocity=0.

	func advance(at,t,dir,pose,id,depth):
		if face==0 or t-last_time>.24:
			x=at
			last_time=t
			face=dir
			gait=0.
			run=0.
			velocity=0.
			drift=0.
			tail=0.
		var dt=maxf(0.,t-last_time)
		if pose!=state:
			state=pose
			since=t
		if dt<=0: return
		var dx=at-x
		var speed=absf(dx)/dt
		if face!=dir:
			turn=.14
			face=dir
			phase=fposmod(.57-phase,1.)
		turn=maxf(0.,turn-dt)
		var walking=speed>1. and pose!="shock"
		if walking: direction=signf(dx)*dir
		gait=move_toward(gait,float(walking),dt*8.)
		run=move_toward(run,smoothstep(165.,385.,speed),dt*6.)
		stride=depth*lerpf(91. if id==17 else (106. if id>=12 else 115.),173.,run)
		if walking: phase=fposmod(phase+direction*absf(dx)/stride,1.)
		lean=move_toward(lean,float(pose in ["battle","alert","warn"]),dt*7.)
		# Two damped stages: fringe follows acceleration, ends lag behind.
		var v=clampf(dx*dir/dt/230.,-1.,1.)
		var impulse=clampf((v-velocity)/dt*.065,-1.,1.)
		velocity=v
		var wind=.27*sin(t*3.+id)+gait*(.65*sin(TAU*phase-.8)+.45*run)
		wind+=impulse*1.8+sin(PI*turn/.14)*1.25
		drift=lerpf(drift,wind,1.-exp(-dt*17.))
		tail=lerpf(tail,drift+.4*v,1.-exp(-dt*8.))
		x=at
		last_time=t


func _init():
	for i in HEIGHT.size():
		var arm=preload("res://ground/arms.gd").new()
		art.append(arm.prepare(load("res://ground/c%d.png"%i),i))
		arms.append(arm)
		if i<12:
			var reg=SHOE[i]
			var width=reg.y-reg.x
			var size=art[i].get_size()
			var pts=PackedVector2Array()
			var uv=PackedVector2Array()
			for v in TOE_EDGE:
				var pixel=v*Vector2(width,reg.z)
				pts.append(pixel-Vector2(width*.68,0))
				uv.append((pixel+Vector2(reg.x,size.y-reg.z))/size)
			loafer.append([pts,uv,reg.y-width*.45-size.x*ANKLE[i]])
	# The painted vest pose hides the fingers behind the back. Use complete
	# hands and shirt sleeves from the same approved cast on the existing bones.
	for i in [4,5,14]:
		arms[i].shirt_sleeve=arms[15].sleeve
		arms[i].hand=arms[15 if i==14 else 6].sleeve

func shadow(node,p,r):
	node.draw_set_transform(p,0,Vector2(1,.23))
	for j in 4:
		node.draw_circle(Vector2.ZERO,r-j*5,Color("44253816"))
	node.draw_set_transform(Vector2.ZERO)

# Blend widths over a short strip so long hair and trouser seams stay continuous.
func strip(node,tex,a,y0,y1,top,bottom,tint):
	var w=tex.get_width()
	var h=float(tex.get_height())
	var xy=PackedVector2Array([Vector2(-a*top,0),Vector2((w-a)*top,0),
		Vector2((w-a)*bottom,y1-y0),Vector2(-a*bottom,y1-y0)])
	var uv=PackedVector2Array([Vector2(0,y0/h),Vector2(1,y0/h),Vector2(1,y1/h),Vector2(0,y1/h)])
	node.draw_polygon(xy,PackedColorArray([tint]),uv,tex)

# The near arm carries the painted register. The far arm holds the ruler.
func patrol_arm(node,body,torso,q,gait,warning,hit):
	var shoulder=Vector2(-3,27.-torso)
	var swing=cos(q-.4)*gait
	var lift=warning*.94
	var strike=0.
	var follow=0.
	if hit>=0.:
		strike=smoothstep(.012,.114,hit)
		follow=1.-smoothstep(.18,.49,hit)
		lift=lerpf(lift,1.-.29*strike,follow)
	var elbow=shoulder+Vector2.DOWN.rotated(.18+.48*swing*(1.-lift)+1.76*lift)*32.
	var hand=elbow+Vector2.DOWN.rotated(.46+.37*swing*(1.-lift)+2.52*lift)*32.
	if follow>0.:
		elbow=elbow.lerp(shoulder+Vector2.DOWN.rotated(2.56-.29*strike)*32.,follow)
		hand=hand.lerp(elbow+Vector2.DOWN.rotated(2.88-.62*strike)*32.,follow)
	var sleeve=Color("71384d")
	node.draw_set_transform_matrix(body)
	var curve=Joint.bend(shoulder,elbow,hand)
	forearm=body*curve
	node.draw_polyline(curve,sleeve,13.,true)
	var angle=lerpf(.67,1.45,lift)+.09*swing
	angle=lerpf(angle,1.48-1.73*strike,follow)
	var ruler=body*Transform2D(angle,hand)
	foreground=ruler
	if hit<0. or hit>=.24: ruler_prop(node,ruler)
	return ruler*Vector2(-58,0)

func ruler_prop(node,ruler):
	node.draw_set_transform_matrix(ruler)
	node.draw_rect(Rect2(-59,-4,66,8),Color("975530"))
	node.draw_rect(Rect2(-58,-3,64,6),Color("ffcf74"))
	for j in 9:
		var x=-54+j*6
		node.draw_line(Vector2(x,-3),Vector2(x,0 if j%2==0 else -1),Color("975530"),1.)
	node.draw_circle(Vector2.ZERO,6,Color("ffd1ad"))

# Deform the outer silhouette only. The central eye/cheek panel stays rigid.
# Bun styles have a single moving side lock below the ear.
func portrait_mesh(node,tex,id,a,neck,drift,tint):
	var w=float(tex.get_width())
	var h=float(tex.get_height())
	var bun=id==14 or id==17
	var edge=.70 if id==13 else .65
	var cols=[0.,.11,edge,1.] if not bun else [0.,.31,.43,.55,1.]
	var rows=[0.,.39,.62,.83,1.+1./neck]
	var prev=PackedVector2Array()
	for j in rows.size():
		var v=rows[j]
		var row=PackedVector2Array()
		for i in cols.size():
			var weight=0.
			if bun:
				if i==2 and j==3: weight=.42
			elif i==0:
				weight=.48 if j==1 else 0.
			elif i==3:
				weight=[0.,.18,.64,1.,0.][j]
				if id==13: weight*=2.7
			var shift=weight*drift*neck/70.
			row.append(Vector2(cols[i]*w-a+shift,(v-1.)*neck-absf(shift)*.22))
			if i>0 and j>0:
				var y0=rows[j-1]*neck/h
				var y1=v*neck/h
				node.draw_primitive([prev[i-1],prev[i],row[i],row[i-1]],[tint],
					[Vector2(cols[i-1],y0),Vector2(cols[i],y0),Vector2(cols[i],y1),Vector2(cols[i-1],y1)],tex)
		prev=row

func draw(node,id,key,p,dir,t,world_x,state="idle",age=-1.,depth=1.):
	var tex=art[id]
	var size=tex.get_size()
	var h=float(HEIGHT[id])
	var neck=float(COLLAR[id])
	var head_scale=HEAD[id]/neck
	var breadth=WIDTH[id]
	var a=size.x*ANKLE[id]
	var hem=.66 if id>=4 else .62
	if id==17: hem=.763
	var cut=roundf(size.y*hem)
	# Add length below the lapel on the three VIP uniforms.
	# The foot and crown stay fixed, sleeves retain their original dimensions.
	var previous=9. if id in [8,9] else (10. if id in [10,11] else 0.)
	var extra_waist=12. if id in [6,7] else (6. if id in [8,9,10,11] else 0.)
	var drop=previous+extra_waist
	var leg=float(LEG[id])-drop
	var torso=h-leg-HEAD[id]
	var stretch=(torso-extra_waist)/(cut-neck)
	if not steps.has(key): steps[key]=Motion.new()
	var m=steps[key]
	m.advance(world_x,t,dir,state,id,depth)
	var q=TAU*m.phase
	var elapsed=t-m.since
	var jump=state=="shock"
	var love=state=="follow"
	var breath=sin(t*3.+id*1.7)
	var pulse=sin(PI*clampf(elapsed/.56,0.,1.))
	var gait=m.gait
	var run=m.run
	var bob=lerpf(1.+breath,cos(2.*q+2.)*(1.9+run*3.)-1.,gait)
	var tilt=.009*breath+.018*gait*sin(q)+.11*run
	var nod=.016*sin(t*2.7+id)+.023*gait*sin(q*2.-.5)
	var sway=gait*cos(q-.55)*(3.5+2.*run)
	if id==17:
		tilt+=.055*m.lean
		nod+=.095*m.lean+.05*pulse
		sway*=1.4
		if age>=0.:
			var snap=sin(PI*clampf(age/.31,0.,1.))
			tilt+=.115*snap
			nod-=.12*snap
	elif id>=12:
		tilt+=m.lean*(.13+.026*sin(t*15.))
		nod-=.06*m.lean
		if state=="victory":
			bob+=10.*pulse
			nod+=.15*pulse
			tilt-=.08*pulse
		elif state=="defeat":
			bob-=9.*pulse
			nod-=.23*pulse
			tilt+=.16*pulse
	if love:
		tilt+=.13
		nod+=.08*sin(t*7.)
		bob+=6.*absf(sin(t*6+id))
	if jump:
		bob=25.+absf(sin(elapsed*17))*15.
		tilt=-.13+.05*sin(47*t)
	var fall=0.
	if love and age<.56:
		fall=smoothstep(0.,.16,age)*(1.-smoothstep(.29,.56,age))
		tilt=lerpf(tilt,PI*.5,fall)
		bob=lerpf(bob,0.,fall)+leg*(cos(fall*PI*.5)-1.)+30.*fall
	var tint=Color("21192c") if jump else Color.WHITE
	shadow(node,p,47*depth)
	var base=Transform2D(0.,Vector2(-dir*(1.-.29*sin(PI*m.turn/.14)),1)*depth,0.,p)
	if fall>0.:
		base=base*Transform2D(-tilt,Vector2(0,-leg-bob))*Transform2D(0.,Vector2(0,leg+bob))
		tilt=0.
	var pivot=base*Transform2D(0.,Vector2(0,-leg-bob))
	var body=pivot*Transform2D(-tilt,Vector2.ZERO)
	var shirt=body*Transform2D(0.,Vector2(breadth,stretch),0.,Vector2(0,-extra_waist))
	var arm_basis=shirt
	if drop>0.:
		arm_basis=body*Transform2D(0.,Vector2(breadth,(torso-drop)/(cut-neck)),0.,Vector2(0,-drop))
	if id!=17 and not jump: arms[id].pose(node,arm_basis,a,cut,m,t,true)
	var join=roundf(lerpf(neck,cut,.23))
	var hem_y_src=minf(cut,roundf(size.y*HEM[id]/360.))
	var hem_u=inverse_lerp(join,cut,hem_y_src)
	var lift=(cut-hem_y_src)*stretch+extra_waist*(1.-smoothstep(.18,.79,hem_u))
	var hip=Vector2(0,-lift).rotated(-tilt)
	# Stance travels backwards at ground speed. Flex the knee on recovery.
	for side in [1,0]:
		var u=fposmod(m.phase+.5*side,1.)
		var foot=gait_curve.walk_step(u)
		var swing=clampf((u-.32)/.68,0.,1.)
		var flight=sin(PI*swing)
		var step_x=lerpf(-foot.x*gait_curve.UNIT/160.,u-.16-smoothstep(0.,1.,swing),run)
		var dx=lerpf(-4. if side else 3.,step_x*m.stride/depth,gait)
		var rise=gait*lerpf((-foot.y-43.)*gait_curve.UNIT,flight*(28.+9.*sin(TAU*swing)),run)
		var roll=-gait*lerpf(foot.z*.48,flight*(.45*sin(TAU*swing)+.24),run)
		if id<12 and not jump:
			rise*=lerpf(.65,.52,run)
		if love:
			dx=lerpf(dx,18. if side else -10.,1.-gait)
			rise+=lerpf(12. if side else 2.,3.,gait)+5.*absf(sin(t*6+id))
			dx*=1.-fall
			rise*=1.-fall
		if jump:
			rise=57.+9.*sin(t*24) if side else 12.
			dx=-21. if side else 9.
			roll=-.52 if side else -.15
		var sole=Vector2(dx,leg+bob-rise-(bob if jump else 0.))
		if love: sole.y-=leg*(cos(fall*PI*.5)-1.)+30.*fall
		if state=="victory": sole.y-=10.*pulse
		var shade=Color("d2c7d4") if side else tint
		if jump: shade=tint
		var sx=breadth*(.72 if id<12 else .93)
		# Isolate the planted pump and calf from the teacher's offset rear leg.
		var span=207. if id==17 else size.x
		var axis=169. if id==17 else a
		if id==17: sx=breadth*.92
		# Keep the shoe horizontal, rotating the shin about its ankle.
		var shoe=roundf(size.y*(.927 if id==17 else .935))
		if id<12: shoe=size.y-SHOE[id].z
		var sole_height=(size.y-shoe)*breadth
		var ankle=sole-Vector2(0,sole_height)
		if not jump and not love:
			# Roll around the planted heel/toe, not the middle of the ankle.
			var tip=-15. if id<12 else -12.
			var pin=Vector2(6. if roll>0. else tip,sole_height)
			var lock=1.-smoothstep(.57-.25*run,.68-.25*run,u)
			if u>.86: lock=smoothstep(.86,1.,u)
			ankle+=(pin-pin.rotated(roll))*lock
			if u<=.57-.25*run: ankle.y+=rise
		if id<12:
			# Rotate a single loafer under the cuff, never the whole pair.
			var cuff=loafer[id][2]*sx
			node.draw_set_transform_matrix(pivot*Transform2D(roll,Vector2(.92,1.)*breadth,0.,ankle+Vector2(cuff,0)))
			node.draw_polygon(loafer[id][0],PackedColorArray([shade]),loafer[id][1],tex)
		var d=ankle-hip
		var flex=.45+minf(4.5,maxf(0.,rise)*.27)+gait*.45
		if id>=12: flex=.8+minf(8.,maxf(0.,rise)*.68)*gait
		var knee=hip+d*.5+Vector2(-d.y,d.x).normalized()*flex
		if jump and side: knee=Vector2(-53,10)
		# Draw only clean fabric below the old cut. Extend its top under
		# the moving hem, leaving no stationary section of thigh.
		var top=hip-(knee-hip).normalized()*(6. if id<12 else 3.)
		var bottom=ankle+(ankle-knee).normalized()*(SHOE[id].z*breadth*.32 if id<12 else 1.)
		node.draw_set_transform_matrix(pivot)
		Joint.limb(node,tex,shade,top,knee,bottom,span,axis,cut+21 if id==17 else cut,shoe,sx,.22 if id<12 else 0.)
		if id<12: continue
		node.draw_set_transform_matrix(pivot*Transform2D(roll,Vector2(sx,breadth),0.,ankle))
		foot(node,tex,id,axis,span,shoe,shade)
	if jump:
		# Raised arms in silhouette, elbows out on impact.
		node.draw_set_transform_matrix(pivot)
		for side in [-1,1]:
			var elbow=Vector2(47*side,-88)
			var hand=Vector2(60*side,-139+sin(t*22+side)*9)
			node.draw_polyline(Joint.bend(Vector2(0,-70),elbow,hand),tint,15.,true)
			node.draw_circle(hand,9,tint)
	var tip=Vector2.ZERO
	if id==17:
		tip=patrol_arm(node,body,torso,q,gait,m.lean,age)
	var head=body*Transform2D(-nod,Vector2.ONE*head_scale,0.,Vector2(0,-torso))
	if jump:
		node.draw_set_transform_matrix(body)
		node.draw_colored_polygon(PackedVector2Array([
			Vector2(-11,-torso-3),Vector2(11,-torso-3),Vector2(21,-70),
			Vector2(15,-34),Vector2(19,2),Vector2(-18,2),
			Vector2(-14,-33),Vector2(-21,-70)]),tint)
	else:
		node.draw_set_transform_matrix(shirt*Transform2D(0.,Vector2(0,neck-cut-1)))
		strip(node,tex,a,neck-1,join+1,head_scale/breadth,1.,tint)
		# Gentle cloth lag at the hem.
		node.draw_set_transform_matrix(shirt)
		var left=Vector2(-a,join-cut)
		var right=left+Vector2(size.x,0.)
		var split=.71 if id!=15 else .57
		var seam=left.lerp(right,split)
		var long_hair=id in [11,15,16]
		for j in 6:
			if j/6.>=hem_u: break
			var u=minf(hem_u,(j+1)/6.)
			var y=lerpf(join,cut,u)
			var offset=.3*sway*(sin(PI*u)+(.43*u if id==17 else 0.))/breadth
			var hem_y=y-cut+extra_waist*smoothstep(.18,.79,u)/stretch
			var l=Vector2(-a+offset*.35,hem_y)
			var r=Vector2(size.x-a+offset*1.45,hem_y)
			var v0=lerpf(join,cut,j/6.)/size.y
			var v1=y/size.y
			if long_hair:
				var joint=l.lerp(r,split)
				var weight=smoothstep(0.,.48 if id!=16 else .68,u)
				r.x+=m.tail*weight*4.2/breadth
				node.draw_primitive([left,seam,joint,l],[tint],[Vector2(0,v0),Vector2(split,v0),Vector2(split,v1),Vector2(0,v1)],tex)
				node.draw_primitive([seam,right,r,joint],[tint],[Vector2(split,v0),Vector2(1,v0),Vector2(1,v1),Vector2(split,v1)],tex)
				seam=joint
			else:
				node.draw_primitive([left,right,r,l],[tint],[Vector2(0,v0),Vector2(1,v0),Vector2(1,v1),Vector2(0,v1)],tex)
			left=l
			right=r
		arms[id].pose(node,arm_basis,a,cut,m,t,false)
	node.draw_set_transform_matrix(head)
	portrait_mesh(node,tex,id,a,neck,m.drift,tint)
	var iris=Vector2(size.x*EYE[id]-a,size.y*(.19 if id==17 else .227)-neck)
	if state=="idle" and (id!=17 or age<0.):
		var close=Blink.amount(t,key)
		if close>.01:
			var pixel=size.y/1200.
			Blink.paint(node,id,head*Transform2D(0.,Vector2.ONE*pixel,0.,iris-Vector2(120,100)*pixel),close)
	node.draw_set_transform(Vector2.ZERO)
	crown=head*Vector2(0,-neck)
	var eye=head*(iris+PUPIL_OFFSET[id]*(size.y/1200.))
	if id==17 and age>=0. and age<.31:
		var flare=1.-smoothstep(.13,.31,age)
		var mark=eye+Vector2(-dir*27,-21)
		for j in 4:
			node.draw_arc(mark+Vector2.RIGHT.rotated(j*PI*.5)*7.,5.,j*PI*.5+2.2,j*PI*.5+4.08,7,Color("e74442"),2.4,true)
		if age>.045:
			node.draw_arc(tip+Vector2(-dir*28,-10),31.,-.95 if dir>0 else PI-.55,.55 if dir>0 else PI+.95,14,Color(1.,.89,.48,flare),4.,true)

	if love and age>.44:
		node.heart(eye,12,node.ROSE)
		node.heart(crown+Vector2(6*sin(t*5),-17),10,node.ROSE)
	if id in [6,10,11] and not jump and fall<=0.:
		for j in (5 if id>=10 else 2):
			var pos=p+Vector2((1 if j%2==0 else -1)*(58 if j<2 else 37),-h+20+j*33-bob)*depth
			var radius=7+3*sin(t*5+j)
			for axis in [Vector2.UP,Vector2.RIGHT]:
				node.draw_line(pos-axis*radius,pos+axis*radius,Color("ffbd37"),3,true)
			node.draw_circle(pos,radius*.36,Color("fff6ad"))
	return eye

# Isolate the near shoe from the painted pair. The original alpha on the
# ankle of the pumps and two straps needs backing when the far foot moves.
func foot(node,tex,id,axis,span,shoe,tone):
	var h=tex.get_height()
	var offset=Vector2(axis,shoe-h)
	if id==17:
		node.draw_colored_polygon(PackedVector2Array([
			Vector2(124,-72)-offset,Vector2(181,-72)-offset,
			Vector2(151,-38)-offset,Vector2(108,-31)-offset,
			Vector2(84,-34)-offset]),Color("ffd0b1")*tone)
		node.draw_texture_rect_region(tex,Rect2(-axis,-2,span,h-shoe+2),Rect2(0,shoe-2,span,h-shoe+2),tone)
		return
	var toe=[59.,77.,56.,50.,70.][id-12]
	var ankle=[94.,111.,90.,80.,102.][id-12]
	var pts=PackedVector2Array()
	var uv=PackedVector2Array()
	if id==13 or id==15:
		node.draw_colored_polygon(PackedVector2Array([
			Vector2(ankle,-45)-offset,Vector2(ankle+21,-40)-offset,
			Vector2(ankle+16,-13)-offset,Vector2(toe+6,-16)-offset,
			Vector2(toe+13,-27)-offset]),Color("fae9ea")*tone)
	for point in [Vector2(ankle-3,shoe-h-2),Vector2(span,shoe-h-2),Vector2(span,0),
			Vector2(toe+4,0),Vector2(toe,-7),Vector2(toe,-18),Vector2(toe+6,-23),
			Vector2(ankle-10,-30),Vector2(ankle-7,-40)]:
		pts.append(point-offset)
		uv.append((point+Vector2(0,h))/tex.get_size())
	node.draw_polygon(pts,PackedColorArray([tone]),uv,tex)
