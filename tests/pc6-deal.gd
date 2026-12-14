extends SceneTree
# Godot --headless --path native --script /absolute/path/to/tests/pc6-deal.gd
var d=preload("res://deal.gd").new()
var rng=RandomNumberGenerator.new()
var errors=0
const SAMPLES=5000

func check(condition, label):
	if not condition:
		if errors<6:push_error(label)
		errors+=1

func shuffled(cards):
	var a=cards.duplicate()
	for i in range(a.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=a[j]
		a[j]=a[i]
		a[i]=tmp
	return a

func intact(game):
	var mask=0
	for c in game.hand+game.deck:
		mask |= 1<<c.id
	return mask==(1<<52)-1 and game.hand.size()+game.deck.size()==52

func _init():
	rng.seed=681633
	var cards=range(52).map(func(id):return {"id":id,"rank":3+(id>>2),"element":id%4})
	var n=[905753420,6210454250,33442005480,145902727750,529277689360]
	var totals=[3679075400,15820024220,60403728840,206379406870,635013559600]
	for k in range(9,14):
		d.warm({"deck":cards,"handLimit":k,"dealStreak":2})
		d.finish()
		var p=d.plan_for(cards.slice(0,k),cards.slice(k),0,null)
		check(abs(p.natural-n[k-9]/float(totals[k-9]))<1.e-10,"exact "+str(k))
		var counts=[0,0,0,0,0]
		var time=[]
		for i in SAMPLES:
			var a=shuffled(cards)
			var original=a.slice(0,k)
			for stage in 5:
				var g={"hand":original,"deck":a.slice(k),"dealStage":stage}
				var t=Time.get_ticks_usec()
				d.limit(g,0,rng.randf)
				time.append(Time.get_ticks_usec()-t)
				if d.valuable(g.hand):counts[stage]+=1
				if not d.valuable(original) or p.natural<=d.CAPS[stage]:
					check(g.hand==original and g.deck==a.slice(k),"altered natural deal")
				check(intact(g) and g.hand.size()==k,"deck corruption")
		for j in 5:
			check(abs(counts[j]/float(SAMPLES)-minf(d.CAPS[j],p.natural))<.025,"observed cap")
		time.sort()
		print(k," exact ",p.natural," counts ",counts," / ",SAMPLES," deal limit usec p50/p95/p99/max ",[time[time.size()/2],time[time.size()*95/100],time[time.size()*99/100],time.back()])
	var fixed=[0,4,8,12,17,21,26,31].map(func(i):return cards[i])
	var rest=[32,37,42,47].map(func(i):return cards[i])
	var test=d.plan_for(fixed+rest.slice(0,2),rest.slice(2),8,0)
	check(abs(test.natural-(1.-(39./60.)*(26./47.)))<1.e-10,"conduit bias and reshuffle")
	var g={"hand":fixed+rest.slice(0,2),"deck":rest.slice(2),"dealStage":4,"bias":0}
	d.limit(g,8,func():return .99)
	check(g.hand.slice(0,8)==fixed and g.hand.size()==10 and not d.valuable(g.hand),"mandatory tail")
	g.hand=fixed+rest
	g.deck=[]
	d.limit(g,0,rng.randf)
	check(d.forced_deals==1 and g.hand==fixed+rest,"forced")
	for stage in [1,2,3,4]:
		var forced=d.forced_deals
		var draws=0
		for k in range(9,14):
			for j in 40:
				var a=shuffled(cards)
				# All draws from one complete deck, followed by its reshuffle.
				while a.size()>=k:
					draws+=1
					g={"hand":a.slice(0,k),"deck":a.slice(k),"dealStage":stage}
					d.limit(g,0,rng.randf)
					a=g.deck
				draws+=1
				var pool=shuffled(cards.filter(func(c):return c not in a))
				g={"hand":a+pool.slice(0,k-a.size()),"deck":pool.slice(k-a.size()),"dealStage":stage}
				d.limit(g,a.size(),rng.randf)
				check(intact(g) and g.hand.slice(0,a.size())==a,"recycle")
		print("stage ",stage," forced ",d.forced_deals-forced," / ",draws)
	print("Draw checks failed ",errors)
	quit(int(errors>0))
