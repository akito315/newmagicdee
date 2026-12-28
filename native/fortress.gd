extends Node2D
var driver=preload("res://combat.gd").new()
var score=preload("res://score.gd").new()
var hud=preload("res://hud.gd").new()
var layers=[]
var arena=CanvasLayer.new()
var folio_width=0.
var folio_face=0
var folio_aim=Vector2.ZERO
var folio_pad=false
var last_draft_press=-1.

# Rewards can enter via the battle queue or a pack in the shop state. Their
# layout must not depend on the number of cards or the way the run was loaded.
func central_draft() -> bool:
	if screen!="":return false
	if g.get("mode")=="reward":return true
	if g.get("mode")!="shop":return false
	var run=driver.rules.v_game
	return run.get("draft") or run.get("market",{}).get("attune") or run.get("freePack")

# Reframe only the canvas. No screenshot, second battlefield, input remap or
# change to spawn limits. The whole 1280x720 field fits inside the open side.
func frame_field():
	var book=screen=="ledger"
	var comparing=screen=="" and g.get("mode")=="equipment"
	folio_width=0.
	var view=Transform2D.IDENTITY
	view.origin=Vector2(margin,0)
	if g.has("player") and (book or comparing):
		folio_width=(554.+minf(125.,margin*.45)) if book else (421.+minf(82.,margin*.32))
		var space=1280.+2*margin-folio_width
		var zoom=minf(.85,space/1280.)
		view=Transform2D(0.,Vector2(zoom,zoom),0.,Vector2((space-1280.*zoom)*.5,(720.-720.*zoom)*.5-10.))
		for item in hud.glass:item.hide()
	if arena.transform!=view:arena.transform=view

func turn_page(step):
	album_tab=posmod(album_tab+step,4)
	nav=album_tab+1

func thumb(step):
	folio_pad=true
	if abs(step)==1:folio_face=posmod(folio_face+step,54)
	elif folio_face>=52:folio_face=(39 if step<0 else 0)+(folio_face-52)*12
	elif folio_face+step not in range(52):folio_face=52+int(folio_face%13>=7)
	else:folio_face+=step

var g:Dictionary
var db:Dictionary
var flight=preload("res://flight.gd").new()
var images={}
var root=""
var font:Font
var display_face:Font
var fader=-1
var glow:GradientTexture2D
var screen="home"
var grab_slot=-1
var pointing=Vector2(640,275)
var commands=[]
var assist=false
var slow=true
var focus_pct=30
var central=true
var forging=-1
var chosen_id=-1
var desired_suit=-1
var album_tab=0
var reduce=false
var peek_range=false
var pick=0
var page=0
var chapter=0
var examine=-1
var inspected_slot=-1
var cursor=-1
var held=false
var hold_at=0.
var detail=false
var guide_pos=0
var wall_pad=false
var wall_key=false
var atlas_views={}
var mouse_start=Vector2.ZERO
var drag=false
var deselect=-1
var bench_mode=false
var sample_tick=0
var pad=false
var nav=0
var stick_latch=false
var pin=""
var opts=ConfigFile.new()
var test=false
var test_clock=0
var test_part=-1
var last_us=0
var start_us=0
var test_data=[]
var import_text=""
var proposed={}
var muted=false
var display_preset=0
const SIZES=[Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]
var message=""
var cachedir=""
var margin=0.
var classic=false
var load_score=0.
var frugal=false
var total_time=0.0
var loader=Thread.new()
var waiting=Mutex.new()
var pending={}
var stop_load=false

func _ready():
	test=OS.get_cmdline_user_args().has("--native-test")
	get_tree().auto_accept_quit=false
	get_window().min_size=Vector2i(800,450)
	Engine.max_fps=120
	g=driver.open(test)
	if driver.failed!="":
		push_error(driver.failed)
		OS.alert(driver.failed,"鋤DEE魔法守城")
		get_tree().quit(1)
		return
	db=driver.database
	root=driver.path+"assets/"
	if OS.has_feature("editor") and not DirAccess.dir_exists_absolute(root):root=ProjectSettings.globalize_path("res://../assets/")
	var face=FontFile.new()
	if face.load_dynamic_font(driver.path+"noto.otf")==OK:font=face
	else:
		var f=SystemFont.new()
		f.font_names=PackedStringArray(["Microsoft JhengHei","Noto Sans CJK TC","PingFang TC"])
		font=f
	var headings=FontFile.new()
	display_face=headings if headings.load_dynamic_font(driver.path+"vespers.otf")==OK else font
	glow=GradientTexture2D.new()
	glow.width=96;glow.height=96
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5);glow.fill_to=Vector2(.5,0)
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0,.13,.38,1])
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.67),Color(1,1,1,.20),Color(1,1,1,0)])
	glow.gradient=grad
	add_child(score)
	score.configure(driver.path)
	if not test and opts.load("user://settings.ini")==OK:
		assist=opts.get_value("pc","assist",false)
		slow=opts.get_value("pc","slow",true)
		central=opts.get_value("pc","central",true)
		focus_pct=int(opts.get_value("pc","focus_pct",30))
		if focus_pct not in [20,30,50]:focus_pct=30
		muted=opts.get_value("pc","muted",false)
		AudioServer.set_bus_mute(0,muted)
		classic=opts.get_value("pc","classic",false)
		reduce=opts.get_value("pc","reduce",false)
		score.language=opts.get_value("pc","voice","ja")
		score.gains=opts.get_value("pc","volume",[.38,.57,.67])
	if not test and DisplayServer.get_name()!="headless":
		var px=DisplayServer.screen_get_size(get_window().current_screen)
		var best=2 if px.x>=2560 and px.y>=1440 else (1 if px.x>=1920 and px.y>=1080 else 0)
		display_preset=clampi(opts.get_value("pc","resolution",best),0,best)
		choose_size()
	layers=[preload("res://world.gd").new(),preload("res://spell_layer.gd").new(),preload("res://facets.gd").new(),preload("res://front.gd").new(),hud]
	arena.layer=-1
	add_child(arena)
	for layer in layers:
		layer.app=self
		if layer==hud:add_child(layer)
		else:arena.add_child(layer)
	for key in ["gothic-relics","chapter-gilt","armoury","miracles","star-vault","crescent-wall","codex-tools","sigils","seals","masks","four-heroes-menu","title-lettering","menu-relics","grimoire-deck","hero-skills","ruined-pass","volume-1","apprentice-action","raider"]:texture(key)
	loader.start(_warmup)
	if DisplayServer.get_name()!="headless":
		flight.prepare(self)
		for name in ["grimoire-deck","wind-white-tiger","siege-ogre","void-wolf","overlord"]:
			prepare_atlas(name)

