extends SceneTree
var game
var sim
var errors=0
func check(ok,reason):
	if not ok:
		printerr("FAIL ",reason)
		errors+=1
func _init():call_deferred("probe")
func tick():
	game._process(1./60.)
func key(code,down=true):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=down
	game._input(ev)
	tick()
func rt(press,frame=true):
	var e=InputEventJoypadMotion.new()
	e.axis=JOY_AXIS_TRIGGER_RIGHT
	e.axis_value=1. if press else 0.
	game._input(e)
	if frame:tick()
func btn(code,press=true):
	var e=InputEventJoypadButton.new()
	e.button_index=code
	e.pressed=press
	game._input(e)
	tick()
func setup(role=0,choose=true):
	if game.g.has("player"):
		game.act("back","forfeit")
		tick()
	game.pick=role
	game.act("deploy")
	tick()
	var b=sim.v_game
	b.erase("offer")
	b.rewards=[]
	sim.v_setMode("playing")
	b.nextSpawn=999.
	b.siege.nextAuto=999.
	b.randomState=24862
	var deck=sim.v_freshDeck()
	deck.sort_custom(func(a,b2):return a.id<b2.id)
	b.hand=[0,1,2,3,16,25,30,43,51].map(func(i):return deck[i])
	b.deck=deck.filter(func(c):return c not in b.hand)
	sim.v_renderHand()
	game.cursor=-1
	game.pointing=Vector2(640,300)
	game.act("cancel")
	tick()
	if choose:
		game.act("select",0)
		tick()
func status():
	return {"selected":sim.v_chosenCards.call().size(),"aim":not game.g.aim.is_empty(),"placing":sim.v_game.siege.placing,"wall":game.g.wall!=null and not not game.g.wall,"built":sim.v_game.get("rampart")!=null,"mode":game.g.mode,"casts":sim.v_game.handsPlayed,"mana":game.g.mana,"slow":game.g.slow}
func equip():
	for st in sim.v_studies:
		if st.id=="rampart":sim.v_game.extraSkill=st;break
	sim.v_game.extraReady=0
	tick()
func probe():
	seed(146)
	game=load("res://fortress.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.test_clock=-10000
	game.slow=true
	game.g=game.driver.connect_slot(true)
	sim=game.driver.rules
	setup()
	check(game.g.slow,"select enters focus")
	key(KEY_SPACE);key(KEY_ESCAPE)
	check(not status().aim and status().selected==1 and game.g.slow,"escape aim")
	key(KEY_ESCAPE)
	check(game.g.mode=="paused" and not game.g.slow,"pause with selection")
	key(KEY_ESCAPE);key(KEY_X)
	check(not game.g.slow and status().selected==0,"cancel")
	key(KEY_C)
	check(game.g.slow,"find hand")
	key(KEY_SPACE);key(KEY_Q);key(KEY_Q,false)
	check(not status().aim,"skill exits aim")
	setup(2);key(KEY_Q);key(KEY_SPACE)
	check(status().placing and not status().aim,"mine owns aim")
	key(KEY_ESCAPE);key(KEY_Q,false)
	check(not status().placing,"mine cancel")
	setup(0,false);equip();key(KEY_E);key(KEY_SPACE)
	check(status().wall and not status().aim,"rampart owns aim")
	key(KEY_E,false)
	check(status().built and not status().wall and not game.g.slow,"wall release")
	key(KEY_E)
	check(not status().wall and not game.g.slow,"wall cooldown")
	key(KEY_E,false)
	for k in 4:
		setup(k);rt(true);rt(false)
		check(status().casts==1,"RT release")
		setup(k);rt(true,false);rt(false)
		check(status().casts==1,"RT tap")
		setup(k);rt(true);btn(JOY_BUTTON_B);btn(JOY_BUTTON_B,false)
		key(KEY_1);key(KEY_SPACE);rt(false)
		check(status().casts==0 and status().aim and status().mana==6,"stale RT")
		for button in [JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_LEFT_STICK]:
			setup(k);rt(true);btn(button)
			check(status().selected==1 and status().aim,"lock card during RT")
			rt(false)
	setup(1,false)
	var b=sim.v_game
	b.siege.tier=2
	sim.v_musterPuppets()
	for u in b.siege.units:
		var i=u.element
		var near={"x":u.x,"y":u.y-125.,"hp":20,"speed":11,"skin":0}
		var far={"x":u.x,"y":u.y-240.,"hp":210 if i==2 else 20,"speed":39 if i==1 else 11,"skin":2 if i==3 else 0}
		b.enemies=[near,far]
		if i==0:
			var adj=far.duplicate()
			adj.x+=50.
			b.enemies.append(adj)
		check(sim.v_puppetTarget(u,450,sim.Ledger.new(false,[]))==far,"puppet priority "+str(i))
	setup(0,false)
	b=sim.v_game
	b.wave=6
	for pattern in [[1,1.,3],[5,.7,7],[5,.45,8],[7,1.,0],[11,1.,1]]:
		b.enemies.clear()
		b.bullets.clear()
		b.volley.clear()
		b.mortars.clear()
		sim.v_spawnEnemy()
		var e=b.enemies[0]
		e.merge({"skin":pattern[0],"pack":false,"rare":false,"captain":false,"boss":pattern[0]==5,"aimAngle":PI/2,"hp":100*pattern[1],"maxHp":100.},true)
		if e.boss:e.lockedFan=sim.v_bossPattern(e)
		var offsets=sim.part_snapshot_227380(e,b.time,[])[19]
		check(offsets.size()==pattern[2] and b.mortars.is_empty() and b.volley.is_empty(),"pure warning")
		if e.boss:e.hp=100.-e.hp
		sim.v_attack(e)
		check(b.bullets.size()==offsets.size(),"locked lanes across threshold")
		for j in offsets.size():
			var a=b.bullets[j]
			check(abs(atan2(a.vy,a.vx)-PI/2-offsets[j])<.00001,"warning angle")
	print("PC4 aiming, input, targeting and volleys. Failures ",errors)
	if errors:quit(1)
	else:await game.finish_app()
