extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var live = load("res://main.tscn").instantiate()
	var reference = load("res://main.tscn").instantiate()
	for scene in [live,reference]:
		root.add_child(scene)
		scene.set_process(false)
		scene.save_results = false
		scene.rng.seed = 134
		scene.reset()
	var toggle = InputEventKey.new()
	toggle.keycode = KEY_M
	toggle.pressed = true
	reference._input(toggle)
	if not "modern" in live or not live.modern or reference.modern:
		print("FAIL visual switch")
		quit(1)
		return
	for frame in 780:
		for scene in [live,reference]:
			if frame in [0,95,130,165] or (scene.mode=="duel" and frame%7==0):
				var click = InputEventMouseButton.new()
				click.button_index = 1
				click.pressed = frame!=95
				click.position = scene.screen(scene.people[0]) if frame==0 else Vector2(970,580)
				scene._input(click)
			if frame in [80,215]: scene._input(toggle)
			scene._process(1./60)
		for field in ["clock","mode","score","speed","x","energy","remaining","progress","people","rivals","drops","followers","sparks","face","patrol_x","camera","combo","total","stun","target","engaged"]:
			if live.get(field)!=reference.get(field):
				printerr("Diverged ",frame," ",field)
				quit(1)
				return
		if live.rng.state!=reference.rng.state:
			quit(1)
			return
	print("PASS 780 frames, two visual modes, identical gameplay and RNG")
	quit()
