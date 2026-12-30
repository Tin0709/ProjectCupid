extends "res://showcase/motion.gd"

# Each skin has its own local joints in source pixels. Reuse the solved skeleton,
# never the player's texture coordinates or the original illustration's aspect.
const LIMBS = {
	"m":{
		"sleeve":[Vector2(120,103),Vector2(102,320),.44],
		"cuff":[Vector2(102,50),Vector2(120,358),.447],
		"thigh":[Vector2(111,88),Vector2(114,373),.55],
		"calf":[Vector2(114,55),Vector2(108,363),.55]},
	"c":{
		"sleeve":[Vector2(105,143),Vector2(102,485),.341],
		"cuff":[Vector2(102,58),Vector2(99,467),.33],
		"thigh":[Vector2(155,98),Vector2(137,538),.365],
		"calf":[Vector2(137,68),Vector2(118,678),.362]}
}
var skin="b"
var world_x=0.0
var mood=""
var since=0.0
var emitter=Vector2(16,-600)
var reaction=0.0
var expression=-1
var last_speed=0.
var stride_scale=1.

func _ready():
	super()
	if skin=="b": return
	for key in ["jacket","sleeve","cuff","hand","thigh","calf","shoe","face0","face1","face2","face3"]+([] if skin=="m" else ["skirt","tail"]):
		art[key]=load("res://anime/"+skin+"/"+key+".png")

func student():
	return skin=="m" and mood!="patrol"

func perform(dt,velocity,action):
	if mood!=action:
		since=0.
		mood=action
	since+=dt
	state=0
	if velocity>2: state=2 if velocity>200 else 1
	if action=="casting": state=3
	var impact=action in ["link","shock","charmed","battle","notice","defeat","victory","hurt"]
	reaction=lerpf(reaction,1. if impact else 0.,1-exp(-dt*12))
	var pace=1.
	if state in [1,2]:
		stride_scale=clampf(velocity/(abs(scale.x)*300*.87),.44,1.)
		if student():
			# Short, unhurried corridor steps. Lengthen the stride before speeding up.
			var rate = velocity/absf(scale.x)
			stride_scale = clampf(rate/(300*.79),.28,1.21) if state==1 else clampf(rate/(620*1.72),.82,1.13)
		pace=clampf(velocity/(abs(scale.x)*stride_scale*(967.2 if state==2 else 276.)),.04 if student() else .45,2.2)
	else: stride_scale=lerpf(stride_scale,1.,1-exp(-dt*8))
	last_speed=velocity
	advance(dt*pace)
	if skin=="b":
		rotation=.17*reaction if action=="hurt" else 0.


# Roll over the leather sole, then swing low from the hip. Match the
# ground velocity at both ends of the swing to avoid a hitch at contact.
func student_step(p,r):
	var d = lerpf(.61,.335,r)
	var travel = lerpf(300.,620.,r)*stride_scale
	var reach = travel*d*.5
	var size = clampf(stride_scale,.38,1.)
	var heel = lerpf(-.12,-.055,r)*size
	var push = lerpf(.24,.47,r)*size
	if p<d:
		var f=p/d
		return roll(reach-travel*p,heel*(1-smoothstep(0,.17,f))+push*smoothstep(.71,1.,f))
	var u=(p-d)/(1-d)
	var span=1.-d
	var v=Vector3(-travel,0,0)
	var back=Vector3(-.99*reach,-50.5-lerpf(21,75,r)*size,lerpf(.31,.78,r)*size)
	var pass_by=Vector3(-.05*reach,-50.5-lerpf(16,48,r)*size,.18*size+.32*r)
	var drive=Vector3(1.13*reach,-50.5-lerpf(9,25,r)*size,-.09*size)
	var bend=Vector3(0,-42*size,0)
	var sweep=Vector3(3.4*reach/span,47*size,-1.5*size)
	var extend=Vector3(0,99*size,-.3)
	if u<.19: return spline(roll(-reach,push),back,v,bend,u/.19,.19*span)
	if u<.5: return spline(back,pass_by,bend,sweep,(u-.19)/.31,.31*span)
	if u<.84: return spline(pass_by,drive,sweep,extend,(u-.5)/.34,.34*span)
	return spline(drive,roll(reach,heel),extend,v,(u-.84)/.16,.16*span)

func step_pose(p,r):
	if student(): return student_step(p,r)
	var v=super(p,r)
	var planted_x=pin(v)
	v.x+=planted_x*(stride_scale-1.)
	v.y=lerpf(roll(0,v.z).y,v.y,stride_scale)
	return v

func tick(dt):
	# The underlying stance solver uses the nominal stride. Correct only the
	# difference from a short walking stride, without moving the game body.
	var before=distance_run
	super(dt)
	var extra=(distance_run-before)*direction*(1-stride_scale)
	for i in 2:
		if locks[i]: offsets[i]+=extra

