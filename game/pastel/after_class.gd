extends "res://main.gd"
# Two-person sandbox. Keep the production step, input, link and reward code.
var sprites={}
var frame=Transform2D.IDENTITY
var inked=Color.WHITE
var contact=0.
var stride=0.
var walk=0.
var scene_time=0.
var join_time=0.
var follower_offset=0.

func reset():
	super()
	people.resize(1)
	people[0].x=width*.5+164.
	people[0].home=people[0].x
	people[0].y=568.
	x=width*.5-164.
	rivals.clear()
	respawn=INF
	patrol_x=INF # No patrol in this two-person study.
	contact=0.
	join_time=0.
	follower_offset=0.
	scene_time=0.
	stride=0.
	walk=0.
	started=true

func finish():
	ended=true
	clear_input()

func _input(e):
	if e is InputEventKey:
		if e.keycode==KEY_M: return
		if e.keycode==KEY_R and e.pressed:
			reset()
			return
	super(e)

func _process(dt):
	width=get_viewport_rect().size.x
	step(minf(dt,.1))
	if not resting and not ended:
		scene_time+=dt
		if mode=="link":
			contact+=dt
			face=1 if target.x>=x else -1
		else: contact=0.
		if total>0:
			join_time+=dt
			follower_offset=lerpf(follower_offset,-face*142.,1.-exp(-dt*8.))
		stride+=abs(speed)*dt/169.*TAU
		walk=move_toward(walk,minf(1,abs(speed)/150.),dt*7.)
	queue_redraw()

func tex(id,body,view="0 0 160 160",dims="480 480"):
	var d=dims.split(" ")
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="%s">%s</svg>'%[d[0],d[1],view,body]
	var im=Image.new()
	var err=im.load_svg_from_string(svg)
	assert(err==OK)
	sprites[id]=ImageTexture.create_from_image(im)

func cut(id,data):
	var body=""
	for s in data.split("|"):
		body+='<path fill="#%s" d="%s"/>'%[s.left(6),s.substr(6)]
	tex(id,body,"-80 -80 160 160")

