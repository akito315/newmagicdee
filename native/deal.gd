extends RefCounted
# One step per successful player hand. Transient probability tables never enter
# the save file. A missing counter in an older checkpoint means a fresh streak.
const HIGH = ["flush", "house", "four", "royal"]
const CAPS = [1.0, 0.3, 0.2, 0.1, 0.05]
var plans = {}
var last_natural := -1.0
var forced_deals := 0
var early_shuffles := 0

# The warning and the commit share the same transition. A missing
# recovery counter (PC7 and earlier) starts with no partial credit.
static func next_stage(game: Dictionary, high: bool) -> int:
	var stage := int(game.get("dealStage",0))
	if high:
		if stage>0:return mini(stage+1,CAPS.size()-1)
		return int(game.get("dealStreak",0)>=2)
	return maxi(0,stage-int(game.get("dealRecovery",0)>0))

func advance(game: Dictionary, kind: String):
	var high := kind in HIGH
	var stage := next_stage(game,high)
	game.dealStreak = int(game.get("dealStreak",0))+1 if high and not stage else 0
	game.dealRecovery = int(not high and stage>0 and not game.get("dealRecovery",0))
	game.dealStage = stage

static func valuable(hand: Array) -> bool:
	var suits = [0,0,0,0]
	var ranks = [0,0,0,0,0,0,0,0,0,0,0,0,0]
	var pairs := 0
	var triple := false
	var red := false
	for card in hand:
		if card.id in [52,53]:
			red=red or card.id==52
			continue
		var i := int(card.get("face",card.id)) >> 2
		var s := int(card.get("face",card.id)) & 3
		suits[s] += 1
		ranks[i] += 1
		if suits[s] >= 5 or ranks[i] == 4: return true
		if ranks[i] == 2: pairs += 1
		if ranks[i] == 3: triple = true
		if triple and pairs >= 2: return true
	return red and (triple or pairs>=2 or suits.max()>=4)

