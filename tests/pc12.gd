extends "pc6.gd"
const A=preload("res://atelier.gd")
const M=preload("res://bazaar.gd")

func play(cmd,dt=0.,central=true,rate=.3):
	return r.v_tick({"central":central,"focusRate":rate,"slow":true,"assist":true,"commands":cmd,"x":640.,"y":325.,"dt":dt,"bench":-1})

func resume():
	r.v_persist()
	r.v_resumeSlot()
	b=r.v_game

func keys():
	for role in 4:
		start(0,8,role)
		var now=b.time
		var ids=b.hand.duplicate(true)
		var frame=play([["space"]],.1)
		check(frame.spread and frame.slow and absf(b.time-now-.03)<.00001,"opening focus")
		frame=play([["space"]],.1)
		check(not frame.spread and not frame.slow and absf(b.time-now-.13)<.00001 and ids==b.hand,"close")
		arrange([52,0,4,8,12])
		frame=play([["select",0],["space"]])
		check(not frame.spread and not frame.slow and frame.hand[0][1],"incomplete kept")
		frame=play([["space"],["select",1],["space"]])
		check(frame.aim and frame.slow and b.handsPlayed==0,"aim")
		frame=play([["space"]])
		check(not frame.spread and not frame.slow and b.handsPlayed==1,"space cast")
		b.handReadyMs=0;b.castReadyMs=0
		frame=play([["space"],["select",0],["cancel"]])
		check(not frame.spread and not frame.slow,"cancel")
		start(0,8,role)
		arrange([0,4,8,12,16])
		check(play([["select",0],["space"]],0.,false).aim.size()>0,"classic")
		check(not play([["cast"]],0.,false).slow,"classic cast")
	print("4 roles, central 30%, close, incomplete, aim and cast, classic")

func markets():
	start(0,8,0)
	var stamp=null
	var periods=0
	var initial
	b.gold=90000
	for w in 60:
		b.wave=w
		M.grant(b)
		play([["shop"]])
		if w%3==0:
			periods+=1
			check(b.market.rerolls==0 and b.market.wave==w and b.shopStock.wave==w,"refresh")
			play([["market",2]])
			stamp=b.market.duplicate(true)
			initial=b.shopStock
		else:check(b.market==stamp and is_same(initial,b.shopStock),"stock persisted")
		play([["pause"]])
		check(b.seals==mini(3,int((w+1)/5)),"seals independent")
	check(periods==20 and b.gold==90000-20*12,"paid refresh")
	start(0,8,0)
	b.wave=2
	b.gold=620
	play([["shop"],["market",3],["atelier",["buy"]]])
	check(b.newCards.size()==3 and b.gold==580,"payment")
	var offer=b.newCards.duplicate()
	resume()
	check(b.newCards==offer and b.gold==580 and r.v_mode=="shop","saved paid offer")
	play([["atelier",["take",1]],["atelier",["take",1]]])
	check(A.amount(b)==55 and b.deck.any(func(c):return c.id==54 and c.face==offer[1]),"physical add once")
	play([["market",3]])
	var before=b.hand[0]
	var init=before.id
	var fx=before.element
	var money=b.gold
	for op in 4:check(not A.edit(r,op,52,0),"joker")
	check(not A.edit(r,2,init,fx) and money==b.gold,"no payment on failure")
	check(A.edit(r,2,init,(fx+1)%4) and before.element==(fx+1)%4,"transmute")
	check(A.edit(r,1,init,-1) and A.amount(b)==56,"duplicate")
	check(not A.edit(r,1,init,-1),"spent")
	check(A.edit(r,3,init,-1) and before.rank==4,"up")
	check(A.edit(r,0,init,-1) and A.amount(b)==55 and b.hand.size()==8,"remove")
	check(b.gold==money-230 and A.price(b,0)==45,"prices")
	play([["pause"]])
	resume()
	check(A.amount(b)==55 and b.market.spent.size()==4 and A.locate(b,init).is_empty(),"custom resume")
	print("20 batches, gear, augments, seals, four tools, backups")

