extends "res://koharu/profile.gd"

# Reuse the previous sandbox, distance clock, dodge envelope and action input.
# Registration uses the brown turnaround's 906 px standing height.
const UNIT=280./906.
const FACE_SCALE=.218
const ANCHOR=Vector2(481,986)
const PUPIL=Vector2(271,646)
var sleeve_width=Vector2.ONE
var trail=0.
var old_velocity=0.

func load_costume(_folder,overrides={}):
	for id in ["head","locks","coat","skirt","arm","thigh","shin","shoe","three","back","cast","flow"]:
		art[id]=load(overrides.get(id,"res://koharu_brown/"+id+".png"))

func reset_motion():
	super()
	trail=0.
	old_velocity=0.

func advance(dt,x,face,speed,contact,dodge):
	super(dt,x,face,speed,contact,dodge)
	var inertia=(abs(speed)-old_velocity)/maxf(.001,dt)
	trail=lerpf(trail,clampf(inertia*.009,-29.,29.),1.-exp(-dt*12.))
	old_velocity=abs(speed)

# The entire approved face is rigid. The beam uses the same transform as the iris.
func portrait(neck,tilt):
	var basis=Transform2D(tilt,Vector2(-FACE_SCALE,FACE_SCALE),0.,neck)
	stamp("head",neck,ANCHOR,tilt,Vector2(-FACE_SCALE,FACE_SCALE))
	return root*(basis*(PUPIL-ANCHOR))

func hair_strip(id,top,push,tilt):
	var size=art[id].get_size()
	draw_node.draw_set_transform_matrix(root*Transform2D(tilt,top))
	var inset=26. if id=="locks" else 19.
	var left=Vector2(inset,0)
	for j in 15:
		var u=(j+1)/15.
		var f=u*u*(2.-u)
		var offset=push+sin(time*3.6-3.*u)*10.
		var right=Vector2(size.x,0)
		var next=Vector2(inset*(1.-smoothstep(0.,.185,u))-f*offset,u*size.y-f*absf(offset)*.34)
		draw_node.draw_primitive([left,left+right,next+right,next],[Color.WHITE],[Vector2(0,j/15.),Vector2(1,j/15.),Vector2(1,u),Vector2(0,u)],art[id])
		left=next

# Distance clock from profile.gd. During stance the contact point moves
# backwards by exactly the distance the player travelled.
func walk_step(p):
	var stance=.57
	var t=clampf((p-stance)/(1.-stance),0.,1.)
	var x=160./UNIT*(stance*.5-p+smoothstep(0.,1.,t))
	var roll=-.095*(1.-smoothstep(0.,.105,p))
	roll+=.19*smoothstep(.465,stance,p)-.285*smoothstep(.08,.84,t)
	# Roll around the actual heel / ball rather than rotating through the floor.
	var pin=Vector2(49,43) if roll>=0. else Vector2(-10,40)
	var clearance=25.*pow(sin(PI*t),2.)*(1.+.15*sin(TAU*t))
	var ankle=Vector2(x,-43.-clearance)+pin-pin.rotated(roll)
	return Vector3(ankle.x,ankle.y,roll)

func leg(i,hip,p,air):
	var far=i==1
	var tone=Color("ecd5cf") if far else Color.WHITE
	var foot=walk_step(p)
	var u=clampf((p-.32)/.68,0.,1.)
	var swing=sin(PI*u)
	var dx=212./UNIT*(.16-p+smoothstep(0.,1.,u))-75.*sin(TAU*u)*swing
	var lift=swing*157.*(1.+.44*sin(u*TAU))
	var roll=lerpf(foot.z,swing*(sin(TAU*u)*.92+.35),run)
	var moving=Vector2(foot.x,foot.y).lerp(Vector2(dx,-42-lift),run)
	var ankle=Vector2(-17 if far else 2,-42).lerp(moving,gait)
	ankle=ankle.lerp(Vector2(-148,-196) if far else Vector2(78,-130),air)
	var d=ankle-hip
	# Ease the last degrees of knee extension before heel strike.
	var bend_sq=212.*212.-d.length_squared()*.25
	var soft=.5*(bend_sq+sqrt(bend_sq*bend_sq+850.*850.))
	var bend=lerpf(maxf(0.,bend_sq),soft,gait*(1.-run)*(1.-air))
	var mid=hip+d*.5+Vector2(d.y,-d.x).normalized()*sqrt(bend)
	# Extend the covered upper leg under the skirt, keeping the knee joint round.
	link("thigh",hip,mid,Vector2(32,-77),Vector2(29,90),tone)
	link("shin",mid,ankle,Vector2(37,16),Vector2(33,243),tone)
	stamp("shoe",ankle,Vector2(26,19),roll*gait+(.63 if far else .26)*air,Vector2.ONE,tone)

