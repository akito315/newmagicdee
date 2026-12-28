extends "pc12.gd"

func run():
	seed(9580)
	r.v_tick({"init":true,"trial":true})
	for role in 4:
		start(0,8,role)
		check(M.allowed(r,24)==(role==0),"twin eligibility")
		for i in range(20,25):
			if i==24 and role:continue
			M.acquire(r,i)
			check(not M.allowed(r,i),"unique new relic")
		if role==0:
			r.v_addClones(2)
			check(b.siege.clones.size()==4 and b.siege.clones[1].child and b.siege.clones[3].child,"one child per clone")
			b.time+=2.6;r.v_tickSiege(.05)
			check(b.siege.clones.size()==2,"short children expire")
		elif role==1:
			r.v_musterPuppets()
			check(b.siege.units.size()==2,"basic pair patrol")
		elif role==2:
			r.v_beginClone()
			r.v_summon({"x":640.,"y":400.})
			check(b.siege.units.size()==1,"trap deployed")
		else:
			r.v_beginClone()
			check(b.siege.units.size()==1,"one tower")
			b.projector=true
			play([["field"]])
			check(b.zones.size()==1,"projector distinct")
	print("4 role fixtures · tower, projector, mine, puppets and secondary clones")
	start(0,8,0)
	M.acquire(r,23)
	for j in 3:
		var card=arrange([0])
		r.v_castAt({"x":640.,"y":360.},card)
	check(b.get("oneCount",0)==3,"three singles primed")
	var pair=arrange([0,1])
	r.v_castAt({"x":640.,"y":360.},pair)
	check(b.get("oneCount",0)==0 and b.relicBook["逆轉命運"].n==1,"double spent on next legal cast")
	start(0,8,0)
	M.acquire(r,22)
	var kept=0
	for i in 60:
		b.handReadyMs=0;b.castReadyMs=0
		b.player.mana=6
		var cards=b.hand.duplicate()
		r.v_castAt({"x":640.,"y":360.},[b.hand[0]])
		if b.kept:
			kept+=1
			check(b.handsPlayed%3==0 and b.hand==cards and is_same(b.hand[0],cards[0]),"same physical hand")
		var bag={}
		for c in b.hand+b.deck+b.discard:bag[c.id]=true
		check(bag.size()==54 and b.hand.size()+b.deck.size()+b.discard.size()==54,"card conservation")
	check(kept>0 and kept<20,"retention only on some thirds")
	print("Retained ",kept," of 20 rolls · 60 casts")
	start(0,8,0)
	M.acquire(r,20)
	var targets=[]
	for j in 8:
		var e=enemy(0,99,610.+j*10,356.)
		e.hp=1;e.maxHp=1;e.shield=0
		targets.append(e)
	targets[0].lastInk=1
	r.v_strike(targets[0],5,"#ffaaff",1,"手牌法術")
	for j in 9:
		b.time+=.09
		r.Weave.tick(r)
	check(b.hit==1 and b.cinders.is_empty() and b.relicBook["赤焰地獄"].damage>0,"no chain HIT")
	start(0,8,0)
	M.acquire(r,21)
	var foe=enemy(0,99)
	b.hit=60
	for j in 4:r.Weave.tick(r)
	check(b.hit==60 and b.relicBook["雷暴君主"].n==2,"no recursive thunder")
	b.hit=29;r.Weave.tick(r);b.hit=30;r.Weave.tick(r)
	check(b.relicBook["雷暴君主"].n==2,"no repeated threshold")
	b.hit=0;r.Weave.tick(r);b.hit=30;r.Weave.tick(r)
	check(b.relicBook["雷暴君主"].n==3,"new combo")
	for wave in [29,30,40,50,59]:
		start(0,8,0);b.wave=wave
		var e=enemy(5,99.,670.,294.)
		r.Director.arrive(r,e)
		if wave<30:
			check(not e.has("formation"),"first 30 unchanged");continue
		b.time+=.4
		r.Director.tick(r)
		check(e.signal!=null,"telegraph")
		r.Director.counter(r,e,"single")
		check(e.signal!=null,"single cannot break")
		r.Director.counter(r,e,"triple")
		check(e.signal==null and e.breachUntil>b.time,"break on hit")
		e.hp=e.maxHp*.6;b.time+=3
		r.Director.tick(r)
		check(e.signal.move=="fire","stage two")
		r.v_dispelBarrage()
		check(e.signal==null,"dispel pending salvo")
	start(0,8,0)
	b.augments=[{"name":"炮塔"},{"name":"戰塔"},{"name":"冰之書"}]
	r.v_setMode("paused")
	r.Bazaar.order(r,0);r.Bazaar.order(r,2)
	check(b.augments[0].name=="冰之書","reorder")
	print("Chapter scaling and registered augments")
	for i in 6:
		b.wave=i*10
		print(i+1," nightingale base per burst ",r.Weave.scale(b)*45.)
	check(r.v_rewards.size()==77,"catalog")
	if "--release" in OS.get_cmdline_user_args():
		keys()
		late_siege()
		await ui_round()
	r.release_run()
	print("PC13 failed ",errors)
	quit(int(errors>0))

