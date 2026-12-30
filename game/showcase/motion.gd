extends "res://showcase/hero.gd"

# Ground frame: anchor a point on the sole while the ankle rolls around it.
const HEEL = Vector2(-14,50.5)
const TOE = Vector2(61,50.5)
const REST = [Vector3(-33,-50.5,0),Vector3(44,-59.44,.158)]
var offsets = [0.0,0.0]
var locks = [false,false]
var gesture = 0.0
var release = 0.0
var turn = 0.0
var wind = 0.0
var wind_speed = 0.0
var swing_skirt = 0.0
var previous_state = 0
var lift = [0.0,0.0]

func _ready():
	super()
	material.shader = preload("res://showcase/silk.gdshader")
	art.relaxed = preload("res://showcase/parts/relaxed.png")

func reset():
	super()
	previous_state = state
	offsets.fill(0.0)
	locks.fill(false)
	lift.fill(0.0)
	gesture = 0
	release = 0
	turn = 0
	wind = mix_pose.z+.32*mix_pose.y
	wind_speed = 0
	swing_skirt = 0

func pivot(a):
	return HEEL if a<0 else TOE

func pin(v):
	return v.x+(pivot(v.z).rotated(v.z)-pivot(v.z)).x

func duty():
	return .335 if mix_pose.z>.035 else .61

func roll(x,a):
	var r = pivot(a)
	var q = r.rotated(a)
	return Vector3(x+r.x-q.x,-q.y,a)

# Tangents are in source units per cycle. Swing keys control heel lift and knee drive.
func spline(a,b,va,vb,t,span):
	return a.lerp(b,t*t*(3-2*t))+span*t*(1-t)*((1-t)*va-t*vb)

func step_pose(p,r):
	var d = lerpf(.61,.335,r)
	var travel = lerpf(300,620,r)
	var reach = travel*d*.5
	var heel = lerpf(-.187,-.065,r)
	var push = lerpf(.46,.72,r)
	var land = roll(reach,heel)
	var leave = roll(-reach,push)
	if p<d:
		var f = p/d
		var a = heel*(1-smoothstep(0,.17,f))+push*smoothstep(.685,1,f)
		return roll(reach-travel*p,a)
	var u = (p-d)/(1-d)
	var v = Vector3(-travel,0,0)
	var back = Vector3(-78,-94,.69).lerp(Vector3(-160,-177,1.11),r)
	var pass_by = Vector3(2,-91,.34).lerp(Vector3(-32,-195,.88),r)
	var drive = Vector3(89,-70,-.13).lerp(Vector3(119,-117,.15),r)
	var a1 = Vector3(0,-85,0).lerp(Vector3(0,-420,0),r)
	var a2 = Vector3(887,48,-4).lerp(Vector3(1060,280,-3.3),r)
	var a3 = Vector3(550,170,-3).lerp(Vector3(536,663,-3),r)
	if u<.21: return spline(leave,back,v,a1,u/.21,.21*(1-d))
	if u<.53: return spline(back,pass_by,a1,a2,(u-.21)/.32,.32*(1-d))
	if u<.83: return spline(pass_by,drive,a2,a3,(u-.53)/.30,.30*(1-d))
	return spline(drive,land,a3,v,(u-.83)/.17,.17*(1-d))

func raw_foot(i):
	var p = fposmod(phase+.5*i,1)
	var a = REST[i]*(mix_pose.x+mix_pose.w)+step_pose(p,0.0)*mix_pose.y+step_pose(p,1.0)*mix_pose.z
	# During recovery, take the unloaded shoe off the floor before replanting it.
	a.y -= lift[i]
	a.y = minf(a.y,roll(0,a.z).y)
	return a

func foot(i):
	var v = raw_foot(i)
	v.x += offsets[i]
	return v

func advance(dt):
	if state!=previous_state:
		if state in [1,2] and mix_pose.y+mix_pose.z<.02:
			phase = .39 if state==1 else .23
		if state==3: interaction = 0
		previous_state = state
	# Short substeps keep contacts reproducible under slow motion and dropped frames.
	var count = maxi(1,ceili(dt*120))
	for n in count: tick(dt/count)
	queue_redraw()

