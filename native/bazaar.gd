extends RefCounted
# Persist IDs and offers, never callable objects or artwork. Original 52
# positions stay stable so that old in-progress reward screens still work.
const FAMILIES=["奧術秘牌","星辰法典","元素結晶","魔導機關","英靈刻印","城防聖物","禁忌契約","幻面詭術"]
const GRADES=["秘法封包","五芒秘藏","雙冠聖藏"]
const PRICES=[80,130,200]
const ROTATION=3
const CONDITIONS=["出三張或以上","換牌型","純元素","一對或三條","移動出牌","敵人近城","半血以下","打出王牌"]
const CATALOG=[
	["擴充牌匣",0,"hand1","手牌上限 +1。立即補足。",1],
	["空間牌庫",0,"hand2","手牌上限 +2。立即補足。",3],
	["無限魔典",0,"hand3","手牌上限 +3。立即補足。",4],
	["紅王加冕",7,"crown","紅王補成牌型，該手傷害 +40%。",3],
	["深淵笑面",7,"void","黑王每吞一發增傷由 10 提至 16，計算上限由 6 提至 12。",3],
	["千面魔鏡",7,"mirror","黑王單獨出手，另外反擊最多 3 名敵人。",2],
	["鴉羽王盾",7,"ward","每吞一發敵彈修城 1 點，每手最多 5 點。",1],
	["夜星瓶",7,"stars","每吞兩發敵彈回 1 MP，每手最多 2 MP。",2],
	["雙王同座",7,"throne","雙王夜宴對全場敵人造成雙倍傷害。",4],
	["散場小丑",7,"laugh","每棄一張未用王牌，召喚一發魔彈，造成 36 傷害。",2],
	["血刃誓約",6,"blade","生命高於 6 時，三條消耗 6 HP，傷害 +55%。",3],
	["魔債簿",6,"debt","出一對後可用 3 枚局內金幣換回 1 MP。",2],
	["獻祭聖杯",6,"cup","出四條後消耗 1 MP，回復 18 HP。滿血時不支付。",2],
	["逆命沙漏",6,"sand","低於半血打出蛇，消耗 5 枚局內金幣，無敵 2 秒。",3],
	["冥河渡資",6,"toll","出骷髏時若有 10 金幣，支付 10 金幣，傷害 +50%。",3],
	["遠航羅盤",4,"stride","移動中打出一對，向最近兩敵各追擊 14 風傷。",1],
	["觀星鏡",1,"lens","連續兩手同牌型後轉換牌型，回復 2 MP。",2],
	["發條夜鶯",3,"bird","每第三次出牌向最接近城牆的敵人連射 3 發，每發 15 火傷。",2],
	["守夜胸甲",5,"mail","打出三條修復城門 2 點，一波限 3 次。",2],
	["王商天秤",1,"scale","連出三種相異牌型，獲得 4 枚局內金幣，重新計算。",1],
	["赤焰地獄",2,"hell","火焰擊殺後引爆半徑 98，造成普通敵人生命 27% 火傷。最多連爆三代，每爆最多六敵。",4],
	["雷暴君主",1,"storm","連擊每突破 30 HIT，召雷打擊近城一敵，造成普通敵人生命 70% 傷害。不追加 HIT。",4],
	["時隙回卷",0,"loop","每第三次出牌有 40% 機會保留整手，照付魔力及冷卻。該手不觸發棄牌效果。",3],
	["逆轉命運",6,"turn","連打三手單張，下一手法術威力翻倍。用後重新累積。",3],
	["禁忌雙生",4,"twinEcho","每個新分身再喚出一個維持 2.5 秒的分身。次級分身不再召喚。",4],
]
const SETS=[
	["雙星引線","三環消矢","蛇紋鐵尺","借位法陣","銜尾金環","擴域符"],
	["魔力泉源","連詠刻印","群星手札","月弦回音","法術連擊","凝時沙漏","聚能"],
	["赤焰銘文","深潮銘文","磐岩銘文","嵐風銘文","焰芯火漆","潮汐水印","鎮石印","逆風羽印","冰之書","沙塵暴","元素導流器"],
	["陷阱升級","元素力場發生裝置","城巡飛輪","風眼織機","棄火風箱","踏風輪","熔心界碑","賞金沙漏"],
	["倍化術式","時輪刻印","遊擊步法","護身藥囊","不死鳥卵","火偶・散焰","水偶・寒鎖","土偶・裂片","風偶・穿雲","萬絲交響曲","無限魔雷陣"],
	["戰塔","炮塔","城防工事","城門補給站","雙塔金橋","荊棘王冠","戰地工箱"],
	["透支稜鏡","晝夜雙面"]
]
static func family(title):
	for i in SETS.size():
		if title in SETS[i]:return i
	for data in CATALOG:
		if title==data[0]:return data[1]
	return -1

