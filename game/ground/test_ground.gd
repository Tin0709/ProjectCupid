extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var scene=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.save_results=false
	scene.rng.seed=42
	scene.reset()
	var duel=false
	var fall=false
	var scores=[]
	for i in 420:
		if i in [20,105,210,244] or (scene.mode=="duel" and i%8==0):
			var e=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_LEFT
			e.position=scene.screen(scene.people[0])
			e.pressed=i not in [105,244]
			scene._input(e)
			if scene.mode=="duel":
				e.pressed=false
				scene._input(e)
		if i in [106,207,310]:
			for key in ([KEY_D] if i==310 else [KEY_D,KEY_S]):
				var input=InputEventKey.new()
				input.keycode=key
				input.pressed=i!=207
				scene._input(input)
		scene._process(1./60.)
		duel=duel or scene.mode=="duel"
		fall=fall or scene.knocked_down
		if i in [120,181,419]: scores.append(scene.score)
	if not duel or not fall or scene.total!=2 or scores!=[20,520,2038] or scene.followers.size()!=2:
		printerr("Ground pilot failed ",scores,duel,fall)
		quit(1)
		return
	scene.reset()
	scene.started=true
	scene.patrol_x=scene.x
	scene.evade()
	scene.step(.016)
	if scene.knocked_down or scene.shield<=0:
		quit(1)
		return
	scene.remaining=.01
	scene.step(.02)
	if not scene.ended:
		quit(1)
		return
	print("PASS ground: hold, duel, two pickups, followers, collision, dodge, timeout")
	quit()
