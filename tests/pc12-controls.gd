extends SceneTree

var game
var failed=0
func _init():call_deferred("run")

func expect(ok,what):
	if not ok:
		failed+=1
		push_error(what)

func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	game._input(e)
	game._process(1./60.)

func run():
	game=load("res://fortress.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.test_clock=-5000
	game.act("deploy")
	game._process(1./60.)
	game.act("choice",0)
	game._process(1./60.)
	var r=game.driver.rules
	var b=r.v_game
	if r.v_mode=="reward":
		game.act("choice",0)
		game._process(1./60.)
	expect(game.screen=="" and game.g.mode=="playing","Battle boot")
	var start=b.time
	key(KEY_SPACE)
	expect(game.g.spread and game.g.slow and absf(b.time-start-.005)<.0001,"30%")
	key(KEY_TAB)
	start=b.time
	var frozen=b.hand.duplicate(true)
	for i in 180:game._process(1./60.)
	expect(game.screen=="ledger" and b.time==start and b.hand==frozen,"Deck pause")
	key(KEY_TAB)
	expect(game.screen=="" and game.g.slow and game.g.spread,"restore")
	key(KEY_SPACE)
	expect(not game.g.spread and not game.g.slow,"withdraw")
	var slot=0 if b.hand[0].id<52 else 1
	key(KEY_1+slot)
	expect(game.g.spread and game.g.type=="single","numeric opener")
	key(KEY_SPACE)
	expect(game.g.aim.size()>0,"aim centre")
	game.pointing=Vector2(b.player.x,b.player.y-180)
	key(KEY_SPACE)
	expect(b.handsPlayed==1 and not game.g.aim and not game.g.slow and not game.g.spread,"SPACE casts")
	key(KEY_H)
	expect(game.g.mode=="shop","H")
	game.act("market",3)
	game._process(1./60.)
	expect(r.counter==2,"atelier")
	game.act("forge",0)
	game.act("target",b.hand[0].id)
	var gold=b.gold
	key(KEY_ESCAPE)
	expect(game.forging==-1 and b.gold==gold and not b.market.spent,"cancel purchase")
	key(KEY_ESCAPE)
	expect(game.g.mode=="playing","Shop exit")
	for rate in [50,0,20,30]:
		game.act("slow_opt")
		key(KEY_SPACE)
		expect(game.g.slow==(rate!=0) and (not rate or game.focus_pct==rate),"focus settings")
		key(KEY_X)
	game.act("central_opt")
	key(KEY_1)
	expect(not game.g.spread and game.g.slow,"classic hand")
	print("Keyboard + 180 frozen frames + shop cancellation + four focus settings + classic, failures ",failed)
	game.finish_app()