# Bake the original HTML display layers once on the GPU, separately from the
# unmodified source files. The HUD then samples only the required rectangle.
func prepare_atlas(key):
	var tx=texture(key)
	var v=SubViewport.new()
	v.size=tx.get_size()
	v.disable_3d=true
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(v)
	var layer=Sprite2D.new()
	layer.centered=false
	layer.texture=tx
	var mat=ShaderMaterial.new()
	if key in ["grimoire-deck","wind-white-tiger"]:
		mat.shader=preload("res://parchment.gdshader")
		mat.set_shader_parameter("tiger",key=="wind-white-tiger")
	else:mat.shader=preload("res://actor_edge.gdshader")
	layer.material=mat
	v.add_child(layer)
	atlas_views[key]=v.get_texture()

func paper(id):
	return atlas("wind-white-tiger" if id==51 else "grimoire-deck")

func atlas(key):
	return atlas_views[key] if atlas_views.has(key) else texture(key)

func _warmup():
	var names=["combo-crest","combo-letters","cancel-hand","find-hand","assist-cast","treasury","loot-relics","device-sigils","talent-relics","raider","void-wolf","siege-ogre","overlord","apprentice-stride","flight-front","flight-side","flight-back","grounded","cast-directions","turret-heads","archer","invaders","void-bat","puppeteer-conduct","puppet-directions","puppet-gait","rune-snare","emplacements","tempest-fire","tempest-frost","tempest-gale","tempest-sand","tempest-quake"]
	for n in [1,2,4,8,3,5,6,9,10,12,7,11,13,14,15]:
		for part in ["volume-","bloom-","flow-","crest-"]:names.append(part+str(n))
	for key in names:
		if stop_load:return
		var img=Image.load_from_file(root+key+(".png" if key in ["assist-cast","find-hand"] else ".webp"))
		if img:
			waiting.lock()
			pending[key]=img
			waiting.unlock()

func texture(key):
	if not images.has(key):
		waiting.lock()
		var img=pending.get(key)
		pending.erase(key)
		waiting.unlock()
		if not img:img=Image.load_from_file(root+key+(".png" if key in ["assist-cast","find-hand"] else ".webp"))
		if img and key in ["seals","sigils","codex-tools"]:
			# Black-matte inventory art is composed on the menu itself. Convert
			# very dark atlas pixels once at load time, never in the draw loop.
			img.convert(Image.FORMAT_RGBA8)
			var data=img.get_data()
			for i in range(0,data.size(),4):
				var peak=maxi(data[i],maxi(data[i+1],data[i+2]))
				if peak<35:data[i+3]=clampi((peak-12)*11,0,255)
			img.set_data(img.get_width(),img.get_height(),false,Image.FORMAT_RGBA8,data)
		if img and key=="miracles":
			# The shared engraved sheet has a translucent white underpainting.
			# Remove the veil while the CPU copy is resident, before minification.
			img.convert(Image.FORMAT_RGBA8)
			var coverage=img.get_data()
			for j in range(3,coverage.size(),4):
				coverage[j]=clampi((coverage[j]-218)*7,0,255)
			img.set_data(img.get_width(),img.get_height(),false,Image.FORMAT_RGBA8,coverage)
			img.fix_alpha_edges()
		if img and key in ["gothic-relics","chapter-gilt","armoury","miracles","star-vault","crescent-wall"]:
			img.generate_mipmaps()
		if img:images[key]=ImageTexture.create_from_image(img)
		else:images[key]=null
	return images[key]

var closing=false
func finish_app():
	if closing:return
	closing=true
	set_process(false)
	set_process_input(false)
	score.silence()
	# Fixed-step clients must let the real audio mixer finish its last buffer.
	var drain=Time.get_ticks_msec()+180
	while Time.get_ticks_msec()<drain:
		OS.delay_msec(5)
		await get_tree().process_frame
	get_tree().quit()

func _exit_tree():
	stop_load=true
	if loader.is_started():loader.wait_to_finish()
	driver.shutdown()

