extends Node2D

# Local units are illustration pixels, with the floor at y = 0.
const PARTS = ["tail","jacket","skirt","open","blink","wink","sleeve","cuff","hand","fist","thigh","calf","shoe"]
const FAR = Color(.81,.75,.82)
var art = {}
var interaction = 0.0
var clock = 0.0
var phase = 0.0
var distance_run = 0.0
var state = 0
var mix_pose = Vector4(1,0,0,0)
var rig = false
var only = ""
var bones = []
var expr = ""
var direction = 1.0

func _ready():
	material = ShaderMaterial.new()
	material.shader = preload("res://showcase/gaze.gdshader")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for key in PARTS:
		art[key] = load("res://showcase/parts/"+key+".png")

func target():
	var v = Vector4.ZERO
	v[state] = 1
	return v

func reset():
	phase = 0
	clock = 0
	interaction = 0
	distance_run = 0
	mix_pose = target()
	queue_redraw()

func advance(dt):
	clock += dt
	interaction += dt
	mix_pose = mix_pose.lerp(target(),1-exp(-10*dt))
	var walk = mix_pose.y
	var run = mix_pose.z
	var freq = .87 + .59*run
	phase = fposmod(phase+freq*dt,1)
	distance_run += direction*dt*freq*(walk*144/.6+run*184/.36)
	queue_redraw()

func piece(label,key,at,pivot,angle,sx,sy,tint=Color.WHITE):
	if only != "" and only != label:
		return
	draw_set_transform(at,angle,Vector2(sx,sy))
	draw_texture(art[key],-pivot,tint)

func link_part(label,key,a,b,start,end,width,tint):
	var src = end-start
	var dest = b-a
	var scale_y = dest.length()/src.length()
	var correction = Vector2(src.x*width,src.y*scale_y)
	piece(label,key,a,start,dest.angle()-correction.angle(),width,dest.length()/abs(src.y)*abs(sin(correction.angle())),tint)
	bones.append([a,b])

# Continuous textured ribbons, rooted at the tie or waistband.
func fabric(key,at,pivot,angle,sx,sy,strength):
	if only != "" and only != key:
		return
	draw_set_transform(at,angle,Vector2(sx,sy))
	var size = art[key].get_size()
	var prev = []
	for i in 25:
		var f = i/24.0
		var a = Vector2(size.x*f,0)
		var b = a+Vector2(0,size.y)
		var offset = Vector2.ZERO
		if key == "tail":
			var lag = 1-f
			offset.y = lag*(strength*sin(TAU*phase*2-3*lag)+9*sin(clock*2-3*lag))
			offset.x = -lag*strength*.55
		else:
			a = Vector2(0,size.y*f)
			b = a+Vector2(size.x,0)
			offset.x = f*f*(strength*(.4*sin(TAU*phase-2*f)-.65)+10*sin(clock*2-f))
			offset.y = f*f*strength*.19*cos(TAU*phase*2-f)
		var row = [a-pivot+offset,b-pivot+offset,a/size,b/size]
		if i:
			draw_primitive(PackedVector2Array([prev[0],prev[1],row[1],row[0]]),PackedColorArray([Color.WHITE]),PackedVector2Array([prev[2],prev[3],row[3],row[2]]),art[key])
		prev = row

# Hermite return stroke matches the velocity of the planted sole at both ends.
func stride(p,running):
	var duty = .36 if running else .6
	var reach = 92.0 if running else 72.0
	if p <= duty:
		return Vector3(reach*(1-2*p/duty),0,0)
	var u = (p-duty)/(1-duty)
	var arc = sin(PI*u)
	var x = reach*(2*smoothstep(0,1,u)-1)-2*reach/duty*(1-duty)*u*(u-1)*(2*u-1)
	var lift = (112 if running else 34)*arc*arc*(1+.55*cos(PI*u))
	return Vector3(x,-lift,arc*arc*((1.32 if running else .48)*cos(PI*u)+(.51 if running else .14)))

func leg(near,hip):
	var side = 1 if near else -1
	var tag = "near_" if near else "far_"
	var p = fposmod(phase+(0 if near else .5),1)
	var k = Vector3(-side*35,0,0)*(mix_pose.x+mix_pose.w)+stride(p,false)*mix_pose.y+stride(p,true)*mix_pose.z
	var toe_clearance = 63*sin(k.z)+50*(cos(k.z)-1)
	var ankle = Vector2(k.x,minf(k.y,-toe_clearance)-50.5)
	var axis = ankle-hip
	var knee = hip+axis*.494+Vector2(axis.y,-axis.x).normalized()*sqrt(max(0,167*167-axis.length_squared()*.244))
	var shade = Color.WHITE if near else FAR
	link_part(tag+"thigh","thigh",hip,knee,Vector2(155,92),Vector2(156,576),.28,shade)
	link_part(tag+"calf","calf",knee,ankle,Vector2(156,76),Vector2(117,810),.28,shade)
	piece(tag+"shoe","shoe",ankle,Vector2(117,60),k.z,.248,.248,shade)
	bones.append([ankle,ankle+Vector2(61,42).rotated(k.z)])

