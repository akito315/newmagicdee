extends RefCounted
# Squads spend the wave's existing arrival budget, including reinforcements.
# No accelerated movement or extra loot. Keep warnings on the casting unit.
const BEATS=[.21,.26,.91,.38,.79,.49]
const THRESHOLDS=[1.,.67,.34]

static func live(g):
	return g.wave>=30 and not g.get("legacyWaves",false)

static func flank(r):
	var g=r.v_game
	if not live(g) or g.spawned%6 not in [3,4]:return null
	return r.v_LEFT+(r.v_RIGHT-r.v_LEFT)*(.12 if g.spawned%12<6 else .88)

static func cadence(r):
	var g=r.v_game
	if not live(g):return
	g.nextSpawn=g.time+BEATS[g.spawned%6]*(1. if g.wave<50 else .94)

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
		elif g.spawned%6==4:
			e.formation="flank"
			e.invokeAt=g.time+1.83

static func counter(r,e,kind):
	if not e.has("formation"):return
	var g=r.v_game
	var strong=e.formation=="leader"
	var breaking=e.get("signal") and ((kind in ["triple","straight","four"] if strong else kind in ["pair","triple","straight","house","four"]))
	if kind in ["pair","four"] and e.get("warded"):
		e.shield=0
		e.warded=false
	if not breaking:return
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
		if e.get("signal") and e.signal.move in ["fire","siege"]:
			e.signal=null
			e.invokeAt=g.time+1.38

static func arm(r,e):
	var g=r.v_game
	var leader=e.formation=="leader"
	var phase=0
	var delay=.88
	var move="fire"
	var count=1
	if leader:
		phase=e.threshold
		if phase>=3 or e.hp>e.maxHp*THRESHOLDS[phase]:
			e.invokeAt=g.time+.14
			return
		e.threshold+=1
		delay=1.23
		count=phase+2
		if phase==0 and g.wave>=40 and g.spawned<r.v_waves[g.wave].count-2:move="call"
		g.phases=g.get("phases",0)+1
	elif e.formation=="ward":
		move="ward"
	elif e.formation=="flank" and e.y<r.v_WALL_TOP-115 and g.time>=g.get("nextSiegeLob",0.):
		# A telegraphed siege cast replaces a hero volley and shares the normal lockout.
		move="siege"
		delay=1.15
		g.nextSiegeLob=g.time+(5.8 if g.wave<50 else 4.8)
	elif e.formation=="wing":
		count=2
	var angle=atan2(g.player.y-e.y,g.player.x-e.x)
	var spread=.17 if g.wave<40 else .214 if g.wave<50 else .135
	var fan=[]
	for i in count:
		var d=(i-(count-1)*.5)*spread
		if leader and g.wave>=50:d+=.13*(-1 if phase%2 else 1)
		fan.append(d)
	e.signal={"move":move,"end":g.time+delay,"angle":angle,"fan":fan,"delay":delay}
	if leader:
		r.v_sounds.append(["siege_lob",clampf(e.x/640.-1.,-1.,1.)])
	g.beatAt=g.time+(.34 if g.wave>=50 else .52)

static func tick(r):
	var g=r.v_game
	if not live(g):return
	var reinforcements=0
	for e in g.enemies:
		if e.hp<=0 or not e.has("formation"):continue
		if e.get("signal"):
			if r.v_stunned(e) or r.v_blinded(e) or r._value(e.get("rootUntil"))>g.time:
				e.signal=null
				e.invokeAt=g.time+2.
				continue
			if g.time<e.signal.end:continue
			var sig=e.signal
			e.signal=null
			e.invokeAt=g.time+(1.22 if e.formation=="leader" else 4.7)
			match sig.move:
				"ward":
					var given=0
					for ally in g.enemies:
						if ally.hp<=0 or ally.get("part") or ally.get("boss") or ally.get("warded") or is_same(e,ally):continue
						if absf(e.x-ally.x)>430. or ally.y>e.y+48:continue
						ally.shield=maxf(r._value(ally.get("shield")),ally.maxHp*.24)
						ally.warded=true
						r.Weave.burst(g,ally,"ward",2)
						given+=1
						if given>=3:break
				"call":reinforcements=2
				"siege":
					e.attackedAt=g.time
					e.gateShot=true
					r.v_planVolley(e,sig.angle)
				"fire":
					r.v_attack(e,sig.angle,sig.fan)
					g.salvos=g.get("salvos",0)+1
		elif g.time>=e.get("invokeAt",INF) and g.time>=g.get("beatAt",0) and not r.v_stunned(e) and not r.v_blinded(e):
			arm(r,e)
	for i in reinforcements:
		if g.spawned>=r.v_waves[g.wave].count-1 or g.spawned==r.v_waves[g.wave].rareAt:break
		r.v_spawnEnemy(r.v_LEFT+(r.v_RIGHT-r.v_LEFT)*(.14 if i==0 else .86))
		g.reinforced=g.get("reinforced",0)+1
		g.nextSpawn=g.time+1.15