func _notification(n):
	if n in [NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT] and fader>=0:
		release_fader()
	if n==NOTIFICATION_WM_CLOSE_REQUEST:
		if not test and g.has("player"):driver.exchange({"commands":[["save"]]})
		finish_app()
	if n==NOTIFICATION_APPLICATION_FOCUS_OUT and not test and g.get("mode")=="playing":
		commands.append(["pause"])
		drag=false;held=false

func choose_size():
	var win=get_window()
	var work=DisplayServer.screen_get_usable_rect(win.current_screen)
	var px=DisplayServer.screen_get_size(win.current_screen)
	var target=SIZES[display_preset]
	if target.x>work.size.x or target.y>work.size.y:
		if target.x<=px.x and target.y<=px.y:win.mode=Window.MODE_FULLSCREEN
		return
	win.mode=Window.MODE_WINDOWED
	win.size=target
	win.position=work.position+(work.size-target)/2

func save_settings():
	if test:return
	for v in [["resolution",display_preset],["muted",muted],["classic",classic],["assist",assist],["slow",slow],["central",central],["focus_pct",focus_pct],["reduce",reduce],["voice",score.language],["volume",score.gains]]:
		opts.set_value("pc",v[0],v[1])
	opts.save("user://settings.ini")

func go(to):
	release_fader()
	if screen=="home" and to!="home":hud.recall(to)
	if to=="home":hud.deck_in=total_time
	if to!="import":
		import_text=""
		proposed={}
	grab_slot=-1
	screen=to;page=0;chapter=0;examine=-1;nav=0;message="";pin=""
	hud.buttons=[]

func end_forge():
	forging=-1
	chosen_id=-1
	desired_suit=-1
	album_tab=0
	nav=0

func act(a,b=null):
	if a=="":return
	if a=="choice" and g.mode in ["reward","equipment"] and (commands or b==null or int(b) not in range(g.choices.size()) or g.choices[int(b)][1]):return
	if a in ["choice","market","atelier"] and central_draft():
		last_draft_press=total_time
	if a=="choice" and g.mode=="reward":
		hud.stamp_choice(b)
		score.play_events([["relic",2]])
	# Only a press that started the current aim can commit on RT release.
	if a in ["pause","back","shop","end_preview","cancel","skill","extra","select","find","assist","cast","aim"]:
		rt_armed=false
	if a in ["pause","back","shop","end_preview","cancel"]:
		wall_key=false
		wall_pad=false
		if a=="end_preview":held=false;drag=false
	match a:
		"home","roster","settings","library","academy","pin","gold","confirm","restart","replace","inventory","guide","report":
			go(a)
		"bestiary":
			go("library");chapter=2
		"clip":
			if not test:
				var name="0.5g-"+("elements" if b==1 else "spells")+".mp4"
				var path=driver.path+"films/"+name
				if OS.has_feature("editor") and not FileAccess.file_exists(path):path=ProjectSettings.globalize_path("res://../design/"+name)
				OS.shell_open(path)
		"resolution":
			var px=DisplayServer.screen_get_size(get_window().current_screen)
			var best=2 if px.x>=2560 and px.y>=1440 else (1 if px.x>=1920 and px.y>=1080 else 0)
			display_preset=(display_preset+1)%(best+1)
			choose_size()
			save_settings()
		"mute":
			muted=not muted
			AudioServer.set_bus_mute(0,muted)
			save_settings()
		"retry":
			commands.append(["save"])
		"read_vault":
			if not driver.can_import():return
			import_text=DisplayServer.clipboard_get()
			proposed=driver.web_profile(import_text)
			if proposed:
				go("import")
			else:
				import_text=""
				message="請複製網頁版玩家金庫備份完整內容"
		"accept_vault":
			if driver.import_web(import_text):
				g=driver.connect_slot(false)
				go("home")
			else:
				go("settings")
				message="未能匯入，已保留原檔"
		"menu":
			go("")
		"roster_check":
			go("replace" if g.slot else "roster")
		"ledger":
			if screen=="ledger":
				pointing=folio_aim
				go("")
			elif g.mode=="playing" and not screen and not g.transition and not held and not wall_key and not wall_pad and not drag and not g.placing and not commands:
				end_forge()
				rt_armed=false
				detail=false
				folio_aim=pointing
				folio_face=0
				folio_pad=pad
				go("ledger")
		"zone":
			album_tab=b
			chosen_id=-1
			nav=b+1 if screen=="ledger" else 0
		"forge":
			end_forge()
			forging=b
		"target":
			chosen_id=b
			desired_suit=-1
		"suit":
			desired_suit=b
		"atelier":
			if commands:return
			commands.append(["atelier",b])
			end_forge()
		"choice":
			if g.mode=="shop":
				if commands:return
				# First focus on the confirmation screen is always Cancel.
				var shop_rules=driver.rules
				nav=shop_rules.v_shopSlots.find(shop_rules.v_shopSlot) if shop_rules.v_pendingTrade else (b if b in [0,1,2] else 0)
			commands.append([a,b])
		"market":
			if commands:return
			end_forge()
			nav=0
			commands.append([a,b])
		"role":
			pick=int(b)
		"deploy":
			if pick>0 and not g.trial and not db.rolePurchases[pick] in g.profile.owned:
				go("academy");chapter=5;examine=db.studies.size()-4+pick
			else:
				go("");commands.append(["start",pick])
		"resume":
			go("");commands.append(["resume"])
		"restart_ok":
			go("");commands.append(["start",int(g.role)])
		"back":
			go("home");commands.append(["back",b])
		"page":
			page=maxi(0,int(page+b));examine=-1;nav=0
		"tab":
			chapter=b;page=0;examine=-1;nav=0
		"inspect":
			examine=b
		"author":
			g=driver.connect_slot(false);go("settings")
		"pin_ok":
			if screen=="gold":
				if pin.is_valid_int():commands.append(["credit",int(pin)])
				go("" if g.has("player") else "settings")
			elif pin.sha256_text()=="3dae35a974004d9515fef8861fab0acb4d8774bfdf5b1fa29e9f0e27c0ed4b23":
				g=driver.connect_slot(true);go("settings")
			else:
				pin="";message="密碼不正確"
		"digit":
			if pin.length()<8:pin+=str(b)
		"del":pin=pin.left(-1)
		"volume":
			score.gains[b]=fmod(snappedf(score.gains[b],.2)+.2,1.2)
			if score.gains[b]>1.01:score.gains[b]=0
			save_settings()
		"voice":
			score.language="en" if score.language=="ja" else "ja";save_settings()
		"assist_opt":
			assist=not assist;save_settings()
		"central_opt":
			central=not central
			save_settings()
		"slow_opt":
			if not slow:slow=true;focus_pct=20
			elif focus_pct==50:slow=false
			else:focus_pct=30 if focus_pct==20 else 50
			save_settings()
		"reduce":
			reduce=not reduce;save_settings()
		"art":
			classic=not classic;save_settings()
		"fullscreen":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"skill":
			held=true;hold_at=total_time
			if g.role!=3:commands.append([a])
		"release":
			if g.role!=3:commands.append([a])
			elif held and total_time-hold_at<.38:commands.append(["skill"])
		"cancel":
			held=false;drag=false;detail=false
			commands.append(["cancel"])
		"equipment_detail":
			if g.mode=="playing":
				inspected_slot=int(b)
				commands.append(["pause"])
		"pause":
			if forging!=-1:end_forge();return
			go("");commands.append([a])
		_:
			commands.append([a,b])
	if a not in ["release","select","cast","aim","assist"]:score.sample("select",1,.09)

