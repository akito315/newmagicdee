extends SceneTree
# Run under the native project with the absolute --script path. Never opens a save.
const Terrain=preload("res://world.gd")
var sim=preload("res://defense.gd").new()
var failures=0
# PC11 hash of species, spawn X/Y and clamped X/Y at seven heights.
const PC11="a81092bf1f4530d2611bd795af0f84f38ee557b29ceb252922359a82522e05d9"
var sha=HashingContext.new()
func check_path(e):
	var key=[e.skin,float(e.x),float(e.y)]
	var probe=e.duplicate()
	for y in [37.,136.,171.,218.,310.,460.,528.]:
		probe.y=y
		probe.x=63. if probe.x<640. else 1220.
		sim.v_constrainEntry(probe)
		key.append_array([float(probe.x),float(probe.y)])
	sha.update(var_to_bytes(key))

func tick(commands):
	return sim.v_tick({"dt":1./60,"commands":commands,"x":640,"y":300,"assist":false,"bench":-1})

func _init():
	seed(146)
	sha.start(HashingContext.HASH_SHA256)
	sim.v_tick({"init":true,"trial":true})
	for chapter in 6:
		var rect=Terrain.gate_rect(sim,chapter)
		var ground=0
		var air=0
		var misplaced=0
		var illegal=0
		for i in range(chapter*10,chapter*10+10):
			tick([["start",0]])
			tick([["choice",0]])
			if sim.v_mode=="reward":tick([["choice",0]])
			var battle=sim.v_game
			battle.wave=i
			battle.map=chapter
			battle.randomState=177+i
			battle.enemies.clear()
			battle.spawned=0
			var attempts=0
			while battle.spawned<sim.v_waves[i].count and attempts<1000:
				sim.ground_entries.clear()
				sim.v_spawnBatch()
				attempts+=1
				var index=0
				for e in battle.enemies:
					check_path(e)
					if sim.v_airborne(e):
						air+=1
					else:ground+=1
					var lane=sim.v_entryBounds(e)
					if e.x<lane.lo-.01 or e.x>lane.hi+.01 or (not sim.v_airborne(e) and e.y<sim.v_groundStart(e)):illegal+=1
					var outside=absf(e.x-rect.get_center().x)>=rect.size.x*.5-22.
					var gap=e.y-Terrain.gate_y(rect,chapter,e.x)
					if outside or gap<11.99 or gap>43.01 or absf(e.x-rect.get_center().x)>(rect.size.x*.5-22.)*.89:misplaced+=1
					if index>=sim.ground_entries.size() or not sim.ground_entries[index].is_equal_approx(Vector3(e.x,e.y,battle.time)):
						failures+=1
					index+=1
				if index!=sim.ground_entries.size():failures+=1
				battle.enemies.clear()
			if battle.spawned<sim.v_waves[i].count:failures+=1
			tick([["back","forfeit"]])
		failures+=misplaced+illegal
		if ground==0:failures+=1
		print("Chapter ",chapter+1," ground ",ground," air ",air," misplaced ",misplaced," illegal ",illegal)
	var digest=sha.finish().hex_encode()
	print("Coordinate hash ",digest)
	if digest!=PC11:failures+=1
	print("Ingress checks failed ",failures)
	quit(int(failures>0))