# Count only hands without a flush, four or full house. Each rank supplies
# one subset of its available suits. The memo key records suit counts in
# 3-bit lanes, hand size in bits 12..15 and pair/triple in bits 16..17.
class Plan:
	const OVERFLOW = 0x924
	const RED = 1 << 18
	const PAIR = 1 << 16
	const TRIPLE = 2 << 16
	var edited := false
	var rows: Array = []
	var cache: Array = []
	var required := 0
	var shift := 0
	var weights: Array = []
	var low := 0.0
	var natural := 0.0
	var locked := 0
	var scale := 1.0

	static func combinations(n: int, k: int) -> float:
		if k < 0 or k > n: return 0.
		var value := 1.0
		for i in mini(k,n-k): value = value*(n-i)/(i+1)
		return value

	# All subsets with the same number of conduit cards are equiprobable.
	# Successive weighted draws without replacement use the original 21:13.
	func weight_table(total: int, fav: int, draws: int):
		scale = combinations(total, draws)
		weights.resize(5)
		weights.fill(1.)
		if not fav or fav == total: return
		var mass := PackedFloat64Array()
		mass.resize(draws+1)
		mass[0] = 1.
		for i in draws:
			for j in range(i, -1, -1):
				if mass[j] == 0.: continue
				var fav_left := (fav-j)*21.
				var other_left := (total-fav-i+j)*13.
				var part := mass[j]*fav_left/(fav_left+other_left)
				mass[j+1] += part
				mass[j] -= part
		for j in 5:
			var n := j-locked
			var ways := combinations(fav,n)*combinations(total-fav,draws-n)
			weights[j] = scale*mass[n]/ways if ways>0 else 0.

	# Aggregate identical faces by rank. Enumerate at most three of a rank
	# in a low hand. A choice of k out of n copies weighs n choose k.
	func branch(opts:Array,bag:Array,tail:Array,rank:int,suit:int,amount:int,lanes:int,counts:int,ways:float):
		if suit==4:
			var marker := PAIR if amount==2 else TRIPLE if amount==3 else 0
			var forbidden := TRIPLE if amount==2 else PAIR|TRIPLE if amount==3 else 0
			if rank==13:
				marker=RED if tail[52] or (counts&3) else 0
				forbidden=0
			opts.append([lanes | (amount<<12),marker,forbidden,counts,ways,rank])
			return
		var face=rank*4+suit
		var forced=int(tail[face])
		var left=3-amount-forced
		for n in range(mini(bag[face],left)+1):
			var sum=forced+n
			branch(opts,bag,tail,rank,suit+1,amount+sum,lanes if rank==13 else lanes|(sum<<(3*suit)),counts|(n<<(2*suit)),ways*combinations(bag[face],n))

	func multiset(bag:Array,tail:Array,size:int,bias:int):
		edited=true
		var total=0
		var fav=0
		var must=0
		for face in 54:
			total+=bag[face]
			must+=tail[face]
			if face<52 and face%4==bias:
				fav+=bag[face]
				locked+=tail[face]
		for rank in 14:
			var opts=[]
			branch(opts,bag,tail,rank,0,0,0,0,1.)
			rows.append(opts)
			cache.append({})
		var masks_row=rows.pop_back()
		rows.sort_custom(func(a,b):return a.size()<b.size())
		rows.push_front(masks_row)
		weight_table(total,fav,size-must)
		low=count(0,0)
		natural=clampf(1.-low/scale,0.,1.)

	func _init(masks: Array, keep: Array, size: int, bias: int):
		required = size
		shift = maxi(0,bias)*3
		if masks.size()==56:
			multiset(masks,keep,size,bias)
			return
		var total := 0
		var fav := 0
		var must := 0
		for rank in masks.size():
			var optional := int(masks[rank])
			var forced := int(keep[rank])
			if not (optional | forced): continue
			var choices := []
			for suit in 4:
				if optional & (1<<suit):
					total += 1
					if rank<13 and suit == bias: fav += 1
				if forced & (1<<suit):
					must += 1
					if rank<13 and suit == bias: locked += 1
			var sub := optional
			while true:
				var set_mask := sub | forced
				var lanes := 0
				var amount := 0
				for suit in 4:
					if set_mask & (1<<suit):
						if rank<13:lanes |= 1 << (3*suit)
						amount += 1
				if amount < 4:
					var marker := PAIR if amount==2 else TRIPLE if amount==3 else 0
					var forbidden := TRIPLE if amount==2 else PAIR|TRIPLE if amount==3 else 0
					if rank==13:
						marker=RED if set_mask&1 else 0
						forbidden=0
					choices.append([lanes | (amount << 12),marker,forbidden,sub << (rank*4)])
				if sub == 0: break
				sub = (sub-1) & optional
			rows.append(choices)
			cache.append({})
		# Count masks first so the wildcard constrains every real rank.
		if masks.size()==14 and (masks[13]|keep[13]):
			var masks_row=rows.pop_back()
			rows.sort_custom(func(a,b):return a.size()<b.size())
			rows.push_front(masks_row)
		else:rows.sort_custom(func(a,b):return a.size()<b.size())
		weight_table(total,fav,size-must)
		low = count(0,0)
		natural = clampf(1.-low/scale,0.,1.)

	func count(i: int, state: int) -> float:
		var left := required - ((state >> 12) & 15)
		if left < 0 or left > 2*(rows.size()-i)+1: return 0.
		if i == rows.size():
			return weights[(state >> shift) & 7] if left == 0 else 0.
		var memo: Dictionary = cache[i]
		if memo.has(state): return memo[state]
		var sum := 0.
		for opt in rows[i]:
			if state & int(opt[2]): continue
			var next := state + int(opt[0])
			# Four is permitted. Five is the first forbidden suit count.
			if (next & OVERFLOW) & ((next << 2) | (next << 1)): continue
			if state & RED and (next & OVERFLOW or opt[1]==TRIPLE or (opt[1]==PAIR and state&PAIR)):continue
			sum += count(i+1, next | int(opt[1])) * (float(opt[4]) if edited else 1.)
		memo[state] = sum
		return sum

	# Descend the same tree by cumulative weight. No unbounded retry loop.
	func pick_low(u: float, copies:Array=[]) -> int:
		var target := u*low
		var state := 0
		var picked := 0
		for i in rows.size():
			for opt in rows[i]:
				if state & int(opt[2]): continue
				var next := state + int(opt[0])
				if (next & OVERFLOW) & ((next << 2) | (next << 1)): continue
				if state & RED and (next & OVERFLOW or opt[1]==TRIPLE or (opt[1]==PAIR and state&PAIR)):continue
				next |= int(opt[1])
				var w := count(i+1,next) * (float(opt[4]) if edited else 1.)
				if w <= 0.: continue
				if target < w:
					if edited:
						for s in 4:copies[opt[5]*4+s]=(opt[3]>>(s*2))&3
						target/=opt[4]
					else:picked |= int(opt[3])
					state = next
					break
				target -= w
		return picked

