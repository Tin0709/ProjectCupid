extends "res://test_loop.gd"

func setup(count):
	game.reset()
	game.patrol_x = 3800
	game.people[1].x = 710
	game.rivals.resize(count)
	for i in count:
		var r = game.rivals[i]
		r.home = 620 + i*42
		r.x = r.home
		r.dir = -1
	game.cfg.npc_speed = 0
	game.energy = 60

func hold(n, seconds, touch=false):
	var p = game.screen(n)
	press(p,true,touch)
	advance(seconds)
	press(p,false,touch)

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.cfg = game.cfg.duplicate()
	game.set_process(false)
	game.save_results = false
	setup(0)
	var a = game.people[0]
	var b = game.people[1]
	hold(a,1.1)
	check(a.has("bank"),"progress exists per student")
	if not a.has("bank"): quit(1); return
	var bank = a.bank
	hold(b,1.5,true)
	check(a.bank==bank and minf(a.bank,b.bank)>0.75,"two prepared targets")
	game.x=2400
	advance(4)
	game.x=355
	check(a.bank==bank,"distance")
	hold(a,0.05)
	check(a.bank==bank,"resume delay")
	hold(a,0.21,true)
	check(a.bank>bank and b.bank>0.75,"touch resume")
	setup(1)
	a = game.people[0]
	hold(a,0.43)
	check(game.mode=="free" and a.bank>0 and game.engaged.is_empty(),"release before alert")
	press(game.screen(a),true)
	advance(0.32)
	check(game.mode=="link","new reaction window")
	advance(0.4)
	check(game.mode=="duel" and game.progress>0.55,"prepared advantage")
	advance(4)
	check(a.bank==0 and game.total==0 and game.drops.is_empty(),"loss resets only contested target")
	setup(1)
	a=game.people[0]
	game.rivals[0].x = 1400
	press(game.screen(a),true)
	advance(0.36)
	game.rivals[0].x = a.x+30
	advance(0.37)
	check(game.mode=="link","late arrival has own delay")
	advance(0.32)
	check(game.mode=="duel","late entrant")
	for count in 4:
		setup(count)
		a = game.people[0]
		var p = game.screen(a)
		press(p,true)
		advance(1.1 if count>0 else 1.5)
		press(p,false)
		if count>0:
			check(game.engaged.size()==count,"joined %d" % count)
			for i in 16:
				if game.mode!="duel": break
				press(p,true)
				press(p,false)
				advance(0.13)
		check(game.drops.size()==1,"drop %d" % count)
		if game.drops.is_empty(): continue
		var drop = game.drops[0]
		check(drop.level==count+1 and game.score==100,"tier and deferred score")
		advance(1)
		var saved = game.energy
		game.x = drop.x
		advance(0.05)
		check(game.drops.is_empty() and game.score==100+game.cfg.heart_points[count],"collect once")
		check(game.energy>saved+game.cfg.heart_energy[count]-0.1,"energy gain")
	setup(0)
	hold(game.people[0],1.5)
	advance(game.cfg.heart_lifetime+1)
	check(game.drops.is_empty() and game.score==100,"expired")
	setup(0)
	hold(game.people[0],1.5)
	hold(game.people[0],0.5)
	game.reset()
	check(game.drops.is_empty() and game.engaged.is_empty() and game.people.all(func(n): return n.bank==0),"restart clears all")
	setup(3)
	a = game.people[0]
	hold(a,0.40)
	hold(a,0.48,true)
	hold(a,0.48)
	hold(a,0.45)
	check(game.total==1 and game.drops[0].level==1,"alert alone earns no multiplier")
	setup(4)
	for r in game.rivals:
		r.x=game.people[0].x+20*r.id
		r.home=r.x
	press(game.screen(game.people[0]),true)
	advance(0.65)
	check(game.engaged.size()==1,"first arrival")
	advance(0.14)
	check(game.engaged.size()==2,"staggered second")
	advance(0.5)
	check(game.engaged.size()==3,"cap")
	setup(2)
	game.charge=1
	a = game.people[0]
	hold(a,0.90)
	for i in 12:
		if game.mode!="duel": break
		hold(a,0.10,true)
		advance(0.05)
	check(game.total==1 and game.fever==0 and game.charge==2,"hold off on fever")
	advance(0.7)
	game.x=game.drops[0].x
	advance(0.1)
	check(game.fever>7 and game.charge==0,"collect for early fever")
	setup(0)
	a=game.people[0]
	hold(a,0.6)
	var before_hit = a.bank
	game.patrol_x=game.x
	advance(0.05)
	check(a.bank==before_hit and game.stun>0,"bank survives patrol")
	setup(0)
	a=game.people[0]
	hold(a,1.5)
	game.resting=true
	advance(11)
	check(game.drops.size()==1,"pause freezes expiration")
	game.resting=false
	game.energy=99.9
	game.x=game.drops[0].x
	advance(0.7)
	check(game.energy==100 and game.score==125,"cap and one collection")
	print(checks," trick checks, ",failures," failures")
	quit(1 if failures else 0)
