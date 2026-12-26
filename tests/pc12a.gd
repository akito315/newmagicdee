extends "pc12.gd"

func skip_rewards():
	for n in [3,5]:
		var seen={}
		for i in 95:
			start(0,8,0)
			b.randomState=43210+76543*i
			b.gold=27
			b.seals=2
			var e=enemy(1,30,650,200)
			e.boss=n==5;e.captain=n==3
			r.v_defeat(e)
			play([],.01)
			var family=8 if b.get("newCards") else b.draft.family
			if seen.has(family):continue
			seen[family]=true
			var loot=b.drops.duplicate(true)
			play([["pause"]])
			check(r.v_mode=="shop" and b.freePack==n,"back does not discard")
			resume()
			play([["market",99],["market",99]])
			check(b.drops==loot and b.gold==27 and b.seals==2 and not b.augments and A.amount(b)==54,"skip preserves loot")
			check(not b.get("freePack") and not b.get("draft") and not b.get("newCards") and r.v_mode=="playing","resume battle")
			resume()
			check(r.v_mode=="playing" and not b.get("prizes"),"skip persists")
			if seen.size()==9:break
		check(seen.size()==9,"skip all families")
	start(0,8,0)
	b.wave=59
	b.spawned=r.v_waves[59].count
	b.enemies.clear()
	b.prizes=[3,5]
	b.intermission=b.time-.5
	for size in [3,5]:
		play([],.01)
		check(r.v_mode=="shop" and b.freePack==size,"queue order")
		play([["market",99]])
	play([],.04)
	check(r.v_mode=="win","victory after skip")
	print("Free skip across nine families x two sizes, reload, queued gifts, final victory")

func skip_paid():
	start(0,8,0)
	b.gold=620
	b.seals=2
	play([["shop"],["market",3],["atelier",["buy"]]])
	play([["market",0],["market",3],["market",2]])
	check(b.newCards.size()==3 and b.gold==580,"still in pack")
	play([["market",99],["atelier",["buy"]]])
	check(r.v_mode=="shop" and r.counter==2 and b.gold==580 and b.seals==2 and A.amount(b)==54 and not b.get("newCards"),"no second payment")
	play([["market",0]])
	var cost=b.market.packs[0].price
	play([["market",20],["market",99],["market",20]])
	check(b.market.packs[0].sold and not b.get("draft") and b.gold==580-cost and b.seals==1 and not b.augments,"paid skip")
	play([["pause"]])
	resume()
	play([["shop"]])
	check(not b.market.booster and b.market.packs[0].sold,"spent remains spent")
	for i in 120:
		start(0,8,0)
		b.gold=620;b.seals=2;b.randomState=1234+i*32451
		play([["shop"]])
		if b.market.packs[0].grade!=2:continue
		play([["market",20],["market",30]])
		if b.market.get("attune"):
			play([["market",99]])
			check(b.market.get("attune"),"cannot discard committed choice")
			play([["market",40]])
		check(b.get("draft") and b.draft.left==1,"one choice left")
		play([["market",99]])
		check(not b.get("draft") and b.gold==420 and b.seals==1 and b.augments.size()==1,"retained first augment")
		print("Paid skip, stock persisted and first of two retained")
		return
	check(false,"missing double pack")

func advance_mana(frames):
	for frame in frames:r.v_recoverActor(b.player,b,b.siege,1./60.)

func mana():
	for role in 4:
		for moving in [true,false]:
			start(0,8,role)
			b.player.moving=moving
			b.player.mana=0
			b.player.maxMana=6
			b.siege.charm={"passive":"watch"}
			var frames=72 if moving else 48
			for point in 6:
				advance_mana(frames-1)
				check(b.player.mana==point,"regen not early")
				advance_mana(1)
				check(b.player.mana==point+1,"regen due")
			advance_mana(frames*3-1)
			check(not b.devices.get("guard"),"watch waits")
			advance_mana(1)
			check(b.devices.get("guard",false),"watch at 3")
	start(0,8,0)
	b.player.mana=0
	b.player.moving=false
	advance_mana(24)
	resume()
	b.player.moving=true
	advance_mana(36)
	check(b.player.mana==1,"half resting and moving across resume")
	b.manaRegen=.1
	b.siege.charm={"regen":.1}
	advance_mana(59)
	check(b.player.mana==1,"bonuses not early")
	advance_mana(1)
	check(b.player.mana==2,"combined +20%")
	print("Mana 4 roles, 6 points moving and resting, overflow guard, mixed movement, resume, gear + augment")

func run():
	seed(431)
	r.v_tick({"init":true,"trial":true})
	skip_rewards()
	skip_paid()
	mana()
	r.release_run()
	print("PC12a failed ",errors)
	quit(int(errors>0))