# Warm the next table while the player considers the current hand. Workers
# own only masks and numeric data. Never give them game objects or the RNG.
class Work:
	var inputs: Array
	var result: Plan
	var reserve: Array = []
	var fallback: Plan
	func build():
		if not result:
			result = Plan.new(inputs[0],inputs[1],inputs[2],inputs[3])
		if result.low<=0. and reserve:
			fallback = Plan.new(reserve[0],reserve[1],reserve[2],reserve[3])

var job: Work
var task := -1
var waiting_for := []
var refresh := false

func _inputs(pool: Array, forced: Array, size: int, bias) -> Array:
	if pool.any(func(c):return c.has("face")) or forced.any(func(c):return c.has("face")):
		var bag=[]
		bag.resize(56)
		bag.fill(0)
		var tail=bag.duplicate()
		for c in pool:bag[c.get("face",c.id)]+=1
		for c in forced:tail[c.get("face",c.id)]+=1
		return [bag,tail,size,int(bias) if bias!=null else -1]
	var masks := [0,0,0,0,0,0,0,0,0,0,0,0,0]
	masks.append(0)
	var keep := masks.duplicate()
	for card in pool:
		var id := int(card.id)
		masks[id>>2] |= 1<<(id&3)
	for card in forced:
		var id := int(card.id)
		keep[id>>2] |= 1<<(id&3)
	return [masks,keep,size,int(bias) if bias != null else -1]

func _save_plan(inputs: Array, plan: Plan):
	if not plans.has(inputs) and plans.size()>=8: plans.erase(plans.keys()[0])
	plans[inputs] = plan

func finish():
	refresh = false
	if task == -1: return
	WorkerThreadPool.wait_for_task_completion(task)
	_save_plan(job.inputs,job.result)
	if job.fallback: _save_plan(job.reserve,job.fallback)
	job = null
	task = -1
	waiting_for = []

func upcoming(game: Dictionary) -> Array:
	var crosses: bool = game.deck.size()<game.handLimit
	return _inputs(game.discard+game.hand if crosses else game.deck, game.deck if crosses else [], game.handLimit, game.get("bias"))

# No random draws, deck changes or waits on the rendering thread.
func conduit_note(game: Dictionary, kind) -> String:
	if game.deck.size()<game.handLimit:return "即將重整牌庫"
	var high := next_stage(game,true)
	var low := next_stage(game,false)
	if not kind and high!=low and not valuable(game.hand):high=low
	var undecided: bool = not kind and high!=low
	var stage := high if not kind or kind in HIGH else low
	if not stage:return ""
	var plan=plans.get(upcoming(game))
	var forced: bool = (game.deck.size()==game.handLimit and valuable(game.deck)) or (plan!=null and plan.low<=0.)
	if forced:return "可能重整牌庫" if undecided and not low else "即將重整牌庫"
	if plan==null:return "計算中"
	if plan.natural>CAPS[stage]:return "按牌型調整" if undecided else "強牌受限"
	return ""

