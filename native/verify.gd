extends SceneTree
# Gameplay fixtures use memory. File checks use disposable names, never the player or author slot.
var rules=preload("res://defense.gd").new()
var errors=0
var frames=0

func step(commands=[],dt=1./30):
	frames+=1
	return rules.v_tick({"dt":dt,"commands":commands,"x":640,"y":238,"assist":true,"bench":-1})

func check(condition,reason):
	if not condition:
		push_error(reason)
		errors+=1

func begin(role):
	var f=step([["start",role]])
	check(f.choices.size()==3,"Opening choices")
	step([["choice",0]])
	if rules.v_mode=="reward":step([["choice",0]])
	check(rules.v_mode=="playing","Start")

func _init():
	call_deferred("run")

func run():
	rules.v_tick({"init":true,"trial":true})
	print("Catalogs: waves ",rules.v_waves.size()," foes ",rules.v_enemySpecies.size()," rewards ",rules.v_rewards.size()," gear ",rules.v_gearCatalog.size()," studies ",rules.v_academyItems.size())
	if "--short" in OS.get_cmdline_user_args():
		coverage()
		print("Checks failed ",errors)
		quit(errors);return
	for role in 4:
		begin(role)
		for n in 420:
			var f=step([["skill"]] if n==5 else [["release"]] if n==20 else [["find"],["aim"],["cast"]] if n%70==0 else [])
			if f.mode in ["reward","equipment"]:step([["choice",0]])
		check(rules.v_game.handsPlayed>0,"Card cast")
		check(step([["shop"]]).has("shop"),"Shop")
		step([["pause"]]);step([["pause"]])
		var hand=rules.v_game.hand.duplicate(true)
		var raw=step([["back"]]).save
		rules.v_tick({"init":true,"trial":true,"saved":raw})
		step([["resume"]])
		check(rules.v_game.hand==hand and rules.failure=="","Resume dealt cards")
		step([["back","forfeit"]])
	print("Roles + suspend: ",errors)
	step([["credit",250000]])
	for item in rules.v_academyItems:step([["purchase",item.id]])
	print("Owned: ",rules.v_academyProfile.owned.size())
	for i in 60:
		begin(i%4)
		var battle=rules.v_game
		battle.wave=i
		battle.map=int(i/10)
		battle.randomState=177+i
		battle.player.invulnerable=1000
		battle.siege.nextAuto=999
		battle.time=5
		for j in 3:rules.v_spawnBatch()
		battle.spawned=rules.v_waves[i].count-1
		rules.v_spawnEnemy()
		for e in battle.enemies:
			e.hp=90000
			e.maxHp=90000
			e.y=300
		for n in 140:
			var f=step([["skill"]] if n==2 else [["release"]] if n==25 else [["assist"]] if n==60 else [])
			if n==20 and i%10==0:
				var save=rules.v_persist()
				check(not save.is_empty(),"save")
			if not f:break
		if (i+1)%10==0:print("Wave ",i+1," sampled")
	var hands=[[0],[0,1],[0,1,2],[0,5,10,15,16],[0,4,8,12,20],[0,1,2,4,5],[0,1,2,3,4],[0,4,8,12,16]]
	for role in 4:
		for ids in hands:
			for suit in 4:
				begin(role)
				var game=rules.v_game
				game.player.invulnerable=999
				var cards=rules.v_freshDeck()
				cards.sort_custom(func(a,b):return a.id<b.id)
				game.hand=[]
				for i in ids:game.hand.append(cards[(i&~3)+((i+suit)%4)])
				for card in cards:
					if card not in game.hand and game.hand.size()<9:game.hand.append(card)
				game.deck=cards.filter(func(c):return c not in game.hand)
				rules.v_renderHand()
				rules.v_spawnEnemy()
				game.enemies[0].y=250
				game.enemies[0].hp=7000
				for i in ids.size():step([["select",i]])
				if ids.size()==5 and ids!=hands[3] and ids!=hands[5] and ids!=hands[6]:
					rules.v_attack(game.enemies[0],PI/2,[0])
				step([["aim"]]);step([["cast"]])
				check(game.handsPlayed==1,"Cast "+str(ids)+" "+str(role))
				if ids==hands[4] or ids==hands[7]:check(game.bullets.size()==0,"Dispel")
				for i in 39:step()
	print("128 casts: ",errors)
	coverage()
	rules.v_tick({"init":true,"trial":false})
	check(not rules.v_roleAvailable(3) and rules.v_academyProfile.gold==0,"Author isolation")
	begin(0)
	rules.v_game.gold=420
	rules.v_finish(false)
	var receipt=step().save
	rules.v_tick({"init":true,"saved":receipt})
	check(rules.v_academyProfile.gold==105 and rules.v_slot==null,"Vault")
	rules.v_tick({"init":true,"saved":"{}"})
	check(rules.failure!="","Invalid slot rejected")
	print("Frame count ",frames," checks failed ",errors)
	quit(1 if errors>0 else 0)

func moving_hands():
	for role in 4:
		for n in [9,13]:
			begin(role)
			var battle=rules.v_game
			battle.handLimit=n
			rules.v_drawHand()
			check(battle.hand.size()==n,"Hand capacity")
			var request={"dt":1./60,"x":640,"y":350,"dx":1.,"dy":0.,"commands":[["select",0],["aim"]]}
			var first=rules.v_tick(request)
			var x=battle.player.x
			request.commands=[["cast"]]
			var cast=rules.v_tick(request)
			check(first.aim and cast.player[4] and battle.player.x>x and battle.handsPlayed==1,"Moving cast")
			for tick in 52:step([],1./60)
			request.commands=[["skill"]]
			var skill=rules.v_tick(request)
			request.commands=[]
			for tick in 12:rules.v_tick(request)
			request.commands=[["release"]]
			var released=rules.v_tick(request)
			var units=battle.siege.clones if role==0 else battle.siege.units
			check(skill.player[4] and released.player[4] and not units.is_empty(),"Moving skill or puppet")
			step([["back","forfeit"]])
	print("Moving casts and skills 4 roles x 2 sizes, errors ",errors)

