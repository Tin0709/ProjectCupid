extends SceneTree
func _initialize():
	start.call_deferred()
func start():
	var v = SubViewport.new()
	v.size = Vector2i(1536,2304)
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var h = load("res://anime/cast.gd").new()
	h.skin = OS.get_cmdline_user_args()[1]
	v.add_child(h)
	h.position = Vector2(790,2214)
	h.scale = Vector2(2.91,2.91)
	for part in ["tail","far_sleeve","far_hand","far_cuff","far_thigh","far_calf","far_shoe","near_thigh","near_calf","near_shoe","skirt","jacket","face","face1","face2","face3","near_sleeve","near_hand","near_cuff","full"]:
		if h.skin=="m" and part in ["skirt","tail"]: continue
		h.only = part
		if part=="full": h.only = ""
		h.expression = -1
		if part in ["face1","face2","face3"]:
			h.only = "face"
			h.expression = int(part.right(1))
		h.queue_redraw()
		await RenderingServer.frame_post_draw
		var img = v.get_texture().get_image()
		var box = img.get_used_rect()
		for y in range(box.position.y,box.end.y):
			for x in range(box.position.x,box.end.x):
				var c = img.get_pixel(x,y)
				if c.a>0 and c.a<1: img.set_pixel(x,y,Color(c.r/c.a,c.g/c.a,c.b/c.a,c.a))
		print(part,img.get_used_rect())
		img.save_png(OS.get_cmdline_user_args()[0]+"/"+part+".png")
	quit()
