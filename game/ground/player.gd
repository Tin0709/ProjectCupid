extends "res://koharu_brown/brown.gd"

# Seated recoil, using the same portrait, clothing and bone lengths as the walk rig.
func tumble(node,at,dir,u):
	canvas=weakref(node)
	var f=smoothstep(0.,.26,u)*(1.-smoothstep(.68,1.,u))
	root=Transform2D(0.,Vector2(dir*UNIT,UNIT)*display_scale,0.,at)
	var hip=Vector2(-80*f,-465+382*f-90*sin(PI*clampf(u/.3,0,1)))
	var angle=-.42*f-.14*sin(PI*u)
	var waist=hip+Vector2(0,-27).rotated(angle)
	var neck=waist+Vector2(0,-198).rotated(angle)
	var shoulder=waist+Vector2(-3,-144).rotated(angle)
	hair_strip("locks",neck+Vector2(-184,-44),-64*f,angle*.25)
	arm(true,shoulder,-.82*f,0.)
	for i in [1,0]:
		var tone=Color("ecd5cf") if i else Color.WHITE
		var knee=hip+Vector2.DOWN.rotated(-(1.66+i*.19)*f)*212.
		var ankle=knee+Vector2.DOWN.rotated(-(1.35-i*.17)*f)*212.
		link("thigh",hip,knee,Vector2(32,-77),Vector2(29,90),tone)
		link("shin",knee,ankle,Vector2(37,16),Vector2(33,243),tone)
		stamp("shoe",ankle,Vector2(26,19),-1.1*f,Vector2.ONE,tone)
	stamp("skirt",waist,Vector2(106,6),-1.25*f)
	stamp("coat",waist,Vector2(41,216),angle)
	arm(false,shoulder,.12*f,0.)
	var eye=portrait(neck,.18*f)
	draw_node.draw_set_transform(Vector2.ZERO)
	return eye

const Blink=preload("res://ground/blink.gd")
var allow_blink=true

func portrait(neck,tilt):
	var eye=super(neck,tilt)
	if allow_blink and action<=.04 and turn<=0. and jump<=0.:
		var close=Blink.amount(time,-100)
		if close>.01:
			var basis=root*Transform2D(tilt,Vector2(-FACE_SCALE,FACE_SCALE),0.,neck)
			Blink.paint(draw_node,18,basis*Transform2D(0.,Vector2.ONE*2.5,0.,PUPIL-ANCHOR-Vector2(300,250)),close)
	return eye