func _ready():
	width=get_viewport_rect().size.x
	modern=false
	reset()
	cut("locks","583143M8 -13C-52 -52 -29 13 -52 35Q-40 31 -38 23Q-39 37 -54 47Q-19 43 -18 10L-16 27Q-3 21 8 -13Z|784054M-2 -14Q-30 -32 -32 6Q-35 29 -42 32Q-23 25 -25 2Q-21 -14 -2 -14Z|a8616bM-28 -11Q-23 -21 -12 -18Q-23 -17 -28 -11Z")
	cut("girl","5b3144M-22 17Q-42 -24 -8 -30Q26 -36 29 1L20 21L-4 32L-2 23L-15 30L-12 20Z|ffe1c2M-10 -17Q29 -23 26 6L29 10L25 13Q25 26 9 25L-10 19Z|f7ad9eM4 11Q11 6 17 12Q15 18 5 16Z|50344aM9 0Q23 -4 21 6Q16 14 12 5L7 -1Z|ae5963M13 5H20Q16 13 13 5Z|fffef5M15 1h3v3h-3Z|74394cM-28 9Q-39 -17 -15 -27Q17 -41 31 -10L33 0Q22 -3 15 -12L19 -4Q6 -7 1 -13Q0 3 -10 10L-12 27L-19 15L-22 21Z|955268M-29 -5Q-28 -29 2 -30Q21 -30 28 -15Q1 -27 -29 -5Z|e4a19aM-17 -15Q-1 -23 18 -18L11 -18L12 -16L5 -18L4 -15L2 -18Z|ffe0bfM-11 6C-20 -3 -24 12 -12 14Z|bc6061M19 17L24 16Q22 20 19 17Z")
	cut("clip","f66c66M0 0Q-25 -19 -17 4L-4 4Q-13 21 -6 25L2 5Q19 14 14 -5Q11 -10 0 0Z|ffe08dM-4 -4H4V4H-4Z")
	cut("boy","4c405bM-26 6Q-38 -23 -7 -30Q19 -35 30 -11L25 8L-8 24L-12 19L-17 28L-20 19L-25 22Z|ffe0beM-11 -13L24 -12L26 6L30 11L26 13Q24 26 8 25L-8 19Z|45364aM10 1L22 -1L20 6Q15 10 14 3Z|ffffffM16 1h2v2h-2Z|574961M-27 14L-35 -4L-30 -3L-36 -14L-28 -12Q-27 -29 -10 -28L-14 -36L0 -31L15 -36L12 -31Q28 -29 34 -15L28 -17L35 -7L24 -8L26 -3L14 -8L18 -4L5 -6L-2 4L-3 -2L-9 13L-14 4Z|776682M-27 -12Q-12 -32 16 -26L26 -18Q-2 -23 -27 -12Z|b09aaaM-22 -9L-9 -15L-10 -12L5 -16L3 -13L21 -14L1 -11L2 -13L-13 -10L-12 -13Z|ffdcbeM-9 6Q-21 -4 -17 9Q-14 15 -8 13Z|a95658M19 16L25 15L21 18Z")
	cut("dress","437686M-12 -41L13 -42L10 -10Q17 3 30 25Q2 35 -31 25L-12 -10Z|67b4b3M-10 -38L11 -39L8 -10L25 24L10 26L2 4L5 27L-16 26L-9 3L-21 25L-30 23L-12 -10Z|fff9dcM-14 -40L15 -44L16 -33L5 -26L-17 -37ZM-30 21Q1 30 27 21L28 23Q0 33 -30 23Z|ef7571M11 -32L21 -36L20 -26L15 -28L21 -16L15 -18L10 -29L3 -24L2 -34Z|34596fM-12 -12H10V-8H-12Z|ffc674M4 -12H9V-8H4Z")
	cut("vest","fcf1dfM-15 -52H15L17 4H-18Z|569594M-16 -46L9 -26L13 -46L18 -39L20 0H-19Z|39737dM-18 -12L20 -6V0H-19ZM-16 -42L10 -18L16 -40L10 -22Z|c45c65M7 -48L14 -46L10 -28L5 -39Z|ffde97M-17 -8L19 -3V-1L-17 -6Z")
	cut("shoe","794055M-6 -10H6L7 -3Q20 -3 17 4H-6Z|b36a68M-5 -8H5L14 -2H-5Z")
	cut("hand","ffdbbbM-5 -3Q-9 11 0 11Q7 10 5 -3Z")
	cut("sleeve","e4d9d8M-7 1Q-3 -12 7 -1L9 19L-9 21Z|fff9e8M-6 -2Q4 -10 7 3L7 17H-7Z")
	cut("heart","fb599fM0 16C-37 -7 -12 -24 0 -10C12 -24 37 -7 0 16Z|ffacd7M-13 -4Q-10 -13 -4 -9Z")
	cut("star","fffbeaM0 -17L2 -3L10 -10L3 -1L16 0L3 2L10 10L1 3L0 17L-2 3L-10 10L-3 1L-16 0L-3 -2L-10 -10L-2 -3Z")
	tex("light",'<defs><radialGradient id="r"><stop stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs><circle cx="80" cy="80" r="80" fill="url(#r)"/>')
	hall_art()

