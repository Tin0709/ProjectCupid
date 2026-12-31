extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var base=load("res://pastel/AfterClass.tscn").instantiate()
	var current=load("res://koharu_brown/KoharuBrown.tscn").instantiate()
	for scene in [base,current]:
		root.add_child(scene)
		scene.set_process(false)
		scene.set_process_input(false)
		scene.rng.seed=42
		scene.reset()
	for i in 540:
		for scene in [base,current]:
			if i in [10,34,43,144]:
				var mouse=InputEventMouseButton.new()
				mouse.button_index=1
				mouse.pressed=i in [10,43]
				mouse.position=scene.screen(scene.people[0]) if mouse.pressed else Vector2.ZERO
				scene._input(mouse)
			if i in [155,204,270,300,374,440]:
				var key=InputEventKey.new()
				key.keycode=KEY_SPACE if i in [204,440] else (KEY_A if i in [300,374] else KEY_D)
				key.pressed=i not in [270,374]
				scene._input(key)
			scene._process(1./60)
		for field in ["x","speed","face","camera","energy","mode","progress","total","score","dodge","cooldown","followers","people","drops"]:
			if base.get(field)!=current.get(field):
				printerr("Divergence: ",field," frame ",i)
				quit(1)
				return
	if current.total!=1 or current.score!=125:
		quit(1)
		return
	print("PASS 540 frames: interrupted hold, resume, follower, pickup, turn, two dodges")
	quit()