func link_part(label,key,a,b,start,end,width,tint):
	if skin!="b":
		var spec=LIMBS[skin][key]
		start=spec[0]
		end=spec[1]
		width=spec[2]
		if student() and key=="sleeve":
			start=Vector2(113,114)
			width=.394
	super(label,key,a,b,start,end,width,tint)

func piece(label,key,at,pivot_pos,angle,sx,sy,tint=Color.WHITE):
	if skin!="b":
		var male=skin=="m"
		if key=="shoe":
			pivot_pos=Vector2(107,43) if male else Vector2(113,50)
			sx=.385 if male else .342
			sy=.414 if male else .324
		if key in ["fist","relaxed","hand"]:
			if student():
				angle += .32*mix_pose.z
			key="hand"
			pivot_pos=Vector2(120,38) if male else Vector2(99,43)
			sx=sign(sx)*(.32 if male else .264)
			sy=.302 if male else .254
	if label=="near_hand":
		emitter=at+Vector2.DOWN.rotated(angle)*(41 if skin=="m" else 46)
	super(label,key,at,pivot_pos,angle,sx,sy,tint)

func hair(root,tilt):
	if only!="" and only!="tail": return
	draw_set_transform(root,tilt,Vector2(.468,.522))
	var prev=[]
	for j in 21:
		var f=j/20.
		var delta=Vector2(f*f*(sin(clock*2-3*f)*14-92*wind+31*wind*sin(phase*TAU-3*f)),f*f*wind*14*cos(phase*TAU*2-f))
		var a=Vector2(-412,627*f-104)+delta
		var b=a+Vector2(634,0)
		if j:
			var u=(j-1)/20.
			draw_primitive([prev[0],prev[1],b,a],[Color.WHITE],[Vector2(0,u),Vector2(1,u),Vector2(1,f),Vector2(0,f)],art.tail)
		prev=[a,b]

func raw_foot(i):
	var v=super(i)
	var rest=mix_pose.x+mix_pose.w
	if skin=="m" and i==1:
		v=v.lerp(Vector3(55,-50.5,0.),rest)
	elif skin=="c" and i==0:
		v.x-=17*rest
	return v

# Only the render rig reads this clock. Patrol immunity stays with the game.
var jump_time = 1.0
var jump_feet = []
var arm_offset = 0.0
var jump_bend = 0.0
var jump_air = 0.0

func jump_pose(remaining,duration):
	var previous = jump_time
	jump_time = clampf(1.-remaining/maxf(duration,.01),0.,1.)
	var t = jump_time
	# 55 ms to load, then extend into a ballistic arc. Sink fastest at impact.
	var launch = .115
	var contact = .705
	var u = clampf((t-launch)/(contact-launch),0.,1.)
	jump_air = 4.*u*(1.-u)
	var load = smoothstep(0.,.064,t)*(1.-pow(clampf((t-.064)/.051,0.,1.),2))
	var land = clampf((t-contact)/.092,0.,1.)
	var absorb = (2.*land-land*land)*(1.-smoothstep(.797,1.,t))
	jump_bend = 11.*load+lerpf(18.,9.,mix_pose.z)*absorb
	position.y += jump_bend-105.*jump_air
	z_index = 1 if jump_air>.01 else 0
	# Meet the ground on the leading foot, then resume the live stride.
	if previous<.41 and t>=.41 and mix_pose.y+mix_pose.z>.5:
		# Hide the phase correction while the airborne pose fully owns the limbs.
		var stride = lerpf(300.,620.,mix_pose.z)*stride_scale*absf(scale.x)
		phase = fposmod(.5-(contact-t)*duration*last_speed/stride,1.)
		offsets.fill(0.)
		locks.fill(false)
	var delta = .37+.21*u-phase
	if t<.055 or (t>.29 and t<.53):
		arm_offset = wrapf(delta,-.5,.5)
	else:
		arm_offset += wrapf(delta-arm_offset,-.5,.5)

func foot(i):
	if jump_feet.is_empty(): return super(i)
	return jump_feet[i]