func cancel():
	if screen=="ledger":act("ledger");return
	if forging!=-1:end_forge();return
	if screen!="":
		if screen in ["inventory","confirm","restart","report"]:go("")
		elif screen in ["pin","gold","import"]:go("settings")
		elif screen in ["settings","guide"] and g.has("player"):go("")
		elif screen!="home":go("home")
	elif g.mode=="playing" and (g.aim or g.placing):act("end_preview")
	elif g.mode in ["win","lose"]:act("back")
	else:act("pause")

func adjust_fader():
	if fader<0:return
	var position_in_track=inverse_lerp(hud.MIX_LEFT,hud.MIX_RIGHT,pointing.x)
	score.gains[fader]=clampf(snappedf(position_in_track,.01),0.,1.)

func release_fader():
	if fader<0:return
	fader=-1
	save_settings()

func _input(e):
	if e is InputEventMouseMotion:
		if screen=="ledger":folio_pad=false
		pad=false
		pointing=get_local_mouse_position()
		if fader>=0:
			if e.button_mask&MOUSE_BUTTON_MASK_LEFT:adjust_fader()
			else:release_fader()
			return
	if e is InputEventMouseButton:
		pad=false;pointing=get_local_mouse_position()
		if not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			if fader>=0:
				adjust_fader()
				release_fader()
				return
			if grab_slot>=0:
				var from=grab_slot
				grab_slot=-1
				for item in hud.buttons:
					if item[1]=="order" and item[0].has_point(pointing):
						if item[2]==from:act("order",from)
						else:act("swap",[from,item[2]])
						break
				return
			if held:act("release");held=false
			if drag and pointing.y<570 and pointing.distance_to(mouse_start)>(32 if central else 14):
				act("aim");act("cast")
			elif drag and deselect>=0:act("select",deselect)
			drag=false
			return
		if not e.pressed:return
		if screen=="ledger" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			turn_page(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and screen in ["library","inventory","academy","report"]:
			var target=1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
			for b in hud.buttons:
				if b[1]=="page" and b[2]==target:act("page",target);break
			return
		if e.button_index==MOUSE_BUTTON_RIGHT:
			if grab_slot>=0:grab_slot=-1;return
			if g.mode=="playing" and not screen:act("end_preview" if g.aim else "cancel")
			else:cancel()
			return
		if e.button_index!=MOUSE_BUTTON_LEFT:return
		if e.double_click and (central_draft() or folio_width>0. or total_time-last_draft_press<.35 or total_time-hud.loot_at<.35):return
		for i in range(hud.buttons.size()-1,-1,-1):
			var b=hud.buttons[i]
			if b[0].has_point(pointing):
				if b[1]=="volume" and pointing.x>=hud.MIX_LEFT-7 and pointing.x<=hud.MIX_RIGHT+7:
					fader=int(b[2])
					adjust_fader()
					return
				if b[1]=="order":grab_slot=b[2];return
				if b[1]=="select":
					mouse_start=pointing;drag=true;deselect=-1
					if g.hand[int(b[2])][1]:
						deselect=int(b[2]);return
				act(b[1],b[2])
				return
		if g.mode=="playing" and screen=="":act("cast")
	if e is InputEventKey:
		if e.echo:return
		if e.keycode==KEY_E and not e.pressed:
			if wall_key:act("wall_release")
			wall_key=false
			return
		if e.keycode==KEY_Q and not e.pressed:
			if held:act("release");held=false
			return
		if not e.pressed:return
		if e.keycode==KEY_TAB and (screen=="ledger" or (not screen and g.mode=="playing")):act("ledger");return
		if e.keycode==KEY_M:act("mute");return
		if e.keycode==KEY_F11:act("fullscreen");return
		if e.keycode==KEY_ESCAPE:cancel();return
		if screen=="ledger":
			if e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
				thumb({KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-13,KEY_DOWN:13}[e.keycode])
			elif e.keycode in [KEY_Q,KEY_E,KEY_PAGEUP,KEY_PAGEDOWN]:turn_page(-1 if e.keycode in [KEY_Q,KEY_PAGEUP] else 1)
			elif e.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:turn_page(e.keycode-KEY_1-album_tab)
			elif e.keycode==KEY_ENTER:act("ledger")
			return
		if screen in ["pin","gold"]:
			if e.keycode==KEY_BACKSPACE:act("del")
			elif e.keycode==KEY_ENTER:act("pin_ok")
			elif e.unicode>=48 and e.unicode<=57:act("digit",e.unicode-48)
			return
		if screen!="" or g.mode!="playing":
			if g.mode=="shop" and not screen:
				var key={KEY_1:0,KEY_2:1,KEY_3:2,KEY_4:3,KEY_5:4}.get(e.keycode)
				var rules=driver.rules
				if key!=null:
					for item in hud.buttons:
						if item[1]=="atelier" and item[2] is Array and item[2]==["take",key]:
							act(item[1],item[2]);return
						if (item[1]=="market" and item[2] in [10+key,30+key,40+key] or item[1]=="choice" and item[2]==key and key<3 and not rules.v_pendingTrade):
							act(item[1],item[2]);return
				if e.keycode in [KEY_U,KEY_I,KEY_O] and not rules.v_pendingTrade:
					var action={KEY_U:1,KEY_I:0,KEY_O:3}[e.keycode]
					for item in hud.buttons:
						if item[1]=="market" and item[2]==action:act("market",action);return
			if e.keycode>=KEY_1 and e.keycode<=KEY_4 and g.mode in ["equipment","reward"]:act("choice",e.keycode-KEY_1);return
			if e.keycode in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_ENTER,KEY_TAB]:
				nav_action(0 if e.keycode==KEY_ENTER else (-1 if e.keycode in [KEY_LEFT,KEY_UP] else 1))
			return
		match e.keycode:
			KEY_C:act("find")
			KEY_X:act("cancel")
			KEY_F:if assist:act("assist")
			KEY_Q:act("skill")
			KEY_E:
				if g.extraId=="rampart" and not g.wall and not g.placing:
					wall_key=true
					pointing=Vector2(clampf(g.player[0],driver.rules.v_LEFT+200,driver.rules.v_RIGHT-200),driver.rules.v_WALL_TOP-112)
				act("extra","key")
			KEY_G:act("field")
			KEY_SPACE:act("skip" if g.transition else "space")
			KEY_P:act("pause")
			KEY_H:act("shop")
			KEY_B:act("speed")
			KEY_N:if g.trial:act("skip")
			_:
				var slot=card_slot(e.keycode)
				if slot>=0 and slot<g.hand.size():act("select",slot)
	if e is InputEventJoypadButton:
		pad=true
		if not e.pressed:
			if e.button_index==JOY_BUTTON_A and wall_pad:
				wall_pad=false
				if g.mode=="playing":act("wall_release")
			if e.button_index==JOY_BUTTON_X and held:act("release");held=false
			return
		var k=e.button_index
		if k==JOY_BUTTON_BACK and (screen=="ledger" or (g.mode=="playing" and Input.is_joy_button_pressed(e.device,JOY_BUTTON_LEFT_SHOULDER))):
			act("ledger")
			return
		if screen=="ledger":
			if k in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:
				thumb({JOY_BUTTON_DPAD_LEFT:-1,JOY_BUTTON_DPAD_RIGHT:1,JOY_BUTTON_DPAD_UP:-13,JOY_BUTTON_DPAD_DOWN:13}[k])
			elif k in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:turn_page(-1 if k==JOY_BUTTON_LEFT_SHOULDER else 1)
			elif k in [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START]:act("ledger")
			return
		if screen=="" and g.mode in ["playing","paused","shop"] and k==JOY_BUTTON_BACK:
			act("pause" if g.mode=="shop" else "shop")
			return
		if screen!="" or g.mode!="playing":
			if screen=="" and g.mode=="shop" and k in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_Y]:
				var section={JOY_BUTTON_LEFT_SHOULDER:0,JOY_BUTTON_RIGHT_SHOULDER:1,JOY_BUTTON_Y:3}[k]
				for item in hud.buttons:
					if item[1]=="market" and item[2]==section:act("market",section);return
			if k==JOY_BUTTON_A or k==JOY_BUTTON_START:cancel()
			elif k==JOY_BUTTON_B:nav_action(0)
			elif k in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT]:nav_action(-1)
			elif k in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT]:nav_action(1)
			return
		if g.transition:
			if k in [JOY_BUTTON_A,JOY_BUTTON_X]:act("skip")
			return
		if detail:
			if k in [JOY_BUTTON_B,JOY_BUTTON_A,JOY_BUTTON_Y,JOY_BUTTON_START]:
				detail=false
				if k==JOY_BUTTON_START:act("pause")
			elif k in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT]:guide_pos=posmod(guide_pos-1,guide_actions().size())
			elif k in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT]:guide_pos=(guide_pos+1)%guide_actions().size()
			return
		var lb=Input.is_joy_button_pressed(e.device,JOY_BUTTON_LEFT_SHOULDER)
		match k:
			JOY_BUTTON_X:act("skill")
			JOY_BUTTON_Y:
				guide_pos=0;detail=true
			JOY_BUTTON_A:
				if g.extraId=="rampart" and not g.wall and not g.placing:
					pointing=Vector2(clampf(g.player[0],driver.rules.v_LEFT+200,driver.rules.v_RIGHT-200),driver.rules.v_WALL_TOP-112)
					wall_pad=true
				act("extra")
			JOY_BUTTON_B:wall_pad=false;act("cancel")
			JOY_BUTTON_START:act("pause")
			JOY_BUTTON_DPAD_DOWN:
				if lb:act("field")
			JOY_BUTTON_DPAD_UP:
				if lb:act("speed")
			JOY_BUTTON_RIGHT_STICK:if not (g.aim or rt_armed):act("find")
			JOY_BUTTON_LEFT_STICK:
				if g.aim or rt_armed:return
				cursor=clampi(cursor,0,g.hand.size()-1)
				act("select",cursor)
			JOY_BUTTON_LEFT_SHOULDER:cursor=g.hand.size()-1 if cursor<0 else posmod(cursor-1,g.hand.size())
			JOY_BUTTON_RIGHT_SHOULDER:
				if central and not g.spread:act("fan")
				cursor=posmod(cursor+1,g.hand.size())
	if e is InputEventJoypadMotion:
		if e.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
			var down=e.axis_value>.55
			if down!=triggered[e.axis]:
				triggered[e.axis]=down
				if g.mode!="playing" or screen!="" or g.transition:
					if e.axis==JOY_AXIS_TRIGGER_RIGHT:rt_armed=false
					return
				if e.axis==JOY_AXIS_TRIGGER_LEFT and down:act("assist" if assist else "pause")
				if e.axis==JOY_AXIS_TRIGGER_RIGHT:
					var release=rt_armed and not down
					rt_armed=false
					if detail or wall_pad or wall_key or g.placing:return
					if down and g.type!=null and g.type!="":
						pointing=Vector2(g.player[0],g.player[1]-.7*db.spells[g.type].reach)
						act("aim")
						rt_armed=true
					elif release:act("cast")

