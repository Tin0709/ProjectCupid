extends RefCounted
# Source registration at 360 px high: shoulder, elbow, wrist, hand.
# Rows describe y, sleeve edges and the jacket silhouette behind the sleeve.
const JOINTS=[
 [69,140,94,180,75,201,69,210],[71,143,96,183,78,204,71,213],
 [69,143,94,183,76,204,69,213],[73,141,98,181,80,202,73,211],
 [90,137,106,177,116,206,116,217],[81,136,96,176,107,205,107,215],
 [80,135,86,177,88,216,88,226],[71,134,78,176,80,214,80,224],
 [74,126,79,164,81,203,81,214],[67,124,72,163,74,200,74,210],
 [68,126,73,164,76,206,76,216],[66,120,70,161,73,201,73,209],
 [54,126,40,162,30,196,26,207],[54,130,80,153,63,174,56,180],
 [47,126,58,153,65,180,67,188],[51,122,55,163,57,201,57,212],
 [56,119,63,157,68,199,69,210],[50,123,56,161,51,204,48,212]]
const MASK=[
 [[130,63,80,73],[147,61,98,78],[177,79,114,81],[191,75,110,80],[200,65,100,79],[205,58,95,80],[221,57,85,83]],
 [[122,82,98,91],[148,79,111,99],[182,94,130,110],[204,109,130,111],[211,111,129,107],[229,106,129,106]],
 [[121,77,90,82],[137,70,99,90],[204,74,108,95],[216,76,106,93],[221,76,105,89],[238,78,102,89]],
 [[114,68,81,74],[131,63,89,79],[199,68,100,88],[206,69,96,84],[224,71,95,83]],
 [[111,63,75,69],[130,57,85,74],[197,62,93,81],[207,63,90,78],[227,66,90,78]],
 [[114,48,63,0],[128,43,66,0],[188,20,40,0],[201,16,39,0],[219,16,33,0]],
 [[120,49,60,56],[135,47,76,62],[152,69,96,62],[165,59,93,60],[175,47,81,61],[190,46,70,66]],
 [[116,43,55,48],[128,38,58,52],[153,47,71,61],[184,59,76,65],[195,62,73,66]],
 [[111,46,59,52],[126,41,62,55],[199,47,67,63],[208,47,68,64],[225,49,69,66]],
 [[110,50,63,54],[126,46,66,59],[193,58,80,70],[205,59,79,70],[221,60,80,74]],
 [[111,44,56,49],[124,38,60,53],[158,47,68,57],[173,46,68,57],[174,16,77,63],[220,16,77,67],[222,35,65,68]]]
const GROUP=[0,0,0,0,1,1,2,2,3,3,4,3,5,6,7,8,9,10]
const SHIFT=[0,2,0,4,0,-9,0,-8,0,-7,0,-8,0,0,0,0,0,0]
var sleeve
var shirt_sleeve
var hand
var shoulder:Vector2
var elbow:Vector2
var wrist:Vector2

var k:float
var origin:Vector2
var id:int

func prepare(source,index):
	id=index
	var img=source.get_image()
	k=img.get_height()/360.
	var j=JOINTS[id]
	shoulder=Vector2(j[0],j[1])
	elbow=Vector2(j[2],j[3])
	wrist=Vector2(j[4],j[5])

	var rows=MASK[GROUP[id]]
	var offset=Vector2i(0,0)
	offset.y=[0,3,3,1,0,-1,0,-2,0,-3,0,-5,0,0,0,0,0,0][id]
	offset.x=SHIFT[id]
	var y0=roundi((rows[0][0]+offset.y)*k)
	var y1=roundi((rows[-1][0]+offset.y)*k)
	var piece=Image.create_empty(img.get_width(),y1-y0,false,img.get_format())
	origin=Vector2(0,y0/k)
	var i=1
	for y in range(y0,y1):
		var v=y/k-offset.y
		while i<rows.size()-1 and v>rows[i][0]: i+=1
		var a=rows[i-1]
		var b=rows[i]
		var t=clampf(inverse_lerp(a[0],b[0],v),0.,1.)
		var left=roundi((lerpf(a[1],b[1],t)+offset.x)*k)
		var right=mini(img.get_width(),roundi((lerpf(a[2],b[2],t)+offset.x)*k))
		if id in [0,1,2,3,4,5,6,7,8,9,10,13,14,17] and v>142:
			right=img.get_width()
		var edge=clampi(roundi((lerpf(a[3],b[3],t)+offset.x)*k),left,right)
		piece.blit_rect(img,Rect2i(left,y,right-left,1),Vector2i(left,y-y0))
		var color=img.get_pixel(maxi(left-2,0),y)
		if id==12:
			color=img.get_pixel(right+1,y)
			edge=right
		if id==17 and v>=174.:
			color=img.get_pixel(roundi(44*k),roundi(226*k))
			img.fill_rect(Rect2i(left,y,maxi(0,roundi(25*k)-left),1),Color.TRANSPARENT)
			left=roundi(25*k)
		# Remove matte fragments on the skin side of cuffs, using the
		# source colour boundaries. The register stays with the teacher.
		if id!=17:
			var skin_start=[185,188,188,186,209,208,219,217,206,203,208,204,199,178,184,205,204][id]
			if y/k>=skin_start or id in [4,5,14,12,13]:
				for px in range(left,right):
					var c=piece.get_pixel(px,y-y0)
					if c.a<.01: continue
					if (c.r<c.b-.01 or c.r<c.g-.01) or (y/k>=skin_start and c.r-c.b<.09):
						piece.set_pixel(px,y-y0,Color.TRANSPARENT)
			if id<=3 and v>=199:
				color=img.get_pixel(roundi((53+offset.x)*k),y)
			if id in [4,5] and v>225:
				color=img.get_pixel(roundi((89+offset.x)*k),y)
		if id in [4,5,14] and v<150:
			# Do not stretch the neckline stripe or leave the old sleeve behind.
			if v>=(118 if id==14 else 126):
				color=img.get_pixel(roundi((51 if id==14 else 76+offset.x)*k),roundi(165*k))
			if v>=(116 if id==14 else 130): right=img.get_width()
		if right>edge: img.fill_rect(Rect2i(edge,y,right-edge,1),Color.TRANSPARENT)
		if edge>left: img.fill_rect(Rect2i(left,y,edge-left,1),color)
	sleeve=ImageTexture.create_from_image(piece)
	return ImageTexture.create_from_image(img)

