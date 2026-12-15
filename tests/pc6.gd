extends "pc5.gd"

const TARGET={"x":640.,"y":45.}
const KINDS=["fire","frost","quake","gale"]
const DURATIONS=[5.,5.,2.5,4.]
const POWER=[7.,3.,14.,6.]

func arrange(ids):
	var deck=r.v_freshDeck()
	deck.sort_custom(func(a,c):return a.id<c.id)
	var cards=ids.map(func(i):return deck[i])
	b.hand=(cards+deck.filter(func(c):return c not in cards)).slice(0,b.handLimit)
	b.deck=deck.filter(func(c):return c not in b.hand)
	b.discard=[]
	b.player.mana=6
	b.castReadyMs=0
	b.handReadyMs=0
	r.v_renderHand()
	return cards

func field(suit,royal):
	start(suit,9,0)
	var cards=arrange([0,4,8,12,16 if royal else 20].map(func(j):return j+suit))
	var e=enemy(0,99.,640.,381.)
	e.element=(suit+2)%4
	# Match the post-cast Tier bonus of a royal while leaving rank at +0%.
	if not royal:b.tier.points=7
	e.shield=0
	r.v_attack(e,PI/2,[0])
	var preview=tick([["select",0],["select",1],["select",2],["select",3],["select",4]])
	var duration=DURATIONS[suit]*(2 if royal else 1)
	var label=r.field_name(KINDS[suit],royal)
	check(preview.castName==label and preview.hint.contains(str(duration).trim_suffix(".0")),"preview "+label)
	r.v_castAt(TARGET,cards)
	check(b.siege.fields.size()==1 and b.casts.is_empty() and clear_field(),"one field and clear "+label)
	check(b.player.mana==(1 if royal else 3),"MP")
	var f=b.siege.fields[0]
	check(f.kind==KINDS[suit] and f.royal==royal and f.end-f.start==duration,"duration "+label)
	var normalizer=f.power*r.v_spellAffinity(f.weights,e)
	check(abs(normalizer-1.1)<.000001,"unmatched Tier/rank/affinity "+label)
	var total=0.
	var kill=-1
	var hits=[]
	for i in range(ceili(duration)):
		b.time=f.start+i
		r.v_tickSiege(0.)
		r.v_tickSiege(0.)
		var damage=(100000.-e.hp)/normalizer-total
		hits.append(snappedf(damage,.01))
		var want=POWER[suit]*(2 if royal else 1)*(1.+.8*i/(duration-1) if suit==0 else 1.)
		if suit==2:want=([28.,36.,44.,52.,60.] if royal else [14.,22.,30.])[i]
		check(abs(damage-want)<.00001 and f.pulsesDone==i+1,label+" pulse "+str(i))
		total+=damage
		if 100000.-e.hp>=15. and kill<0:kill=i
		if suit==3:check(e.x==640. and e.y==381.-20.*(i+1),"wind direction")
	b.time=f.end
	r.v_tickSiege(.01)
	check(f.pulsesDone==ceili(duration) and b.siege.fields.is_empty(),"expiry "+label)
	print(label," power ",normalizer," base pulses ",hits," total ",snappedf(total,.001)," neutral 15 HP kill time ",kill)
	return total

func streak():
	start(0,9,0)
	var kinds=["flush","house","four","royal","flush","four","house","single","pair","triple","straight","royal","pair"]
	var hands=[[0,4,8,12,20],[0,1,2,4,5],[0,1,2,3],[0,4,8,12,16],[0],[0,1],[0,1,2],[0,5,10,15,16]]
	var indexes=[0,1,2,3,0,2,1,4,5,6,7,3,5]
	var expected=[0,0,1,2,3,4,4,3,2,1,0,0,0]
	for i in indexes.size():
		var cards=arrange(hands[indexes[i]])
		check(r.v_handType(cards)==kinds[i],"test fixture")
		if i==2:
			tick([["select",0],["cancel"]])
			b.player.mana=0
			r.v_castAt({"x":610.,"y":291.},cards)
			b.player.mana=6
			r.v_castAt(TARGET,[b.hand[0],b.hand[4]])
			check(b.dealStreak==2 and b.handsPlayed==2,"failed hand changed streak")
		r.v_castAt({"x":610.,"y":291.},cards)
		check(b.dealStage==expected[i] and b.handsPlayed==i+1,"stage "+str(i))
		r.v_castAt({"x":610.,"y":291.},b.hand.slice(0,1))
		check(b.handsPlayed==i+1,"cooldown")
		if i==3:
			var saved=r.v_persist()
			r.v_tick({"init":true,"saved":saved,"trial":true})
			r.v_resumeSlot()
			b=r.v_game
			check(b.dealStage==2 and b.siege.fields[-1].royal,"resume")
	check(b.dealStreak==0,"streak reset")
	var cast=start(1,9,0)
	b.spellCombo=true
	r.v_addClones(1)
	b.randomState=1
	r.v_castAt(TARGET,cast)
	check(b.siege.clones.size()==1 and not b.followUps.is_empty(),"clone and follow up fixture")
	b.time+=1.
	r.v_advanceCasts()
	check(b.followUps.is_empty() and b.dealStreak==1 and b.handsPlayed==1,"copy counted")
	print("Mixed streak, recovery, cooldown, save, clone and follow up checked")

