extends Node2D
const HALL=preload("res://ground/hall.png")

func campus(camera,width,_clock):
	# Cap both ends once. Repeat only the central bays, joining on pillars.
	var span=get_parent().MAP
	var cap=307.
	var bay=(span-cap*2)/3.
	var section=Rect2(307,0,1558,724)
	draw_texture_rect_region(HALL,Rect2(-camera,0,cap,720),Rect2(0,0,307,724))
	for i in 3:
		var left=cap+i*bay-camera
		if left<width and left+bay>0:
			draw_texture_rect_region(HALL,Rect2(left,0,bay+.5,720),section)
	draw_texture_rect_region(HALL,Rect2(span-cap-camera,0,maxf(cap,width-span+cap),720),Rect2(1865,0,307,724))
