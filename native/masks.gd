extends RefCounted
# Only projections are changed. The two physical IDs live in every deck,
# checkpoint and discard pile exactly once.
const RED=52
const BLACK=53

static func physical(id:int):
	return {"id":id,"joker":true,"rank":3,"element":2}

static func black(cards:Array)->bool:
	return cards.size()<=2 and cards.any(func(c):return c.id==BLACK)

# Use the highest legal run, then a flush, or the missing rank in a set.
# Never represent a second copy of a physical card already in the cast.
static func complete(base:Array):
	var n=base.size()
	if n==0 or n>4:return null
	var ranks=0
	var suits=0
	var low=16
	var high=0
	var distinct=0
	var repeats=0
	for c in base:
		var bit=1<<int(c.rank)
		if ranks&bit:repeats|=bit
		else:distinct+=1
		ranks|=bit
		suits|=1<<int(c.element)
		high=maxi(c.rank,high)
		low=mini(c.rank,low)
	var rank=low
	var suit=0
	var kind=""
	if distinct==1 and n<4:
		while suits&(1<<suit):suit+=1
		kind=["","pair","triple","four"][n]
	elif n==4:
		if distinct==4 and high<=14 and high-low<=4:
			rank=mini(14,low+4)
			while ranks&(1<<rank):rank-=1
			suit=base[0].element
			kind="royal" if (suits&(suits-1))==0 else "straight"
		elif distinct>2 and (suits&(suits-1))==0:
			suit=base[0].element
			rank=15
			while ranks&(1<<rank):rank-=1
			kind="flush"
		elif distinct<=2:
			kind="house" if (repeats&(repeats-1))!=0 else "four"
			rank=high if repeats&(1<<high) else low
			if distinct==1:rank=15 if high!=15 else 14
			var used=0
			for c in base:
				if c.rank==rank:used|=1<<int(c.element)
			while used&(1<<suit):suit+=1
	if not kind:return null
	return {"id":RED,"rank":rank,"element":suit,"wild":kind}

static func resolve(cards:Array)->Array:
	if cards.is_empty() or cards.size()>5:return cards
	if not cards.any(func(c):return c.id in [52,53]):return cards
	if cards.any(func(c):return c.id==BLACK):return cards
	var base=[]
	for c in cards:
		if c.id!=RED:base.append(c)
	if base.size()==cards.size():return cards
	var copy=complete(base)
	if not copy:return cards
	base.append(copy)
	return base

static func groups(hand:Array,ordinary:Callable)->Array:
	var normal=[]
	var bits=[]
	var red=0
	var dark=0
	for i in hand.size():
		match int(hand[i].id):
			RED:red=1<<i
			BLACK:dark=1<<i
			_:
				bits.append(1<<i)
				normal.append(hand[i])
	var list=ordinary.call(normal)
	if normal.size() and bits.back()!=(1<<(normal.size()-1)):
		for g in list:
			var mask=0
			for i in bits.size():
				if g.mask&(1<<i):mask|=bits[i]
			g.mask=mask
	if dark:
		list.append({"mask":dark,"size":1,"type":"single","special":true})
		if red:list.append({"mask":red|dark,"size":2,"type":"pair","special":true})
	if red:
		var n=normal.size()
		for i in n:
			var a=normal[i]
			append_wild(list,red|bits[i],[a])
			for j in range(i+1,n):
				var b=normal[j]
				var ij=red|bits[i]|bits[j]
				if a.rank==b.rank:append_wild(list,ij,[a,b])
				for k in range(j+1,n):
					var c=normal[k]
					if a.rank==b.rank and a.rank==c.rank:append_wild(list,ij|bits[k],[a,b,c])
					for l in range(k+1,n):
						append_wild(list,ij|bits[k]|bits[l],[a,b,c,normal[l]])
	return list

static func append_wild(out:Array,mask:int,base:Array):
	var c=complete(base)
	if c:out.append({"mask":mask,"type":c.wild,"size":base.size()+1,"wild":c})

static func unleash(r,cards:Array):
	var game=r.v_game
	var dual=cards.size()==2
	var p=game.player
	var n=game.bullets.size()+game.mortars.size()+game.volley.size()+game.get("rays",[]).size()
	var name="雙王夜宴" if dual else "黑王反噬"
	r.v_stopMouseAim()
	r.v_startCastRecovery(.23)
	p.mana-=cards.size()
	game.handsPlayed+=1
	var critical=r.Weave.prepare(r,"joker")
	p.castAt=game.time
	p.poseKind="card"
	p.castMask=15 if dual else 10
	p.castMapOnly=true
	game.firstCast=true
	r.v_dispelBarrage()
	var foes=game.enemies.filter(func(e):return e.hp>0)
	foes.sort_custom(func(a,b):return a.y>b.y)
	var buffs=game.get("runes",{})
	var cap=12 if buffs.has("void") else 6
	var power=(86 if dual else 18)+mini(n,cap)*(16 if buffs.has("void") else 10)
	if critical:power*=2
	if buffs.has("stars") and n>=2:r.Weave.record(game,"夜星瓶","mp",minf(p.maxMana-p.mana,mini(2,int(n/2))))
	if buffs.has("ward") and n>0:r.Weave.record(game,"鴉羽王盾","gate",minf(100-game.gate,mini(5,n)))
	if dual and buffs.has("throne"):r.Weave.record(game,"雙王同座")
	if buffs.has("void") and n>0:r.Weave.record(game,"深淵笑面")
	if buffs.has("stars"):p.mana=mini(p.maxMana,p.mana+mini(2,int(n/2)))
	if buffs.has("ward") and n>0:game.gate=mini(100,game.gate+mini(5,n))
	if dual and buffs.has("throne"):power*=2
	var hits=[]
	for i in mini(3,game.augments.size()):
		if r.Bazaar.family(game.augments[i].name)==7:
			power*=1.+[.04,.06,.1][i]
			hits.append(i)
			r.Weave.record(game,game.augments[i].name,"link",1)
	if hits:
		game.runePulse={"time":game.time,"slots":hits}
		if hits.size()==3:p.mana=minf(p.maxMana,p.mana+1)
	var count=foes.size() if dual else mini(foes.size(),1+mini(cap,n)+(3 if buffs.has("mirror") else 0))
	if not dual and buffs.has("mirror") and count>1+mini(cap,n):r.Weave.record(game,"千面魔鏡")
	game.maskFlash={"time":game.time,"dual":dual,"count":n}
	var factor=game.power*r.v_multiplier.call()
	for i in count:
		var e=foes[i]
		if i<8:r.v_queueBattleSpell(p,e,"pair",3,p.castMask,true,46.)
		r.v_registerContact(e,p.castMask,false,true,false)
		r.Weave.activate(r,e,0,"joker",critical)
		r.v_strike(e,roundi(power*factor),"#cdb5ff",1,name,true)
	r.v_castIceBook(cards)
	r.v_animateHandRelease("pair" if dual else "single",cards)
	r.v_audio("phase")
	r.v_audio("cast",1.,3)
	r.v_showNotice("%s   ·   吞噬 %d   /   反擊 %d"%[name,n,count],1.6)
	r.deal.advance(game,"single")
	r.finish_deal()
	r.v_audio("draw")
