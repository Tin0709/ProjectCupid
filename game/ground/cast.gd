extends RefCounted

# Artwork faces left. Each entry registers the load-bearing leg, eye and hem.
const ANKLE=[.50,.52,.51,.53,.55,.53,.53,.54,.51,.50,.55,.48,.48,.43,.49,.42,.47,.38]
const EYE=[.37,.31,.30,.31,.31,.32,.37,.28,.32,.26,.29,.27,.24,.25,.23,.21,.26,.17]
# Pixel heights in the pilot. Keep faces isotropic and register each collar
# against its own source image. WIDTH controls costume and limb breadth.
const HEIGHT=[288,296,292,295,287,291,300,302,298,301,303,305,266,277,274,271,275,298]
const COLLAR=[197,202,206,199,192,186,208,189,293,275,341,312,221,243,234,210,228,366]
const HEAD=[72,73,73,72,69,69,73,70,70,68,68,66,63,66,66,62,64,69]
const WIDTH=[.36,.365,.36,.37,.35,.36,.36,.37,.24,.24,.195,.20,.27,.27,.27,.27,.27,.18]
const LEG=[129,133,131,133,121,123,126,128,128,130,134,134,99,103,102,101,102,82]
var art=[]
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

	func advance(at,t,dir,pose,id):
		if face==0 or t-last_time>.24:
			x=at
			last_time=t
			face=dir
			gait=0.
			run=0.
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
		stride=lerpf(91. if id==17 else (106. if id>=12 else 115.),173.,run)
		if walking: phase=fposmod(phase+direction*absf(dx)/stride,1.)
		lean=move_toward(lean,float(pose in ["battle","alert","warn"]),dt*7.)
		x=at
		last_time=t