func tick(dt):
	clock += dt
	interaction += dt
	if turn>0:
		var before = turn
		turn = maxf(0,turn-dt)
		if before>.13 and turn<=.13:
			var previous = [foot(1),foot(0)]
			direction *= -1
			phase = fposmod(phase+.5,1)
			for i in 2:
				offsets[i] = -previous[i].x-raw_foot(i).x
			locks.fill(false)
	var old = [pin(foot(0)),pin(foot(1))]
	var aim = target()
	if turn>0: aim = aim.lerp(Vector4(1,0,0,0),sin(PI*turn/.26))
	mix_pose = mix_pose.lerp(aim,1-exp(-dt*(16 if turn>0 else 12)))
	var amount = mix_pose.y+mix_pose.z
	var step = dt*(.92+.64*mix_pose.z)*minf(amount*4,1)
	phase = fposmod(phase+step,1)
	var dx = step*(300*mix_pose.y+620*mix_pose.z)
	distance_run += direction*dx
	for i in 2:
		var p = fposmod(phase+.5*i,1)
		var planted = p<duty() and amount>.22 and turn<=0
		if planted and locks[i]:
			offsets[i] = old[i]-dx-pin(raw_foot(i))
		else:
			offsets[i] *= exp(-dt*12)
		var gather = minf(20,absf(offsets[i])*.55) if not planted and amount<.45 else 0.0
		lift[i] = lerpf(lift[i],gather,1-exp(-dt*26))
		locks[i] = planted
	var airflow = mix_pose.z+.32*mix_pose.y
	wind_speed += ((airflow-wind)*127-14*wind_speed)*dt
	wind += wind_speed*dt
	swing_skirt = lerpf(swing_skirt,airflow*sin(phase*TAU-.42),1-exp(-dt*13))
	if state==3:
		gesture = maxf(gesture,smoothstep(.065,.375,interaction))
		release = maxf(release,smoothstep(.41,.695,interaction))
	else:
		gesture *= exp(-dt*10)
		release *= exp(-dt*5)

func draw_leg(i,hip):
	var tag = "near_" if i==0 else "far_"
	var v = foot(i)
	var joint = Vector2(v.x,v.y)
	var dir = joint-hip
	var span = dir.length()
	var line = dir/span
	var along = (167.0*167-172.0*172+span*span)/(2*span)
	var knee = hip+line*along+Vector2(line.y,-line.x)*sqrt(maxf(0,167*167-along*along))
	var tint = Color.WHITE if i==0 else Color(.855,.806,.88)
	link_part(tag+"thigh","thigh",hip,knee,Vector2(155,92),Vector2(156,576),.281,tint)
	link_part(tag+"calf","calf",knee,joint,Vector2(156,76),Vector2(117,810),.277,tint)
	piece(tag+"shoe","shoe",joint,Vector2(117,60),v.z,.248,.248,tint)
	bones.append([joint,joint+TOE.rotated(v.z)])

func draw_arm(near,root_pos,lean):
	var side = 1 if near else -1
	var tag = "near_" if near else "far_"
	var shade = Color.WHITE if near else Color(.85,.79,.855)
	var w = mix_pose.y
	var r = mix_pose.z
	var rest = 1-w-r
	var swing = -side*cos(TAU*phase-.24)
	var delay = -side*cos(TAU*phase-.59)
	var upper = rest*((-.235 if near else .19)+.033*sin(clock*1.86+side)) + w*(-.15+.47*swing)+r*(-.19+.98*swing)
	var lower = rest*((.25 if near else .55)+.048*sin(clock*1.86+side-.58))+w*(.29+.55*delay)+r*(1.27+.96*delay+.09*sin(2*TAU*phase))
	var palm = lower-.105+.078*side*sin(TAU*phase-.7)*(r+w)
	if near:
		upper = lerpf(upper,.66+.58*release+.028*sin(4*clock),gesture)
		lower = lerpf(lower,2.95-.84*release+.035*sin(4*clock-.46),gesture)
		palm = lerpf(palm,2.76-1.38*release+.07*sin(4*clock-.84),gesture)
	else:
		upper -= .83*gesture
		lower -= .33*gesture
		palm -= .31*gesture
	var elbow = root_pos+Vector2.DOWN.rotated(-upper+lean*.21)*99
	var wrist = elbow+Vector2.DOWN.rotated(-lower)*98
	link_part(tag+"sleeve","sleeve",root_pos,elbow,Vector2(146,144),Vector2(131,601),.211,shade)
	var key = "fist" if r>.56 else ("hand" if gesture>.25 and near else "relaxed")
	var grip = {"hand":159,"relaxed":135,"fist":120}[key]
	piece(tag+"hand",key,wrist,Vector2(grip,45),-palm,.171*side,.168,shade)
	link_part(tag+"cuff","cuff",elbow,wrist,Vector2(131,81),Vector2(159,635),.207,shade)
	bones.append([wrist,wrist+Vector2.DOWN.rotated(-palm)*46])

