extends "pc6.gd"
const Market=preload("res://bazaar.gd")
const InputMapPC=preload("res://fortress.gd")
const Wild=preload("res://masks.gd")
func cards():
	for role in 4:
		var view=tick([["start",role]])
		b=r.v_game
		check(b.handLimit==8 and b.hand.size()==8 and b.deck.size()==46,"opening")
		check(b.seals==0,"no free seals")
		tick([["choice",0]])
		var original=b.handLimit
		r.v_collect({"gold":0,"xp":2800})
		check(b.level>=10 and b.handLimit==original,"no XP growth")
		for w in 60:
			b.wave=w
			Market.grant(b)
			Market.grant(b)
			check(b.handLimit==original and b.seals==mini(3,int((w+1)/5)),"milestone")
		check(view.gold==0,"run money")
	for size in range(8,14):
		start(0,size,0)
		b.handLimit=size
		for i in 3:check(r.part_displayReward_209268(r.v_rewards[52+i])==(size+i+1<=13),"excluded oversize")
	start(0,8,0)
	var visible=b.hand.duplicate()
	r.inscribe(5,2)
	check(b.handLimit==11 and b.hand.size()==11 and visible.all(func(c):return c in b.hand),"growth keeps hand")
	r.inscribe(4,1)
	r.inscribe(2,0)
	check(b.handLimit==13 and b.hand.size()==13,"hard cap")
	for i in 13:
		check(InputMapPC.card_slot([KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_R,KEY_T,KEY_Y][i])==i,"row")
		check(InputMapPC.card_slot([KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4,KEY_KP_5,KEY_KP_6,KEY_KP_7,KEY_KP_8,KEY_KP_9,KEY_KP_0,KEY_KP_DIVIDE,KEY_KP_MULTIPLY,KEY_KP_SUBTRACT][i])==i,"numpad")
	print("Four roles, XP, 60 charges, capacity filters, both keyboards")

func wild():
	for spec in [[[1,52],"pair"],[[1,2,52],"triple"],[[1,2,3,52],"four"],[[0,4,8,16,52],"royal"],[[1,5,10,12,52],"straight"],[[2,6,14,42,52],"flush"],[[1,2,6,7,52],"house"],[[1,2,6,52],null],[[52],null],[[5,53],null]]:
		start(0,8,0)
		var selected=arrange(spec[0])
		var match_id=(1<<spec[0].size())-1
		check(r.v_handType(selected)==spec[1],"match "+str(spec))
		check(r.v_groupsForHand().any(func(h):return h.mask==match_id)==(spec[1]!=null),"wild mask "+str(spec))
		if spec[1]!=null:
			for i in selected.size():tick([["select",i]])
			check(tick().type==spec[1],"preview "+str(spec))
			enemy(1,99.,640.,375.)
			tick([["aim"],["cast"]],640,380)
			check(b.handsPlayed==1 and b.hand.size()==8,"cast "+str(spec))
			for i in 18:tick([],640.,300.,.033)
			check(b.hand.size()+b.deck.size()+b.discard.size()==54,"physical cards")
	for ids in [[53],[52,53]]:
		start(0,8,0)
		var targets=[enemy(1,99.),enemy(1,99.),enemy(1,99.)]
		r.v_attack(targets[0],PI/2,[0])
		var chosen=arrange(ids)
		for i in ids.size():tick([["select",i]])
		check(tick().joker==2,"black preview")
		tick([["aim"],["cast"]],640,40)
		check(b.player.mana==6-ids.size() and clear_field() and b.handsPlayed==1,"absorb")
		check(targets[0].hp<100000 and (targets[2].hp<100000)==(ids.size()==2),"counter targets")
		check(b.discard.size()==8,"redraw all")
	print("Red wildcard, black absorption, twin cast")

