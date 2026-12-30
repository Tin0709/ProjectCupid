extends Node2D
# Isolated motion study. Local artwork is authored around each moving joint.
var parts = {}
var time := 0.0
var scroll := 0.0
var phase := 0.0
var speed := 0.0
var manual := false
var direction := 1.
var wink := 0.
var bounce := 0.
var paused := false

func art(id, paths):
	var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="420" height="420" viewBox="-210 -210 420 420">'
	for path in paths.split("|"):
		svg += '<path fill="#%s" d="%s"/>' % [path.left(6),path.substr(6)]
	var im = Image.new()
	im.load_svg_from_string(svg+"</svg>",1.5)
	parts[id] = ImageTexture.create_from_image(im)

func _ready():
	art("tail","114456M5 3Q-29 -58 -81 -21C-136 18 -97 77 -158 95Q-139 96 -126 89Q-138 108 -158 111Q-107 122 -83 95Q-85 107 -97 116C-27 94 -83 18 4 15Z|196070M-9 0C-70 -60 -107 1 -105 46Q-106 74 -133 89C-75 80 -92 11 -9 0Z|348488M-43 -22Q-82 -25 -96 12Q-77 -15 -43 -22Z")
	art("head","123d50M-67 37Q-93 -7 -58 -50Q-24 -92 32 -63Q82 -44 68 12L63 32L58 19L45 50L10 60L-26 63L-18 53L-52 61L-47 50L-70 52Z|ffdec2M-26 -37Q56 -64 61 1L62 13Q78 22 62 25Q63 52 29 54Q-9 58 -32 34Z|ffb29aM-22 39Q-8 53 31 54Q-9 61 -24 49Z|ff9a8aM9 25Q25 19 32 26Q34 34 12 33Q2 30 9 25Z")
	art("fringe","175665M-67 34C-96 -44 -31 -88 25 -69Q79 -54 76 -3Q67 -14 56 -17L64 -4Q47 -10 28 -32Q34 -16 43 -10Q22 -14 10 -23Q7 4 -13 26L-10 10Q-20 19 -22 36L-20 52Q-44 45 -42 15L-54 41Z|22707aM-74 -1Q-71 -59 -11 -70Q51 -78 69 -31Q38 -55 8 -47Q-44 -43 -74 -1Z|62ada7M-45 -39Q-24 -54 2 -54L-4 -49Q-30 -47 -45 -39ZM8 -55L22 -52L12 -50Z|ffdec2M-21 12C-43 -8 -47 28 -22 29Z|f69882M-26 16Q-38 6 -32 20Q-33 13 -26 16Z|ffcf54M-31 29a5 5 0 1 0 10 0a5 5 0 1 0 -10 0")
	art("eye","fff9e9M21 0Q44 -14 53 4Q54 26 37 25Q24 24 21 0Z|30243cM30 -2C24 31 53 33 51 5L46 -4Z|c25939M32 12Q41 16 49 10Q48 24 40 23Q33 22 32 12Z|ffbd46M34 18Q42 21 47 16Q41 28 34 18Z|322138M15 -7L23 -4Q43 -14 54 4Q39 -5 24 5L17 1L22 0Z|ffffffM33 3a4 4 0 1 0 8 0a4 4 0 1 0 -8 0M44 12h3v3h-3Z")
	art("smile","45293eM20 14Q35 -8 52 12Q36 2 23 18L16 10Z")
	art("mouth","ac4348M-7 0Q2 1 8 -3Q5 10 -2 8Z|ff9580M-4 5Q0 1 5 4Q0 12 -4 5Z")
	art("curl","185260M-3 0Q-10 -35 21 -39Q38 -38 30 -25Q29 -40 13 -31Q2 -26 3 1Z")
	art("bow","ff604eM0 4Q-47 -1 -42 -23Q-41 -40 -23 -32L-2 -10Q9 -53 25 -39Q39 -22 4 5Z|ffb545M0 0L-25 -23L-7 -14L16 -31Z")
	art("petal","fff6cdM0 0C-28 -31 18 -40 4 0Z")
	art("coat","ad3047M-21 -51L18 -51L44 4Q-6 22 -50 2Z|ec4944M-22 -53L17 -53L37 0Q6 15 -46 -1Z|ff7350M-7 -55L19 -47L38 -2L4 4Z|ffcb62M-44 -6Q-4 7 36 -8L38 -4Q-4 12 -45 -2Z|ae394aM-26 -31L23 -31L25 -25L-28 -25Z|fff2bdM9 -32h10v9H9Z")
	art("cape","df7430M-23 -6Q-9 -17 20 -10L38 22Q19 27 10 20Q-13 34 -43 21Z|ffc342M-25 -9Q-10 -18 20 -10L38 18Q20 23 11 16Q-12 29 -44 18Z|ffdf74M-27 -10Q-8 -20 24 -12L27 -2Q0 8 -28 -2Z|fff9d4M9 3C3 -6 -6 7 10 14C26 4 14 -6 9 3Z")
	art("ribbon","ffb432M0 -5Q-48 -22 -90 -2L-73 1L-80 13Q-51 2 0 6Z|ffe384M-56 -10L-70 9L-65 8L-51 -10Z")
	art("arm","ffdec2M-7 37L-8 51Q-4 64 6 55L10 46L7 37Z|bc3540M-10 3Q-3 -14 11 2L14 40Q0 48 -15 41Z|fa6245M-9 2Q4 -10 10 3L11 36L-12 38Z|fff2ccM-14 34L13 33L14 42L-14 44Z")
	art("leg","39314bM-10 0Q-1 -11 10 0L8 44L-8 44Z")
	art("boot","803543M-11 -15L9 -15L10 -4Q32 -4 24 9L-11 9Z|b1443aM-9 -13L8 -13L9 -3Q29 -2 24 5H-9Z|ffb54cM-12 -16H10V-10H-12Z|ffdb8dM10 -2L16 -1L13 4H8Z")
	art("heart","ff5771M0 14C-38 -10 -9 -27 0 -11C13 -27 34 -8 0 14Z|ffbcb0M-12 -7Q-11 -14 -5 -12Z")


