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
var steps={}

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

func draw(node,id,key,p,dir,t,world_x,state="idle",age=0.,depth=1.):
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
	var history=steps.get(key,Vector3(world_x,0,t))
	var delta=world_x-history.x
	var dist=history.y+(absf(delta) if absf(delta)<32 else 0.)
	steps[key]=Vector3(world_x,dist,t)
	var walk=absf(delta)>.01 and state in ["idle","follow"]
	var q=TAU*dist/(85 if id!=17 else 98)
	var jump=state=="shock"
	var love=state=="follow"
	var bob=absf(sin(q))*4. if walk else 1.+sin(t*3+id)
	if love: bob+=9.*absf(sin(t*6+id))
	if jump: bob=26.+absf(sin(t*17))*16.
	var tilt=0.
	if state=="battle": tilt=.13
	if love: tilt=.18
	if jump: tilt=-.13+.05*sin(47*t)
	if love and age<.46:
		tilt+=1.32*sin(PI*age/.46)
		bob-=leg*.84*sin(PI*age/.46)
	var tint=Color("21192c") if jump else Color.WHITE
	shadow(node,p,47*depth)
	var base=Transform2D(0.,Vector2(-dir,1)*depth,0.,p)
	if love and age<.46:
		base=base*Transform2D(-tilt,Vector2(0,-leg-bob))*Transform2D(0.,Vector2(0,leg+bob))
		tilt=0.
	var pivot=base*Transform2D(0.,Vector2(0,-leg-bob))
	# Stance travels backwards at ground speed. Flex the knee on recovery.
	for side in ([0] if id==17 else [1,0]):
		var u=fposmod(q/TAU+.5*side,1.)
		var swing=clampf((u-.54)/.46,0,1)
		var dx=(u-.27-smoothstep(0.,1.,swing))*85 if walk else (-4. if side else 3.)
		if walk and not love: dx/=depth
		if id==17:
			dx=sin(q)*12 if walk else 0.
		var rise=sin(PI*swing)*9 if walk and id!=17 else 0.
		if jump or love:
			dx=24. if side else -19.
			rise=34. if side else 8.
		if jump:
			rise=58.+9.*sin(t*24) if side else 12.
			dx=-21. if side else 9.
		var sole=Vector2(dx,leg+bob-rise-(bob if jump or love else 0.))
		var shade=Color("d2c7d4") if side else tint
		if jump: shade=tint
		var sx=breadth*(.72 if id<12 else .93)
		# The teacher's staggered heels are a single pose.
		if id==17:
			node.draw_set_transform_matrix(pivot*Transform2D(0.,Vector2(breadth,sole.y/(size.y-cut)),0.,Vector2.ZERO))
			node.draw_texture_rect_region(tex,Rect2(-a,-2,size.x,size.y-cut+2),Rect2(0,cut-2,size.x,size.y-cut+2),shade)
			continue
		# Keep the shoe horizontal, rotating the shin about its ankle.
		var shoe=roundf(size.y*(.944 if id<12 else .958))
		var ankle=sole-Vector2(0,(size.y-shoe)*breadth)
		var knee=ankle*.5-Vector2(1.5+rise*.8,0)
		if jump and side: knee=Vector2(-53,10)
		var mid=roundf((shoe+cut)*.5)
		for part in 2:
			var v=knee if part==0 else ankle-knee
			var y0=cut if part==0 else mid
			var y1=mid if part==0 else shoe
			var overlap=6 if part==0 else 2
			var region=Rect2(0,y0-overlap,size.x,y1-y0+overlap+2)
			var sk=Vector2(sx,v.length()/(y1-y0))
			node.draw_set_transform_matrix(pivot*Transform2D(Vector2.DOWN.angle_to(v),sk,0.,Vector2.ZERO if part==0 else knee))
			if part==0 and id<12:
				node.draw_set_transform_matrix(pivot*Transform2D(Vector2.DOWN.angle_to(v),sk,0.,Vector2.ZERO)*Transform2D(0.,Vector2(0,-overlap)))
				strip(node,tex,a,y0-overlap,y1+2,1.38,1.,shade)
			else:
				node.draw_texture_rect_region(tex,Rect2(Vector2(-a,-overlap),region.size),region,shade)
		node.draw_set_transform_matrix(pivot*Transform2D(0.,Vector2(sx,breadth),0.,ankle))
		node.draw_texture_rect_region(tex,Rect2(-a,-2,size.x,size.y-shoe+2),Rect2(0,shoe-2,size.x,size.y-shoe+2),shade)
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
	var head=body*Transform2D(0.,Vector2.ONE*head_scale,0.,Vector2(0,-torso))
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
		node.draw_set_transform_matrix(shirt)
		node.draw_texture_rect_region(tex,Rect2(-a,join-cut,size.x,cut-join),Rect2(0,join,size.x,cut-join),tint)
	node.draw_set_transform_matrix(head)
	node.draw_texture_rect_region(tex,Rect2(-a,-neck,size.x,neck+1),Rect2(0,0,size.x,neck+1),tint)
	node.draw_set_transform(Vector2.ZERO)
	var eye=head*Vector2(size.x*EYE[id]-a,size.y*(.19 if id==17 else .227)-neck)
	if love and age>.32:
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