func arm(near,shoulder,gesture,release,lean):
	var side = 1 if near else -1
	var tag = "near_" if near else "far_"
	var shade = Color.WHITE if near else FAR
	var swing = -side*cos(TAU*phase-.32)
	var upper = -.21+side*.045*sin(clock*1.8)+(.52*swing-.12)*mix_pose.y+(.85*swing-.25)*mix_pose.z
	var lower = upper+.38+.16*mix_pose.y+mix_pose.z*(1.29+.12*swing)
	var palm = lower-.13
	if near:
		upper = lerp(upper,.65+.68*release,gesture)
		lower = lerp(lower,2.93-.93*release,gesture)
		palm = lerp(palm,2.75-1.39*release,gesture)
	else:
		upper += .39*mix_pose.x - gesture*.61
		lower += .36*mix_pose.x - gesture*.26
		palm = lower-.13
	var elbow = shoulder+Vector2.DOWN.rotated(-upper+lean*.3)*98
	var wrist = elbow+Vector2.DOWN.rotated(-lower)*99
	link_part(tag+"sleeve","sleeve",shoulder,elbow,Vector2(146,144),Vector2(131,601),.211,shade)
	var fist = mix_pose.z>.52
	piece(tag+"hand","fist" if fist else "hand",wrist,Vector2(120 if fist else 159,45),-palm,.185*side,.185,shade)
	link_part(tag+"cuff","cuff",elbow,wrist,Vector2(131,81),Vector2(159,635),.208,shade)
	bones.append([wrist,wrist+Vector2.DOWN.rotated(-palm)*46])

func _draw():
	bones.clear()
	var walk = mix_pose.y
	var run = mix_pose.z
	var t = fposmod(interaction,3.2)
	var flirt = mix_pose.w
	var gaze = flirt*smoothstep(.13,.46,t)*(1-smoothstep(1.87,2.38,t))
	material.set_shader_parameter("gaze",gaze)
	var prep = flirt*sin(PI*clamp(t/.56,0,1))
	var gesture = flirt*smoothstep(.26,.98,t)*(1-smoothstep(1.93,2.76,t))
	var release = smoothstep(1.04,1.54,t)
	var bounce = cos(phase*TAU*2-.76)
	var breath = sin(clock*2.25)
	var hip = Vector2(5*sin(clock*1.41)*(1-walk-run)+3*walk*sin(TAU*phase)+gesture*7-prep*7,-386+walk*(7-5*bounce)+run*(20-14*cos(phase*TAU*2-.72))+prep*7)
	var lean = .014*breath+.055*walk+.25*run-.13*prep+.135*gesture
	var waist = hip+Vector2(0,-56)
	var neck = waist+Vector2(-6,-137-2*breath).rotated(lean)
	var tilt = .035*breath+.09*run-.13*gesture+.08*prep+.025*bounce*(walk+run)
	var tie = neck+Vector2(-31,-98).rotated(tilt)
	fabric("tail",tie,Vector2(350,66),.07+.31*run+.09*walk+.11*gesture,.49,.49,17*walk+65*run+gesture*22)
	arm(false,waist+Vector2(39,-97).rotated(lean),gesture,release,lean)
	leg(false,hip+Vector2(13,0))
	leg(true,hip-Vector2(13,0))
	fabric("skirt",waist,Vector2(428,55),.025+.08*run+.035*sin(TAU*phase)*walk,.248+.034*run,.257,42*walk+95*run+26*gesture)
	piece("jacket","jacket",waist,Vector2(323,570),lean,.268,.263+.003*breath)
	var front = waist+Vector2(-48,-99).rotated(lean)
	var face = "blink" if fposmod(clock+.84,3.13)<.125 or fposmod(clock+2.73,7.4)<.1 else "open"
	if flirt>.52 and t>.82 and t<1.62:
		face = "wink"
	if face == "blink": material.set_shader_parameter("gaze",0.0)
	piece("face",expr if expr else face,neck,Vector2(290,526),tilt,.238,.238)
	arm(true,front,gesture,release,lean)
	bones.append([hip,waist])
	bones.append([waist,neck])
	bones.append([neck,tie])
	bones.append([tie,tie+Vector2(-146,93).rotated(.31*run)])
	draw_set_transform(Vector2.ZERO)
	if gesture>0 and release>0 and only=="":
		var f = clampf((t-1.06)/1.14,0,1)
		var points = PackedVector2Array()
		for j in 48:
			var a = j*TAU/48
			points.append(Vector2(99+130*f,-612-81*f)+Vector2(16*pow(sin(a),3),-13*cos(a)+5*cos(2*a)+2*cos(3*a)+cos(4*a))*(.4+f))
		draw_colored_polygon(points,Color(1,.19,.42,sin(f*PI)))
	if rig:
		for pair in bones:
			draw_line(pair[0],pair[1],Color("#13cbd5"),2.7,true)
			for pos in pair:
				draw_circle(pos,5,Color("#102540"))
				draw_circle(pos,3,Color("#fff09c"))
