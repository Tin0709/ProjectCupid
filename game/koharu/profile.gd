extends RefCounted

# All pivots in approved sheet pixels. Costumes can override individual
# textures at the same registration without changing gait or gameplay.
const SCALE=280./917.
const PARTS=["arm","back","calf","cast","eye","hair","jacket","rose","shoe","skirt","thigh","three"]
var art={}
var canvas:WeakRef
var draw_node:
	get: return canvas.get_ref()
var root:Transform2D
var phase=0.
var time=0.
var last_x=0.
var direction=0.
var turn=0.
var action=0.
var gait=0.
var run=0.
var wind=0.
var jump=0.
var hold=0.

func load_costume(folder,overrides={}):
	for id in PARTS:
		art[id]=load(overrides.get(id,folder+id+".png"))

func reset_motion():
	phase=0.
	time=0.
	direction=0.
	turn=0.
	action=0.
	gait=0.
	run=0.
	wind=0.
	jump=0.
	hold=0.

func advance(dt,x,face,speed,contact,dodge):
	time+=dt
	if direction==0: last_x=x
	elif direction!=face and contact==0: turn=.148
	direction=face
	turn=maxf(0.,turn-dt)
	if contact>0: turn=0.
	hold=contact
	action=move_toward(action,float(contact>0),dt*(10. if contact>0 else 7.))
	run=move_toward(run,smoothstep(185.,420.,abs(speed)),dt*6.)
	gait=move_toward(gait,clampf(abs(speed)/170.,0,1),dt*8.)
	# One full cycle advances by the two-step distance.
	phase=fposmod(phase+abs(x-last_x)/lerpf(160.,212.,run),1.)
	last_x=x
	wind=lerpf(wind,run+.33*gait,1.-exp(-dt*8))
	jump=1.-dodge if dodge>0 else 0.

func stamp(key,point,pivot,angle=0.,size=Vector2.ONE,tint=Color.WHITE):
	draw_node.draw_set_transform_matrix(root*Transform2D(angle,size,0.,point))
	draw_node.draw_texture(art[key],-pivot,tint)

func link(key,p,q,a,b,tint):
	var v=q-p
	var uv=b-a
	stamp(key,p,a,v.angle()-uv.angle(),Vector2(1.,v.length()/uv.length()),tint)

# A curve sampled at fixed UV rows keeps the hair roots attached.
func curls(at,angle,push):
	draw_node.draw_set_transform_matrix(root*Transform2D(angle,at))
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	for i in 19:
		var u=i/18.
		var f=smoothstep(.28,1.,u)
		var offset=Vector2(-push+sin(time*4.-3.*u)*12.,-.28*push)*f
		points.append(Vector2(-140,-176+485*u)+offset)
		uv.append(Vector2(0,u))
	for i in range(18,-1,-1):
		var u=i/18.
		var f=smoothstep(.28,1.,u)
		points.append(Vector2(120,-176+485*u)+Vector2(-push+sin(time*4.-3.*u)*12.,-.28*push)*f)
		uv.append(Vector2(1,u))
	draw_node.draw_polygon(points,[Color.WHITE],uv,art.hair)
	stamp("rose",at,Vector2(30,96),angle)
	stamp("eye",at,Vector2(-20,71),angle)

func leg(i,hip,p,air):
	var far=i==1
	var tint=Color("dfcbd6") if far else Color.WHITE
	var stance=lerpf(.56,.34,run)
	var travel=lerpf(160.,212.,run)/SCALE
	var u=clampf((p-stance)/(1.-stance),0.,1.)
	var dx=travel*(stance*.5-p+smoothstep(0.,1.,u))
	# Rear leg folds early. Extend before contact and keep the sole level in stance.
	dx-=run*65.*sin(TAU*u)*sin(PI*u)
	var dy=sin(PI*u)*lerpf(56.,149.,run)*(1.+.46*sin(u*TAU))
	var shoe_angle=sin(TAU*u)*(.44+.42*run)*sin(PI*u)+.35*run*sin(PI*u)
	var rest=Vector2(-15 if far else 5,0)
	var ankle=rest.lerp(Vector2(dx,-dy),gait)
	ankle=ankle.lerp(Vector2(-147,-140) if far else Vector2(72,-93),air)
	var joint=Vector2(ankle.x,ankle.y-52)
	var d=joint-hip
	var k=(joint+hip)*.5+Vector2(d.y,-d.x).normalized()*sqrt(maxf(0.,219.*219.-d.length_squared()*.25))
	link("thigh",hip,k,Vector2(49,24),Vector2(44,194),tint)
	link("calf",k,joint,Vector2(47,41),Vector2(41,250),tint)
	stamp("shoe",joint,Vector2(46,31),shoe_angle*gait+.42*air,Vector2.ONE,tint)