static func install(r):
	for i in CATALOG.size():
		var row=CATALOG[i]
		r.v_rewards.append({"name":row[0],"category":row[1],"key":row[2],"grade":row[4],"icon":46+i,
			"available":r.can_inscribe.bind(i),"describe":description.bind(i),"apply":r.inscribe.bind(i)})
	for o in r.v_rewards:o.category=family(o.name)

static func description(i):
	return CATALOG[i][3]

static func allowed(r,i):
	var code=CATALOG[i][2]
	if code=="twinEcho" and r.v_game.siege.role!=0:return false
	if i<3:return r.v_game.handLimit+i+1<=13
	return not r.v_game.get("runes",{}).has(code)

static func acquire(r,i):
	var game=r.v_game
	if not allowed(r,i):return
	if i<3:
		game.handLimit+=i+1
		# Expanding a hand only draws the missing slots. Never exchange the
		# already visible cards, even when a high-hand cap is in effect.
		while game.hand.size()<game.handLimit:
			if not game.deck:
				game.deck=game.discard
				game.discard=[]
				r.v_shuffle(game.deck)
			game.hand.append(r.v_drawWeighted(game.deck))
		game.hand.sort_custom(func(a,b):return a.get("face",a.id)<b.get("face",b.id))
		r.v_renderHand()
		r.deal.warm(game)
	else:
		if not game.has("runes"):game.runes={}
		game.runes[CATALOG[i][2]]=true

static func grant(g):
	var wave=g.wave+1
	if wave%5==0 and g.get("chargedAt",0)<wave:
		g.chargedAt=wave
		g.seals=mini(3,g.get("seals",0)+1)

static func price_tier(r,o):
	if o.has("grade"):return o.grade
	if o.get("purpleOnly"):return 3
	if o.get("legendaryOnly"):return 4
	return r.v_rollRarity("level")

static func pool(r):
	var buckets=[[],[],[],[],[],[],[],[]]
	for i in r.v_rewards.size():
		var o=r.v_rewards[i]
		if o.category<0 or not r.part_displayReward_209268(o):continue
		buckets[o.category].append(i)
	return buckets

static func item(r,i):
	var o=r.v_rewards[i]
	var grade=price_tier(r,o)
	return {"id":i,"grade":grade,"price":[38,55,72,105,150][grade],"sold":false}

# Save data uses zero-based wave indices. Only the displayed wave is one-based.
static func period(wave):
	return floori(wave/float(ROTATION))

static func next_restock(display_wave):
	return (period(display_wave-1)+1)*ROTATION+1

static func stock(r):
	var g=r.v_game
	if period(g.get("market",{}).get("wave",-1))==period(g.wave):return
	g.market={"wave":g.wave,"rerolls":0,"packs":[],"items":[],"notice":""}
	var pools=pool(r)
	var eligible=[]
	for i in pools.size():
		r.v_shuffle(pools[i])
		if pools[i].size()>=3:eligible.append(i)
	r.v_shuffle(eligible)
	for n in 2:
		var odds=r.v_runRandom()
		var grade=0 if odds<.65 else 1 if odds<.90 else 2
		var count=3 if grade==0 else 5
		var k=eligible.find_custom(func(i):return pools[i].size()>=count)
		if k<0:
			if eligible.is_empty():break
			grade=0
			count=3
			k=0
		var cat=eligible.pop_at(k)
		var pack={"family":cat,"grade":grade,"price":PRICES[grade],"sold":false,"cards":[]}
		for id in pools[cat].slice(0,count):pack.cards.append(item(r,id))
		g.market.packs.append(pack)
	merchandise(r,pools)
	r.v_pendingSave=true

static func merchandise(r,pools):
	var market=r.v_game.market
	var previous=market.items.map(func(v):return v.id)
	var ids=[]
	for bag in pools:ids.append_array(bag)
	r.v_shuffle(ids)
	var current=ids.filter(func(id):return id not in previous)
	current.append_array(ids.filter(func(id):return id in previous))
	market.items=[]
	for id in current.slice(0,3):market.items.append(item(r,id))

static func valid(r,it):
	return not it.sold and r.part_displayReward_209268(r.v_rewards[it.id])