func _draw():
	bones.clear()
	var w = mix_pose.y
	var r = mix_pose.z
	var idle = 1-w-r
	var q = phase*TAU
	var step = 2*q
	var inhale = sin(clock*1.89)+.21*sin(clock*3.78-.75)
	var shift = smoothstep(-.84,.86,sin(.72*clock-1.2))
	var anticipation = mix_pose.w*sin(PI*clampf(interaction/.22,0,1))*(1-release)
	var hips = Vector2((-13+12*shift)*idle+w*6*sin(q-.7)+r*5*sin(step-1.4)+gesture*9-anticipation*6,
		(-385+2*shift)*idle+w*(-377+8*cos(step-1.21)+1.6*sin(2*step))+r*(-367+22*cos(step-1.64))+anticipation*7+9*sin(PI*turn/.26))
	var roll_hip = (.055-.055*shift)*idle+.058*w*sin(q+.4)+r*.048*sin(q)
	var spread = Vector2(14+6*cos(q)*(w+r),roll_hip*63)
	# Lower the pelvis before solving IK, so neither knee hyperextends.
	for i in 2:
		var f = foot(i)
		var off = spread*(2*i-1)
		var x = f.x-hips.x-off.x
		var limit = f.y-sqrt(maxf(0,338.7*338.7-x*x))-off.y
		hips.y += .5*(limit-hips.y+sqrt(pow(limit-hips.y,2)+4))
	var lean = -.035*idle+.01*inhale+.045*w+.255*r+.036*r*cos(step-2.03)-.115*anticipation+.134*gesture
	var twist = (w*.062+r*.088)*cos(q-.29)-.042*idle
	var waist = hips+Vector2(-2*roll_hip,-55)
	var neck = waist+Vector2(-6+twist*27,-137-2.45*inhale-2*r*sin(step-.6)).rotated(lean)
	var tilt = -.095*idle+.031*inhale+.105*r-.154*gesture+.075*anticipation+.021*sin(step-2)*(w+r)
	var tie = neck+Vector2(-32,-99).rotated(tilt)
	var drag = -.405+.84*wind+.051*wind_speed+.022*inhale+.115*gesture+.091*r*sin(step-2.31)
	fabric("tail",tie,Vector2(350,66),drag,.49,.49,22*w+58*r+17*gesture)
	draw_arm(false,waist+Vector2(37-twist*85,-98+roll_hip*58).rotated(lean),lean)
	draw_leg(1,hips+spread)
	draw_leg(0,hips-spread)
	fabric("skirt",waist,Vector2(428,55),roll_hip+.088*r+.09*swing_skirt,.253+.039*r,.257,48*w+105*r+18*gesture)
	piece("jacket","jacket",waist,Vector2(323,570),lean,.268+twist*.066,.263+.0038*inhale)
	var blink_time = fposmod(clock,14.8)
	var closed = absf(turn-.13)<.039
	for stamp in [1.61,4.75,5.04,8.83,11.12,13.92]:
		if blink_time>=stamp and blink_time<stamp+.104: closed = true
	var look = .18+.42*smoothstep(.35,.92,sin(clock*1.28+.6))+.3*(w+r)
	var face = "blink" if closed else "open"
	if gesture>.87 and interaction<1.14 and state==3: face = "wink"
	material.set_shader_parameter("gaze",0.0 if face=="blink" else lerpf(look,1,gesture))
	piece("face",expr if expr else face,neck,Vector2(290,526),tilt,.248,.248)
	draw_arm(true,waist+Vector2(-45+twist*86,-99-roll_hip*58).rotated(lean),lean)
	bones.append([hips,waist])
	bones.append([waist,neck])
	bones.append([neck,tie])
	bones.append([tie,tie+Vector2(-146,93).rotated(drag)])
	draw_set_transform(Vector2.ZERO)
	if release>.01 and only=="":
		var f = fposmod(maxf(0,interaction-.475),1.34)/1.34
		var points = PackedVector2Array()
		for j in 48:
			var a = j*TAU/48
			points.append(Vector2(122+124*f,-604-96*f)+Vector2(16*pow(sin(a),3),-13*cos(a)+5*cos(2*a)+2*cos(3*a)+cos(4*a))*(.56+f))
		draw_colored_polygon(points,Color(1,.19,.42,sin(f*PI)*gesture))
	if rig:
		for pair in bones:
			draw_line(pair[0],pair[1],Color("#139fae"),2.5,true)
			for pos in pair:
				draw_circle(pos,4,Color("#102540"))
				draw_circle(pos,2.5,Color("#fff09c"))
