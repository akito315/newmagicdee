extends SceneTree
# Capture a single still, and count distinct actor crops in memory over one
# simulated second. No frames or video streams are written to disk.
func _init():call_deferred("run")

func run():
	var scene=load("res://fortress.tscn").instantiate()
	root.add_child(scene)
	scene.test_clock=-10000
	for i in 5:await RenderingServer.frame_post_draw
	scene.act("deploy")
	for i in 4:await RenderingServer.frame_post_draw
	scene.set_process(false)
	var world=scene.layers[0]
	for layer in scene.layers:
		if layer!=world:layer.hide()
	var state=scene.g
	state.enemies=[]
	state.towers=[]
	state.units=[]
	state.zones=[]
	state.fence=0
	var digests=[]
	var regions=[]
	var total=scene.driver.rules.v_enemySpecies.size()
	for id in total:
		var x=122+115*(id%10)
		var y=92+107*int(id/10)
		var r=19. if id in [5,13,25,37] else 16.
		state.enemies.append([x,y,id,r,1.,.23,false,false,"",id%4,false,1.,null,0.,0.,id*.173,0,null,0.,[],PI*.5])
		regions.append(Rect2i(x-46,y-64,92,88))
		digests.append({})
	world.update_state(state)
	# Flat ground, frozen camera, no other entities near sample regions.
	for child in world.get_children():child.hide()
	for j in 5:await RenderingServer.frame_post_draw
	for frame in 30:
		world.t=3.+frame/30.
		world.queue_redraw()
		await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		assert(shot.get_size()==Vector2i(1280,720))
		for id in total:
			var bytes=shot.get_region(regions[id]).get_data()
			digests[id][hash(bytes)]=true
		if frame==0:shot.save_jpg("user://pc4-roster.jpg",.95)
	var failed=0
	for id in total:
		if digests[id].size()!=30:
			print("Motion check ",id," unique ",digests[id].size())
			failed+=1
	print("Species ",total," each 30 distinct stills at 30Hz. Failed ",failed)
	await scene.finish_app()
