extends RefCounted
# Shared, read-only forecast for C and unselected F. Never simulate a real hit
# (armor breaks, damage RNG, charges and enemy timers must stay untouched).
const TYPES=["single","pair","triple","straight","flush","house","four","royal"]
const ELEM=[1,8,64,512]
const URGENCY=1.45

static func candidates(groups: Array, hand: Array, mana: int, spells: Dictionary) -> Array:
	# At fixed type and element counts only the best rank can win. Keep
	# stable finder order for ties. Hands are in increasing physical ID order.
	var best: Dictionary={}
	for group in groups:
		var kind: String=group.type
		if group.get("special") or spells[kind].cost>mana:continue
		var mask: int=group.mask
		var code:=0
		var mid:=0
		var nth:=int(group.size)>>1
		for i in hand.size():
			if mask & (1<<i):
				var card=group.wild if hand[i].id==52 else hand[i]
				code+=ELEM[int(card.element)]
				if nth==0:mid=card.rank
				nth-=1
		var key: int=(TYPES.find(kind)<<12)|code
		var rank: int=mask if kind in ["flush","royal","straight"] else mid
		if not best.has(key) or best[key][0]<rank:
			best[key]=[rank,group,code]
	return best.values()

static func threat(r, e: Dictionary) -> Array:
	var distance:=maxf(0.,r.v_WALL_TOP-28.-e.y)+maxf(0.,absf(e.x-640.)-r.v_gateHalfWidth)
	var close:=1.-clampf(distance/320.,0.,1.)
	var urgency:=1.+URGENCY*close
	if e.get("siegingGate") or e.get("fuse")!=null or e.get("breachStart")!=null:urgency+=2.
	if e.get("boss") or e.get("captain"):urgency+=.65
	if e.get("aimAngle")!=null or e.get("telegraph")!=null:urgency+=.8
	var affinity:=Vector4.ZERO
	for i in 4:affinity[i]=1.+r.v_affinityFor(i,e)
	var life:=maxf(1.,e.hp+(float(e.shield) if e.get("shield") else 0.))
	var armor: bool=e.skin==6 and not e.get("broken")
	return [e,life,urgency,affinity,close,r.v_airborne(e),armor]

static func in_pattern(r, aim: Dictionary, foes: Array, kind: String) -> Array:
	var hits: Array=[]
	if kind=="house":
		for f in foes:
			if r.v_spellOverlaps(aim,f[0]):hits.append(f)
		return hits
	# Precompute each local axis once, using the same rectangles and
	# round snake endcaps as v_pathTouches.
	var bands:=r.v_pathBands(aim) as Array
	var a: float=r.v_pathAngle(aim)
	var origin:=Vector2(aim.origin.x,aim.origin.y)
	var shapes: Array=[]
	for band in bands:
		shapes.append([origin+Vector2(band.x,band.y).rotated(a),Vector2.from_angle(a+band.angle),float(band.length),float(band.width)])
	for f in foes:
		var p:=Vector2(f[0].x,f[0].y)
		var radius: float=f[0].radius
		for shape in shapes:
			var delta: Vector2=p-shape[0]
			var forward:=delta.dot(shape[1])
			var side:=absf(delta.cross(shape[1]))
			var x:=maxf(-forward,maxf(0.,forward-shape[2]))
			var y:=maxf(0.,side-shape[3])
			if x*x+y*y<=radius*radius or (kind=="straight" and x*x+side*side<=pow(shape[3]+radius,2.)):
				hits.append(f)
				break
	return hits

# No living target. Spend as little as possible for a real full-map
# dispel. A plain straight cannot substitute for unlocked sandstorm.
static func intercept(r, groups: Array):
	var game: Dictionary=r.v_game
	var best=null
	var price:=99
	for group in groups:
		var kind: String=group.type
		if group.get("special") and group.size==1 and game.player.mana>=1:return group
		if kind not in ["flush","royal","straight"]:continue
		var cost: int=r.v_spells[kind].cost
		if cost>=price or cost>game.player.mana:continue
		if kind=="straight":
			if not game.siege.get("sand"):continue
			var cards: Array=[]
			for i in game.hand.size():
				if group.mask & (1<<i):cards.append(group.wild if game.hand[i].id==52 else game.hand[i])
			if not r.v_fieldType(kind,cards):continue
		best=group
		price=cost
		if price==1:break
	return best

# Preview the tier that will be in effect on this hit without mutating
# the streak counter or consuming the random threshold.
static func power_after(r, g: Dictionary, kind: String) -> float:
	var i:=TYPES.find(kind)
	var points: int=g.tier.points+r.v_tierPoints[i]
	var falls: bool=g.tier.peak-i>=3 and g.tier.low>0 and g.tier.low+1>=g.tier.threshold
	return g.power*(10+floori((g.hit+1.e-9)/20.)+floori(points/10.))*.1*(.7 if falls else 1.)