func wind():
	var hand=start(3,9,0)
	var ground=enemy(0,99.,640.,372.)
	var air=enemy(2,99.,580.,358.)
	var boss=enemy(5,99.,530.,383.)
	var edge=enemy(0,99.,605.,30.)
	edge.y=r.v_groundStart(edge)+2.
	var rock=enemy(0,99.,r.v_terrainX(767),178.)
	r.v_castAt(TARGET,hand)
	check(ground.y==352. and air.y==348. and boss.y==376.,"ground, air, boss")
	check(edge.y==r.v_groundStart(edge) and rock.y>=172.,"north boundary, ridge")
	r.v_setMode("pause")
	for j in 15:tick([],640.,300.,.1)
	check(b.time==5. and ground.y==352.,"pause")
	r.v_setMode("playing")
	b.enemies=[ground]
	ground.shooter=false
	ground.speed=0.
	b.siege.nextAuto=999.
	tick([["select",0]])
	for j in 15:tick([],640.,300.,.1)
	check(abs(b.time-5.75)<.001 and ground.y==352.,"slow selection")
	tick([["select",0]])
	b.speedFactor=2
	for j in 4:tick([],640.,300.,.1)
	check(abs(b.time-6.55)<.001 and ground.y==332.,"speed x2")
	print("Wind and game clock checked ",b.time," ",ground.y)

func gate_time(suit,royal=false):
	start(0,9,0)
	var e=enemy(0,99.,640.,361.)
	e.merge({"speed":40.,"shooter":false,"breacher":false,"entrant":false,"element":1,"siegeTime":null},true)
	var gate=b.gate
	if suit>=0:
		var cards=arrange([0,4,8,12,16 if royal else 20].map(func(j):return j+suit))
		r.v_castAt(TARGET,cards)
	for j in 900:
		r.v_update(1./60.)
		if b.gate<gate:return snappedf(b.time-5.,.01)
	return -1.

func legacy():
	var hand=start(0,9,0)
	r.v_castAt(TARGET,hand)
	var f=b.siege.fields[0]
	for key in ["pulsesDone","royal"]:f.erase(key)
	for key in ["dealStreak","dealStage"]:b.erase(key)
	f.end=f.start+6.
	var saved=r.v_persist()
	r.v_tick({"init":true,"saved":saved,"trial":true})
	r.v_resumeSlot()
	b=r.v_game
	f=b.siege.fields[0]
	b.time=f.start+5.
	r.v_tickSiege(.01)
	check(f.legacy and f.pulsesDone==5 and f.end==11.,"legacy fire")
	r.deal.advance(b,"royal")
	check(b.dealStreak==1 and b.dealStage==0,"legacy streak")
	print("Legacy checkpoint carries active field")

func recycle():
	var timings=[]
	var trials=0
	for bias in [null,0,1,2,3]:
		start(0,9,0)
		b.handLimit=13
		b.dealStage=4
		b.bias=bias
		for j in 20:
			r.deal.warm(b)
			r.deal.finish()
			var old=b.deck.duplicate() if b.deck.size()<13 else []
			var t=Time.get_ticks_usec()
			r.v_replaceHand()
			r.v_drawHand()
			timings.append(Time.get_ticks_usec()-t)
			var mask=0
			for c in b.deck+b.hand+b.discard:mask|=1<<c.id
			check(b.hand.size()==13 and mask==(1<<52)-1 and b.deck.size()+b.discard.size()==39,"deck IDs")
			for c in old:check(c in b.hand,"tail missing")
			if r.deal.last_natural>=0.:trials+=1
	timings.sort()
	print("13 card complete replacement + draw us p50/p95/max ",[timings[50],timings[95],timings[-1]]," baseline high ",trials)

func run():
	seed(681633)
	r.v_tick({"init":true,"trial":true})
	for s in 4:
		var normal=field(s,false)
		var royal=field(s,true)
		check(abs(royal/normal-(10./3. if s==2 else 4.))<.0001,"field ratio")
	streak()
	legacy()
	wind()
	var arrival=gate_time(-1)
	check(arrival>0,"baseline arrival")
	for s in 4:
		var a=gate_time(s)
		var c=gate_time(s,true)
		print(KINDS[s]," first gate damage / s ",[arrival,a,c])
		check(a>=arrival and c>=a,"gate encounter")
	recycle()
	print("PC6 checks failed ",errors)
	r.release_run()
	quit(int(errors>0))
