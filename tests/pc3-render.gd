extends SceneTree
# Exercise the native scene with a memory-only profile and deterministic
# poses. Stills are contact sheets, not a recording or a complete playthrough.
const Flight=preload("res://flight.gd")
const IDS=[2,12,15,16,20,27,29,31,35,36,37]
var game
var failures=0

func _init():call_deferred("probe")
func check(ok,subject):
	if not ok:
		print("FAIL ",subject)
		failures+=1

func wait_frames(n):
	for i in n:await RenderingServer.frame_post_draw

func trigger(axis,amount):
	var event=InputEventJoypadMotion.new()
	event.axis=axis
	event.axis_value=amount
	game._input(event)
	game._process(1./60)

func start_button():
	var btn=InputEventJoypadButton.new()
	btn.button_index=JOY_BUTTON_START
	btn.pressed=true
	game._input(btn)
	game._process(1./60)

func input_cases():
	game.assist=false
	for n in 3:
		trigger(JOY_AXIS_TRIGGER_LEFT,1.)
		check(game.g.mode=="paused","LT pauses")
		trigger(JOY_AXIS_TRIGGER_LEFT,0.)
		check(not game.triggered[JOY_AXIS_TRIGGER_LEFT],"LT release")
		start_button()
		check(game.g.mode=="playing","Start resumes")
	game.act("select",0)
	game._process(1./60)
	trigger(JOY_AXIS_TRIGGER_RIGHT,1.)
	check(game.g.aim.size()>0,"RT aims")
	start_button()
	trigger(JOY_AXIS_TRIGGER_RIGHT,0.)
	start_button()
	check(game.driver.rules.v_game.handsPlayed==0,"No cast on pause")
	trigger(JOY_AXIS_TRIGGER_RIGHT,1.)
	check(game.rt_armed,"RT can aim again")
	game.act("cancel")
	game._process(1./60)
	trigger(JOY_AXIS_TRIGGER_RIGHT,0.)
	check(game.driver.rules.v_game.handsPlayed==0,"No cast on cancel")
	print("Repeated LT and interrupted RT errors ",failures)

func probe():
	if not "--native-test" in OS.get_cmdline_user_args():quit(2);return
	game=load("res://fortress.tscn").instantiate()
	root.add_child(game)
	game.test_clock=-10000
	await wait_frames(4)
	game.act("deploy")
	await wait_frames(2)
	game.act("choice",0)
	await wait_frames(2)
	game.set_process(false)
	input_cases()
	var sim=game.driver.rules
	check(sim.v_wingIds==IDS,"flight order")
	var mesh=game.flight
	for index in [1,3]:
		var atlas=mesh.painted[index].get_image()
		for slot in 11:
			var rect=Flight.region(index,slot)
			var solid=0
			var white=0
			for row in range(2,int(rect.size.y),5):
				for col in range(2,int(rect.size.x),5):
					var c=atlas.get_pixel(int(rect.position.x)+col,int(rect.position.y)+row)
					if c.a>.36:solid+=1
					if c.a>.25 and minf(c.r,minf(c.g,c.b))>.89:white+=1
			check(solid>35 and white==0,"alpha "+str([index,slot,solid,white]))
	var world=game.layers[0]
	for layer in game.layers:
		if layer!=world:layer.hide()
	world.g.enemies=[]
	world.g.units=[]
	world.g.towers=[]
	world.t=.15
	var points=[]
	for row in 11:
		var id=IDS[row]
		for column in 8:
			var direction=[0,1,2,3,4,-3,-2,-1][column]
			var px=176+88*row
			var py=58+column*55
			var e=[px,py,id,12.,1.,0.,false,false,"",1,false,1.,null,0.,0.,row*.1,direction,null]
			world.g.enemies.append(e)
			points.append(Vector2(px,py))
	world.queue_redraw()
	await wait_frames(3)
	var sheet=root.get_texture().get_image()
	var scale=sheet.get_width()/1280.
	sheet.get_region(Rect2i(132*scale,0,970*scale,469*scale)).save_jpg("user://pc3-flight.jpg",.96)
	for p in points:
		var centre=p+Vector2(0,-14)
		var area=Rect2i((centre-Vector2(15,15))*scale,Vector2(30,30)*scale)
		var patch=sheet.get_region(area)
		var bright=0
		for y in range(0,patch.get_height(),2):
			for x in range(0,patch.get_width(),2):
				if patch.get_pixel(x,y).v>.48:bright+=1
		check(bright>=2,"visible "+str(p))
	# Render landing through the real snapshot, including the short boss stun.
	world.g.enemies=[]
	for row in 11:
		var id=IDS[row]
		var enemy={"skin":id,"x":176+row*88,"y":120,"hp":100,"maxHp":100,"radius":15,"phase":row*.3,"element":1,"flash":0,"shot":0,"direction":0}
		sim.v_game.time=1.
		var duration=1.5*(.35 if id==37 else 1.)
		sim.v_downEnemy(enemy,duration)
		var fall=enemy.fallState
		for stamp in [1.,fall.contact-.02,fall.contact,fall.contact+.07,fall.end-.04,fall.end]:
			var h=Flight.pose(fall,stamp)
			sim.v_game.time=stamp
			check(sim.v_airborne(enemy)==(stamp<fall.contact or stamp>=fall.end),"landing rule")
			if stamp==fall.contact:check(h.x==0. and h.y==1.,"contact")
			if stamp==fall.end:check(h.x==1.,"recovery")
			if stamp==fall.contact+.07:
				var data=sim.part_snapshot_227380(enemy,stamp,[])
				world.g.enemies.append(data)
				check(data[17]==fall and h.w>0,"squash")
	world.t=1.37
	world.queue_redraw()
	await wait_frames(2)
	root.get_texture().get_image().get_region(Rect2i(132*scale,52*scale,970*scale,106*scale)).save_jpg("user://pc3-ground.jpg",.96)
	print("88 directions, 22 keyed cells, 11 falls. Checks failed ",failures)
	if failures:
		quit(1)
		return
	await game.finish_app()