var rt_armed=false
var triggered={JOY_AXIS_TRIGGER_LEFT:false,JOY_AXIS_TRIGGER_RIGHT:false}

func guide_actions():
	var keys=["skill","extra"]
	if g.projector:keys.append("field")
	if assist:keys.append("assist")
	keys.append_array(["find","cancel"])
	return keys

func nav_action(d):
	pad=true
	if not hud.buttons:return
	nav=posmod(nav+d,hud.buttons.size())
	var b=hud.buttons[nav]
	if d==0:act(b[1],b[2])

func motion(dt):
	if wall_key and g.mode=="playing":
		var arrows=Vector2(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP)))
		pointing+=arrows*Vector2(730,415)*dt
	var v=Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if wall_key:v=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	for id in Input.get_connected_joypads().slice(0,1):
		var step=Vector2(Input.get_joy_axis(id,JOY_AXIS_LEFT_X),Input.get_joy_axis(id,JOY_AXIS_LEFT_Y))
		if step.length()>.2:v+=step
		if not detail and not Input.is_joy_button_pressed(id,JOY_BUTTON_LEFT_SHOULDER):
			v+=Vector2(int(Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_RIGHT))-int(Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_LEFT)),int(Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_DOWN))-int(Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_UP)))
		var a=Vector2(Input.get_joy_axis(id,JOY_AXIS_RIGHT_X),Input.get_joy_axis(id,JOY_AXIS_RIGHT_Y))
		if a.length()>.25 and g.mode=="playing":
			pad=true
			if detail:
				if not stick_latch and a.length()>.55:
					stick_latch=true
					guide_pos=posmod(guide_pos+int(sign(a.x if abs(a.x)>abs(a.y) else a.y)),guide_actions().size())
			elif g.aim or g.wall:pointing=(pointing+a*dt*416).clamp(Vector2(driver.rules.v_LEFT,24),Vector2(driver.rules.v_RIGHT,635))
			elif not held and not stick_latch and a.length()>.62:
				stick_latch=true
				cursor=clampi(cursor,0,g.hand.size()-1)
				if abs(a.x)>abs(a.y):
					if central and not g.spread:act("fan")
					cursor=posmod(cursor+signi(int(a.x*10)),g.hand.size())
				elif g.hand[cursor][1]!=(a.y<0):act("select",cursor)
		else:stick_latch=false
	if wall_key or wall_pad:
		var sim=driver.rules
		pointing=pointing.clamp(Vector2(sim.v_LEFT+200,sim.v_WALL_TOP*.5),Vector2(sim.v_RIGHT-200,sim.v_WALL_TOP-12))
	return v.limit_length()

