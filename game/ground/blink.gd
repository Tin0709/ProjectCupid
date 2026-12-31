extends RefCounted

# Local portrait registration: upper edge and lower edge at five columns.
# One tile spans 240 x 200 with the original eye anchor at (120,100).
const LIDS=[
 [[58,67,80,106,130],[66,65,66,71,84],[96,118,134,127,97]],
 [[81,95,113,140,165],[65,67,71,83,105],[91,138,155,149,118]],
 [[90,103,122,150,171],[70,72,76,89,110],[94,138,157,149,118]],
 [[85,98,115,142,169],[59,60,64,78,96],[81,128,145,138,105]],
 [[105,111,129,157,179],[66,54,54,70,90],[80,110,136,127,99]],
 [[86,98,114,144,170],[38,37,41,55,78],[61,99,127,118,90]],
 [[60,75,90,115,139],[28,29,34,47,68],[50,93,113,101,77]],
 [[89,102,119,145,170],[36,38,43,55,78],[60,99,121,112,89]],
 [[86,99,114,136,158],[11,14,18,30,48],[34,74,91,82,56]],
 [[98,112,125,151,174],[24,26,29,41,62],[48,87,102,93,71]],
 [[99,113,128,149,168],[25,25,29,38,56],[43,80,96,84,64]],
 [[99,111,124,148,171],[5,5,7,16,29],[21,52,70,58,34]],
 [[94,106,121,149,172],[32,22,19,15,15],[38,59,78,65,21]],
 [[88,99,118,145,155],[61,51,48,42,41],[69,99,111,94,53]],
 [[96,105,119,147,167],[55,48,45,42,41],[61,88,100,86,47]],
 [[96,109,123,151,178],[38,29,26,22,21],[44,61,76,65,25]],
 [[101,115,129,157,181],[45,38,35,31,31],[51,73,90,74,36]],
 [[102,114,126,144,160],[105,100,94,86,80],[113,115,113,106,84]],
 [[88,104,123,151,180],[58,36,45,64,96],[69,119,139,131,103]]]
const SKIN=["fed2b6","fed2b7","fed2b7","c87f54","ffdfca","ffdfca",
	"ffdfca","ffdfca","ffdfca","ffdfca","ffdfca","ffdfca",
	"fed5bf","fed3ba","fed6c1","fed7c5","fed5c1","fecdb1","ffe5ca"]

# Independent, deterministic windows; never touch the simulation RNG.
static func amount(time,key):
	var slot=floori(time/5.)
	var seed_value=hash(Vector2i(key,slot))
	var t=fposmod(time,5.)-(1.+float(seed_value%2800)*.001)
	if t<=0. or t>=.18: return 0.
	return smoothstep(0.,.06,t)*(1.-smoothstep(.083,.18,t))

static func paint(node,id,basis,close):
	if close<=.01: return
	node.draw_set_transform_matrix(basis)
	var shape=LIDS[id]
	var skin=Color(SKIN[id])
	var line=PackedVector2Array()
	for i in 4:
		var quad=PackedVector2Array()
		for j in [i,i+1]:
			var x=shape[0][j]
			var top=shape[1][j]-(3 if id!=17 else 0)
			var bottom=shape[2][j]+1
			quad.append(Vector2(x,top))
			quad.append(Vector2(x,lerpf(top,bottom,close)))
		node.draw_colored_polygon(PackedVector2Array([quad[0],quad[2],quad[3],quad[1]]),skin)
	for j in 9:
		var u=j/8.
		var y=lerpf(shape[1][0],shape[1][4],u)
		var closed=lerpf(shape[2][1],shape[2][3],u)-11.+7.*sin(PI*u)
		line.append(Vector2(lerpf(shape[0][0]+4,shape[0][4]-4,u),lerpf(y,closed,close)))
	if id==14:
		# Restore the glasses bridge in front of the moving lid.
		node.draw_line(Vector2(140,57),Vector2(188,57),Color("716563"),1.8,true)
	if id==17:
		node.draw_line(Vector2(135,97),Vector2(173,97),Color("583423"),3.,true)
	node.draw_polyline(line,Color("352839") if id!=17 else Color("582c23"),5.5 if id!=17 else 3.5,true)
