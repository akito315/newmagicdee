extends SceneTree
var r=preload("res://defense.gd").new()
var b
func _init():call_deferred("run")
func start(suit=0,count=12,role=1):
	r.v_tick({"commands":[["start",role]],"dt":0.,"x":640,"y":300,"bench":-1})
	b=r.v_game
	b.erase("offer")
	b.rewards=[]
	r.v_setMode("playing")
	b.time=5.
	b.enemies.clear()
	b.bullets.clear()
	b.nextSpawn=999.
	b.siege.nextAuto=999.
	b.wave=3
	b.spawned=0
	b.randomState=24862
	b.player.x=640.
	b.player.mana=6
	b.player.hp=100.
	b.player.invulnerable=0.
	var deck=r.v_freshDeck()
	deck.sort_custom(func(a,c):return a.id<c.id)
	var cards=[0,4,8,12,20].map(func(i):return deck[i+suit])
	b.hand=(cards+deck.filter(func(c):return c not in cards)).slice(0,count)
	b.deck=deck.filter(func(c):return c not in b.hand)
	r.v_renderHand()
	return cards
func enemy(id,shot,x=640.,y=180.):
	var n=b.enemies.size()
	r.v_spawnEnemy()
	b.enemies.resize(n+1)
	var e=b.enemies[n]
	e.merge({"skin":id,"radius":14,"speed":0.,"shooter":true,"pack":false,"boss":id in [5,13],"captain":false,"rare":false,"element":0,"x":x,"y":y,"hp":100000.,"maxHp":100000.,"shot":shot,"phase":0.,"stride":0.,"direction":0,"aimAngle":null},true)
	return e
func tick(cmds=[],x=640.,y=325.,dt=0.):
	return r.v_tick({"commands":cmds,"dt":dt,"x":x,"y":y,"bench":-1,"slow":true,"assist":true})

var errors=0
func check(ok:bool,label:String):
	if not ok:
		errors+=1
		push_error(label)

func clear_field():
	return not (b.bullets.size() or b.mortars.size() or b.volley.size() or b.get("rays",[]).size())

func run():
	seed(146)
	r.v_tick({"init":true,"trial":true})
	var far={"x":640.,"y":40.}
	for role in 4:
		for suit in 4:
			var cards=start(suit,12,role)
			var first=enemy(1,99.)
			r.v_attack(first,PI/2,[0])
			b.bullets[0].y=b.player.y-25
			r.v_attack(enemy(7,99,530.),PI/2)
			r.v_attack(enemy(11,99,720.),PI/2)
			b.rays=[{"start":b.time,"x":640.,"mask":1,"r":5}]
			check(not r.v_aiming(r.v_spells.single,far).legal,"single must keep its range")
			check(r.v_aiming(r.v_spells.flush,far).legal,"flush range")
			r.v_castAt(far,cards)
			check(clear_field() and b.handsPlayed==1,"immediate clear")
			for frame in 120:
				r.v_update(1./60.)
				if not clear_field() or b.player.hp<100.:
					check(false,"residue role %s suit %s"%[role,suit])
					break
	print("Far flush, four roles x four suits, 120 frames each")
	for method in ["assist","manual"]:
		for dist in [300.,425.,426.,510.]:
			start()
			var first=enemy(1,99.,640.,b.player.y-dist)
			r.v_attack(first,PI/2,[0])
			b.bullets[0].y=b.player.y-25
			var seq=[["select",0],["select",1],["select",2],["select",3],["select",4]]
			if method=="assist":seq.append(["assist"])
			else:seq.append_array([["aim"],["cast"]])
			r.v_tick({"commands":seq,"dt":0.,"x":first.x,"y":first.y,"assist":true,"bench":-1})
			var shots=b.bullets.size()
			for i in 10:r.v_update(1./60.)
			check(shots==0 and b.player.hp==100 and b.handsPlayed==1 and b.player.mana==3,method+" flush at "+str(dist))
	print("Manual and assisted casts at 300, 425, 426 and 510")
	for lv in [0,1,2,3]:
		var cards=start(0,9,0)
		if lv:b.devices.levels.glass=lv
		var e=enemy(1,99.,610.,180.)
		var boss=enemy(5,99.,690.,220.)
		r.v_attack(e,PI/2,[0])
		r.v_castAt(far,cards)
		check(clear_field(),"old shot survived")
		r.v_attack(e,PI/2,[0])
		var bullet=b.bullets[0]
		var y=bullet.y
		r.v_attack(boss,PI/2,[0])
		var big=b.bullets.back()
		var by=big.y
		for i in 12:r.v_update(1./60.)
		check(big.y>by,"boss should be moving")
		if lv:
			check(is_equal_approx(b.devices.freezeReady,11.),"cooldown")
			check(is_equal_approx(bullet.freezeUntil,5.+.1*(5+lv)),"duration")
			r.v_attack(e,PI/2,[0])
			check(b.bullets.back().freezeUntil==bullet.freezeUntil,"late shot must share end")
			for i in (5+lv)*6-13:r.v_update(1./60.)
			check(is_equal_approx(bullet.y,y),"moved before window closed")
			for i in 3:r.v_update(1./60.)
		check(bullet.y>y,"did not resume")
		print("Glass ",lv," cutoff ",bullet.get("freezeUntil")," current time ", b.time)
	for factor in [1,2]:
		start(0,9,3)
		if factor==2:r.part_campaign_206101() # Apply the actual gold device, including extra charge slots.
		var charges=b.siege.deployCharges
		tick([["skill"]])
		check(b.siege.units.size()==factor and b.siege.deployCharges==charges-1,"tower count or cost")
		print("Artificer factor ",factor," towers ",b.siege.units.size())
	check_spacing()
	print("PC5 failed ",errors)
	r.release_run()
	quit(1 if errors else 0)

func check_spacing():
	seed(146)
	var samples=0
	for group in 5:
		start(0,12,1)
		b.siege.tier=1
		r.v_musterPuppets()
		b.nextSpawn=5.
		b.randomState=24862+group*1447
		for frame in 480:
			r.v_update(1./60.)
			if frame%4:continue
			samples+=1
			var ground=b.enemies.filter(func(e):return e.hp>0 and not r.v_airborne(e))
			for i in ground.size():
				var e=ground[i]
				var lane=r.v_terrainLane(0,e.y,r.v_footRadius(e))
				check(e.x>=lane.lo-.01 and e.x<=lane.hi+.01 and e.x==r.v_avoidRidge(e,e.x,lane.lo,lane.hi),"terrain boundary")
				for j in i:
					var other=ground[j]
					var delta=Vector2(e.x-other.x,e.y-other.y)
					check(delta.length()>=e.radius+other.radius,"W4 crowd %d frame %d"%[group,frame])
	print("Wave 4 sampled frames ",samples)