func align_camera():
	var screen_size=get_window().size
	if screen_size.y<1:return
	var cam=clampf(roundf((screen_size.x*720./screen_size.y-1280.)*.5),0,960)
	var side=cam
	if margin==side:return
	margin=side
	position.x=margin
	get_window().content_scale_size=Vector2i(1280+2*int(margin),720)
	driver.rules.v_measureIngress()
	layers[0].update_terrain()
	for layer in layers:layer.queue_redraw()

func _process(dt):
	if driver.failed!="":
		set_process(false)
		push_error(driver.failed)
		if test:get_tree().quit(1)
		else:OS.alert(driver.failed,"鋤DEE魔法守城")
		return
	align_camera()
	total_time+=dt
	var busy=g.has("player") and (g.spells.size()>=2 or g.sparks.size()>=7 or g.fields or g.enemies.size()>=24)
	var stamp=Time.get_ticks_usec()
	if last_us>0:
		var late=stamp-last_us>20833
		load_score=clampf(load_score+(1.0 if busy and late else (-.13 if busy else -.5)),0.,14.)
		if load_score>=2:frugal=true
		elif load_score<=0:frugal=false
	last_us=stamp
	# Stage atlas uploads away from active movement. A gameplay cache miss can
	# also consume a decoded frame directly, without rereading the same image.
	if g.mode!="playing":
		waiting.lock()
		var key=null if pending.is_empty() else pending.keys()[0]
		waiting.unlock()
		if key:
			texture(key)
			waiting.lock()
			pending.erase(key)
			waiting.unlock()
	if test:bench_mode=OS.get_cmdline_user_args().has("--bench")
	if test:exercise()
	if closing:return
	frame_field()
	if screen=="ledger":
		hud.queue_redraw()
		return
	var move=motion(dt)
	peek_range=held and total_time-hold_at>=.38 and g.get("role")==3
	var last=g.mode
	if last=="playing" or commands:
		var frame=driver.exchange({"bench":test_part,"dt":1./60 if test else dt,"commands":commands,"x":pointing.x,"y":pointing.y,"dx":move.x,"dy":move.y,"central":central,"focusRate":focus_pct/100.,"slow":slow,"assist":assist})
		commands=[]
		if frame.is_empty():return
		g=frame
		frame_field()
		if not g.get("wall"):wall_pad=false;wall_key=false
		if not g.get("aim"):rt_armed=false
		if g.mode!="paused":inspected_slot=-1
		if last!=g.mode:
			hud.buttons.clear()
			end_forge()
			nav=0;held=false;drag=false;detail=false;rt_armed=false
		for layer in layers:layer.update_state(g)
		score.muted=muted
		score.play_events(g.events)
	else:
		hud.update_state(g)
		if not g.has("player") and layers[0].g.has("player"):
			for layer in layers:layer.update_state(g)
	score.muted=muted
	score.advance(dt,g)

