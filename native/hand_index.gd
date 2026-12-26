extends RefCounted
const Masks=preload("res://masks.gd")
# Card slots stay fixed until the next deal. The mask is a set of hand
# indices, independent of the IDs on the physical cards.
static func groups(hand: Array) -> Array:
	if hand.any(func(c):return c.id in [52,53]):return Masks.groups(hand,groups)
	var n := hand.size()
	var singles := []
	var pairs := []
	var triples := []
	var quads := []
	var fives := []
	var ranks := PackedInt32Array()
	var suits := PackedInt32Array()
	for i in n:
		ranks.append(1 << (int(hand[i].rank)-3))
		suits.append(1 << int(hand[i].element))
		singles.append({"mask":1<<i,"type":"single","size":1})
	# Generate in the old tie order (size, then lexicographic slot order).
	# No card arrays, sorting, rank parsing or callback per candidate.
	for a in n:
		var ra := ranks[a]
		for b in range(a+1,n):
			var ab := (1<<a)|(1<<b)
			var r2 := ra|ranks[b]
			var s2 := suits[a]|suits[b]
			if r2==ra:pairs.append({"mask":ab,"type":"pair","size":2})
			for c in range(b+1,n):
				var abc := ab|(1<<c)
				var r3 := r2|ranks[c]
				var s3 := s2|suits[c]
				if r3==ra:triples.append({"mask":abc,"type":"triple","size":3})
				for d in range(c+1,n):
					var abcd := abc|(1<<d)
					var r4 := r3|ranks[d]
					var s4 := s3|suits[d]
					if r4==ra:quads.append({"mask":abcd,"type":"four","size":4})
					for e in range(d+1,n):
						var r := r4|ranks[e]
						var s := s4|suits[e]
						var flush := (s & (s-1))==0
						# Five adjacent bits, highest rank at most Ace.
						var run := r<4096 and r==31*(r & -r)
						var kind: String
						if run:kind="royal" if flush else "straight"
						else:
							var rest := r & (r-1)
							if rest & (rest-1):
								if flush:fives.append({"mask":abcd|(1<<e),"type":"flush","size":5})
								continue
							# Exactly two ranks. A singleton on either side
							# implies four + kicker. Otherwise it is 3 + 2.
							var same := 1+int(ranks[b]==ra)+int(ranks[c]==ra)+int(ranks[d]==ra)+int(ranks[e]==ra)
							kind="four" if same>=4 or same==1 else "house"
						fives.append({"mask":abcd|(1<<e),"type":kind,"size":5})
	return pairs+triples+quads+fives+singles

static func finder(all_groups: Array) -> Array:
	var counts := {}
	var rounds := []
	var result := []
	for group in all_groups:
		var kind: String=group.type
		var index: int=counts.get(kind,0)
		if index==rounds.size():rounds.append([])
		rounds[index].append(group)
		counts[kind]=index+1
	for row in rounds:result.append_array(row)
	return result