func gifts():
	var families={}
	for n in [3,5]:
		var seen={}
		for i in 95:
			start(0,8,0)
			b.randomState=43210+76543*i
			b.gold=0
			b.seals=0
			var e=enemy(1,30,650,200)
			e.boss=n==5;e.captain=n==3
			r.v_defeat(e)
			A.note_defeat(b,e)
			check(b.prizes==[n],"once on death")
			play([],.01)
			check(r.v_mode=="shop" and b.get("freePack")==n,"automatic gift")
			var key=8 if b.get("newCards") else b.draft.family
			if not seen.has(key):
				var old=b.get("draft",b.get("newCards")).duplicate(true)
				resume()
				check(r.v_mode=="shop" and b.get("draft",b.get("newCards"))==old,"resume gift")
			seen[key]=true
			if key==8:
				check(b.newCards.size()==n,"star pack count")
				play([["atelier",["take",n-1]]])
				check(A.amount(b)==55,"added")
			else:
				check(b.draft.cards.size()==n and b.draft.left==1,"augment count")
				play([["market",30+n-1]])
				if b.market.get("attune"):play([["market",40]])
				check(b.augments.size()==1,"free upgrade")
			check(b.gold==0 and b.seals==0 and r.v_mode=="playing" and not b.get("freePack"),"free and returned")
		check(seen.size()==9,"every family")
		families[n]=seen.size()
	print("190 captain and boss drops, eligible families ",families)

func physical(i,face):
	return {"id":i,"face":face,"rank":3+int(face/4),"element":face%4}

func copies():
	start(0,8,0)
	var pool=[]
	for key in [0,0,4,4,8,12,16,2,5,6,11,15,19,23]:
		pool.append(physical(54+pool.size(),key))
	var low=0
	for i in range(1<<pool.size()):
		var hand=[]
		for j in pool.size():
			if i&(1<<j):hand.append(pool[j])
		if hand.size()!=6:continue
		if not r.deal.valuable(hand):low+=1
		if i%5:continue
		var groups=r.v_listLegalGroups(hand)
		for q in groups:
			var list=[]
			for j in hand.size():
				if q.mask&(1<<j):list.append(hand[j])
			check(r.v_handType(list)==q.type,"index type")
	var plan=r.deal.plan_for(pool.slice(0,6),pool.slice(6),0,null)
	check(is_equal_approx(plan.low,float(low)),"exact multiset "+str(plan.low)+" vs "+str(low))
	for i in 250:
		var g={"hand":pool.slice(0,6),"deck":pool.slice(6),"dealStage":4}
		r.deal.limit(g,0,r.v_runRandom)
		var ids={}
		for c in g.hand+g.deck:ids[c.id]=true
		check(ids.size()==14 and g.hand.size()==6,"duplicate card conservation")
	print("Multiset exact enumeration, 250 restricted draws, legal groups")

func end_and_growth():
	start(0,8,0)
	b.wave=59
	b.spawned=r.v_waves[59].count
	b.enemies.clear()
	b.prizes=[5]
	b.intermission=b.time-.5
	play([],.01)
	check(r.v_mode=="shop" and b.freePack==5,"last prize before victory")
	if b.get("newCards"):play([["atelier",["take",2]]])
	else:play([["market",32]])
	if b.market.get("attune"):play([["market",40]])
	play([],.04)
	check(r.v_mode=="win","victory after last pack")
	start(0,8,0)
	b.bias=1
	for i in 18:A.add(r,1 if i<5 else i)
	b.handLimit=13
	for i in 55:
		r.v_replaceHand()
		b.dealStage=4
		r.v_drawHand()
		var seen={}
		for c in b.hand+b.deck+b.discard:seen[c.id]=true
		check(seen.size()==72 and b.hand.size()==13 and A.amount(b)==72,"72 physical cards")
		if i==1:resume()
	print("Final reward precedes win. 72 cards with duplication, bias, strong restriction, reload and redraw")

func run():
	seed(53433)
	r.v_tick({"init":true,"trial":true})
	keys()
	markets()
	gifts()
	copies()
	end_and_growth()
	r.release_run()
	print("PC12 failed ",errors)
	quit(int(errors>0))