func exercise():
	test_clock+=1
	if test_clock==3:print("Window ",get_window().size," logical ",get_window().content_scale_size)
	if "--gallery" in OS.get_cmdline_user_args():
		inspect_gallery()
		return
	if "--compare" in OS.get_cmdline_user_args():
		if test_clock==12:
			var ice=0
			for i in driver.rules.v_rewards.size():
				if driver.rules.v_rewards[i].name=="冰之書":ice=i
			driver.rules.v_displayReward({"source":"opening","picks":[{"id":ice,"rarity":0},{"id":0,"rarity":0},{"id":1,"rarity":0}]})
		if test_clock==20:
			var deck=driver.rules.v_freshDeck()
			deck.sort_custom(func(a,b):return a.id<b.id)
			var ids=[0,1,2,3,16,25,30,43,51]
			driver.rules.v_game.hand=ids.map(func(i):return deck[i])
			driver.rules.v_game.deck=deck.filter(func(c):return c.id not in ids)
			driver.rules.v_renderHand()
		if test_clock==98:act("equipment_detail",1)
		if test_clock==102:
			print("Equipment detail ",g.mode," slot ",inspected_slot)
			act("pause")
		if test_clock in [3,6,11,33,100,122,130,152,157,161,165,213]:
			get_viewport().get_texture().get_image().save_jpg("user://compare-%d.jpg"%test_clock,.96)
	if "--layout" in OS.get_cmdline_user_args():
		if test_clock in [25,47,69,90]:
			var sim=driver.rules
			var track=sim.v_walkableWall
			if sim.v_LEFT!=128. or sim.v_RIGHT!=1152. or track.left!=152. or track.right!=1128.:
				push_error("Changed playfield")
				get_tree().quit(1)
				return
			var frame=get_viewport().get_texture().get_image()
			if frame:
				var path="user://layout-%d-%d.jpg"%[frame.get_width(),test_clock]
				frame.save_jpg(path,.94)
				print("Layout ",frame.get_size()," cards ",g.hand.size()," aim ",g.aim.size()," action buttons ",hud.buttons.size())
		if test_clock==54:
			act("cancel")
			driver.rules.v_game.handLimit=13
			driver.rules.v_drawHand()
		if test_clock==76:act("find")
		if test_clock==80:act("aim")
		if test_clock==93:finish_app()
	if test_clock==4:act("roster")
	if test_clock==8:act("deploy")
	if test_clock==13:act("choice",0)
	if "--encounters" in OS.get_cmdline_user_args():
		if test_clock>=18:
			if test_clock>=18+24*4:
				print("Frontier 14-37 visual windups completed")
				finish_app()
				return
			if test_clock%4==2:
				var sim=driver.rules
				var battle=sim.v_game
				var foe_id=14+int((test_clock-18)/4)
				battle.wave=42 if foe_id<26 else 54
				battle.map=int(battle.wave/10)
				battle.enemies.clear()
				battle.nextSpawn=100.
				battle.spawned=0
				battle.siege.nextAuto=999.
				sim.v_spawnFrontier(640)
				battle.enemies.resize(1)
				var e=battle.enemies[0]
				e.skin=foe_id
				e.x=650;e.y=sim.v_WALL_TOP-40
				e.hp=1000;e.maxHp=2200
				var state=sim.v_vanguard()
				state.nextDanger=0
				state.shells=[{"x":450.,"y":250.,"until":battle.time+2.}]
				sim.v_prepareArt(e)
				battle.rampart={"x":520.,"y":345.,"start":battle.time-.28,"end":battle.time+2.,"hp":23.}
				if foe_id==37:sim.v_component(e,"pod",520,100,.3,{"x":640,"y":500},1.3)
		return
	if bench_mode:benchmark();return
	if test_clock==40:act("find")
	if test_clock==42:act("aim")
	if test_clock==50:act("cast")
	if test_clock==90:act("skill")
	if test_clock==91:act("release");held=false
	if test_clock==120:act("shop")
	if test_clock==123:act("pause")
	if test_clock==127:act("pause")
	if test_clock==131:act("inventory")
	if test_clock==133:go("")
	if test_clock==138:act("back","save")
	if test_clock==142:act("resume")
	if test_clock==145:act("pause")
	if test_clock==147:act("back","forfeit")
	if test_clock==151:go("settings")
	if test_clock==153:go("guide")
	if test_clock==155:go("academy")
	if test_clock in range(156,162):act("tab",test_clock-156)
	if test_clock==162:go("library");act("tab",4)
	if test_clock==163:go("library");act("tab",3)
	if test_clock in range(164,167):act("tab",test_clock-164)
	if test_clock in range(167,176):act("page",1)
	if test_clock==177:g=driver.connect_slot(true);go("")
	for idx in 4:
		var index=test_clock-180-idx*45
		if index==0:pick=idx;act("deploy")
		if index==2:act("choice",0)
		if index==4:act("skill")
		if index==9:act("release")
		if index==10:act("find")
		if index==12:act("aim")
		if index==15:act("cast")
		if index==18:detail=true
		if index==19:act("skip")
		if index==22:driver.rules.v_game.handLimit=13;driver.rules.v_drawHand()
		if index==25:driver.rules.v_game.wave=10;driver.rules.v_enterChapter()
		if index==29:act("skip")
		if index==31:driver.rules.v_finish(idx%2==1);commands.append(["save"])
		if index==32:go("report")
		if index==34:go("")
		if index==36:act("back","forfeit")
	if test_clock==177:print("Exercised menu, reward, shop, pause, journal and catalog")
	if test_clock==365:
		print("PC scene test completed through four roles, return mode ",g.mode)
		finish_app()