static func details(r,it):
	var o=r.v_rewards[it.id]
	var note=r.v_recipeHint(o.name)
	var resonance=r.v_resonanceHint(o.name,true)
	return r._invoke(o.describe,[it.grade+1])+("  "+note if note else "")+("  "+resonance if resonance else "")

static func refine(r):
	# Recheck after purchases and each crown. Never let a capacity increase
	# make a second pick waste points, or offer the same unlock again.
	var g=r.v_game
	var buckets=null
	for pack in g.market.packs:
		if pack.sold and pack!=g.get("draft"):continue
		var ids=pack.cards.map(func(c):return c.id)
		for i in pack.cards.size():
			var c=pack.cards[i]
			if c.sold or valid(r,c):continue
			if buckets==null:buckets=pool(r)
			for id in buckets[pack.family]:
				if id not in ids:
					pack.cards[i]=item(r,id)
					ids.append(id)
					break
		pack.cards=pack.cards.filter(func(c):return c.sold or valid(r,c))
		if not pack.sold and pack.cards.size()<(3 if pack.grade==0 else 5):pack.sold=true
	if g.get("draft") and not g.draft.cards.any(func(c):return valid(r,c)):g.erase("draft")

static func give(r,it):
	var g=r.v_game
	var o=r.v_rewards[it.id]
	var rare=r.v_rarities[it.grade]
	it.sold=true
	g.augments.append({"name":o.name,"rarity":rare[0],"color":rare[1],"iconIndex":o.icon,"skillRole":o.get("skillRole"),"effect":r._invoke(o.describe,[it.grade+1])})
	r._invoke(o.apply,[it.grade+1])
	r.Weave.acquired(g,o.name)
	var evolved=r.v_evolveDevices()
	g.market.notice="獲得  "+o.name+("    ·    進化  "+evolved[0].name if evolved else "")
	r.v_audio("level")
	refine(r)
	if o.get("conduit"):g.market.attune=true

static func order(r,idx):
	var owned=r.v_game.augments
	if idx<0 or idx>=owned.size():return
	if r.marked<0:
		r.marked=idx
		return
	if r.marked<owned.size():
		var a=owned[idx]
		owned[idx]=owned[r.marked]
		owned[r.marked]=a
	r.marked=-1
	r.v_pendingSave=true

static func act(r,code):
	if r.v_mode!="shop" or r.v_pendingTrade or code==null:return
	var g=r.v_game
	var m=g.market
	if m.get("attune"):
		if code in range(40,44):
			g.bias=code-40
			r.deal.warm(g)
			m.erase("attune")
			r.v_pendingSave=true
		return
	# An opened pack is already paid for. Closing it only discards unclaimed options.
	if code==99 and (g.get("newCards") or g.get("draft")):
		g.erase("newCards")
		g.erase("draft")
		m.notice="已略過餘下選項"
		r.v_pendingSave=true
		return
	if g.get("newCards"):return
	if g.get("draft"):
		if code>=30 and code<30+g.draft.cards.size():
			var c=g.draft.cards[code-30]
			if not valid(r,c):return
			g.draft.left-=1
			if not g.draft.left:g.erase("draft")
			give(r,c)
		else:return
	elif code in [0,1,3]:
		r.counter=2 if code==3 else code
		if code==1:r.v_renderShop()
	elif r.counter!=0:return
	elif code==2:
		var cost=12+8*m.rerolls
		if g.gold<cost:return
		g.gold-=cost
		m.rerolls+=1
		merchandise(r,pool(r))
		r.v_audio("draw")
		m.notice="已更換三件增幅"
	elif code>=10 and code<10+m.items.size():
		var c=m.items[code-10]
		if not valid(r,c) or g.gold<c.price:return
		g.gold-=c.price
		give(r,c)
	elif code>=20 and code<20+m.packs.size():
		var pack=m.packs[code-20]
		if pack.sold or g.gold<pack.price or g.get("seals",0)<1:return
		g.gold-=pack.price
		g.seals-=1
		pack.sold=true
		pack.left=2 if pack.grade==2 else 1
		g.draft=pack
		m.notice=""
		r.v_audio("draw")
		r.v_sounds.append(["mask_open",pack.grade])
	else:return
	r.v_pendingSave=true

# The first three sockets run left to right, once per player cast. These
# riders never re-enter the hand, fatigue, shuffle, or joker event handlers.
static func matching(r,kind,count,mask,red):
	var g=r.v_game
	var p=g.player
	var before=g.get("lastKinds",[])
	return [count>=3,not before.is_empty() and before.back()!=kind,not (mask&(mask-1)),kind in ["pair","triple"],p.get("moving"),g.enemies.any(func(e):return e.hp>0 and e.y>r.v_WALL_TOP-110.),p.hp<p.maxHp*.5,red]

