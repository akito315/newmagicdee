extends "pc6.gd"
func run():
	seed(681633)
	r.v_tick({"init":true,"trial":true})
	for k in [13]:
		start(0,9,0)
		b.randomState=687344
		b.handLimit=k
		b.deck=r.v_freshDeck()
		b.discard=[]
		b.hand=[]
		var key="early_shuffles" if r.deal.get("early_shuffles")!=null else "forced_deals"
		var before=r.deal.get(key)
		var streak=0
		var series=[0,0,0,0,0,0,0,0]
		var reached=[0,0,0,0,0]
		var won=[0,0,0,0,0]
		var total=0
		for i in 12000:
			var lvl=b.get("dealStage",0)
			r.v_drawHand()
			var high=r.deal.valuable(b.hand)
			reached[lvl]+=1
			won[lvl]+=int(high)
			total+=int(high)
			streak=streak+1 if high else 0
			if streak>0:series[mini(streak,7)]+=1
			r.deal.advance(b,"flush" if high else "single")
			var mask=0
			for c in b.deck+b.hand+b.discard:mask|=1<<c.id
			check(mask==(1<<52)-1 and b.hand.size()==k and b.deck.size()+b.discard.size()==52-k,"missing")
			r.v_replaceHand()
		print("actual ",k," / 12000 ", total," reached ",reached," high ",won," early ",r.deal.get(key)-before," streaks ",series)
	r.release_run()
	print("errors ",errors)
	quit(int(errors>0))