func benchmark():
	if test_clock<90:return
	var tick=Time.get_ticks_usec()
	if test_part>=0:test_data.append((tick-sample_tick)*.001)
	sample_tick=tick
	if test_data.size()==120:
		test_data.sort()
		print("Load %d enemies %d mode %s FPS %.2f median %.2f ms p95 %.2f ms"%[test_part,g.enemies.size(),g.mode,120000000./(tick-start_us),test_data[59],test_data[113]])
		test_data.clear()
	elif test_part>=0:return
	test_part+=1
	start_us=tick
	if test_part>2:test_part=-1;finish_app()

# Stills for comparing actual PC renders. Uses only an isolated --native-test run.
func inspect_gallery():
	var frame=test_clock
	if frame==2:act("art")
	if frame==4:act("roster")
	if frame==8:act("deploy")
	if frame==13:act("choice",0)
	if frame in [2,3,22,26,30,34,38,42,55,69,82,96]:
		var shot=get_viewport().get_texture().get_image()
		if not shot:return
		if frame<=42:
			shot.save_jpg("user://scene-%d.jpg"%frame,.93)
		if frame in [22,55,69,82,96]:
			var h=shot.get_height()
			var w=roundi(h*.87)
			shot.get_region(Rect2i((shot.get_width()-w)/2,h-roundi(.188*h),w,roundi(.188*h))).save_png("user://glass-%d.png"%frame)
			print("Vessels ",frame," ",g.player[8]," ",g.mana," ",hud.levels)
	if frame>=22 and frame<=42 and frame%4==2:
		var scene=1+int((frame-22)/4)
		var sim=driver.rules.v_game
		sim.map=scene%6
		sim.wave=sim.map*10
		sim.enemies.clear()
		sim.nextSpawn=99.
		print("Gate ",g.map," ",layers[0].breach.position," ",layers[0].breach.size)
	if frame==55:
		driver.rules.v_game.player.hp=51.
		driver.rules.v_game.player.mana=3
	if frame==69:
		driver.rules.v_game.player.hp=3.
		driver.rules.v_game.player.mana=1
	if frame>=82:
		driver.rules.v_game.player.mana=0
		reduce=true
	if frame==97:finish_app()

static func card_slot(code:int)->int:
	var index=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_R,KEY_T,KEY_Y].find(code)
	if index>=0:return index
	return [KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4,KEY_KP_5,KEY_KP_6,KEY_KP_7,KEY_KP_8,KEY_KP_9,KEY_KP_0,KEY_KP_DIVIDE,KEY_KP_MULTIPLY,KEY_KP_SUBTRACT].find(code)
