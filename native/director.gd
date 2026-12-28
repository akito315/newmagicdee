extends RefCounted
# Squads spend the wave's existing arrival budget, including reinforcements.
# No accelerated movement or extra loot. Keep warnings on the casting unit.
const BEATS=[.21,.26,.91,.38,.79,.49]
const THRESHOLDS=[1.,.67,.34]

static func live(g):
	return g.wave>=30 and not g.get("legacyWaves",false)

# Evaluate the last complete wave once, never a keypress or selected hand.
# Relief overrides a high historical delta, even on a boss chapter boundary.
static func close_wave(g):
	if g.wave<29:return
	var stats=g.get("pressure") if g.get("pressure") else {}
	var strain=stats.get("gate",0)>=7 or stats.get("wounds",0)>=g.player.maxHp*.32
	g.breathWave=g.wave+1 if strain or g.gate<30 or g.player.hp<.30*g.player.maxHp else -1

static func intensity(g):
	if not live(g):return 0
	var delta=g.pressure.get("delta",0) if g.get("pressure") else 0
	if g.get("breathWave",-1)==g.wave or delta<=-6:return 0
	return 2 if delta>=8 else 1

static func flank(r):
	var g=r.v_game
	if not live(g) or g.spawned%6 not in [3,4]:return null
	return r.v_LEFT+(r.v_RIGHT-r.v_LEFT)*(.12 if g.spawned%12<6 else .88)

static func cadence(r):
	var g=r.v_game
	if not live(g):return
	# Compact the middle of a group, then leave an opening after it.
	var pace=intensity(g)
	var slot=g.spawned%6
	var group=[1.13,1.,.93][pace]
	var rest=.16 if slot in [2,4] and pace==0 else 0.
	g.nextSpawn=g.time+BEATS[slot]*(1. if g.wave<50 else .94)*group+rest

static func arrive(r,e):
	var g=r.v_game
	if not live(g) or e.get("part"):return
	var elite=e.get("boss") or e.get("captain") or e.get("rare")
	if elite:
		e.formation="leader"
		e.threshold=0
		e.invokeAt=g.time+.24
	elif not e.get("pack"):
		var air=r.v_airborne(e)
		if g.spawned%6==1:
			e.formation="ward"
			e.shield=maxf(r._value(e.get("shield")),e.maxHp*.38)
			e.warded=true
			e.invokeAt=g.time+.43
		elif air or g.spawned%6==2 or (g.wave>=50 and g.spawned%6==5):
			e.formation="wing" if air else "caster"
			e.invokeAt=g.time+(1.34 if air else .89)
		elif g.spawned%6==4 or (g.spawned%6==0 and intensity(g)==2 and g.wave>=40):
			e.formation="flank"
			e.invokeAt=g.time+(1.83 if g.spawned%6 else 2.36)
	# Guard equipment breaks on a matching counter or once the shield expires.
	if e.has("formation") and e.formation=="ward" and intensity(g)>0:
		e.shield+=e.maxHp*.04*intensity(g)

static func counter(r,e,kind):
	if not e.has("formation"):return
	var g=r.v_game
	var strong=e.formation=="leader"
	var breaking=e.get("signal") and ((kind in ["triple","straight","four"] if strong else kind in ["pair","triple","straight","house","four"]))
	if kind in ["pair","four"] and e.get("warded"):
		e.shield=0
		e.warded=false
	if not breaking:return
	e.erase("backbeat")
	e.erase("mantle")
	e.signal=null
	e.breachUntil=g.time+(2.2 if strong else 1.35)
	e.shield=0
	e.invokeAt=e.breachUntil+.5
	r.Weave.burst(g,e,"break",10)
	r.Weave.accent(r,3)
	g.breaks=g.get("breaks",0)+1

static func dispel(r):
	var g=r.v_game
	if not live(g):return
	for e in g.enemies:
		e.erase("backbeat")
		if e.get("signal") and e.signal.move in ["fire","siege"]:
			e.erase("mantle")
			e.signal=null
			e.invokeAt=g.time+1.38