var base := Transform2D.IDENTITY
func part(id, at, angle=0., size=Vector2.ONE, tint=Color.WHITE):
	draw_set_transform_matrix(base*Transform2D(angle,size,0.,at))
	draw_texture_rect(parts[id],Rect2(-210,-210,420,420),false,tint)

func _unhandled_key_input(e):
	if not e.pressed or e.echo: return
	match e.keycode:
		KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT: manual=true
		KEY_SPACE: wink=1.
		KEY_P: paused=not paused
		KEY_R: manual=false

func _process(dt):
	if paused: return
	time+=dt
	var t=fmod(time,10.)
	var axis=0
	if manual:
		axis=int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		if axis: direction=sign(axis)
	else:
		direction=1.
		axis=1 if t>=1.65 and t<7.45 else 0
		if t>=8.1 and t-dt<8.1: wink=1.
	var fast=Input.is_key_pressed(KEY_SHIFT) if manual else (t>4.15 and t<6.95)
	var goal=(1. if fast else .42) if axis else 0.
	var old=speed
	speed=move_toward(speed,goal,dt*2.9)
	bounce=lerpf(bounce,(speed-old)/maxf(dt,.001),1.-exp(-dt*13))
	var run=smoothstep(.42,1.,speed)
	var move=smoothstep(0.,.42,speed)
	var rate=lerpf(.98,1.55,run)*move
	phase=fposmod(phase+dt*rate,1.)
	scroll+=direction*dt*rate*lerpf(110.,284.,run)*1.65
	wink=maxf(0,wink-dt)
	queue_redraw()

func limb(i,hip,run,move):
	var p=fposmod(phase+.5*i,1.)
	var stance=lerpf(.6,.34,run)
	var reach=lerpf(33.,48.28,run)
	var foot=Vector2((1.-2.*p/stance)*reach,-9.)
	var angle=0.
	if p>stance:
		var u=(p-stance)/(1.-stance)
		foot.x=reach*(-1.+2.*smoothstep(.12,.93,u))-10*sin(TAU*u)
		foot.y-=sin(PI*u)*(16.+run*29.)*(1.+.37*sin(TAU*u))
		angle=sin(TAU*u)*(.46+.32*run)+.25*sin(PI*u)
	foot=Vector2(14.-31.*i,-9).lerp(foot,move)
	var d=foot-hip
	var knee=hip+d*.5+Vector2(d.y,-d.x).normalized()*sqrt(maxf(0,37.*37.-d.length_squared()*.25))
	var tone=Color.WHITE if i==0 else Color("c5b6cb")
	for pair in [[hip,knee],[knee,foot]]:
		var v=pair[1]-pair[0]
		part("leg",pair[0],v.angle()-PI/2,Vector2(1,v.length()/40.),tone)
	part("boot",foot,angle*move,Vector2.ONE,tone)