static func trigger(r,cast,kind,cards):
	var g=r.v_game
	var p=g.player
	var perks=g.get("runes",{})
	var before=g.get("lastKinds",[])
	cast.critical=r.Weave.prepare(r,kind)
	cast.form=kind
	if cast.critical:cast.damageRate*=2.
	var red=cards.any(func(c):return c.id==52)
	var flags=matching(r,kind,cards.size(),cast.elementMask,red)
	var hits=[]
	var cats=[]
	for i in mini(3,g.augments.size()):
		var a=g.augments[i]
		var cat=family(a.name)
		if cat>=0 and flags[cat]:
			hits.append(i)
			cats.append(cat)
			r.Weave.record(g,a.name,"link",1)
			cast.damageRate*=1.+[.04,.06,.10][i]
	if hits:
		r.Weave.cadence(r,hits,cats)
		r.Weave.accent(r,3 if hits.size()==3 else 1)
		if hits.size()==3:cast.refund=1
	if perks.has("crown") and red:cast.damageRate*=1.4;r.Weave.record(g,"紅王加冕")
	if perks.has("blade") and kind=="triple" and p.hp>6:
		r.Weave.record(g,"血刃誓約")
		p.hp-=6
		cast.damageRate*=1.55
	if perks.has("toll") and kind=="house" and g.gold>=10:
		r.Weave.record(g,"冥河渡資")
		g.gold-=10
		cast.damageRate*=1.5
	if perks.has("sand") and kind=="straight" and p.hp<p.maxHp*.5 and g.gold>=5:
		r.Weave.record(g,"逆命沙漏")
		g.gold-=5
		p.invulnerable=maxf(p.invulnerable,2.)
	if perks.has("bird") and g.handsPlayed%3==0:
		var target=null
		for e in g.enemies:
			if e.hp>0 and (not target or e.y>target.y):target=e
		if target:
			for i in 3:r.v_fireDeviceShot(p,target,15,0,"發條夜鶯")
	if perks.has("stride") and p.get("moving") and kind=="pair":
		for e in r.v_nearbyEnemies(p,1500,2):r.v_fireDeviceShot(p,e,14,3,"遠航羅盤")
	if perks.has("mail") and kind=="triple" and g.get("mailCount",0)<3 and g.gate<100:
		g.mailCount=g.get("mailCount",0)+1
		r.Weave.record(g,"守夜胸甲","gate",minf(2,100-g.gate))
		g.gate=mini(100,g.gate+2)
	if perks.has("laugh") and not g.kept:
		for c in g.hand:
			if c.id in [52,53] and not cards.any(func(q):return q.id==c.id):
				var e=r.v_nearest(p,g.enemies)
				if e:r.v_fireDeviceShot(p,e,36,3,"散場小丑")
	if perks.has("scale"):
		var seq=g.get("ledgerKinds",[])
		if kind in seq:seq=[]
		seq.append(kind)
		if seq.size()==3:
			r.Weave.record(g,"王商天秤","money",4)
			g.gold+=4
			seq=[]
		g.ledgerKinds=seq
	if perks.has("lens") and before.size()==2 and before[0]==before[1] and before[1]!=kind:cast.refund=cast.get("refund",0)+2
	g.lastKinds=[before.back(),kind] if before else [kind]

static func after(g,cast,kind):
	var logbook=preload("res://resonance.gd")
	var p=g.player
	var perks=g.get("runes",{})
	if perks.has("debt") and kind=="pair" and g.gold>=3 and p.mana<p.maxMana:
		logbook.record(g,"魔債簿","mp",1)
		g.gold-=3
		p.mana+=1
	if perks.has("cup") and kind=="four" and p.mana>=1 and p.hp<p.maxHp:
		logbook.record(g,"獻祭聖杯","hp",minf(18.,p.maxHp-p.hp))
		p.mana-=1
		p.hp=minf(p.maxHp,p.hp+18.)
	if cast.get("refund"):
		var actual=minf(cast.refund,p.maxMana-p.mana)
		if cast.refund>=2:logbook.record(g,"觀星鏡","mp",minf(actual,2))
		if cast.refund%2 and actual>=cast.refund:logbook.record(g,g.augments[2].name,"mp",1,false)
		p.mana=minf(p.maxMana,p.mana+cast.refund)