func segment(node,basis,start,end,angle,top,bottom,color):
	var y0=maxf(top,origin.y)
	var y1=minf(bottom,origin.y+sleeve.get_height()/k)
	var size=Vector2(sleeve.get_width()/k,y1-y0)
	node.draw_set_transform_matrix(basis*Transform2D(angle,end))
	node.draw_texture_rect_region(sleeve,Rect2(Vector2(-start.x,y0-start.y),size),Rect2(Vector2(0,(y0-origin.y)*k),size*k),color)

func vest_arm(node,basis,s,e,w,angle,tone):
	var girl=id==14
	var radius=7.8 if girl else 10.
	var cotton=Color("f9e9e9")*tone
	# Shoulder cap, elbow and cuff overlap. The hand rotates about the wrist.
	node.draw_set_transform_matrix(basis*Transform2D(angle,w))
	var palm=Rect2(101,202,42,40) if girl else Rect2(128,165,39,30)
	var width=14. if girl else 18.
	node.draw_texture_rect_region(hand,Rect2(-width*.5,-2,width,17. if girl else 18.),palm,tone)
	node.draw_set_transform_matrix(basis)
	node.draw_circle(s,radius,cotton,true,-1,true)
	node.draw_circle(e,radius*.89,cotton,true,-1,true)
	for upper in [true,false]:
		var start=s if upper else e
		var v=(e if upper else w)-start
		var r=radius if upper else radius*.91
		node.draw_set_transform_matrix(basis*Transform2D(Vector2.DOWN.angle_to(v),start))
		var src=Rect2(91,22,44,90) if upper else Rect2(99,111,44,87)
		node.draw_texture_rect_region(shirt_sleeve,Rect2(-r,-3,2*r,v.length()+4),src,tone)

func pose(node,shirt,anchor,cut,m,time,far):
	var side=-1. if far else 1.
	var breath=sin(time*3.+id)
	var phase=TAU*m.phase
	var effort=m.gait*(.34+.21*m.run)
	var swing=-side*(effort*cos(phase-.32)+.032*breath+.04*m.drift)
	if id in [4,5,14]: swing+=.16
	var reach=Vector2(0.,-1.3*sin(phase*2.)*m.gait)
	var upper=Vector2.DOWN.angle_to(elbow-shoulder)
	var lower=Vector2.DOWN.angle_to(wrist-elbow)
	var arm_angle=swing-upper*.82
	var fore_angle=swing+.18+.4*m.run+.06*m.gait*sin(phase-.63)-lower
	if id==17:
		arm_angle=swing*.55
		fore_angle=swing*.33
	if id==13:
		arm_angle=swing-upper*.68
		fore_angle=swing+.41+.25*m.run-lower
	var basis=shirt*Transform2D(0.,Vector2.ONE*k,0.,Vector2(-anchor,-cut))
	var tone=Color("d9cdd2") if far else Color.WHITE
	var s=shoulder+reach+Vector2(-12 if far else 0,0)
	var e=s+(elbow-shoulder).rotated(arm_angle)
	var w=e+(wrist-elbow).rotated(fore_angle)
	if hand!=null:
		vest_arm(node,basis,s,e,w,fore_angle-.06*m.drift,tone)
		return
	segment(node,basis,shoulder,s,arm_angle,0,elbow.y+3,tone)
	if id==17:
		segment(node,basis,elbow,e,fore_angle,elbow.y-3,360,tone)
	else:
		segment(node,basis,elbow,e,fore_angle,elbow.y-4,wrist.y+1,tone)
		segment(node,basis,wrist,w,fore_angle-.06*m.drift,wrist.y-2,360,tone)