func arm(far,shoulder,swing,air):
	var sign_arm=-1 if far else 1
	var rot=sign_arm*swing-.032+air*(sign_arm*.74-.21)
	var elbow=shoulder+Vector2.DOWN.rotated(rot)*121.
	var bend=rot-.08-.88*run-.62*air
	var tone=Color("e2d7dd") if far else Color.WHITE
	for upper in [true,false]:
		var joint=Transform2D(rot if upper else bend,shoulder if upper else elbow)
		var thickness=sleeve_width.x if upper else sleeve_width.y
		draw_node.draw_set_transform_matrix(root*joint.scaled_local(Vector2(thickness,1.)))
		var region=Rect2(0,0,61,153) if upper else Rect2(0,130,61,162)
		draw_node.draw_texture_rect_region(art.arm,Rect2(Vector2(-27,-20) if upper else Vector2(-27,-11),region.size),region,tone)

func paint(node,at,dir):
	canvas=weakref(node)
	var spin=turn/.148
	var view=-dir if spin>.65 else dir
	var q=phase*TAU
	var breath=sin(time*3.3)
	var air=smoothstep(.09,.34,jump)*(1.-smoothstep(.56,.82,jump))
	var u=clampf((jump-.09)/.72,0.,1.)
	var crouch=24.*sin(PI*clampf(jump/.12,0.,1.))+36.*sin(PI*clampf((jump-.8)/.2,0.,1.))
	root=Transform2D(0.,Vector2(view*UNIT,UNIT),0.,at-Vector2(0,428.*u*(1.-u)))
	var eye
	if action>.68:
		var hit=sin(PI*clampf(hold/.32,0.,1.))
		var tilt=.009*breath-.044*hit
		var basis=Transform2D(tilt,Vector2(1.,1.+.006*breath+.021*hit),0.,Vector2.ZERO)
		var neck=basis*Vector2(19,-690)
		hair_strip("flow",neck+Vector2(-206,-52),wind*28.+26.*hit,tilt)
		stamp("cast",Vector2.ZERO,Vector2(138,707),tilt,basis.get_scale())
		eye=portrait(neck,tilt-.035*hit)
	elif spin>0. or action>.04:
		var back=spin>.32 and spin<.68
		var dip=sin(spin*PI)
		stamp("back" if back else "three",Vector2.ZERO,Vector2(144,938) if back else Vector2(154,938),-.016*dip,Vector2(1.,1.-.022*dip))
		eye=root*Vector2(76,-766)
	else:
		# Sink over double support and rise as the free leg passes.
		var walk_dip=14.+11.*cos(2.*q-.25)
		var dip=lerpf(walk_dip,11.+24.*cos(2.*q-1.8),run)
		var hip=Vector2(-3,-465+gait*dip+crouch)
		var lean=.028*gait+.156*run+.085*air
		var waist=hip+Vector2(0,-27).rotated(lean)
		var stretch=1.-(3.*breath+.18*crouch)/185.
		var neck=waist+Vector2(0,-198*stretch).rotated(lean)
		var shoulder=waist+Vector2(-3,-144*stretch).rotated(lean)
		var tilt=.012*breath+.049*run+.05*sin(jump*TAU)
		var swing=gait*(.33+.57*run)*cos(q+.12*run-.16)+.025*breath*(1.-gait)
		hair_strip("locks",neck+Vector2(-184,-44).rotated(tilt),wind*(60.+16.*sin(2.*q-.7))+air*70.+trail,tilt)
		arm(true,shoulder+Vector2(10,0),swing,air)
		leg(1,hip+Vector2(6,0),fposmod(phase+.5,1.),air)
		leg(0,hip,phase,air)
		stamp("skirt",waist,Vector2(106,6),.039*sin(q-.5)*gait+.054*wind+.001*trail,Vector2(1.+.1*run+.12*air,1.))
		stamp("coat",waist,Vector2(41,216),lean,Vector2(1.,stretch))
		arm(false,shoulder,swing,air)
		eye=portrait(neck,tilt)
	draw_node.draw_set_transform(Vector2.ZERO)
	return eye