func _init():
	for i in HEIGHT.size():
		art.append(load("res://ground/c%d.png"%i))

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
	forearm=PackedVector2Array([body*shoulder,body*elbow,body*hand])
	node.draw_line(shoulder,elbow,sleeve,14,true)
	node.draw_circle(elbow,7,sleeve)
	node.draw_line(elbow,hand,sleeve,12,true)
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
	var leg=float(LEG[id])
	var torso=h-leg-HEAD[id]
	var stretch=torso/(cut-neck)
	if not steps.has(key): steps[key]=Motion.new()
	var m=steps[key]
	m.advance(world_x,t,dir,state,id)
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
		if love:
			dx=lerpf(dx,18. if side else -10.,1.-gait)
			rise+=lerpf(23. if side else 2.,3.,gait)+5.*absf(sin(t*6+id))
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
		var shoe=roundf(size.y*(.927 if id==17 else (.944 if id<12 else .958)))
		var ankle=sole-Vector2(0,(size.y-shoe)*breadth)
		var bend=sqrt(maxf(0.,(leg-(size.y-shoe)*breadth)**2-ankle.length_squared()))*.43
		var knee=ankle*.5+Vector2(-ankle.y,ankle.x).normalized()*(1.5+lerpf(bend,rise*.68,.52)*gait)
		if love: knee.x-=rise*.52*(1.-gait)
		if jump and side: knee=Vector2(-53,10)
		var mid=roundf((shoe+cut)*.5)
		for part in 2:
			var v=knee if part==0 else ankle-knee
			var y0=(cut+21 if id==17 else cut) if part==0 else mid
			var y1=mid if part==0 else shoe
			var overlap=6 if part==0 else 4
			var region=Rect2(0,y0-overlap,span,y1-y0+overlap+2)
			var sk=Vector2(sx,v.length()/(y1-y0))
			node.draw_set_transform_matrix(pivot*Transform2D(Vector2.DOWN.angle_to(v),sk,0.,Vector2.ZERO if part==0 else knee))
			if part==0 and id<12:
				node.draw_set_transform_matrix(pivot*Transform2D(Vector2.DOWN.angle_to(v),sk,0.,Vector2.ZERO)*Transform2D(0.,Vector2(0,-overlap)))
				strip(node,tex,a,y0-overlap,y1+2,1.38,1.,shade)
			else:
				node.draw_texture_rect_region(tex,Rect2(Vector2(-axis,-overlap),region.size),region,shade)
		node.draw_set_transform_matrix(pivot*Transform2D(roll,Vector2(sx,breadth),0.,ankle))
		node.draw_texture_rect_region(tex,Rect2(-axis,-2,span,size.y-shoe+2),Rect2(0,shoe-2,span,size.y-shoe+2),shade)
	if jump:
		# Raised arms in silhouette, elbows out on impact.
		node.draw_set_transform_matrix(pivot)
		for side in [-1,1]:
			var elbow=Vector2(47*side,-88)
			var hand=Vector2(60*side,-139+sin(t*22+side)*9)
			node.draw_line(Vector2(0,-70),elbow,tint,17,true)
			node.draw_line(elbow,hand,tint,14,true)
			node.draw_circle(elbow,8,tint)
			node.draw_circle(hand,9,tint)
	var body=pivot*Transform2D(-tilt,Vector2.ZERO)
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
		var shirt=body*Transform2D(0.,Vector2(breadth,stretch),0.,Vector2.ZERO)
		var join=roundf(lerpf(neck,cut,.23))
		node.draw_set_transform_matrix(shirt*Transform2D(0.,Vector2(0,neck-cut-1)))
		strip(node,tex,a,neck-1,join+1,head_scale/breadth,1.,tint)
		# Sleeve and hand share the painted jacket. Bias the trailing edge,
		# leaving the collar and the hip attachment fixed.
		node.draw_set_transform_matrix(shirt)
		var left=Vector2(-a,join-cut)
		var right=left+Vector2(size.x,0.)
		for j in 6:
			var u=(j+1)/6.
			var y=lerpf(join,cut,u)
			var offset=sway*(sin(PI*u)+(.43*u if id==17 else 0.))/breadth
			var l=Vector2(-a+offset*.35,y-cut)
			var r=Vector2(size.x-a+offset*1.45,y-cut)
			var v0=(left.y+cut)/size.y
			var v1=y/size.y
			node.draw_primitive([left,right,r,l],[tint],[Vector2(0,v0),Vector2(1,v0),Vector2(1,v1),Vector2(0,v1)],tex)
			left=l
			right=r
	node.draw_set_transform_matrix(head)
	node.draw_texture_rect_region(tex,Rect2(-a,-neck,size.x,neck+1),Rect2(0,0,size.x,neck+1),tint)
	node.draw_set_transform(Vector2.ZERO)
	var eye=head*Vector2(size.x*EYE[id]-a,size.y*(.19 if id==17 else .227)-neck)
	if id==17 and age>=0. and age<.31:
		var flare=1.-smoothstep(.13,.31,age)
		var mark=eye+Vector2(-dir*27,-21)
		for j in 4:
			node.draw_arc(mark+Vector2.RIGHT.rotated(j*PI*.5)*7.,5.,j*PI*.5+2.2,j*PI*.5+4.08,7,Color("e74442"),2.4,true)
		if age>.045:
			node.draw_arc(tip+Vector2(-dir*28,-10),31.,-.95 if dir>0 else PI-.55,.55 if dir>0 else PI+.95,14,Color(1.,.89,.48,flare),4.,true)

	if love and age>.44:
		node.heart(eye,12,node.ROSE)
		node.heart(p+Vector2(6*sin(t*5),-(h+bob)*depth-17),10,node.ROSE)
	if id in [6,10,11] and not jump:
		for j in (5 if id>=10 else 2):
			var pos=p+Vector2((1 if j%2==0 else -1)*(58 if j<2 else 37),-h+20+j*33-bob)*depth
			var radius=7+3*sin(t*5+j)
			for axis in [Vector2.UP,Vector2.RIGHT]:
				node.draw_line(pos-axis*radius,pos+axis*radius,Color("ffbd37"),3,true)
			node.draw_circle(pos,radius*.36,Color("fff6ad"))
	return eye