static func arm(r,e):
	var g=r.v_game
	var leader=e.formation=="leader"
	var phase=0
	var pace=intensity(g)
	var repeat_angle=e.get("backbeat")
	e.erase("backbeat")
	var delay=.88
	var move="fire"
	var count=1
	if repeat_angle!=null:
		# The second fan uses the previous lock, leaving its centre open.
		count=2
		delay=.97
	elif leader:
		phase=e.threshold
		if phase>=3 or e.hp>e.maxHp*THRESHOLDS[phase]:
			e.invokeAt=g.time+.14
			return
		e.threshold+=1
		delay=1.23+(.25 if pace==0 else 0.)
		if pace>0:e.mantle=true
		count=phase+2
		if phase==0 and g.wave>=40 and g.spawned<r.v_waves[g.wave].count-2:move="call"
		g.phases=g.get("phases",0)+1
	elif e.formation=="ward":
		move="ward"
	elif e.formation=="flank" and e.y<r.v_WALL_TOP-115 and g.time>=g.get("nextSiegeLob",0.):
		# A telegraphed siege cast replaces a hero volley and shares the normal lockout.
		move="siege"
		delay=1.15+(.28 if pace==0 else 0.)
		g.nextSiegeLob=g.time+(5.8 if g.wave<50 else 4.8)*[1.25,1.,.87][pace]
	elif e.formation=="wing" or (pace>0 and e.formation=="caster" and g.wave>=40):
		count=2
		delay=1.05
	var angle=atan2(g.player.y-e.y,g.player.x-e.x)
	var spread=.17 if g.wave<40 else .214 if g.wave<50 else .135
	if repeat_angle!=null:
		angle=repeat_angle
		spread=.55
	elif count==2 and not leader:
		spread=.43
	var fan=[]
	for i in count:
		var d=(i-(count-1)*.5)*spread
		if repeat_angle==null and leader and g.wave>=50:d+=.13*(-1 if phase%2 else 1)
		fan.append(d)
	e.signal={"move":move,"end":g.time+delay,"angle":angle,"fan":fan,"delay":delay}
	if repeat_angle!=null:e.signal.reply=true
	if leader:
		r.v_sounds.append(["siege_lob",clampf(e.x/640.-1.,-1.,1.)])
	g.beatAt=g.time+(.38 if g.wave>=50 else .52)*[1.43,1.,.92][pace]

static func tick(r):
	var g=r.v_game
	if not live(g):return
	var reinforcements=0
	var pace=intensity(g)
	for e in g.enemies:
		if e.hp<=0 or not e.has("formation"):continue
		if e.get("signal"):
			if r.v_stunned(e) or r.v_blinded(e) or r._value(e.get("rootUntil"))>g.time:
				e.signal=null
				e.erase("mantle")
				e.erase("backbeat")
				e.invokeAt=g.time+2.
				continue
			if g.time<e.signal.end:continue
			var sig=e.signal
			e.erase("mantle")
			e.signal=null
			e.invokeAt=g.time+(1.22 if e.formation=="leader" else [5.55,4.52,4.13][pace])
			match sig.move:
				"ward":
					var given=0
					for ally in g.enemies:
						if ally.hp<=0 or ally.get("part") or ally.get("boss") or ally.get("warded") or is_same(e,ally):continue
						if absf(e.x-ally.x)>430. or ally.y>e.y+48:continue
						ally.shield=maxf(r._value(ally.get("shield")),ally.maxHp*[.20,.26,.30][pace])
						ally.warded=true
						r.Weave.burst(g,ally,"ward",2)
						given+=1
						if given>=[2,3,4][pace]:break
				"call":reinforcements=2
				"siege":
					e.attackedAt=g.time
					e.gateShot=true
					r.v_planVolley(e,sig.angle)
				"fire":
					r.v_attack(e,sig.angle,sig.fan)
					g.salvos=g.get("salvos",0)+1
					# At most one echo per team at a time. No recursive bursts.
					if g.wave>=50 and pace>0 and e.formation in ["leader","wing"] and not sig.get("reply") and g.time>=g.get("crossAt",0.):
						e.backbeat=sig.angle
						e.invokeAt=g.time+.24
						g.crossAt=g.time+(5.2 if pace==1 else 4.1)
		elif g.time>=e.get("invokeAt",INF) and g.time>=g.get("beatAt",0) and not r.v_stunned(e) and not r.v_blinded(e) and r._value(e.get("rootUntil"))<=g.time and e.get("aimAngle")==null:
			arm(r,e)
	for i in reinforcements:
		if g.spawned>=r.v_waves[g.wave].count-1 or g.spawned==r.v_waves[g.wave].rareAt:break
		r.v_spawnEnemy(r.v_LEFT+(r.v_RIGHT-r.v_LEFT)*(.14 if i==0 else .86))
		g.reinforced=g.get("reinforced",0)+1
		g.nextSpawn=g.time+1.15
