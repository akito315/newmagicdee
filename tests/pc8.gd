extends "pc6.gd"

func example(hz,role,royal,combo):
	start(3,9,role)
	arrange([3,7,11,15,19 if royal else 23])
	var e=enemy(1,99.,640.,388.)
	b.spellCombo=combo
	b.randomState=1
	tick([["select",0],["select",1],["select",2],["select",3],["select",4],["aim"],["cast"]],640.,200.)
	var end=b.siege.fields[0].end
	check(b.followUps.size()==int(combo),"combo fixture")
	var dmg=0.
	var next=0.
	for i in int(hz*1.5):
		if i==int(hz*.2):r.v_attack(e,PI/2,[0])
		tick([],640.,200.,1./hz)
		if i==int(hz*.5):next=b.siege.fields[0].next-5.
		if b.player.hp<100 and not dmg:dmg=100-b.player.hp
	var f=b.siege.fields[0]
	check(is_equal_approx(next,1.) and f.end==end and f.pulsesDone==2,"wind timing")
	check(dmg==0 and b.handsPlayed==1 and b.followUps.is_empty(),"wind interception")

func last_bolt(role,auto):
	start(3,9,role)
	arrange([3,7,11,15,23])
	var e=enemy(1,99.,640.,396.)
	b.spawned=r.v_waves[b.wave].count
	r.v_attack(e,PI/2,[0])
	e.hp=0.
	r.v_update(1./60.)
	var sel=tick([["select",0],["select",1],["select",2],["select",3],["select",4]])
	tick([["assist"]] if auto else [["aim"],["cast"]],640.,71.)
	var impact=0.
	for i in 85:
		r.v_update(1./60.)
		if b.player.hp<100 and not impact:impact=100.-b.player.hp
	check(sel.type=="flush" and b.handsPlayed==1 and impact==0.,"last arrow")

func tail_fire():
	start(0,9,0)
	var deck=r.v_freshDeck()
	deck.sort_custom(func(a,b2):return a.id<b2.id)
	var held=[0,4,8,12,20,5,6,11,19,22,32,45,51].map(func(i):return deck[i])
	var tail=[1,2,3,7,9,13,17,23,25,26,31,37,42].map(func(i):return deck[i])
	var rest=deck.filter(func(c):return c not in tail and c not in held)
	b.handLimit=13
	b.bias=0
	var nonzero=0
	var total=0
	var before=r.deal.early_shuffles
	for i in 100:
		b.hand=held.duplicate()
		b.deck=tail.duplicate()
		b.discard=rest.duplicate()
		b.player.mana=6
		b.castReadyMs=0
		b.handReadyMs=0
		b.dealStage=0
		b.dealStreak=2
		r.v_renderHand()
		r.deal.warm(b)
		r.deal.finish()
		var state=b.randomState
		check(r.v_biasText().contains("可能重整牌庫"),"conditional shuffle")
		tick([["select",0],["select",1],["select",2],["select",3],["select",4]])
		check(r.v_biasText().contains("即將重整牌庫"),"planned shuffle")
		check(b.randomState==state and b.deck==tail,"forecast changed deck or RNG")
		r.v_castAt(TARGET.duplicate(),b.hand.slice(0,5))
		var count=b.hand.filter(func(c):return c.element==0).size()
		nonzero+=int(count>0)
		total+=count
		r.deal.finish()
	check(r.deal.early_shuffles-before==100 and nonzero>0,"early shuffle restored fire")
	print("early shuffles ",r.deal.early_shuffles-before," hands with fire ",nonzero," fire total ",total," of 1300")

func advice_check():
	seed(681633)
	r.v_tick({"init":true,"trial":true})
	start(0,9,0)
	b.handLimit=13
	b.player.mana=6
	var foes=[]
	for i in 12:
		var e=enemy(0,99.,640.+(i%3)*122.-(i%2)*240.,390.-(i%4)*48.)
		e.element=i%4
		foes.append(e)
	var alone={}
	var many={}
	var weak={}
	var strong=0
	for n in 250:
		var ids=range(52)
		ids.shuffle()
		ids=ids.slice(0,13)
		ids.sort()
		arrange(ids)
		if r.deal.valuable(b.hand):strong+=1
		for tier in 3:
			var foes2=foes.slice(0,12 if tier==2 else 1)
			for f in foes2:
				f.hp=[5.,100.,100.][tier]
				f.shield=0.
			b.enemies=foes2
			var states=b.randomState
			var g=r.v_recommendedHand(r.v_groupsForFinder(),foes2,r.v_nearest(b.player,foes2))
			check(b.randomState==states,"AI changed RNG")
			var out=[weak,alone,many][tier]
			var kind=g.type if g else "none"
			out[kind]=out.get(kind,0)+1
	check(weak.get("single",0)==250 and strong>100,"unnecessary overkill")
	check(many.get("flush",0)>0 and many.get("house",0)>0,"crowd choice")
	print("strong available ",strong," weak ",weak," solo ",alone," crowd ",many)

