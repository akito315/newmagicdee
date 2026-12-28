extends RefCounted
# A face indexes the existing engraving. id remains unique for the lifetime
# of this run, including across a re-engraving, a discard and a resume.
const Market=preload("res://bazaar.gd")
const TOOLS=["斷章銀剪","雙生魔鏡","四輝稜鏡","鎏金羽筆"]
const COST=[30,100,60,40]
const VERBS=["移除一張普通牌","複製一張普通牌","轉換一張牌的元素","提升一級點數"]
const SIGNS=["火","水","土","風"]
const RANKS=["3","4","5","6","7","8","9","10","J","Q","K","A","2"]
const PACK_COST=40
const FLOOR_SIZE=30

static func face(c):
	return c.get("face",c.id)

static func title(id):
	return SIGNS[id%4]+" "+RANKS[int(id/4)] if id<52 else ("紅王" if id==52 else "黑王")

static func period(wave):
	return Market.period(wave)

static func make_cards(r,n):
	var faces=range(52)
	r.v_shuffle(faces)
	return faces.slice(0,n)

static func stock(r):
	var m=r.v_game.market
	if not m.has("booster"):
		m.booster=make_cards(r,3)
		m.spent=[]
		r.v_pendingSave=true

static func amount(g):
	return g.deck.size()+g.discard.size()+g.hand.size()

static func add(r,key):
	var g=r.v_game
	var id=g.get("nextPhysical",54)
	g.nextPhysical=id+1
	var card={"id":id,"face":key,"element":key%4,"rank":3+int(key/4)}
	# Insert out of sight, with a uniform position even without a conduit.
	g.deck.insert(floori(r.v_runRandom()*(g.deck.size()+1)),card)
	r.deal.warm(g)

static func valid_target(g,op,c):
	if c.id in [52,53]:return false
	if op==0:return amount(g)>FLOOR_SIZE
	if op==3:return c.rank<15
	return true

static func price(g,op):
	return COST[op]+(15*g.get("cuts",0) if op==0 else 0)

static func available(g,op):
	if op in g.market.spent:return false
	for card in g.deck+g.discard+g.hand:
		if valid_target(g,op,card):return true
	return false

static func locate(g,id):
	for row in [g.deck,g.discard,g.hand]:
		for c in row:
			if c.id==id:return [row,c]
	return []

# Payment and consumption are one transaction, only on a valid confirmation.
static func edit(r,op,id,suit):
	var g=r.v_game
	if op not in range(4) or not available(g,op) or g.gold<price(g,op):return false
	var where=locate(g,id)
	if not where or not valid_target(g,op,where[1]):return false
	var pile=where[0]
	var c=where[1]
	if op==2 and (suit not in range(4) or c.element==suit):return false
	var held=is_same(pile,g.hand)
	var text=title(face(c))
	g.gold-=price(g,op)
	g.market.spent.append(op)
	match op:
		0:
			pile.erase(c)
			g.cuts=g.get("cuts",0)+1
			if held:
				if not g.deck:
					g.deck=g.discard
					g.discard=[]
					r.v_shuffle(g.deck)
				g.hand.append(r.v_drawWeighted(g.deck))
		1:add(r,face(c))
		2,3:
			if op==2:c.element=suit
			else:c.rank+=1
			c.face=(c.rank-3)*4+c.element
			text+=" → "+title(c.face)
	if held and op!=1:
		r.v_selected.items.clear()
		g.hand.sort_custom(func(a,b):return face(a)<face(b))
		r.v_renderHand()
	r.deal.warm(g)
	g.market.notice=TOOLS[op]+"   ·   "+text
	r.v_pendingSave=true
	r.v_audio("draw")
	return true

static func act(r,cmd):
	if r.v_mode!="shop" or r.v_pendingTrade or cmd is not Array or not cmd:return
	var g=r.v_game
	if g.get("draft") or g.market.get("attune"):return
	if g.get("newCards"):
		if cmd[0]=="take" and cmd.size()==2 and cmd[1]>=0 and cmd[1]<g.newCards.size():
			var key=g.newCards[cmd[1]]
			add(r,key)
			g.market.notice=title(key)+" 已加入牌庫"
			g.erase("newCards")
			r.v_audio("draw")
			r.v_pendingSave=true
			finish_gift(r)
		return
	if r.counter!=2:return
	if cmd[0]=="buy" and g.market.booster and g.gold>=PACK_COST:
		g.gold-=PACK_COST
		g.market.notice=""
		g.newCards=g.market.booster
		g.market.booster=[]
		r.v_pendingSave=true
		r.v_sounds.append(["mask_open",0])
	elif cmd[0]=="edit" and cmd.size()==4:
		edit(r,cmd[1],cmd[2],cmd[3])

static func note_defeat(g,e):
	if not e.get("boss") and not e.get("captain"):return
	if e.get("part") or e.get("giftCounted"):return
	e.giftCounted=true
	if not g.has("prizes"):g.prizes=[]
	g.prizes.append(5 if e.get("boss") else 3)

static func offer_gift(r):
	var g=r.v_game
	var n=g.prizes.pop_front()
	r.v_openShop()
	g.freePack=n
	# One eligible family, then exactly three or five distinct choices.
	var pools=Market.pool(r)
	var families=[8]
	for i in pools.size():
		if pools[i].size()>=n:families.append(i)
	var family=families[floori(r.v_runRandom()*families.size())]
	if family==8:g.newCards=make_cards(r,n)
	else:
		var bag=pools[family]
		r.v_shuffle(bag)
		var items=[]
		for idx in bag.slice(0,n):items.append(Market.item(r,idx))
		g.draft={"cards":items,"family":family,"grade":0 if n==3 else 1,"left":1,"sold":true,"free":true}
	g.market.notice=""
	r.v_sounds.append(["mask_open",0 if n==3 else 1])
	r.v_pendingSave=true

static func finish_gift(r):
	var g=r.v_game
	if g.get("freePack") and not g.get("draft") and not g.market.get("attune") and not g.get("newCards"):
		g.erase("freePack")
		r.v_pendingSave=true
		r.v_shopBack()
