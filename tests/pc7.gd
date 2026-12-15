extends "pc6.gd"

func indexed():
	start(0,9,0)
	b.handLimit=13
	var cases=[range(0,52,4),range(13),[51,0,1,2,5,6,8,9,12,16,20,24,28]]
	for n in 7:
		var ids=range(52)
		ids.shuffle()
		cases.append(ids.slice(0,13))
	var total=0
	for ids in cases:
		arrange(ids)
		var groups=r.v_groupsForFinder()
		var indexed_masks={}
		for group in groups:
			indexed_masks[group.mask]=group.type
		check(groups.size()==indexed_masks.size(),"duplicate finder entry")
		for mask in range(1,1<<13):
			var cards=[]
			for j in 13:
				if mask&(1<<j):cards.append(b.hand[j])
				if cards.size()>5:break
			if cards.size()>5:continue
			var expected=r.v_handType(cards)
			check(indexed_masks.get(mask)==expected,"finder mask %d"%mask)
			total+=1
	print("Compared ",total," subsets to cast legality")

func overlay(suit):
	start(suit,9,0)
	var royal=arrange([0,4,8,12,16].map(func(i):return i+suit))
	var e=enemy(1,99.,640.,375.)
	e.element=(suit+2)%4
	r.v_castAt(TARGET.duplicate(),royal)
	var f=b.siege.fields[0]
	b.time+=1.1
	b.playElapsedMs+=1100
	r.v_tickSiege(0.)
	var normal=arrange([20,24,28,32,44].map(func(i):return i+suit))
	var preview=tick([["select",0],["select",1],["select",2],["select",3],["select",4]])
	check(preview.hint.contains("追擊一次") and preview.fields[0][4],"protected field preview")
	check(is_equal_approx(preview.fields[0][2],DURATIONS[suit]*2-1.1),"remaining time")
	r.v_attack(e,PI/2,[0])
	var hp=e.hp
	var state=f.duplicate(true)
	r.v_castAt(TARGET.duplicate(),normal)
	check(b.siege.fields.size()==1 and is_same(f,b.siege.fields[0]) and f==state,"field retained")
	check(clear_field() and b.player.mana==3 and hp>e.hp,"bonus hit and clear")
	hp=e.hp
	b.time+=.4
	r.v_tickSiege(0.)
	check(hp==e.hp,"no extra pulse")
	b.time=f.end
	r.v_tickSiege(0.)
	check(b.siege.fields.is_empty(),"original expiry")
	print("Preserved ",KINDS[suit]," until ",f.end)

func wind_clear(royal):
	start(3,9,0)
	var hand=arrange([3,7,11,15,19 if royal else 23])
	var shooter=enemy(1,99.,560.,338.)
	var thrower=enemy(7,99.,530.,308.)
	var caster=enemy(11,99.,720.,388.)
	var expiry=8 if royal else 4
	for i in expiry+1:
		r.v_attack(shooter,PI/2,[0])
		r.v_attack(thrower,PI/2)
		r.v_attack(caster,PI/2)
		b.rays=[{"start":b.time,"x":640.,"mask":1,"r":5}]
		check(not clear_field(),"incoming attacks")
		if not i:r.v_castAt(TARGET.duplicate(),hand)
		else:
			b.time+=.99
			r.v_tickSiege(0.)
			check(not clear_field(),"not permanent invulnerability")
			b.time=5.+i
			r.v_tickSiege(0.)
		check(clear_field()==(i<expiry),"wind pulse "+str(i))
	print("Wind cleanses ",expiry," then stops")

func tails():
	for bias in [null,0,1,2,3]:
		start(0,9,0)
		b.handLimit=13
		b.bias=bias
		b.dealStage=4
		var deck=r.v_freshDeck()
		deck.sort_custom(func(a,c):return a.id<c.id)
		var before=r.deal.early_shuffles
		b.hand=[]
		b.deck=deck.slice(0,13)
		b.discard=deck.slice(13)
		r.v_drawHand()
		check(r.deal.early_shuffles==before+1 and b.discard.is_empty(),"forced tail")
		var ids={}
		for c in b.hand+b.deck:ids[c.id]=true
		check(ids.size()==52 and b.hand.size()==13 and b.deck.size()==39,"physical deck")
		b.hand=[]
		b.deck=deck.slice(0,37)
		b.discard=deck.slice(37)
		r.v_drawHand()
		check(r.deal.early_shuffles==before+1 and b.discard.size()==15,"optional tail")
		# The old tail alone already includes four equal ranks. A
		# prefix-preserving reshuffle cannot possibly draw a low hand.
		b.hand=[]
		b.deck=deck.slice(0,4)
		b.discard=deck.slice(4)
		r.v_drawHand()
		check(r.deal.early_shuffles==before+2,"forced prefix")
		ids.clear()
		for c in b.hand+b.deck:ids[c.id]=true
		check(ids.size()==52 and b.hand.size()==13 and b.deck.size()==39,"combined deck")
	print("Mandatory and optional tails with all conduits")

func advice(element):
	start(0,9,0)
	b.handLimit=10
	arrange([1,2,5,6,9,10,13,14,21,22])
	b.player.mana=3
	var e=enemy(5,99.,640.,411.)
	e.element=element
	for n in 9:
		var other=enemy(0,99.,320.+n*65.,391.-20*(n%2))
		other.element=element
	var initial=b.randomState
	var pick=tick([["find"]])
	var expected="frost" if element==0 else "quake"
	check(pick.type=="flush" and pick.castName==r.field_name(expected,false),"assist counter")
	check(b.player.mana==3 and b.handsPlayed==0 and b.randomState==initial and e.hp==100000.,"suggestion must be read-only")
	var cycle=tick([["find"]])
	check(pick.hintCards!=cycle.hintCards,"finder cycles")
	tick([["cancel"]])
	r.v_castAssistedHand()
	check(b.siege.fields.size()==1 and b.siege.fields[0].kind==expected,"assisted cast")
	print("Counter for ",element," = ",expected)

func old_quake():
	start(2,9,0)
	var cards=arrange([2,6,10,14,18])
	var e=enemy(1,99.,640.,320.)
	r.v_castAt(TARGET.duplicate(),cards)
	b.siege.fields[0].erase("rising")
	var saved=r.v_persist()
	r.v_tick({"init":true,"saved":saved,"trial":true})
	r.v_resumeSlot()
	b=r.v_game
	e=b.enemies[0]
	var f=b.siege.fields[0]
	var hp=e.hp
	b.time=f.start+1.
	r.v_tickSiege(0.)
	check(absf(hp-e.hp-68.*f.power*r.v_spellAffinity(f.weights,e))<.0001,"old quake on resume")
	print("PC6 earth damage on resume preserved")

func run():
	seed(681633)
	r.v_tick({"init":true,"trial":true})
	check(r.field_name("frost",false)=="暴風雪" and r.field_name("frost",true)=="凜冬天幕","water names")
	indexed()
	for i in 4:overlay(i)
	wind_clear(false)
	wind_clear(true)
	tails()
	advice(0)
	advice(1)
	old_quake()
	r.release_run()
	print("PC7 checks failed ",errors)
	quit(int(errors>0))