func hall_art():
	tex("hall",'''<defs>
<linearGradient id="wall" x2="0" y2="1"><stop stop-color="#ddc4bc"/><stop offset=".53" stop-color="#fff3db"/><stop offset="1" stop-color="#c5d4bf"/></linearGradient>
<linearGradient id="sky" x2="0" y2="1"><stop stop-color="#f6cfe1"/><stop offset=".7" stop-color="#fff8e6"/><stop offset="1" stop-color="#f6e6cd"/></linearGradient>
<linearGradient id="wood" x2="0" y2="1"><stop stop-color="#9e785d"/><stop offset="1" stop-color="#705442"/></linearGradient>
<linearGradient id="floor" x2="0" y2="1"><stop stop-color="#a9b59e"/><stop offset=".29" stop-color="#d0d9bf"/><stop offset="1" stop-color="#f5f5e5"/></linearGradient></defs>
<path fill="url(#wall)" d="M0 0H720V460H0Z"/>
<path fill="#c4aa96" d="M50 70H567V332H50Z"/>
<path fill="url(#sky)" d="M55 0H562V318H55Z"/>
<path fill="#fff" opacity=".38" d="M54 0H152L146 72Q137 158 93 210L123 318H54ZM565 0H463Q440 99 528 212L491 318H566Z"/>
<path fill="#c99db2" opacity=".23" d="M64 0H85Q101 120 75 214Q139 136 130 0H159Q161 135 96 213L125 318H103L86 227L90 318H66ZM551 0H533Q512 129 541 204Q481 153 489 0H455Q459 158 520 210L493 318H510L530 229L519 318H551Z"/>
<path fill="#fff" opacity=".28" d="M210 0H300L149 314H103ZM329 0H361L221 317H184Z"/>
<path fill="url(#wood)" d="M42 0H57V327H42ZM554 0H570V327H554ZM296 0H309V324H296ZM178 0H187V93H178ZM426 0H435V93H426Z"/>
<path fill="#84634c" d="M47 81H570V96H47ZM32 310H580V327H32ZM0 446H720V460H0Z"/>
<path fill="#b68b67" d="M32 309H580V314H32ZM48 81H570V85H48ZM0 445H720V448H0Z"/>
<path fill="#8c614a" opacity=".14" d="M31 327H579L554 347H42ZM587 0H593V446H587Z"/>
<path fill="#cbbcad" d="M610 148H694V270H610Z"/><path fill="#fff9e8" d="M607 144H691V266H607Z"/>
<path fill="#a49a84" d="M619 160H680V165H619ZM628 174H670V177H628ZM618 239H681V242H618ZM625 249H674V251H625Z"/>
<path fill="#eea797" d="M649 229C596 197 638 181 649 199C661 181 700 197 649 229Z"/>
<path fill="url(#floor)" d="M0 460H720V720H0Z"/>
<path fill="#fffce8" opacity=".24" d="M55 462H290L111 720H0V534ZM316 462H551L370 720H143Z"/>
<path fill="#fff" opacity=".14" d="M0 553H720V555H0ZM0 663H720V666H0Z"/>''',"0 0 720 720","1080 1080")

func put(id,at,angle=0.,s=Vector2.ONE,tone=Color.WHITE):
	draw_set_transform_matrix(frame*Transform2D(angle,s,0.,at))
	draw_texture_rect(sprites[id],Rect2(-80,-80,160,160),false,tone*inked)

func glow(at,rx,ry,c):
	put("light",at,0,Vector2(rx,ry)/80.,Color(c))

func line_joint(a,b,r,c):
	draw_set_transform_matrix(frame)
	var color=Color(c)*inked
	draw_line(a,b,color,r,true)
	draw_circle(a,r*.5,color,true,-1,true)
	draw_circle(b,r*.5,color,true,-1,true)

