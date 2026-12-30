extends "res://test_tricks.gd"

func motion(px,py=580):
	var e = InputEventMouseMotion.new()
	e.position = Vector2(px,py)
	game._input(e)

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.cfg = game.cfg.duplicate()
	game.set_process(false)
	game.save_results=false
	setup(0)
	motion(900)
	advance(0.3)
	check(not game.started and game.x==355,"no accidental start")
	press(Vector2(355,580),true)
	press(Vector2(355,580),false)
	motion(900)
	advance(0.26)
	check(game.speed==game.cfg.run_speed,"mouse runs without hold")
	motion(game.x-game.camera+95)
	advance(0.15)
	check(game.speed==game.cfg.walk_speed,"approach slows")
	motion(game.x-game.camera)
	advance(0.2)
	check(game.speed==0,"idle")
	motion(10)
	advance(0.18)
	check(game.speed<0,"reverse")
	motion(950,40)
	advance(0.25)
	check(game.speed==0,"HUD stops steering")
	setup(2)
	var a=game.people[0]
	press(game.screen(a)-Vector2(0,125),true)
	advance(0.32)
	motion(960)
	press(game.screen(a),false)
	var bank=a.bank
	advance(0.5)
	check(bank>0 and game.x==355 and a.bank==bank,"head pick and still after release")
	hold(game.people[1],0.32,true)
	hold(a,0.32)
	check(a.bank>bank and game.people[1].bank>0,"A B A retained")
	setup(3)
	a=game.people[0]
	hold(a,0.45)
	hold(a,0.65)
	check(game.mode=="duel" and game.engaged.size()==1,"prepared duel")
	advance(0.3)
	check(game.engaged.size()==3,"wait for premium")
	for i in 12:
		if game.mode!="duel": break
		hold(a,0.11)
	check(game.drops.size()==1 and game.drops[0].level==4,"delayed payout")
	setup(0)
	game.started=true
	game.x=1550
	game.camera=1000
	motion(950)
	advance(1)
	check(game.x-game.camera<game.width*0.46,"look ahead")
	var stopped=game.x
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game.resting=false
	advance(0.4)
	check(game.x==stopped,"no stale mouse after focus")
	setup(3)
	a=game.people[0]
	press(game.screen(a),true)
	advance(0.50)
	check(game.mode=="link","half second preparation is safe")
	advance(0.06)
	check(game.mode=="duel","counter before 560ms")
	advance(0.30)
	check(game.engaged.size()==3,"third arrived by 860ms")
	setup(0)
	game.started=true
	game.patrol_x=game.x
	advance(0.05)
	check(game.get("knocked_down")==true,"impact distinct from duel loss")
	advance(1)
	check(game.get("knocked_down")==false,"recovery")
	setup(0)
	game.started=true
	motion(900)
	advance(0.25)
	press(Vector2(600,680),true)
	advance(0.5)
	check(game.speed==0,"footer never steers")
	game.camera=game.MAP-960
	game.width=1680
	advance(0.1)
	check(game.camera<=game.MAP-1680,"resize at right boundary")
	setup(1)
	a=game.people[0]
	hold(a,0.65)
	var saved=a.bank
	game.patrol_x=game.x
	advance(0.05)
	check(game.knocked_down and game.engaged.is_empty() and saved==a.bank and saved>0,"patrol interrupts duel and keeps bank")
	game.patrol_x=3600
	advance(2.15)
	hold(a,0.25)
	check(a.bank>saved,"resume after knockdown")
	print(checks," classic checks, ",failures," failures")
	quit(1 if failures else 0)