func late_siege():
	var total=0
	for wave in 60:
		start(0,8,wave%4)
		b.map=int(wave/10)
		b.wave=wave
		b.player.invulnerable=30.
		b.nextSpawn=5.
		b.spawned=r.v_waves[wave].count-5
		b.xpNeeded=999999
		for frame in 92:
			if r.v_mode!="playing":break
			play([["assist"]] if frame in [16,46,76] else [],.05)
			total+=1
		if b.enemies and wave<30:check(not b.enemies[0].has("formation"),"early waves")
		if wave==39:
			var time=b.time
			b.relicBook={"發條夜鶯":{"n":3,"damage":45}}
			resume()
			check(b.time==time and b.relicBook["發條夜鶯"].damage==45,"telemetry resume")
		if wave%10==9:print("Sampled chapter ",int(wave/10)+1," through wave ",wave+1)
	print("Sampled combat ticks ",total)

var scene
func paint_frame():
	scene._process(1./60.)
	await RenderingServer.frame_post_draw

func ui_round():
	scene=load("res://fortress.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.test_clock=-5000
	scene.pad=true
	scene.go("home")
	for size in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(2560,1080)]:
		root.size=size
		await process_frame
		scene.align_camera()
		scene.total_time+=1.
		await paint_frame()
		check(scene.hud.deal_frames.size()>=5,"title cards")
		check(scene.hud.buttons[0][1] in ["roster","resume"],"start focus")
		print("Title rendered ",size)
	scene.nav=0
	scene.act("roster")
	await paint_frame()
	check(scene.screen=="roster" and scene.hud.buttons.size()>=6,"roster")
	scene.act("deploy")
	await paint_frame()
	for j in 3:
		if scene.g.mode!="reward":break
		scene.act("choice",0)
		await paint_frame()
	var rules=scene.driver.rules
	var run0=rules.v_game
	check(scene.g.mode=="playing","deployed")
	var coins=scene.hud.buttons.filter(func(item):return item[1]=="shop")
	var slots=scene.hud.buttons.filter(func(item):return item[1]=="equipment_detail")
	check(coins.size()==1 and slots.size()==3,"shops and slots")
	for item in coins+slots:
		check(item[0].position.x>535 and item[0].end.x<745,"between orbs")
	run0.gold=375;run0.shards=30
	scene.act("shop")
	await paint_frame()
	var joy=InputEventJoypadButton.new()
	joy.button_index=JOY_BUTTON_RIGHT_SHOULDER;joy.pressed=true
	scene._input(joy)
	await paint_frame()
	check(rules.counter==1 and scene.g.mode=="shop","controller smith")
	var ev=InputEventKey.new()
	ev.keycode=KEY_I;ev.pressed=true
	scene._input(ev)
	await paint_frame()
	check(rules.counter==0 and run0.gold==375,"keyboard stock")
	scene.act("pause")
	await paint_frame()
	if scene.g.mode=="playing":
		scene.act("pause")
		await paint_frame()
	for i in range(72,77):
		var o=rules.v_rewards[i]
		run0.augments.append({"name":o.name,"iconIndex":o.icon,"color":"#ffc89b","rarity":"稀有","effect":rules._invoke(o.describe,[3])})
	var first=run0.augments[0].name
	scene.go("inventory")
	scene.act("swap",[0,2])
	await paint_frame()
	check(run0.augments[2].name==first,"drag command")
	print("HUD, shop, inventory, controller and keyboard routed")
	scene.score.silence()
	scene.queue_free()
	await process_frame