func arm(far,shoulder,swing,air):
	var side=-1 if far else 1
	var rot=side*swing+.055*side-.065-run*.06+air*(side*.79-.18)
	var elbow=shoulder+Vector2.DOWN.rotated(rot)*116.
	var bend=rot-.04-.85*run-.65*air
	var shade=Color("e5d7e2") if far else Color.WHITE
	for upper in [true,false]:
		var a=rot if upper else bend
		draw_node.draw_set_transform_matrix(root*Transform2D(a,shoulder if upper else elbow))
		var r=Rect2(0,0,93,146) if upper else Rect2(0,126,93,201)
		draw_node.draw_texture_rect_region(art.arm,Rect2(Vector2(-42,-22) if upper else Vector2(-43,-12),r.size),r,shade)

func paint(node,at,dir):
	canvas=weakref(node)
	var q=TAU*phase
	var breathe=sin(time*3.4)
	var spin=turn/.148
	var view=dir
	if spin>.65: view=-dir
	root=Transform2D(0.,Vector2(view*SCALE,SCALE),0.,at)
	var lift=smoothstep(.09,.34,jump)*(1.-smoothstep(.56,.82,jump))
	var flight=clampf((jump-.09)/.72,0.,1.)
	var crouch=26.*sin(PI*clampf(jump/.12,0.,1.))+37.*sin(PI*clampf((jump-.8)/.2,0.,1.))
	root.origin.y-=4.*flight*(1.-flight)*107.
	if action>.68:
		var tilt=.009*sin(time*6.)-.045*sin(PI*clampf(hold/.32,0,1))
		var stretch=1.+.007*breathe+.025*sin(PI*clampf(hold/.23,0,1))
		var basis=Transform2D(tilt,Vector2(1.,stretch),0.,Vector2.ZERO)
		# The lifted locks trail the twist. Only vertices left of the back move.
		draw_node.draw_set_transform_matrix(root*basis)
		var drift=9.*sin(time*5.)-26.*sin(PI*clampf(hold/.43,0,1))
		for j in 12:
			var pts=PackedVector2Array()
			var tex=PackedVector2Array()
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var f=(j+corner.y)/12.
				var offset=drift*smoothstep(.19,.37,f)*(1.-smoothstep(.39,.5,f))
				pts.append(Vector2(350*corner.x-207+offset*(1.-corner.x),952*f-938))
				tex.append(Vector2(corner.x,f))
			draw_node.draw_primitive(pts,[Color.WHITE],tex,art.cast)
		stamp("eye",basis*Vector2(27,-825),Vector2.ZERO,tilt,Vector2(1,stretch))
		draw_node.draw_set_transform(Vector2.ZERO)
		return root*(basis*Vector2(70,-798))
	if spin>0. or action>.04:
		var back=spin>.32 and spin<.68
		stamp("back" if back else "three",Vector2.ZERO,Vector2(144,938) if back else Vector2(162,938),0,Vector2(1.,1.-.025*sin(spin*PI)))
		draw_node.draw_set_transform(Vector2.ZERO)
		return root*Vector2(63,-798)
	var dip=cos(2*q-lerpf(3.14,1.8,run))
	var hip=Vector2(-3,-490+gait*(5+dip*7+run*(5+18*dip))+crouch)
	var lean=.035*gait+.17*run+.09*lift
	var shoulder=hip+Vector2(0,-200+breathe*4+crouch*.21).rotated(lean)
	var head=shoulder+Vector2(0,-67).rotated(lean)
	var tilt=.016*breathe+.05*run+.04*sin(jump*TAU)
	var swing=gait*(.48+.49*run)*cos(q+.12*run-.16)+.026*breathe*(1.-gait)
	curls(head,tilt,wind*(65.+16.*sin(2*q-1.)) + lift*70.)
	arm(true,shoulder+Vector2(9,0),swing,lift)
	leg(1,hip+Vector2(5,0),fposmod(phase+.5,1.),lift)
	leg(0,hip,phase,lift)
	var waist=hip+Vector2(0,-46).rotated(lean)
	stamp("skirt",waist,Vector2(106,13),.034*sin(q-.6)*gait+.065*wind,Vector2(1.+.16*run+.12*lift,1.))
	stamp("jacket",waist,Vector2(49,228),lean,Vector2(1.,1.-(breathe*4+crouch*.21)/154.))
	arm(false,shoulder,swing,lift)
	draw_node.draw_set_transform(Vector2.ZERO)
	return root*(head+Vector2(63,-44).rotated(tilt))