func figure(at,dir,boy,shock,love,pace,beat):
	var t=scene_time
	var dark=Color("211926")
	inked=Color.WHITE.lerp(dark,shock)
	var bob=sin(beat*2.-1.)*3.*pace+sin(t*3.)*1.25
	var skip=love*(11.+9.*sin(beat*2.))
	var lift=shock*(31.+4.*sin(t*47))+skip
	var ground=Transform2D(0.,Vector2(dir*1.72,1.72),0.,at)
	frame=ground
	var prep=sin(PI*clampf(contact/.15,0.,1.))
	var lean=.035+.32*love+pace*.12-.23*shock
	var hip=Vector2(-8.*love,-83.+bob-lift-(5 if boy else 0))
	if not boy:
		hip.y+=6.*prep
		lean+=.08*smoothstep(.09,.21,contact)-.21*prep
	var neck=hip+Vector2(0,-48 if boy else -40).rotated(lean)
	var head=neck+Vector2(2,-22).rotated(lean)
	var tilt=.04*sin(t*3)+.24*love-.18*shock
	if not boy:
		put("locks",head+Vector2(-13,-6),.35*pace+.12*sin(t*4))
	for i in [1,0]:
		var side=1-2*i
		var step_x=sin(beat)*side*pace
		var ankle=Vector2(side*9+step_x*29,-5-maxf(0,cos(beat)*side)*18*pace)
		ankle=ankle.lerp(hip+Vector2(-31+step_x*14,62-9*side*sin(beat)),love)
		ankle=ankle.lerp(hip+(Vector2(29,21) if i==0 else Vector2(-14,70)),shock)
		var h=hip+Vector2(4*side,0)
		var delta=ankle-h
		var k=(h+ankle)*.5+Vector2(delta.y,-delta.x).normalized()*sqrt(maxf(0,1590.-delta.length_squared()*.25))
		k=k.lerp(hip+Vector2(-4+step_x*9,35),love)
		k=k.lerp(hip+Vector2(44,0),shock if i==0 else 0.)
		var color=("473657" if i else "604565") if boy else ("e7bda6" if i else "ffe1bf")
		line_joint(h,k,15 if boy else 10,color)
		line_joint(k,ankle,14 if boy else 8,color)
		if not boy: line_joint(k.lerp(ankle,.32),ankle,8.8,"faf3df")
		put("shoe",ankle,.65*love+.5*shock-.18*step_x)
	put("vest" if boy else "dress",hip,lean)
	for i in [1,0]:
		var side=1-2*i
		var shoulder=neck+Vector2(-5*side,7)
		var ang=.09+side*sin(beat)*pace*.6-.13*love if boy else .12+side*sin(beat)*pace*.69
		var elbow=shoulder+Vector2.DOWN.rotated(ang)*23
		var hand=elbow+Vector2.DOWN.rotated(ang-.19)*21
		if boy:
			elbow=elbow.lerp(shoulder+Vector2(43*side,-23),shock)
			hand=hand.lerp(shoulder+Vector2(54*side,-62),shock)
		elif contact>0:
			var reach=smoothstep(0.,.16,contact)
			elbow=elbow.lerp(shoulder+Vector2(13,18),reach)
			hand=hand.lerp(shoulder+Vector2(24,-1),reach)
		if i==1 and shock==0 and abs(ang)<.24: continue
		line_joint(elbow,hand,8,"f9d5b7")
		put("sleeve",shoulder,(elbow-shoulder).angle()-PI/2,Vector2(.86,(elbow-shoulder).length()/18.))
		put("hand",hand,ang,Vector2.ONE*.8)
	put("boy" if boy else "girl",head,tilt)
	if not boy: put("clip",head+Vector2(-24,-12),-.15,Vector2.ONE*.72)
	inked=Color.WHITE
	if love>.1:
		var eye=head+Vector2(16,6)
		glow(eye,22,19,"ffa1ffea")
		put("heart",eye,.08,Vector2.ONE*.61,Color("ffbaff"))
		for j in 3:
			var z=fposmod(t*.91+j*.33,1.)
			put("heart",head+Vector2(14+14*sin(5*z+j),-26-38*z),.23*sin(t+j),Vector2.ONE*(.25+.17*z),Color(1,1,1,sin(z*PI)))
	frame=Transform2D.IDENTITY
	return ground*head

func flare(p,amount):
	var t=scene_time
	glow(p,206,280,"ff51e49d")
	draw_set_transform(Vector2.ZERO)
	for layer in 5:
		var poly=PackedVector2Array()
		for j in 28:
			var a=j*TAU/28.+.08*sin(t*12.)
			var length=(1. if j%2 else .66)+.08*sin(11*j+19*t)
			poly.append(p+Vector2(cos(a)*162,sin(a)*253)*length*(1.-layer*.086)*amount)
		draw_colored_polygon(poly,Color(["ffd5f5ad","ff8adba9","dc168cca","ff73d9","ffeafa"][layer]))
	for j in 5:
		var path=PackedVector2Array()
		for k in 7:
			var a=j*TAU/5.+.43
			path.append(p+Vector2(65+18*k,17*sin(k*2.+floor(t*16)+j)).rotated(a)*amount)
		draw_polyline(path,Color("ac58e595"),8,true)
		draw_polyline(path,Color.WHITE,2.6,true)