func coverage():
	transfer_cases()
	moving_hands()
	var applied={}
	for role in 4:
		# Inspect every option before choosing a random opening reward. Otherwise
		# taking a role-exclusive upgrade can make it ineligible in this fixture.
		step([["start",role]])
		for option in rules.v_rewards:
			if option.name in applied:continue
			if option.has("available") and not option.available.call():continue
			var effect=rules._invoke(option.describe,[4])
			check(effect is String and not effect.is_empty(),option.name)
			rules._invoke(option.apply,[4])
			applied[option.name]=true
		for i in 10:step()
	for option in rules.v_rewards:
		check(option.name in applied,"Missing upgrade "+option.name)
	check(applied.size()==rules.v_rewards.size(),"Augment coverage")
	print("Unique upgrades ",applied.size())
	begin(0)
	var state=rules.v_game
	for item in rules.v_gearCatalog:
		var meta={}
		rules.v_setGearArt(meta,{"base":item})
		var i=rules.v_gearCatalog.find(item)
		var expected=[i,-1,-1] if i<13 else [i-13,-1,i-13] if i<37 else [i-25,i-25,-1]
		check([meta.icon,meta.treasury,meta.relic]==expected,"Wrong atlas "+item.name)
		state.siege.gearQueue.append(item)
		rules.v_equipLoot()
		if rules.v_mode=="equipment":step([["choice",1]])
		check(state.siege[item.slot].name==item.name,"Equipping "+item.name)
	state.gold=500
	state.shards=15
	for i in 3:
		step([["shop"],["market",1]]);step([["choice",i]])
		step([["choice",3]])
		check(rules.v_mode=="shop","Review "+str(i))
		step([["choice",1]])
		step([["pause"]])
	print("Equipment count ",rules.v_gearCatalog.size())
	var cards=rules.v_freshDeck()
	var ids={}
	for c in cards:
		check((c.id==4*(c.rank-3)+c.element if c.id<52 else c.id in [52,53] and c.joker) and not ids.has(c.id),"Atlas identity")
		ids[c.id]=true
	check(ids.size()==54,"52 originals and two unique masks")
	for side in [0,200,500]:
		begin(0)
		check(rules.v_LEFT==128. and rules.v_RIGHT==1152. and rules.v_walkableWall.left==152. and rules.v_walkableWall.right==1128.,"Flank")
		for x in [-side,1280+side]:
			check(not rules.v_insideCastArea({"x":x,"y":320}),"No spell on scenery")
		check(not rules.v_gateHit(12,{"x":200,"y":495}),"Wing protected")
		check(rules.v_gateHit(12,{"x":640,"y":495}),"Centre impact")
		var before=rules.v_game.gate
		for i in 59:
			step([["skip"]])
			if rules.v_game.get("transition")!=null:
				step([["skip"]])
				check(rules.v_game.map==int((i+1)/10),"Chapter skip")
		check(rules.v_game.wave==59 and rules.v_game.gate==before,"Final wave")
		var saved=step([["save"]]).save
		rules.v_tick({"init":true,"trial":true,"saved":saved})
		step([["resume"]])
		check(rules.v_LEFT==128. and rules.v_RIGHT==1152. and rules.v_walkableWall.left==152. and rules.v_walkableWall.right==1128.,"Flank after resume")
	print("All five chapter cuts, geometry, skip and reload checked")


func transfer_cases():
	var service=preload("res://combat.gd").new()
	service.open(true)
	var snapshot={"profile":{"gold":756,"owned":["hero-puppeteer","stride","ward"],"equipped":"ward","best":[60,55,20,0],"vaultRevision":18},"runs":["run/101-208-992"]}
	var text=JSON.stringify(snapshot)
	check(service.web_profile("broken").is_empty(),"Bad web backup")
	check(service.web_profile(text.replace("756","-1")).is_empty(),"Invalid gold")
	check(service.web_profile(text.replace("ward","missing")).is_empty(),"Unknown talent")
	check(service.import_web(text),"Import web recovery")
	var state=service.connect_slot(false)
	check(state.profile.gold==756 and state.profile.owned.size()==3 and state.profile.equipped=="ward" and state.profile.best[1]==55,"Restore web profile")
	check(service.rules.v_roleAvailable(1) and service.rules.v_paid==["101-208-992"],"Existing unlock and receipt")
	check(not service.import_web(text),"Block double import")
	service.connect_slot(true)
	check(not service.import_web(text),"Isolate trial")
	service.shutdown()
	# Exercise actual Godot file operations on a unique, disposable test slot.
	var first=preload("res://combat.gd").new()
	var second=preload("res://combat.gd").new()
	var file="user://check-%d-%d.tmp"%[OS.get_process_id(),Time.get_ticks_usec()]
	first.prefix=file
	second.prefix=file
	check(first.store("本機金庫"),"New file")
	check(first.store("更新"),"File rotation")
	check(not second.store("stale") and second.stale,"Reject stale write")
	check(FileAccess.get_file_as_string(file)=="更新" and FileAccess.get_file_as_string(file+".old")=="本機金庫","Backup retained")
	for ext in ["",".old",".next"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	first.shutdown()
	second.shutdown()
	print("Web transfer and disk checks, errors ",errors)