func economy():
	var seen={}
	for role in 4:
		start(0,8,role)
		check(r.v_rewards.size()==72 and r.v_rewards.all(func(o):return o.category>=0),"catalog")
		for n in 85:
			b.market={}
			b.randomState=2461+n*37+role*690128
			Market.stock(r)
			var packs=b.market.packs
			check(packs.size()==2 and packs[0].family!=packs[1].family,"pack diversity")
			for p in packs:
				seen[p.family*3+p.grade]=true
				check(p.cards.size()==(3 if p.grade==0 else 5),"pack count")
				for card in p.cards:check(r.v_rewards[card.id].category==p.family and Market.valid(r,card),"category")
	print("Distinct packs ",seen.size())
	check(seen.size()==24,"full pack coverage")
	start(0,8,0)
	b.gold=700
	var profile=r.v_academyProfile.duplicate(true)
	tick([["shop"]])
	var old=b.market.duplicate(true)
	tick([["market",20]])
	check(not b.get("draft") and b.gold==700,"seals required")
	tick([["pause"],["shop"]])
	check(b.market==old,"no reroll on open")
	b.seals=1
	b.gold=0
	tick([["market",20]])
	check(not b.get("draft") and b.seals==1,"gold required")
	b.gold=700
	tick([["market",2]])
	check(b.gold==688 and b.market.rerolls==1 and b.market.packs==old.packs,"refresh only items")
	b.market.packs[0]={"family":0,"grade":2,"sold":false,"price":200,"cards":[52,53,54,30,31].map(func(id):return Market.item(r,id))}
	b.handLimit=10
	tick([["market",20]])
	check(b.draft.left==2 and b.gold==488 and b.seals==0,"spend once")
	tick([["market",31]])
	check(b.handLimit==12 and b.draft.left==1 and not b.draft.cards.any(func(c):return c.id==54),"refilter")
	var raw=r.v_persist()
	var memory=r.v_pack(b)
	r.v_slot={"nodes":memory,"selected":[]}
	r.v_resumeSlot()
	b=r.v_game
	check(r.v_mode=="shop" and b.draft.left==1 and b.market.packs[0].sold and b.gold==488 and not raw.is_empty(),"resume pack")
	tick([["market",30]])
	check(not b.has("draft") and b.handLimit==13 and b.augments.size()==2,"second pick")
	tick([["market",20]])
	check(b.gold==488 and b.augments.size()==2 and profile==r.v_academyProfile,"no repeat or vault change")
	tick([["market",1],["market",0],["pause"],["pause"],["order",0],["order",1]])
	check(b.augments[0].name=="擴充牌匣","socket order")
	print("Pack cost, no reopen reroll, double pick, resume, vault, reorder")
func lobs():
	for skin in [1,7,11]:
		for stop in [0,1,2]:
			start(0,8,0)
			b.wave=7
			var e=enemy(skin,0.,357.,115.)
			e.aimAngle=r.lock_target(e)
			check(r.volley_offsets(e).is_empty(),"marked lob has no fake fan")
			r.v_attack(e)
			check(b.mortars.size()==1 and b.mortars[0].get("gate",false),"gate targeting")
			b.time+=1.6
			r.v_updateVolleys()
			check(b.gate==100,"warning")
			if stop==1:r.v_castAt(TARGET,arrange([0,4,8,12,20]))
			if stop==2:b.siege.fence=80
			b.time+=.25
			r.v_updateVolleys()
			check((b.gate<100)==(stop==0) and not b.mortars,"intercept gate")
			if stop==2:check(b.siege.fence<80,"fort absorbs")
	print("Three siege sources, warning, impact, interception and map dispel")

func distribution():
	start(0,8,0)
	var all_cards=r.v_freshDeck()
	all_cards.sort_custom(func(a,c):return a.id<c.id)
	for bias in [null,2]:
		for prefix in [[],[52],[53],[52,53]]:
			var fixed=prefix.map(func(i):return all_cards[i])
			var pool=[0,1,2,4,5,8,10,12,16,21,52,53].filter(func(i):return i not in prefix).map(func(i):return all_cards[i])
			var total=0.
			var high=0.
			for mask in (1<<pool.size()):
				var hand=fixed.duplicate()
				for i in pool.size():
					if mask&(1<<i):hand.append(pool[i])
				if hand.size()!=6:continue
				var valid=r.v_listLegalGroups(hand).any(func(q):return q.type in ["flush","royal","house","four"])
				check(valid==r.deal.valuable(hand),"high mask")
				var idx=pool.find(all_cards[2])
				var w=1.
				if bias!=null:
					var other=pool.size()-2
					var n=6-fixed.size()
					var a=1.
					var one=0.
					for k in n:
						one=one*(other-k+1)*13./((other-k+1)*13.+21.)+a*42./((other-k)*13.+42.)
						a*=(other-k)*13./((other-k)*13.+42.)
					var j=hand.filter(func(c):return c.id<52 and c.element==2).size()
					w=[a,one,1.-a-one][j]/(r.deal.Plan.combinations(2,j)*r.deal.Plan.combinations(other,n-j))
				total+=w
				if valid:high+=w
			var hand=fixed+pool.slice(0,6-fixed.size())
			var plan=r.deal.plan_for(hand,pool.slice(6-fixed.size()),fixed.size(),bias)
			check(absf(plan.natural-high/total)<.00001,"exact mask probability %s %f %f"%[str(prefix),plan.natural,high/total])
	print("Exact weighted draw including forced masks")
func run():
	seed(7426)
	r.v_tick({"init":true,"trial":true})
	cards()
	wild()
	economy()
	lobs()
	distribution()
	print("PC11 failures ",errors)
	r.release_run()
	quit(int(errors>0))