func actor():
	var q=phase*TAU
	var run=smoothstep(.42,1.,speed)
	var move=smoothstep(0.,.42,speed)
	var breathe=sin(4.*time)
	var joy=sin(PI*wink)
	var nod=cos(2.*q-lerpf(2.05,1.15,run))
	var prep=0. if manual else smoothstep(1.42,1.59,fmod(time,10.))*(1.-smoothstep(1.59,1.79,fmod(time,10.)))
	var squash=.09*prep+.023*breathe*(1.-move)+move*(.04+.04*run)*nod+.09*exp(-pow((wink-.87)*15.,2))-.06*joy
	var hip=Vector2(0,-80+move*(nod*(3.+6.*run)-3.*run)+2*breathe*(1.-move)-9*joy+abs(bounce)*1.4+8.*prep)
	var lean=.04+.26*run+.05*move+.04*bounce-.14*joy
	var neck=hip+Vector2(0,-49+32*squash).rotated(lean)
	var head=neck+Vector2(1,-45+24*squash).rotated(lean*.53)
	var tilt=.033*sin(time*3)+.037*move*sin(2*q-1.6)+lean*.32-.17*joy
	var pin=head+Vector2(-55,-33).rotated(tilt)
	var swing=cos(q-.14)*move*(.73+.54*run)
	var trail=.11*sin(time*3)+.22*move*sin(2*q-2.)+.42*run+.085*bounce
	part("tail",pin,trail,Vector2(.84+.15*run,.95))
	part("bow",pin,trail*.5)
	part("ribbon",neck,.15+trail*.8)
	part("arm",neck+Vector2(15,12),-swing-.26,Vector2.ONE,Color("dcc4ca"))
	limb(1,hip+Vector2(5,0),run,move)
	limb(0,hip-Vector2(5,0),run,move)
	part("coat",hip,lean+.08*sin(q-.6)*move,Vector2(1.+squash,1.-squash))
	if joy<=.01: part("arm",neck+Vector2(-16,11),.21+swing-.26*run,Vector2.ONE)
	part("cape",neck,lean*.55+.05*nod*move)
	var saved=base
	base=base*Transform2D(tilt,Vector2(1.+squash*.66,1.-squash*.66),0.,head)
	part("head",Vector2.ZERO)
	part("fringe",Vector2.ZERO,.022*sin(time*4)+.03*nod*move)
	part("curl",Vector2(-6,-64),-.2+trail*.72)
	var blink=fmod(time,4.7)
	if wink>.24 or abs(blink-1.14)<.066 or abs(blink-3.93)<.05:
		part("smile",Vector2(0,1))
	else: part("eye",Vector2(0,0))
	part("mouth",Vector2(49,32),0.,Vector2.ONE*(.62+.42*joy+.26*run))
	for i in 5: part("petal",Vector2(-48,-21),TAU*i/5.+trail*.38,Vector2.ONE*.76)
	draw_set_transform_matrix(base)
	draw_circle(Vector2(-48,-21),8,Color("ff9d3c"),true,-1,true)
	base=saved
	if joy>.01: part("arm",neck+Vector2(-16,11),.21+swing-.26*run-2.67*joy,Vector2.ONE)
	if wink>0:
		for i in 3:
			var u=clampf((1.-wink)*1.45-.18*i,0,1)
			part("heart",head+Vector2(71+i*26,-8-89*u+14*i),.23*sin(u*6+i),Vector2.ONE*sin(PI*u)*(1.4-.28*i))

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func label(s,x,y,n,c):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,Color(c))

func _draw():
	var w=get_viewport_rect().size.x
	var x=w*.5
	for j in 128:
		draw_rect(Rect2(0,j*4,w,4),Color("749cc3").lerp(Color("ffe2bc"),j/124.))
	draw_circle(Vector2(x+266,227),103,Color("ffedc5"),true,-1,true)
	for j in 9:
		var cx=fposmod(233*j-scroll*.06,w+350)-180
		var cy=193+48*sin(j*4.)
		for k in 4: draw_circle(Vector2(cx+k*28,cy),26+14*sin(k),Color("ffe9d2"))
		box(cx-24,cy,137,9,"ffe9d2")
	for layer in 2:
		for j in 27:
			var u=fposmod(j*83-scroll*(.12+.18*layer),2241)-110
			var h=82+layer*78+78*sin(7.*j+layer)
			box(u,295+h*.5,86,250,["b7a6b4","998ca8"][layer])
			for k in 3: box(u+11+22*k,310+h*.5,11,19,"ffdcaa")
	box(0,435,w,99,"665b80")
	for j in 26:
		var u=fposmod(j*72-scroll*.84,1872)-50
		box(u,380,8,90,"665b80")
	box(0,376,w,10,"544967")
	box(0,374,w,3,"ffe3ab")
	box(0,457,w,263,"efb392")
	box(0,457,w,9,"ffe0af")
	for j in 16:
		var u=fposmod(j*128-scroll,2048)-165
		draw_line(Vector2(u,467),Vector2(u-70,660),Color("dd977f"),3)
	box(0,548,w,3,"dd977f")
	for j in 18:
		var pt=Vector2(fposmod(j*139-scroll*.55-time*39,w+90)-45,100+fposmod(j*73+time*31,445))
		base=Transform2D(0.,pt)
		part("petal",Vector2.ZERO,time+j,Vector2(.19,.32),Color("ffb6b9"))
	draw_set_transform(Vector2(x,565),0,Vector2(1,.135))
	draw_circle(Vector2.ZERO,104-9*speed,Color("763b536a"),true,-1,true)
	base=Transform2D(0.,Vector2(direction*1.65,1.65),0.,Vector2(x,565))
	actor()
	draw_set_transform(Vector2.ZERO)
	box(0,634,w,86,"22213c")
	box(0,0,250,153,"22213c")
	box(0,153,250,4,"ffbe63")
	label("PROJECT CUPID   /   01",34,45,16,"fff7d9")
	label("Mikan",31,104,49,"fff7d9")
	label("CHIBI MOTION STUDY",35,134,15,"fff7d9")
	label("A  D    Move       Shift    Run       Space    Hearts       R    Auto",32,685,18,"fff3dc")
	label("HEARTS" if wink>0 else ("RUN" if speed>.62 else ("WALK" if speed>.03 else "IDLE")),w-132,686,23,"ffbe63")