func ray(a,b):
	draw_set_transform(Vector2.ZERO)
	var pulse=sin(contact*19.)
	for j in 5:
		draw_line(a,b,Color(["ff74be29","ff6dbc57","d81d98","ff72dc","fff2ff"][j]),[32,22,14,10,4][j]+pulse*2,true)
	glow(b,83,83,"ff60efff")
	put("star",b,contact*3,Vector2.ONE*(2.7+.4*pulse))
	for j in 9:
		var u=fmod(j*.111+contact*.92,1.)
		put("star",a.lerp(b,u)+Vector2(0,17*sin(j*7+contact*16)),u,Vector2.ONE*sin(PI*u)*.62)

func _draw():
	draw_set_transform(Vector2.ZERO)
	for j in range(-1,ceili(width/720.)+1):
		draw_texture_rect(sprites.hall,Rect2(720*j-fposmod(camera*.56+109,720.),0,720,720),false)
	for j in 12:
		var u=fposmod(j*174-camera,width+255)-100
		draw_line(Vector2(u,460),Vector2(u-96,720),Color("9e997c1c"),2,true)
	var player=Vector2(x-camera,608)
	var following=not followers.is_empty()
	var n=followers[0] if following else people[0]
	var npc=Vector2(n.x-camera+follower_offset,568)
	if following: npc.x=clampf(npc.x,55,width-55)
	var impact=smoothstep(.085,.17,contact)*(1.-smoothstep(.48,.77,contact))
	var love=smoothstep(.02,.44,join_time)
	var t=scene_time
	var look=face if following else (1 if player.x>npc.x else -1)
	glow(npc,99,25,"664a6599")
	glow(player,103,22,"80516b99")
	if contact>0:
		glow(player,138,32,"ff6cd5da")
		if impact>.01: flare(npc-Vector2(0,212),impact)
	var guy=figure(npc,look,true,impact,love,walk if following else (.33 if contact==0 else 0.),stride-.9 if following else t*4.)
	var hop=sin(PI*dodge/cfg.dodge_duration)*93.
	var hero=figure(player-Vector2(0,hop),face,false,0.,0.,walk,stride)
	if contact>0:
		var a=hero+Vector2(face*31,5)
		var b=guy+Vector2(0,52)
		glow(a,35,35,"ff75d9ed")
		if contact>.08: ray(a,a.lerp(b,smoothstep(.08,.16,contact)))
		var p=Vector2(clampf(npc.x,40,width-40),85)
		glow(p,79,65,"fff8ffef")
		draw_set_transform(Vector2.ZERO)
		heart(p,33,Color("ba308d"))
		heart(p,29,Color("ffe2f6"))
		heart(p,28*sqrt(progress),Color("ff51af"))
		label(str(roundi(progress*100))+"%",p.x,p.y,16,Color("65164b"))
	if success_left>0:
		var u=1.-success_left/.54
		for j in 9:
			var v=Vector2.from_angle(j*TAU/9.-PI*.5)
			put("heart",guy+v*(39+104*u)-Vector2(0,32*u),v.x*.4,Vector2.ONE*sin(PI*u)*.64)
	if following or contact>0:
		for j in 13:
			var u=fmod(t*1.25+j*.167,1.)
			var center=npc if j%2 else player
			put("star",center+Vector2(sin(j*65+t)*70,-19-u*223),u*.7,Vector2.ONE*(.8*sin(u*PI)),Color("fff098") if j%2 else Color.WHITE)
	for d in drops:
		var pos=drop_position(d)
		glow(pos,43,43,"fff197")
		put("heart",pos,0,Vector2.ONE*1.25)
	draw_set_transform(Vector2.ZERO)
	panel(143,36,250,46,Color("fff7e8ed"),19)
	label("AFTER CLASS    •    %04d"%score,143,36,17,Color("72475d"))
	var tip="A / D   Di chuyển       •       Giữ chuột lên bạn nam       •       R   Chơi lại"
	if contact>0: tip="Giữ để lấp đầy trái tim"
	elif following: tip="Đã kết nối!     A / D   Di chuyển     •     R   Chơi lại"
	elif abs(n.x-x)>cfg.interaction_range: tip="Di chuyển lại gần bạn nam"
	if resting or ended: tip="R   Chơi lại" if ended else "Esc   Tiếp tục"
	panel(width*.5,679,650,48,Color("fff8eced"),22)
	label(tip,width*.5,679,18,Color("704659"))
