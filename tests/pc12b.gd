extends "pc12.gd"

const Court=preload("res://court.gd")

func ratios():
	for source in [Vector2(1536,1024),Vector2(1881,836),Vector2(1848,851)]:
		var baseline=Court.painting_rect(source,0)
		for margin in [0.,200.,226.,640.]:
			var bounds=Court.painting_rect(source,margin)
			check(bounds.size==baseline.size and bounds.size.y==720.,"display width independent")
			check(is_equal_approx(bounds.size.x/source.x,bounds.size.y/source.y),"uniform art scale")
			check(bounds.end.x>=1279.99+margin,"no gap on right")
	print("Three menu sources, four aspect ratios")

func order(action):
	return play([["choice",action]])

func trading():
	start(0,8,0)
	b.gold=375
	b.shards=30
	b.wave=15
	play([["shop"],["market",1]])
	var hammer=r.v_gearCatalog.filter(func(i):return i.name=="玄岩戰錘")[0]
	var trident=r.v_gearCatalog.filter(func(i):return i.name=="冰棘三叉戟")[0]
	b.siege.weapon=hammer
	b.shopStock.weapon=trident
	for slot in [1,2,0]:
		order(slot)
		check(r.v_shopSlot==["weapon","armor","charm"][slot],"slot")
	var q=r.trade_quote
	check(q.net==62 and q.sell==8 and q.coins==8 and q.iron==1,"quote prices")
	for i in [3,4,5]:
		var preview=order(i)
		check(r.v_pendingTrade==["buy","sell","forge"][i-3] and preview.choices.size()==1,"preview")
		play([["pause"]])
		check(b.gold==375 and b.shards==30 and b.siege.weapon==hammer and b.shopStock.weapon==trident and not r.v_pendingTrade and r.v_mode=="shop","cancel")
	b.gold=61
	check(order(0).choices[3][1],"unaffordable")
	order(3)
	check(not r.v_pendingTrade,"no purchase")
	b.gold=375
	order(0)
	order(3)
	var after=order(0)
	check(b.gold==313 and b.siege.weapon==trident and not b.shopStock.weapon and after.choices[3][1],"trade in")
	order(5)
	order(0)
	check(b.gold==305 and b.shards==29 and b.siege.weapon.level==1,"upgrade")
	b.shards=0
	check(order(0).choices[5][1],"iron needed")
	b.shards=100
	b.gold=1000
	order(0)
	for i in 8:
		order(5)
		after=order(0)
	check(after.choices[5][1] and not r.trade_quote.upgrade and b.siege.weapon.level==9,"max level")
	var before=b.gold
	var refund=r.trade_quote.sell
	order(4)
	after=order(0)
	check(b.gold==before+refund and not b.siege.weapon and after.choices[4][1] and after.choices[5][1],"sell")
	b.shopStock.weapon=hammer
	check(order(0).choices[3][1]==false and r.trade_quote.net==24,"empty")
	order(3)
	order(0)
	check(b.siege.weapon==hammer and b.gold==before+refund-24,"buy empty")
	b.siege.weapon=trident
	b.shopStock.weapon=r.v_gearCatalog.filter(func(i):return i.slot=="weapon" and i.rarity=="普通")[0]
	order(0)
	before=b.gold
	check(r.trade_quote.net==-11,"receivable")
	order(3)
	order(0)
	check(b.gold==before+11,"refund difference")
	play([["market",0],["market",3]])
	check(r.counter==2,"atelier link")
	play([["market",1]])
	check(order(6).mode=="playing","leave")
	play([["pause"],["shop"],["market",1]])
	check(order(6).mode=="paused","paused return")
	print("Three tabs, three cancels, bank, trade credit, sell, forge cap, stock, returns")

func run():
	seed(82654)
	r.v_tick({"init":true,"trial":true})
	ratios()
	trading()
	r.release_run()
	print("PC12b failures ",errors)
	quit(int(errors>0))
