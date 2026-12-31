extends RefCounted
# A skinned ribbon. Adjacent rows share their edges, UVs and joint weights.
# The two rigid spans meet in a quadratic bend around the joint.
const ROWS=[0.,.18,.33,.40,.45,.5,.55,.60,.67,.82,1.]
static func limb(node,tex,tone,top,joint,end,span,axis,y0,y1,sx,flare=0.):
	var upper=joint-top
	var lower=end-joint
	var size=tex.get_size()
	var prev_l=Vector2.ZERO
	var prev_r=Vector2.ZERO
	var prev_y=0.
	for u in ROWS:
		var pos:Vector2
		var tangent:Vector2
		if u<=.40:
			pos=top+upper*(2.*u)
			tangent=upper
		elif u>=.60:
			pos=joint+lower*(2.*u-1.)
			tangent=lower
		else:
			var f=(u-.4)*5.
			pos=joint+.2*(lower*f*f-upper*(1.-f)*(1.-f))
			tangent=upper.lerp(lower,f)
		var across=Vector2(tangent.y,-tangent.x).normalized()*sx*(1.+flare*(1.-smoothstep(0.,.5,u)))
		var l=pos-axis*across
		var r=pos+(span-axis)*across
		var y=lerpf(y0,y1,u)/size.y
		var w=span/size.x
		if u>0.:
			node.draw_primitive([prev_l,prev_r,r,l],[tone],[Vector2(0,prev_y),Vector2(w,prev_y),Vector2(w,y),Vector2(0,y)],tex)
		prev_l=l
		prev_r=r
		prev_y=y

# Bind the painted sleeve to two bones. Each row near the elbow is
# influenced by both rotations, including the original crease and shading.
static func sleeve(node,tex,tone,axis,joint,top,mid,end,width,height,upper,lower):
	var prev_l=Vector2.ZERO
	var prev_r=Vector2.ZERO
	var prev_y=0.
	var blend=minf(10.,(end-mid)*.46)
	for y in [top,mid-blend,mid-blend*.6,mid-blend*.25,mid,mid+blend*.25,mid+blend*.6,mid+blend,end]:
		var weight=smoothstep(mid-blend,mid+blend,y)
		var rot=lerp_angle(upper,lower,weight)
		var l=joint+Vector2(-axis,y-mid).rotated(rot)
		var r=joint+Vector2(width-axis,y-mid).rotated(rot)
		var v=y/height
		if y>top:
			node.draw_primitive([prev_l,prev_r,r,l],[tone],[Vector2(0,prev_y),Vector2(1,prev_y),Vector2(1,v),Vector2(0,v)],tex)
		prev_l=l
		prev_r=r
		prev_y=v

# Untextured impact silhouettes use the same quadratic elbow transition.
static func bend(start,elbow,hand):
	var curve=PackedVector2Array([start])
	var a=start.lerp(elbow,.8)
	var b=hand.lerp(elbow,.8)
	for i in 6:
		var t=i/5.
		curve.append(a.lerp(elbow,t).lerp(elbow.lerp(b,t),t))
	curve.append(hand)
	return curve