func warm(game: Dictionary):
	if not game.get("dealStage",0) and game.get("dealStreak",0)<2: return
	if task != -1:
		if not WorkerThreadPool.is_task_completed(task):
			# A level-up or conduit can change the pool during the first count.
			refresh = true
			return
		finish()
	var size := int(game.handLimit)
	var crosses: bool = game.deck.size()<size
	var inputs := upcoming(game)
	# If the tail forces a high hand, pre-count the combined pool too.
	# This is only arithmetic. No card moves and no random draws in warm().
	var cached = plans.get(inputs)
	if cached and cached.low>0.: return
	var reserve := []
	if crosses or game.get("discard",[]) or game.get("hand",[]):
		reserve = _inputs(game.deck+game.get("discard",[])+game.get("hand",[]),[],size,game.get("bias"))
		if plans.has(reserve) or reserve==inputs: reserve=[]
	if cached and not reserve: return
	job = Work.new()
	job.inputs = inputs
	job.result = cached
	job.reserve = reserve
	waiting_for = inputs
	task = WorkerThreadPool.add_task(job.build, false, "Count next hand")

func poll(game: Dictionary):
	if task == -1 or not WorkerThreadPool.is_task_completed(task): return
	var again := refresh
	finish()
	if again: warm(game)

func plan_for(hand: Array, deck: Array, prefix: int, bias) -> Plan:
	var inputs := _inputs(deck+hand.slice(prefix),hand.slice(0,prefix),hand.size(),bias)
	if task != -1 and (inputs == waiting_for or WorkerThreadPool.is_task_completed(task)): finish()
	if not plans.has(inputs):
		_save_plan(inputs,Plan.new(inputs[0],inputs[1],inputs[2],inputs[3]))
	return plans[inputs]

# Keep all natural low hands. With probability cap/p retain a natural high
# hand; otherwise sample from the weighted low subset. The prefix is the
# mandatory end of the old deck when a draw crossed a reshuffle boundary.
func limit(game: Dictionary, prefix: int, uniform: Callable, redraw: Callable = Callable()):
	var stage := int(game.get("dealStage",0))
	last_natural = -1.
	if stage == 0 or not valuable(game.hand): return
	var p := plan_for(game.hand,game.deck,prefix,game.get("bias"))
	last_natural = p.natural
	if p.low <= 0.:
		forced_deals += 1
		# No legal low hand exists, even before seeing the provisional hand.
		# Roll back the whole unshown draw, including any mandatory old tail.
		# Only this case may mix in already spent cards, once, before dealing.
		if not redraw.is_valid() or (prefix==0 and not game.get("discard",[])): return
		redraw.call()
		early_shuffles += 1
		prefix = 0
		if not valuable(game.hand):return
		p = plan_for(game.hand,game.deck,0,game.get("bias"))
		last_natural = p.natural
		if p.low <= 0.:return
	var cap := float(CAPS[stage])
	if p.natural<=cap or uniform.call()*p.natural < cap: return
	var copies=[]
	if p.edited:copies.resize(56)
	var chosen := p.pick_low(uniform.call(),copies)
	var hand: Array = game.hand.slice(0,prefix)
	var residue := []
	var pool=game.deck + game.hand.slice(prefix)
	if p.edited:
		# Uniform identity within each face, without revealing the old order.
		for i in range(pool.size()-1,0,-1):
			var j=floori(uniform.call()*(i+1))
			var a=pool[i]
			pool[i]=pool[j]
			pool[j]=a
	for c in pool:
		if p.edited:
			var face=c.get("face",c.id)
			if copies[face]>0:
				copies[face]-=1
				hand.append(c)
			else:residue.append(c)
		elif chosen & (1 << int(c.id)): hand.append(c)
		else: residue.append(c)
	assert(hand.size()==game.hand.size() and not valuable(hand))
	# Restore a uniformly ordered remainder including the returned cards.
	for i in range(residue.size()-1,0,-1):
		var j := floori(uniform.call()*(i+1))
		var tmp = residue[j]
		residue[j] = residue[i]
		residue[i] = tmp
	game.deck = residue
	game.hand = hand