static func choose(r, groups: Array, enemies: Array, target):
	if target==null:return null
	var g: Dictionary=r.v_game
	var foes: Array=[]
	for e in enemies:
		if e.hp>0:foes.append(threat(r,e))
	if foes.is_empty():return null
	var salvo: int=g.bullets.size()+g.mortars.size()*2+g.volley.size()+g.get("rays",[]).size()
	for group in groups:
		if group.get("special") and g.player.mana>=group.size and ((group.size==2 and foes.size()>=5) or (group.size==1 and salvo>=3)):return group
	var danger:=minf(10.,salvo*.65)
	for b in g.bullets:
		if absf(b.x-g.player.x)<64. and b.y>g.player.y-145.:danger+=2.
	var best=null
	var top:=-INF
	var footprints: Dictionary={}
	var aims: Dictionary={}
	var finish=null
	var cost_to_finish:=99
	var finish_score:=-INF
	var incoming: bool=g.spawned<r.v_waves[g.wave].count and g.nextSpawn<=g.time+1.
	var threatened: bool=salvo>0 or enemies.any(func(e):return e.get("aimAngle")!=null or e.get("telegraph")!=null)
	var powers: Dictionary={}
	for candidate in candidates(groups,g.hand,int(g.player.mana),r.v_spells):
		var group: Dictionary=candidate[1]
		var kind: String=group.type
		var spell: Dictionary=r.v_spells[kind]
		if not aims.has(kind):aims[kind]=r.v_aiming(spell,target)
		var aim: Dictionary=aims[kind]
		if not aim.legal:continue
		var cards: Array=[]
		for i in g.hand.size():
			if group.mask & (1<<i):cards.append(group.wild if g.hand[i].id==52 else g.hand[i])
		var weather=r.v_fieldType(kind,cards)
		var coverage=foes
		if not weather:
			if not footprints.has(kind):footprints[kind]=in_pattern(r,aim,foes,kind)
			coverage=footprints[kind]
		if coverage.is_empty():continue
		var weights: Array=[]
		for i in 4:weights.append(float((int(candidate[2])>>(3*i))&7)/group.size)
		var mix:=Vector4(weights[0],weights[1],weights[2],weights[3])
		if not powers.has(kind):powers[kind]=power_after(r,g,kind)
		var power: float=powers[kind]*r.v_cardRates(weights,g.fatigue,g.siege.get("weapon")).damageRate
		var rank: float=1.+r.v_rankBonus(cards,kind)
		var first: float=spell.power
		var total: float=first*(1 if kind=="four" else spell.pulses)
		var score:=0.
		var redundancy:=1.
		var control:=0.
		if weather:
			var royal:=kind=="royal"
			var active=r.active_field(weather)
			var count:=ceili(r.field_duration(weather,royal))
			if active!=null:
				# A normal flush under a royal gives one hit. Replacing
				# another live field forfeits its remaining ticks.
				if active.get("royal") and not royal:count=1
				elif active.get("royal",false)==royal:
					redundancy=clampf(1.-(active.end-g.time)/float(count),.12,1.)
			first=r.field_hit(weather,royal,0)
			total=first
			for j in range(1,count):
				total+=r.field_hit(weather,royal,j)/(1.+.23*j)
			# Incoming reinforcements can benefit from a longer field,
			# but do not count damage on enemies that have not spawned.
			if incoming and count>1:score+=minf(1.2,(count-1)*.22)*redundancy
			score+=danger*3.2
			if weather=="gale":score+=minf(6.,danger)*redundancy
			control={"frost":3.65,"gale":2.1,"sand":3.9,"quake":1.2}.get(weather,0.) if count>1 else 0.
		var utility:=0.
		var clears: bool=coverage.size()==foes.size() and kind!="four"
		for f in coverage:
			var life: float=f[1]
			var affinity:=mix.dot(f[3])
			var scale: float=power*affinity
			if f[6] and not weather and weights[2]==0. and absf(aim.origin.x-f[0].x)<=absf(aim.origin.y-f[0].y):scale*=.45
			var immediate: float=(first*scale if weather else roundi(first*scale))*rank
			var expected: float=total*scale*rank
			if immediate<life:clears=false
			var kill:=3.4 if immediate>=life else (1.9 if expected>=life else 0.)
			var help:=control*float(f[4]) if immediate<life else 0.
			if f[5]:help*=0. if weather=="frost" else .5
			# Reward elemental advantage separately from raw burst; cap
			# its value once even neutral damage would finish the target.
			var counter: float=clampf(affinity-1.,-.5,.5)*minf(1.8,life/25.)
			utility+=f[2]*(kill+counter+minf(1.,expected/life)*2.+minf(life,expected)/32.+minf(life,immediate)/55.+help)
		score+=utility*redundancy
		score-=spell.cost*(.62 if foes.size()>=8 else 1.35)
		# Equal immediate outcomes: prefer the cheapest lethal hand.
		# Do not override interception or a field covering the next batch.
		if clears and not threatened and not incoming:
			if spell.cost<cost_to_finish or (spell.cost==cost_to_finish and score>finish_score):
				cost_to_finish=spell.cost
				finish=group
				finish_score=score
		if score>top:
			top=score
			best=group
	if finish==null and best==null:
		for group in groups:
			if group.get("special") and g.player.mana>=group.size:return group
	return finish if finish!=null else best
