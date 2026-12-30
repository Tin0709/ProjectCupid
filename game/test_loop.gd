extends SceneTree

var game
var checks := 0
var failures := 0

func check(ok, label):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func press(p, down, touch=false):
	var e
	if touch:
		e = InputEventScreenTouch.new()
		e.index = 0
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
	e.position = p
	e.pressed = down
	game._input(e)

func advance(seconds):
	for i in range(roundi(seconds*60)):
		game.step(1.0/60)

func _initialize():
	call_deferred("run")

func run():
	game = load("res://main.tscn").instantiate()
	game.record_path = "user://test_cupid_%s.cfg" % OS.get_process_id()
	root.add_child(game)
	game.set_process(false)
	game.save_results = false
	var p = Vector2(game.x + 160, 580)
	press(p,true)
	advance(0.25)
	check(game.speed > 0 and game.speed <= game.cfg.walk_speed, "walk")
	press(p,false)
	press(Vector2(900,580),true,true)
	advance(0.35)
	check(game.speed > game.cfg.walk_speed, "run touch")
	press(p,false,true)
	advance(0.3)
	check(game.speed == 0, "idle")
	game.reset()
	game.rivals.clear()
	game.patrol_x = 3500
	for i in 3:
		var n = game.people[0]
		n.x = game.x + 175
		var target = game.screen(n)
		press(target,true,i==1)
		advance(3)
		press(target,false,i==1)
		check(game.total == i+1, "link")
	check(game.score > 0 and game.combo == 3 and game.fever > 0, "fever and scoring")
	var old = game.followers[0].x
	press(Vector2(920,600),true)
	advance(0.8)
	check(game.followers[0].x > old, "follow")
	game.reset()
	game.patrol_x = 3500
	game.rivals[0].x = game.people[0].x+30
	p = game.screen(game.people[0])
	press(p,true)
	advance(0.85)
	check(game.mode=="duel","duel starts")
	press(p,false)
	advance(4)
	check(game.total==0 and game.mode=="free" and game.energy < 100,"lose")
	game.reset()
	game.rivals[0].x = game.people[0].x+30
	p = game.screen(game.people[0])
	press(p,true,true)
	advance(0.85)
	press(p,false,true)
	for i in 12:
		if game.mode!="duel": break
		press(p,true,true)
		press(p,false,true)
		advance(0.16)
	check(game.total==1,"win")
	game.patrol_x = game.x
	advance(0.1)
	check(game.stun>0 and game.shield>0,"hit")
	var energy_before = game.energy
	game.patrol_x = game.x
	advance(0.1)
	check(game.energy >= energy_before,"immune")
	game.reset()
	game.patrol_x = game.x
	press(game.dodge_pos(),true)
	advance(0.1)
	check(game.stun==0, "dodge")
	game.reset()
	game.patrol_x=game.x+135
	game.evade()
	advance(1.8)
	check(game.energy==100,"stationary dodge through patrol")
	for i in 3:
		game.started = true
		advance(121)
		check(game.ended and game.remaining==0, "timeout")
		press(game.restart_pos(),true,i==1)
		check(not game.ended and game.score==0 and game.remaining==120, "restart")
	game.started = true
	game.energy=0
	advance(0.1)
	check(game.ended,"energy end")
	game.reset()
	game.rivals.clear()
	game.patrol_x = 4500
	var first = game.people[0]
	press(game.screen(first),true)
	advance(0.2)
	press(game.screen(first),false)
	check(game.mode=="free" and game.score==0,"cancel")
	var far = game.people[5]
	press(game.screen(far),true)
	check(game.mode=="free" and game.held==-2,"range")
	game.reset()
	game.rivals.clear()
	game.patrol_x = 4400
	var rare = game.people.filter(func(n): return n.kind==2)[0]
	game.x = rare.x-180
	game.camera = game.x-400
	press(game.screen(rare),true)
	advance(2.6)
	check(game.score==450 and game.total==1,"special")
	advance(3)
	check(game.people.size()==game.cfg.npc_count, "replace")
	game._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var time_left = game.remaining
	advance(1)
	check(game.resting and game.remaining==time_left and game.held==-2,"focus pause")
	press(Vector2(420,410),true)
	game.save_results=true
	game.remaining=0.01
	advance(0.1)
	var copy = load("res://main.tscn").instantiate()
	copy.record_path = game.record_path
	root.add_child(copy)
	check(copy.best==450,"persist after scene reload")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.record_path))
	copy.queue_free()
	game.save_results=false
	game.reset()
	game.rivals.clear()
	game.patrol_x=4000
	game.fever=5
	press(game.screen(game.people[0]),true)
	advance(1)
	check(game.score==200,"fever doubles")
	advance(5)
	check(game.fever==0,"fever expires")
	advance(4)
	check(game.combo==0,"combo expires")
	game.reset()
	press(Vector2(895,591),true)
	advance(1.2)
	check(game.camera>0,"scroll")
	press(Vector2(895,591),false)
	press(Vector2(10,590),true,true)
	advance(0.5)
	check(game.speed<0,"reverse")
	game.reset()
	game.patrol_x=game.x
	press(game.screen(game.people[0]),true)
	advance(0.1)
	check(game.mode=="free" and game.stun>0 and game.held==-2,"interrupted")
	print(checks," checks, ",failures," failures")
	quit(1 if failures else 0)
