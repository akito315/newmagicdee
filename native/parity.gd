extends SceneTree
# Offline regression data captured from the unmodified 0.6h browser build.
var rules=preload("res://defense.gd").new()
var faults=0
var fields=0
# Keep the archived HTML dataset immutable. Both sides of every approved
# PC6/PC7 change must match; any other difference still fails the run.
const FIELD_CHANGES={"fieldStyles.frost[2]":[8,5],"fieldStyles.fire[2]":[6,5],"fieldStyles.quake[2]":[1,2.5],"fieldStyles.quake[3]":[34,14]}
var approved=0
func compare(a,b,path):
	if a is Dictionary and b is Dictionary:
		for k in a:
			var key=int(k) if k.is_valid_int() and b.has(int(k)) else k
			if not b.has(key):
				miss(path+"."+k,"missing",a[k])
			else:compare(a[k],b[key],path+"."+k)
		for k in b:
			if not a.has(str(k)) and not b[k] is Callable and b[k]!=null:miss(path+"."+str(k),"extra",b[k])
	elif a is Array and b is Array:
		if a.size()!=b.size():miss(path,a.size(),b.size())
		for i in mini(a.size(),b.size()):compare(a[i],b[i],path+"["+str(i)+"]")
	elif a==null and b is Callable:pass
	elif (a is int or a is float) and (b is int or b is float):
		if FIELD_CHANGES.has(path):
			var change=FIELD_CHANGES[path]
			if a!=change[0] or b!=change[1]:miss(path,a,b)
			else:
				approved+=1
				print("Approved ", path, " ", a, " -> ", b)
		elif absf(a-b)>0.000001:miss(path,a,b)
		fields+=1
	elif not is_same(a,b):miss(path,a,b)
	else:fields+=1

func miss(path,a,b):
	if faults<18:print("Mismatch ",path," HTML ",str(a).left(70)," native ",str(b).left(70))
	faults+=1

func _init():
	rules.v_tick({"init":true,"trial":true})
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://../tests/0.6h-parity.json"))
	for k in data.table:
		var before=faults
		var sample=rules.get("v_"+k)
		if k=="rewards":
			# PC11 appended 20 entries after the browser's 52 and added one
			# family key. Compare every legacy field in the original order.
			if sample.size()!=72 or data.table[k].size()!=52:miss(k,52,sample.size())
			for j in sample.size():
				var o=sample[j]
				if not o.get("category",-1) in range(8):miss(k,"category",j)
				if j>=52 and o.name!=rules.Bazaar.CATALOG[j-52][0]:miss(k,"append",j)
			sample=sample.slice(0,52).duplicate(true)
			for o in sample:o.erase("category")
		compare(data.table[k],sample,k)
		print(k," (",data.table[k].size(),") differences ",faults-before)
	if approved!=FIELD_CHANGES.size():miss("field data coverage",FIELD_CHANGES.size(),approved)
	print("Compared data leaves ",fields," approved changes ",approved)
	var deck=rules.v_freshDeck()
	deck.sort_custom(func(a,b):return a.id<b.id)
	var start=faults
	for row in data.matrix:
		var cards=[]
		for id in row[0]:cards.append(deck[int(id)])
		var kind=rules.v_handType(cards)
		compare(row[1],kind,"type "+str(row[0]))
		compare(row[2],rules.v_rankBonus(cards,kind),"rank "+str(row[0]))
	print("Hand and rank cases ",data.matrix.size()," differences ",faults-start)
	start=faults
	for row in data.rates:
		compare(row[2],rules.v_cardRates(row[0],row[1],null),"rates")
		compare(row[3],rules.v_nextFatigue(row[1],row[0]),"fatigue")
	print("Fatigue cases ",data.rates.size()," differences ",faults-start)
	print("Total differences ",faults)
	quit(1 if faults else 0)