func draw_jump():
	var gait = mix_pose
	var cycle = phase
	var t = jump_time
	var speed_mix = gait.y+gait.z
	var gather = smoothstep(.09,.34,t)
	var extend = smoothstep(.40,.675,t)
	var blend = smoothstep(.035,.16,t)*(1.-smoothstep(.705-.095*speed_mix,.865-.136*speed_mix,t))
	var feet = [super.foot(0),super.foot(1)]
	for i in 2:
		var rear = i==0
		var push = Vector3(-46,-65,.26) if rear else Vector3(22,-53,.05)
		var apex = Vector3(-114-35*speed_mix,-151,.98) if rear else Vector3(60,-166,.38)
		var reach = Vector3(-47,-62,.21).lerp(Vector3(-150,-162,1.05),speed_mix) if rear else Vector3(43+57*speed_mix,-51,0.)
		var pose = push.lerp(apex,gather).lerp(reach,extend)
		feet[i] = feet[i].lerp(pose,blend)
		feet[i].y = minf(feet[i].y,roll(0,feet[i].z).y)-jump_bend/absf(scale.y)
	jump_feet = feet
	var swing = smoothstep(.055,.275,t)*(1.-smoothstep(.53,.79,t))
	var drive = .85-.48*extend+.15*speed_mix
	mix_pose = gait.lerp(Vector4(1.-drive,0,drive,0),swing)
	phase = cycle+arm_offset*swing
	var brace = (1.-speed_mix)*jump_bend/18.
	mix_pose = mix_pose.lerp(Vector4(.58,0,.42,0),brace)
	phase = lerp_angle(phase*TAU,.085*TAU,brace)/TAU
	var saved_wind = wind
	wind += .27*sin(TAU*(t-.27))*sin(PI*t)
	super._draw()
	wind = saved_wind
	phase = cycle
	mix_pose = gait
	jump_feet = []

func draw_arm(near,root_pos,lean):
	if not student():
		super(near,root_pos,lean)
		return
	var gait=mix_pose
	var cycle=phase
	var walk=gait.y*clampf(.35+.45*stride_scale,.38,.86)
	var run=gait.z*.77
	mix_pose=Vector4(1.-walk-run,walk,run,0.)
	phase-=.018
	super(near,root_pos,lean)
	mix_pose=gait
	phase=cycle

# Keep the lapels and hem intact. Lengthen the waist panel and taper the
# armholes into the sleeve caps in the jacket's source coordinates.
static var fitted_blazer: ArrayMesh

func student_jacket(waist,lean):
	if only!="" and only!="jacket": return
	if not fitted_blazer: fitted_blazer=fit_blazer()
	draw_set_transform(waist,lean,Vector2(.516,.431))
	draw_mesh(fitted_blazer,art.jacket)

func fit_blazer():
	var rows=[0.,130.,200.,265.,365.,413.,663.]
	var vertices=PackedVector2Array()
	var uv=PackedVector2Array()
	var indices=PackedInt32Array()
	for x in [0.,50.,75.,100.,130.,164.,244.,278.,310.,340.,375.,430.]:
		var left=1.-smoothstep(42,158,x)
		var right=smoothstep(260,360,x)
		for y in rows:
			var weight=1.-smoothstep(125,315,y)
			var drop=(37*left+24*right)*weight
			var shift=(35*left-13*right)*weight
			var length=41*(1.-smoothstep(197,413,y))
			var i=vertices.size()
			vertices.append(Vector2(x+shift-220,y+drop-length-413))
			uv.append(Vector2(x,y)/art.jacket.get_size())
			if x>0 and y>0:
				var j=i-rows.size()
				indices.append_array([j-1,j,i,j-1,i,i-1])
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

# C's painted jacket leans back. Bring the collar over the pelvis and
# soften the front contour, keeping the lower buttons and hem stationary.
func rival_jacket(waist,lean):
	if only!="" and only!="jacket": return
	draw_set_transform(waist,lean,Vector2(.406,.392))
	var size=art.jacket.get_size()
	var previous=[]
	for y in [0.,72.,125.,174.,218.,265.,318.,379.,size.y]:
		var collar=26.*(1.-smoothstep(42,230,y))
		var inset=31.*smoothstep(54,200,y)*(1.-smoothstep(200,359,y))
		var row=[]
		for x in [0.,125.,212.,293.,395.,size.x]:
			var pos=Vector2(x-251+collar-inset*smoothstep(130,408,x),y-379)
			var uv=Vector2(x,y)/size
			var i=row.size()
			if i and not previous.is_empty():
				draw_primitive([previous[i-1][0],previous[i][0],pos,row[i-1][0]],[Color.WHITE],[previous[i-1][1],previous[i][1],uv,row[i-1][1]],art.jacket)
			row.append([pos,uv])
		previous=row

