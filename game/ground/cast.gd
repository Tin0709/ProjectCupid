extends RefCounted

# Artwork faces left. Each entry registers the load-bearing leg, eye and hem.
const ANKLE=[.50,.52,.51,.53,.55,.53,.53,.54,.51,.50,.55,.48,.48,.43,.49,.42,.47,.38]
const EYE=[.37,.31,.30,.31,.31,.32,.37,.28,.32,.26,.29,.27,.24,.25,.23,.21,.26,.17]
const HEIGHT=[276,280,280,280,276,276,288,288,288,288,290,290,266,275,275,270,272,305]
# Per-costume uniform scale around the ground anchor, including eye and shoes.
const MALE_SCALE=[.94,.965,.945,.95,.94,.955,.96,.97,.955,.965,.95,.96]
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

func draw(node,id,key,p,dir,t,world_x,state="idle",age=0.):
	var tex=art[id]
	var size=tex.get_size()
	var h=float(HEIGHT[id])
	var factor=MALE_SCALE[id] if id<MALE_SCALE.size() else 1.
	var s=h/size.y
	var a=size.x*ANKLE[id]
	var hem=.66 if id>=12 else .62
	if id==17: hem=.763
	var cut=roundf(size.y*hem)
	var leg=(size.y-cut)*s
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
	shadow(node,p,57*factor)
	var base=Transform2D(0.,Vector2(-dir,1)*factor,0.,p)
	if love and age<.46:
		base=base*Transform2D(-tilt,Vector2(0,-leg-bob))*Transform2D(0.,Vector2(0,leg+bob))
		tilt=0.
	var pivot=base*Transform2D(0.,Vector2(0,-leg-bob))
	# Stance travels backwards at ground speed. Flex the knee on recovery.
	for side in ([0] if id==17 else [1,0]):
		var u=fposmod(q/TAU+.5*side,1.)
		var swing=clampf((u-.54)/.46,0,1)
		var dx=(u-.27-smoothstep(0.,1.,swing))*85 if walk else (-4. if side else 3.)
		if walk and not love: dx/=factor
		if id==17:
			dx=sin(q)*12 if walk else 0.
		var rise=sin(PI*swing)*9 if walk and id!=17 else 0.
		if jump or love:
			dx=24. if side else -19.
			rise=34. if side else 8.
		if jump:
			rise=58.+9.*sin(t*24) if side else 12.
			dx=-21. if side else 9.
		var ankle=Vector2(dx,leg+bob-rise-(bob if jump or love else 0.))
		var knee=ankle*.5-Vector2(1.5+rise*.9,0)
		if jump and side: knee=Vector2(-53,10)
		var shade=Color("d2c7d4") if side else tint
		if jump: shade=tint
		var mid=roundf((size.y+cut)*.5)
		for part in 2:
			var v=knee if part==0 else ankle-knee
			var overlap=10 if id<12 else 4
			var region=Rect2(0,cut-overlap,size.x,mid-cut+overlap+1) if part==0 else Rect2(0,mid-2,size.x,size.y-mid+2)
			var sk=Vector2(s*(.78 if id<12 else .94),v.length()/(leg*.5)*s)
			node.draw_set_transform_matrix(pivot*Transform2D(Vector2.DOWN.angle_to(v),sk,0.,Vector2.ZERO if part==0 else knee))
			node.draw_texture_rect_region(tex,Rect2(Vector2(-a,-overlap if part==0 else -2),region.size),region,shade)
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
	var body=pivot*Transform2D(-tilt,Vector2(s,s),0.,Vector2.ZERO)
	node.draw_set_transform_matrix(body)
	if jump:
		var chin=roundf(.37*size.y)
		node.draw_texture_rect_region(tex,Rect2(-a,-cut,size.x,chin),Rect2(0,0,size.x,chin),tint)
		node.draw_set_transform_matrix(pivot)
		node.draw_colored_polygon(PackedVector2Array([
			Vector2(-12,-89),Vector2(11,-89),Vector2(23,-71),
			Vector2(16,-34),Vector2(21,2),Vector2(-19,2),
			Vector2(-15,-33),Vector2(-23,-70)]),tint)
		node.draw_circle(Vector2(0,-69),21,tint)
	else:
		node.draw_texture_rect_region(tex,Rect2(-a,-cut,size.x,cut),Rect2(0,0,size.x,cut),tint)
	node.draw_set_transform(Vector2.ZERO)
	var eye=body*Vector2(size.x*EYE[id]-a,size.y*(.19 if id==17 else .227)-cut)
	if love and age>.32:
		node.heart(eye,12,node.ROSE)
		node.heart(p+Vector2(6*sin(t*5),-(h+bob)*factor-17),10,node.ROSE)
	if id in [6,10,11] and not jump:
		for j in (5 if id>=10 else 2):
			var pos=p+Vector2((1 if j%2==0 else -1)*(67 if j<2 else 43),-h+23+j*38-bob)*factor
			var radius=7+3*sin(t*5+j)
			for axis in [Vector2.UP,Vector2.RIGHT]:
				node.draw_line(pos-axis*radius,pos+axis*radius,Color("ffbd37"),3,true)
			node.draw_circle(pos,radius*.36,Color("fff6ad"))
	return eye
