extends "pc12.gd"

# Short matched late-wave drills. Each begins with the closing formation of
# a chapter, including its original boss, and the same unmodified equipment.
func run():
	r.v_tick({"init":true,"trial":true})
	var modern=r.v_rewards.size()>72
	print("batch,role,wave,profile,casts,spawns,shooters,gateLoss,hpLoss,phases,breaks,seconds,live,damage,usPerTick")
	for variant in ([1,2,3] if modern else [0]):
		for role in 4:
			for wave in [40,50,60]:
				for strong in 2:
					trial(variant,role,wave,strong)
	r.release_run()
	quit()

func trial(v,role,wave,strong):
	seed(9580+wave+role)
	start(0,8,role)
	b.wave=wave-1
	b.randomState=6911+wave+role
	b.siege.nextAuto=0.
	b.legacyWaves=v<2
	b.legacyDevices=v==2
	b.level=26
	b.siege.tier=2
	b.power=7. if strong else 3.
	b.player.maxMana=10
	b.player.mana=10
	b.xpNeeded=999999
	b.handLimit=12 if strong else 9
	b.nextSpawn=5.
	b.spawned=r.v_waves[b.wave].count-9
	b.runes={"bird":true,"stride":true}
	if v in [1,3]:
		b.runes.merge({"hell":true,"storm":true,"turn":true,"twinEcho":role==0})
	b.deck=r.v_freshDeck();b.discard=[];b.hand=[]
	r.v_shuffle(b.deck)
	r.v_drawHand()
	var stamp=Time.get_ticks_usec()
	var frames=0
	var units=[]
	var shots=0
	var gate0=b.gate
	var hp0=b.player.hp
	var dealt=0.
	for j in 330:
		if r.v_mode!="playing" or b.wave!=wave-1 or b.intermission:break
		if j%64==2:play([["skill"],["release"]])
		var packet=[["assist"]] if j%19==8 else []
		r.v_tick({"central":true,"focusRate":.3,"slow":true,"assist":true,"commands":packet,"x":640.,"y":325.,"dt":.05,"bench":-1,"mx":sin(.055*j)})
		frames+=1
		for e in b.enemies:
			if e.has("observed"):continue
			e.observed=true
			units.append(e)
		if b.gate<=0 or b.player.hp<=0:break
	var elapsed=Time.get_ticks_usec()-stamp
	for e in units:
		if e.get("attackedAt",-1)>=5 or e.get("siegeAt",-1)>=5:shots+=1
	for pair in b.damageTotals.items:dealt+=pair[1]
	print("%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%.2f,%d,%d,%d"%[v,role,wave,strong,b.handsPlayed,units.size(),shots,gate0-b.gate,hp0-b.player.hp,b.get("phases",0),b.get("breaks",0),b.time-5,b.enemies.size(),dealt,elapsed/maxi(frames,1)])