func _draw():
	if skin=="b":
		if jump_time>0 and jump_time<1:
			draw_jump()
		else:
			super()
		return
	bones.clear()
	var male=skin=="m"
	var q=phase*TAU
	var w=mix_pose.y
	var r=mix_pose.z
	var breath=sin(clock*2.32)
	var surprised=mood in ["notice","shock"] or (mood=="link" and since<.27)
	var shy=mood in ["link","charmed"]
	var proud=mood=="victory"
	var sad=mood=="defeat"
	var challenge=mood=="battle"
	var hit=sin(PI*clampf(since/.34,0,1))*reaction
	var lean=(.047 if male else 0.)+.018*breath+.046*w+.203*r
	var tilt=.025*breath+.07*r
	var action=0.
	var pose=0
	if male:
		lean-=.16*hit
		tilt+=(-.12*hit+.065*reaction)
		if shy:
			pose=2 if mood=="link" else 3
			action=.53*reaction
		if surprised: pose=1
		if mood=="charmed": tilt-=.125
	else:
		lean+=.009-.02*w
		tilt-=.195
		if challenge or surprised:
			lean+=.2*reaction
			pose=1
			action=reaction*(1. if challenge else .54)
			tilt+=.12
		if proud:
			pose=2
			action=.67*reaction
			tilt-=.18*reaction
		if sad:
			pose=3
			lean+=.24*reaction
			tilt+=.34*reaction
			action=.42*reaction
	var hip=Vector2((5 if male else -6)+3*sin(clock)+w*4*sin(q),-385+w*(8+7*cos(2*q-1.2))+r*(18+20*cos(2*q-1.6))-hit*11)
	var spread=Vector2((22 if male else 18)+5*cos(q)*(w+r),3*sin(q)*(r+w))
	if skin=="c":
		# Settle over the supporting leg without changing either foot target.
		hip += Vector2(-4,-3.4)*mix_pose.x
	if student():
		hip.x = 1+2*sin(clock)+4*sin(q-.3)*w+3*sin(2*q)*r
		hip.y = -386+(4+3.2*cos(2*q-1.12))*w+(12+11*cos(2*q-1.32))*r-7*hit
		spread = Vector2(17+3*cos(q)*(w+r),2.8*sin(q+.1)*(w+r))
		lean -= .035*w+.074*r
		tilt -= .026*r
		action *= 1.-.95*(w+r)
	for i in 2:
		var f=foot(i)
		var off=spread*(2*i-1)
		var limit=f.y-sqrt(maxf(0,338.7*338.7-pow(f.x-hip.x-off.x,2)))-off.y
		if student():
			hip.y += .5*(limit-hip.y+sqrt(pow(limit-hip.y,2)+3.))
		else: hip.y=maxf(hip.y,limit)
	var waist=hip+Vector2(0,-55)
	var neck=waist+Vector2(-5,-153-2*breath if male else -138-2*breath).rotated(lean)
	var shoulder=Vector2(-56 if male else -47,-112 if male else -100)
	var far_shoulder=Vector2(42,shoulder.y)
	if student():
		var twist=(w*5+r*8)*cos(q-.31)
		var slope=2.5*sin(q-.28)*(w+r)+breath
		neck+=Vector2(-1,-27).rotated(lean)
		shoulder=Vector2(-57-twist*.58,-102+slope)
		far_shoulder=Vector2(36+twist*.52,-94-slope)
	if not male:
		neck+=Vector2(7,-21).rotated(lean)
		var roll=1.8*sin(q-.3)*(w+r)
		shoulder+=Vector2(-1,13+roll)
		far_shoulder+=Vector2(-9,15-roll)
		hair(neck+Vector2(-4,-68).rotated(tilt),tilt*.44+wind*.13)
	gesture=action
	release=1. if challenge else 0.
	draw_arm(false,waist+far_shoulder.rotated(lean),lean)
	draw_leg(1,hip+spread)
	draw_leg(0,hip-spread)
	if not male: fabric("skirt",waist,Vector2(302,93),.08*swing_skirt+.07*r,.37+.035*r,.32,45*w+84*r)
	if student():
		student_jacket(waist,lean)
	elif male:
		piece("jacket","jacket",waist,Vector2(220,413),lean,.516,.431)
	else:
		rival_jacket(waist,lean)
	if (student() or not male) and only in ["","jacket"]:
		# Shade the visible neck from jaw to the sloping opening of each collar.
		draw_set_transform(waist,lean)
		var corners = [Vector2(-23,-189),Vector2(12,-178),Vector2(13,-152),Vector2(-28,-167)] if male else [Vector2(-13,-177),Vector2(11,-170),Vector2(5,-127),Vector2(-24,-139)]
		var tone=Color.WHITE if male else Color(1.,1.04,1.09)
		var shade=Color(.79,.66,.64)
		draw_primitive(corners,[shade,shade,tone,tone],[Vector2(.411,.091),Vector2(.54,.12),Vector2(.535,.139),Vector2(.409,.105)],preload("res://anime/m/jacket.png"))
	var head_scale = .95 if student() else 1.0
	piece("face","face%d"%(expression if expression>=0 else pose),neck,Vector2(326,484) if male else Vector2(310,470),tilt,.226*head_scale if male else .229,.244*head_scale if male else .249)
	draw_arm(true,waist+shoulder.rotated(lean),lean)
