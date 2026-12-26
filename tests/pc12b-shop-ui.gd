extends "pc12-controls.gd"

func redraw():
	game._process(1./60.)
	await RenderingServer.frame_post_draw

func pad_input(k):
	var e=InputEventJoypadButton.new()
	e.button_index=k
	e.pressed=true
	game._input(e)

func run():
	game=load("res://fortress.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.test_clock=-5000
	game.act("deploy")
	await redraw()
	var r=game.driver.rules
	while r.v_mode=="reward":
		game.act("choice",0)
		await redraw()
	var b=r.v_game
	b.gold=375
	b.shards=30
	b.wave=15
	key(KEY_H)
	b.siege.weapon=r.v_gearCatalog.filter(func(i):return i.name=="玄岩戰錘")[0]
	b.shopStock.weapon=r.v_gearCatalog.filter(func(i):return i.name=="冰棘三叉戟")[0]
	game.act("market",1)
	await redraw()
	expect(game.hud.buttons.size()==9,"three tabs, three actions, three routes")
	for item in game.hud.buttons:
		for other in game.hud.buttons:
			if item!=other:expect(not item[0].intersects(other[0]),"disjoint buttons")
	for i in 5:key(KEY_RIGHT)
	key(KEY_ENTER)
	await redraw()
	expect(r.v_pendingTrade=="buy" and game.nav==0 and game.hud.buttons[0][1]=="pause","first focus cancel")
	expect(not game.hud.buttons[1][0].has_point(Vector2(922,520)),"double click safe")
	key(KEY_ENTER)
	await redraw()
	expect(not r.v_pendingTrade and b.gold==375 and game.g.mode=="shop","keyboard cancel")
	for i in 5:pad_input(JOY_BUTTON_DPAD_RIGHT)
	pad_input(JOY_BUTTON_B)
	await redraw()
	expect(r.v_pendingTrade=="buy" and b.gold==375,"controller preview")
	pad_input(JOY_BUTTON_DPAD_RIGHT)
	pad_input(JOY_BUTTON_B)
	await redraw()
	expect(b.gold==313 and b.siege.weapon.name=="冰棘三叉戟" and game.hud.buttons.size()==8,"controller confirmation")
	game.finish_app()
	print("Shop navigation failures ",failed)
	quit(int(failed>0))