func late_echo(suit):
	start(suit,9,0)
	var e=enemy(1,99.,640.,380.)
	var royal=arrange([0,4,8,12,16].map(func(i):return i+suit))
	r.v_castAt(TARGET.duplicate(),royal)
	var f=b.siege.fields[0]
	while f.next<f.end:
		b.time=f.next+.0001
		r.v_tickSiege(0.)
	b.time=f.end-.15
	var cards=arrange([0,4,8,12,20].map(func(i):return i+suit))
	b.randomState=1
	b.spellCombo=true
	r.v_castAt(TARGET.duplicate(),cards)
	check(b.followUps.size()==1 and is_same(f,b.siege.fields[0]),"protected copy queued")
	b.time=f.end+.01
	r.v_tickSiege(0.)
	var hp=e.hp
	var pos=e.y
	b.time+=.25
	r.v_advanceCasts()
	check(b.siege.fields.is_empty() and e.hp<hp and e.y==pos,"late copy resurrected field or lost impact")
	check(b.handsPlayed==2 and b.dealStreak==2,"echo counted")

func emergencies():
	for hazard in ["mortars","volley","rays"]:
		start(0,9,0)
		arrange([0,4,8,12,20])
		b[hazard]=[{}]
		r.v_castAssistedHand()
		check(clear_field() and b.handsPlayed==1 and b.player.mana==3,hazard)
	for unlocked in [false,true]:
		start(0,9,0)
		arrange([2,7,10,15,18])
		b.siege.sand=unlocked
		tick([["select",0],["select",1],["select",2],["select",3],["select",4]])
		b.mortars=[{}]
		r.v_castAssistedHand()
		check(clear_field()==unlocked and b.handsPlayed==int(unlocked),"sand unlock")
	start(0,9,0)
	arrange([0,4,8,12,16])
	r.v_castAssistedHand()
	check(not b.handsPlayed and b.player.mana==6,"empty field")
	tick([["select",0]])
	b.mortars=[{}]
	r.v_castAssistedHand()
	check(b.mortars.size()==1 and not b.handsPlayed,"non-map selection")
	b.mortars.clear()
	tick([["cancel"]])
	b.mortars=[{}]
	b.player.mana=4
	r.v_castAssistedHand()
	check(not b.handsPlayed and b.player.mana==4,"not enough mana")
	b.player.mana=5
	b.castReadyMs=r.v_playClockMs()+1000.
	r.v_castAssistedHand()
	check(not b.handsPlayed and b.mortars.size()==1,"cooldown")
	b.castReadyMs=0
	r.v_pickAffordableGroup()
	check(r.v_handType(r.v_chosenCards.call())=="royal","finder")
	r.v_castAssistedHand()
	check(b.handsPlayed==1 and not b.player.mana and clear_field(),"royal interception")

func recovery_check():
	start(0,9,0)
	for i in 3:r.v_castAt({"x":640.,"y":290.},arrange([0,4,8,12,20]))
	r.v_castAt({"x":640.,"y":290.},arrange([0]))
	check(b.dealStage==1 and b.dealRecovery==1,"half step")
	tick([["select",0],["cancel"]])
	var saved=r.v_persist()
	r.v_tick({"init":true,"saved":saved,"trial":true})
	r.v_resumeSlot()
	b=r.v_game
	check(b.dealStage==1 and b.dealRecovery==1,"resume half step")
	r.v_castAt({"x":640.,"y":290.},arrange([0,4,8,12,20]))
	check(b.dealStage==2 and not b.dealRecovery,"interrupt recovery")
	for i in 4:
		r.v_castAt({"x":640.,"y":290.},arrange([0,1]))
		check(b.dealStage==[2,1,1,0][i],"two ordinary hands to recover")
	check(not b.dealRecovery and not b.dealStreak,"fully recovered")
	b.erase("dealRecovery")
	b.dealStage=1
	r.v_castAt({"x":640.,"y":290.},arrange([0]))
	check(b.dealStage==1 and b.dealRecovery==1,"PC7 counter migration")

func run():
	seed(681633)
	r.v_tick({"init":true,"trial":true})
	for role in 4:
		for hz in [30,60,120]:
			for royal in [false,true]:
				for combo in [false,true]:
					example(hz,role,royal,combo)
		for auto in [true,false]:last_bolt(role,auto)
	print("48 wind / 8 final arrow scenarios")
	for suit in 4:late_echo(suit)
	emergencies()
	recovery_check()
	tail_fire()
	advice_check()
	r.release_run()
	print("PC8 checks failed ",errors)
	quit(int(errors>0))
