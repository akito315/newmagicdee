extends "res://court.gd"
var buttons=[]
var mark_at=-1.
var top_mark=0
var selected_relic=-1
var select_changed=-1.
var rise_at=-1.
var last_hit=0
var hit_pop=0.
var last_mult=1.
var rate_pop=0.
var ratio_show=1.
var shade=Color("150b2bf8")
var bronze=Color("7d58bf")
var seal=Color("433040")
var last_click=0.0
var last_battle_time=0.

# Gold artwork from the 0.6h inline SVGs. Render the current speed with the game font.
var glyphs={}
const SYMBOLS={"speed":"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48"><defs>
            <linearGradient id="speed-gilt" x2="0%" y2="100%">
              <stop stop-color="#fffbdc"/><stop offset=".41" stop-color="#ffdc80"/><stop offset=".5" stop-color="#bf6f24"/><stop offset=".83" stop-color="#f4b340"/><stop offset="1" stop-color="#ffe4a2"/>
            </linearGradient>
            <linearGradient id="speed-brass" x2="0%" y2="100%">
              <stop stop-color="#fff3ab"/><stop offset=".54" stop-color="#8c511c"/><stop offset="1" stop-color="#d99e4b"/>
            </linearGradient>
          </defs>
          <path d="M6 23Q6 6 24 4Q42 6 42 23M9 30Q24 40 39 30" fill="none" stroke="url(#speed-brass)" stroke-width="1.8"/>
          <path d="M24 2l3 4-3 4-3-4zM3 23l3-4 3 4-3 4zm36 0 3-4 3 4-3 4z" fill="url(#speed-gilt)"/>
          <path d="M10 11l15 10-15 10 4-10zM23 11l15 10-15 10 4-10z" fill="url(#speed-gilt)" stroke="#ffd887" stroke-width=".9"/>
          <path d="M12 13l11 8H15zm13 0 11 8h-8z" fill="#ffeda8" opacity=".7"/>
          <path d="M11 35l5-5h16l5 5-3 9H14z" fill="#171022" stroke="url(#speed-brass)"/></svg>""","skip":"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="38" viewBox="0 0 48 38"><defs>
            <linearGradient id="speed-gilt" x2="0%" y2="100%">
              <stop stop-color="#fffbdc"/><stop offset=".41" stop-color="#ffdc80"/><stop offset=".5" stop-color="#bf6f24"/><stop offset=".83" stop-color="#f4b340"/><stop offset="1" stop-color="#ffe4a2"/>
            </linearGradient>
            <linearGradient id="speed-brass" x2="0%" y2="100%">
              <stop stop-color="#fff3ab"/><stop offset=".54" stop-color="#8c511c"/><stop offset="1" stop-color="#d99e4b"/>
            </linearGradient>
          </defs>
          <path d="M10 3h28l8 16-8 16H10L2 19Z" fill="#130e20" stroke="url(#speed-brass)" stroke-width="2"/>
          <path d="M12 6h24l6 13-6 13H12L6 19Z" fill="#293045" stroke="#97734b"/>
          <path d="M12 10l15 9-15 9 3-9Z M29 10h4v18h-4Z" fill="url(#speed-gilt)" stroke="#ffdf9a"/>
          <path d="M24 1l3 3-3 3-3-3ZM24 31l3 3-3 3-3-3Z" fill="#98ffef" stroke="#497489"/></svg>"""}

func emblem(action,r):
	if not glyphs.has(action):
		var img=Image.new()
		if img.load_svg_from_string(SYMBOLS[action],3.0)!=OK:return
		glyphs[action]=ImageTexture.create_from_image(img)
	draw_texture_rect(glyphs[action],r,false)

func hit_area(r,action,arg=null):
	var hot=(app.nav==buttons.size()) if app.pad else r.has_point(app.pointing)
	if action!="":buttons.append([r,action,arg])
	return hot and action!=""

func button(r,title,action,arg=null,icon=1,active=false):
	var hot=hit_area(r,action,arg)
	press_rect(r,hot,active,action!="")
	var size=minf(r.size.y-8,46)
	if icon>=0:
		var sheet="menu-relics"
		if action in ["mute","pause"]:sheet="talent-relics"
		elif icon==14:sheet="loot-relics"
		elif icon>=16:
			sheet="talent-relics"
			icon-=16
		var location=r.get_center() if title.is_empty() else r.position+Vector2(10+size*.5,r.size.y*.5)
		var dest=Rect2(location-Vector2.ONE*size*.5,Vector2.ONE*size)
		if action=="speed":
			emblem(action,dest)
			label(str(int(g.speed))+"×",dest.position.x,dest.position.y+.855*size,size,12,IVORY)
		elif action=="skip" or (action=="market" and arg==99):emblem("skip",dest)
		elif title=="返回":image("return-gate",dest)
		elif action=="central_opt" or title=="命運牌坊" or action=="zone":relic(0,location,size*.6)
		elif action=="atelier" and app.forging>=0:relic(app.forging+2,location,size*.82)
		elif title in Atelier.SIGNS:image(EMBLEM[Atelier.SIGNS.find(title)],dest.grow(-4))
		else:tile(sheet,4,4,icon,location,size,size,Color.WHITE if action else DIM)
	var offset=size+13 if icon>=0 else 0
	var textsize=21
	while textsize>12 and app.font.get_string_size(title,0,-1,textsize).x>r.size.x-offset-9:textsize-=1
	label(title,r.position.x+offset,r.get_center().y+textsize*.36,r.size.x-offset-5,textsize,Color("aaa0bb") if not action else SNOW if not hot else PLUM)
	if hot:
		slash(Rect2(r.position.x+offset,r.end.y-5,r.size.x-offset-13,3),PULSE,4)

func crest(x,y,w):
	line(Vector2(x-w/2,y),Vector2(x+w/2,y),Color(GOLD,.5))
	for j in [-1,0,1]:
		var p=Vector2(x+j*15,y)
		var d=7 if j==0 else 3
		draw_colored_polygon(PackedVector2Array([p+Vector2(-d,0),p+Vector2(0,d),p+Vector2(d,0),p+Vector2(0,-d)]),GOLD)

func overlay(title,sub=""):
	screen_print()
	var sz=35
	while sz>20 and app.font.get_string_size(title,0,-1,sz).x>702:sz-=1
	var w=app.font.get_string_size(title,0,-1,sz).x
	slash(Rect2(625-w/2,72,w+56,35),Color("7e25fa"),14,Color("49118d"))
	bold(title,640-w/2,104,sz,SNOW,-.024,5)
	nova(Vector2(667+w/2,67),12+sin(rhythm()*3)*2,ICE,.17)
	label(sub,125,146,1030,16,Color("d6ceef"))

func back():
	button(Rect2(103,69,141,47),"返回","menu" if g.has("player") else "home",null,12)

func pages(count,per):
	var last=maxi(0,ceili(count/float(per))-1)
	app.page=min(app.page,last)
	if last==0:return
	button(Rect2(445,597,105,45),"上一頁","page" if app.page else "",-1,12)
	label(str(app.page+1)+"  /  "+str(last+1),565,627,150,18,GOLD)
	button(Rect2(730,597,105,45),"下一頁","page" if app.page<last else "",1,1)

func _draw():
	buttons.clear()
	if not g.has("mode"):return
	if not g.has("player"):
		if app.screen=="roster":
			# No menu backdrop behind the original four portrait cards.
			draw_rect(Rect2(-app.margin,0,1280+2*app.margin,720),Color("080b15"))
		else:
			var painting=app.texture("four-heroes-menu" if app.classic else "void-court")
			if app.classic and classic_film and classic_film.is_playing():
				var frame=classic_film.get_video_texture()
				if frame and frame.get_width()>1 and frame.get_height()>1:painting=frame
			var art=scenery(painting)
			if not app.reduce and not app.classic and app.screen=="home":menu_motion(art)
			if app.screen=="home":title()
	else:
		battle()
		if app.screen!="" or g.mode!="playing":buttons.clear()
		if app.screen=="":
			match g.mode:
				"paused":paused()
				"reward","equipment":offer()
				"shop":shop()
				"win","lose":result_page()
	match app.screen:
		"ledger":catalogue(false)
		"roster":roster_page()
		"settings":settings()
		"pin","gold":keypad()
		"academy":academy()
		"library":library()
		"inventory":inventory()
		"report":report()
		"import":import_page()
		"guide":guide()
		"replace","restart","confirm":confirm_page()
	if app.screen!="home":return_deck()
	if g.trial:label("作者  ·  TEST MODE",5,712,158,13,AQUA)
	if app.driver.save_failed:
		label("其他視窗已更新存檔，請重新開啟遊戲" if app.driver.stale else "儲存失敗，請檢查儲存空間。",250,706,780,18,RED)
		if not app.driver.stale and g.has("player"):button(Rect2(1034,673,188,44),"重試儲存","retry",null,10)

func court_button(r,caption,route,icon,small=false):
	var hot=hit_area(r,route)
	var pt=r.get_center()
	if hot:press_rect(r,true,false)
	else:
		slash(r,Color("2e1757f2") if small else Color("180e30ef"),13,Color("08051acb"))
		slash(Rect2(r.position.x,r.end.y-2,r.size.x*.86,2),Color("a67aff9b"))
	var sz=25 if small else 36
	tile("menu-relics",4,4,icon,Vector2(r.position.x+sz*.5+12,pt.y),sz)
	label(caption,r.position.x+sz+18,pt.y+(5 if small else 7),r.size.x-sz-29,14 if small else 19,PLUM if hot else SNOW)

func title():
	var x=48.-app.margin*.78
	var now=rhythm()
	var w=x+app.margin
	draw_texture_rect(menu_shade,Rect2(-app.margin-1,0,w+595,720),false)
	# The void curtain is cut around the four faces, anchored to the menu.
	draw_colored_polygon(PackedVector2Array([Vector2(-app.margin,0),Vector2(x+436,0),Vector2(x+332,382),Vector2(x+416,720),Vector2(-app.margin,720)]),Color("27086b58"))
	for j in 4:
		wave_ink(-app.margin-60,723+j*19,w+480,44,Color("8c30ff70"),now*.65+j*.19)
	for j in 8:
		for k in 11-j:
			draw_circle(Vector2(x-42+k*10+j%2*5,311+j*11),2.9-.21*k,Color("ba7cff9a"))
	for i in 20:
		var spot=Vector2(x+12+fposmod(187*i,451),711-fposmod(i*95+now*(6+i%9),698))
		nova(spot,2+i%5,Color("aa82ff8d"),now*.4+i)
	# Ink cut lettering, stacked by hand. Keep the animated paintings unmodified.
	var y=222
	rose_window(Vector2(x+198,216),146,Color("b493ff66"),now*.034)
	slash(Rect2(x+26,y-45,302,41),PULSE,23,Color("fa47be"))
	slash(Rect2(x-14,y+18,374,79),Color("6532ee"),35,Color("8a26f4"))
	slash(Rect2(x+16,y+96,332,6),ICE,12)
	bold("鋤",x+6,y+10,115,LILAC,-.108,12)
	bold("DEE",x+128,y-4,110,PULSE,-.108,14)
	bold("DEE",x+126,y-10,110,SNOW,-.108,6)
	bold("魔法守城",x+13,y+92,84,SNOW,-.058,11)
	nova(Vector2(x+363,y-114),25+sin(now*2.2)*5,ICE,.14)
	nova(Vector2(x+386,y-86),9,SNOW)
	streak(Rect2(x+24,y-124,40,12),PULSE)
	slash(Rect2(x+84,y+110,259,24),SNOW,13)
	bold("C A S T L E    /    M A G I C",x+114,y+127,14,ABYSS)
	menu_cards(x)
	court_button(Rect2(x+136,26,115,37),"切換主圖","art",10,true)
	court_button(Rect2(x+261,26,115,37),"操作指南","guide",8,true)
	slash(Rect2(x,26,126,37),ABYSS,12)
	tile("loot-relics",4,4,14,Vector2(x+24,44),27)
	label(str(int(g.profile.gold)),x+38,50,80,16,AMBER)
	label("v"+str(ProjectSettings.get_setting("application/config/version")),x+68,700,315,13,LILAC)

func roster_page():
	overlay("選擇守城法師","先選擇角色，確認後出戰")
	back()
	for i in 4:
		var selected=i==app.pick
		var r=Rect2(114+i*266,173,253,346)
		var hot=hit_area(r,"role",i)
		var open=not i or g.trial or app.db.rolePurchases[i] in g.profile.owned
		slash(r.grow(3),ICE if selected else SNOW if hot else PLUM,9,PULSE)
		slash(r,PLUM if selected or hot else GRAPE,8,ABYSS)
		var tx=app.texture("hero-"+str(i))
		draw_texture_rect_region(tx,Rect2(r.position+Vector2(6,6),Vector2(241,248)),Rect2(0,10,324,334),Color.WHITE if open else Color("77788c"))
		if selected or hot:
			slash(Rect2(r.position.x-4,420,259,6),ICE if selected else SNOW,6,PULSE)
			nova(r.position+Vector2(240,250),14,SNOW)
		if not open:
			box(Rect2(r.position.x+25,373,203,43),shade,GOLD)
			tile("loot-relics",4,4,14,Vector2(r.position.x+48,395),27)
			label("150   ·   尚未解鎖",r.position.x+31,401,222,17,GOLD)
		label(app.db.roster[i][0],r.position.x,464,253,24,GOLD)
		label(app.db.roster[i][1],r.position.x,496,253,16,IVORY)
	label(app.db.roster[app.pick][2],110,561,1060,17,AQUA)
	var locked=app.pick!=0 and not g.trial and not app.db.rolePurchases[app.pick] in g.profile.owned
	button(Rect2(500,589,280,60),"前往解鎖" if locked else "確認出戰","deploy",null,13,true)

func settings():
	overlay("設定",app.message if app.message else "音量按一下調高一級，最高後再按即靜音")
	back()
	button(Rect2(914,69,256,47),["1280 × 720","1920 × 1080","2560 × 1440"][app.display_preset],"resolution",null,3)
	var opt=[[1,"一鍵出招",app.assist,"assist_opt"],[2,"子彈時間  "+(str(app.focus_pct)+"%" if app.slow else "關閉"),app.slow,"slow_opt"],[9,"減少動態",app.reduce,"reduce"],[3,"全螢幕",DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN,"fullscreen"]]
	for i in 4:
		button(Rect2(202,186+89*i,385,66),opt[i][1]+("" if i==1 else ("    開" if opt[i][2] else "    關")),opt[i][3],null,opt[i][0],opt[i][2])
		if i<3:button(Rect2(686,186+89*i,385,66),["背景音樂","戰鬥音效","角色語音"][i]+"     "+str(roundi(100*app.score.gains[i]))+"%","volume",i,i+5)
	button(Rect2(686,453,385,66),"語音    "+("日本語" if app.score.language=="ja" else "English"),"voice",null,10)
	button(Rect2(438,523,404,39),"手牌    "+("中央展開" if app.central else "經典常駐"),"central_opt",null,1,app.central)
	if not g.has("player"):
		if app.driver.can_import():button(Rect2(649,568,317,55),"貼上網頁版金庫備份","read_vault",null,14)
		button(Rect2(340,568,280,55),"退出作者試玩" if g.trial else "作者試玩","author" if g.trial else "pin",null,7)
		if g.trial:button(Rect2(641,568,257,55),"調整測試金庫","gold",null,14)
	else:
		button(Rect2(370 if g.trial else 503,568,260,56),"查看操作","guide",null,10)
		if g.trial:button(Rect2(650,568,260,56),"調整本局金幣","gold",null,14)

func keypad():
	overlay(("本局試玩金幣" if g.has("player") else "測試金庫") if app.screen=="gold" else "作者試玩",app.message)
	button(Rect2(115,71,130,47),"返回","settings",null,12)
	label(app.pin if app.screen=="gold" else "• ".repeat(app.pin.length()),406,216,468,32,AQUA)
	for i in 12:
		var k=(i+1)%11
		button(Rect2(412+154*(i%3),246+92*int(i/3),138,76),("刪除" if i==9 else "確認" if i==11 else str(k)),("del" if i==9 else "pin_ok" if i==11 else "digit"),k,12 if i==9 else 13 if i==11 else -1,i==11)

func guide():
	overlay("守城指南","電腦版支援鍵鼠及手掣")
	back()
	var rows=[["移動","WASD 或方向鍵移動。站定每秒回復 3 HP。","左搖桿"],["選牌","SPACE 展開，1–0 及 R T Y 選牌，亦支援數字鍵盤。","右搖桿上選下取消，按 R3 找牌"],["施法","SPACE 瞄準，移動滑鼠，左鍵或 SPACE 施法。","按住 R2 瞄準，放手出牌"],["快捷","Tab 查看牌庫，X 取消，F 一鍵出牌（設定開啟）。","LB ＋ View 查牌，B 取消，LT 出牌"],["固有技","Q 使用。宿敵按住蓄力，女主角自動操偶。","X 固有技，Y 查技能"],["其他技能","E 使用第二招，岩壁需選地點。G 放置已解鎖力場。","A 第二技，LB ＋ 下力場"],["商店與暫停","H 開商店，B 切換兩倍速，Esc 暫停或返回。","View 商店，Start 暫停"]]
	for i in rows.size():
		var y=201+56*i
		line(Vector2(135,y+19),Vector2(1145,y+19),Color(bronze,.32))
		label(rows[i][0],136,y,159,18,GOLD)
		label(rows[i][1],313,y,600,17,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
		label(rows[i][2],868,y,283,16,AQUA)
	label("商店    U 鍛造    I 增幅    O 牌坊    /    1–3 選貨    /    暫停後可拖放增幅",126,598,1028,16,LILAC)
	label("選單手掣 B 確認、A 返回。勝負結算帶走 25% 金幣，放棄本局沒有獎勵。",130,629,1020,19,GOLD)


func tabrow(tabs):
	var width=1048./tabs.size()
	for i in tabs.size():button(Rect2(116+i*width,163,width-8,45),tabs[i],"tab",i,([8,10,3,9,7] if tabs.size()==5 else [11,16,17,18,19,1])[i],app.chapter==i)

func academy():
	overlay("天賦與技能","金庫  "+str(int(g.profile.gold))+"     "+g.info)
	back()
	tabrow(["共同","主角","女主角","宿敵","跟班","角色解鎖"])
	var ids=[]
	for i in app.db.studies.size():
		var s=app.db.studies[i]
		if (5 if s.has("role") else int(s.get("hero",-1))+1)==app.chapter:ids.append(i)
	var tree=app.chapter>=1 and app.chapter<=4
	var per=ids.size() if tree else 15
	if tree:
		app.page=0
		tree_branches(ids)
	for j in mini(per,ids.size()-app.page*per):
		var idx=ids[app.page*per+j]
		var item=app.db.studies[idx]
		if tree:
			tree_node(idx,item)
			continue
		var r=Rect2(117+138*(j%5),224+121*int(j/5),129,113)
		var hot=hit_area(r,"inspect",idx)
		var got=owned(item)
		box(r,Color("132631") if got else INK,GOLD if hot or idx==app.examine else Color("49455a"))
		if item.has("role"):tile("hero-skills",2,2,int(item.role),r.get_center()-Vector2(0,25),48)
		elif item.has("column"):tile("specialty-"+str(int(item.hero)),5,4,int(item.column)*5+int(item.depth),r.get_center()-Vector2(0,25),49)
		elif item.has("hero"):tile("talent-relics",4,4,int(item.hero),r.get_center()-Vector2(0,25),49)
		else:image("academy-"+item.id,Rect2(r.get_center()-Vector2(25,50),Vector2(50,50)))
		label(item.name,r.position.x,r.position.y+76,129,16,IVORY)
		if not got:tile("loot-relics",4,4,14,r.position+Vector2(41,95),20)
		label("已解鎖" if got else str(int(item.cost)),r.position.x+(0 if got else 13),r.position.y+101,129,14,AQUA if got else GOLD)
	box(Rect2(824,224,337,355),Color("1c1c2c"),bronze)
	if not app.examine in ids:app.examine=ids[0]
	var k=app.db.studies[app.examine]
	label(k.name,835,269,318,24,GOLD)
	copy(k.detail,Rect2(843,293,297,103),18,IVORY)
	if k.has("requires"):
		var parent=""
		for node in app.db.studies:
			if node.id==k.requires:parent=node.name
		label("前置 · "+parent,840,420,305,17,AQUA)
	if k.has("branch"):label(k.branch+" · 第 "+str(int(k.depth)+1)+" 階",840,454,305,17,DIM)
	var use=owned(k)
	var equip=use and k.has("cd") and k.id!=g.profile.equipped
	var msg=("裝備此招" if equip else ("已裝備" if k.id==g.profile.equipped else "已解鎖")) if use else ("解鎖   "+str(int(k.cost)))
	button(Rect2(860,493,268,57),msg,"purchase" if not use or equip else "",k.id,13 if use else 14,true)
	pages(ids.size(),per)

func owned(item):
	if item.has("role"):return g.trial or item.role==0 or app.db.rolePurchases[int(item.role)] in g.profile.owned
	return item.id in g.profile.owned

func library():
	overlay("魔法圖鑑","出牌後整手更新。牌點由 3 至 2，主牌點數最高加傷 30%。")
	back()
	tabrow(["牌型射程","元素配方","魔物圖鑑","全場法術","角色施法"])
	if app.chapter in [0,1]:
		button(Rect2(867,596,291,46),"0.5g 示範影片（本機）","clip",app.chapter,10)
	if app.chapter>=3:
		reference_page()
		return
	if app.chapter==0 and app.page==2:
		joker_guide()
		pages(11,4)
		return
	var n=[11,15,app.db.enemySpecies.size()][app.chapter]
	for j in mini(4,n-4*app.page):
		var i=j+4*app.page
		var y=226+88*j
		var pos=Vector2(165,y+39)
		var title=""
		var sub=""
		var desc=""
		box(Rect2(114,y,1052,82),Color("181b2b"),Color("554653"))
		match app.chapter:
			0:
				var key=["single","pair","triple","straight","flush","house","four","royal"][i]
				var s=app.db.spells[key]
				title=s.name+"  ·  "+str(int(s.cost))+" MP"
				sub=["一張","兩張同點","三張同點","五張連號","同屬性五張","三條加一對","四張同點，可加一張","同屬性五張連號"][i]
				desc=["窄直線 370","闊直線 365，兩段命中","三道直線散射，射程 405","S 形貫穿 500，命中後可彈跳一次。紫色沙塵暴加三風二土或二風三土可發動全場技。","全場清彈。連出三手同花、骷髏、四條或同花順後，上限 30%→20%→10%→5%。連出兩手其他牌型回升一級。","射程 470 的扇形爆發","正北 300、350、400、450 由闊至窄逐段橫掃，近身有空隙。","同屬地圖炮，出手清彈。威力和時間加倍。期間再出同屬同花，只追擊一次兼清彈，保留原倒數。"][i]
				tile("augment-sigils",4,5,i,pos,69)
			1:
				var mat=app.db.spellMaterials[i+1]
				title=mat.name
				for b in 4:
					if (i+1)&(1<<b):sub+=(" ＋ " if sub else "")+SUITS[b]
				desc=["短延時餘燼爆破","短時間緩速","蒸汽遮蔽視線","短暫破甲","熔岩灼燒","泥流拖慢敵人","火山爆發","小幅擊退","烈風捲起燃燒","水龍捲吸引敵人","蒸汽風暴","沙塵遮蔽","熔岩風暴","大地洪流","四象共鳴"][i]
				tile("volume-"+str(i+1),6,5,13,pos,75)
			2:
				var e=app.db.enemySpecies[i]
				title=e.name
				sub=SUITS[int(e.element)]+" 屬性   ·   弱 "+SUITS[int(app.db.weaknessOf[int(e.element)])]
				desc=e.tactics+(" 第 5 波起會瞄準城門，可用同花攔截。" if i in [1,7,11] else "")
				monster(i,pos,76)
		label(title,226,y+35,292,20,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
		label(sub,226,y+62,300,16,AQUA,HORIZONTAL_ALIGNMENT_LEFT)
		if app.chapter==0:
			spell_map(i,Vector2(1042,y+41))
		if app.chapter==1:
			var mask=i+1
			if mask&(mask-1):
				desc=reaction(app.db.spellMaterials[mask],desc)
				recipe(mask,y)
		copy(desc,Rect2(530,y+9,390 if app.chapter<2 else 611,68),15,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
	pages(n,4)

func confirm_page():
	overlay("放棄目前進度？","這局不會結算金幣。已經存入金庫的金幣和天賦會保留。")
	tile("menu-relics",4,4,10,Vector2(640,300),162)
	button(Rect2(339,468,287,66),"返回","home" if app.screen=="replace" else "menu",null,12,true)
	button(Rect2(653,468,287,66),"確認放棄","roster" if app.screen=="replace" else "restart_ok" if app.screen=="restart" else "back","forfeit",6)

func vacant_slot(i,at,radius):
	var ink=Color("a89889")
	if i==0:
		for side in [-1,1]:
			var v=Vector2(side,-1).normalized()
			var cross=v.orthogonal()
			var h=at-v*radius*.55
			line(h-cross*radius*.43,h+cross*radius*.43,bronze,2)
			line(at-v*radius,h,bronze,2.5)
			line(h,at+v*radius,ink,2)
	else:
		draw_arc(at,radius*.91,0,TAU,7 if i==1 else 5,ink,1.6,true)

func paused():
	if app.inspected_slot>=0:
		var i=app.inspected_slot
		var item=g.gear[i]
		var slot=["武器","防具","飾品"][i]
		overlay(item[0] if item else slot+"欄",item[3]+" · "+slot if item else "尚未裝備")
		if item:gear_icon(item,Vector2(640,295),144)
		else:vacant_slot(i,Vector2(640,295),49)
		copy(item[1] if item else "拾取後自動裝備",Rect2(299,400,682,109),22,IVORY)
		button(Rect2(470,528,340,62),"繼續守城","pause",null,13,true)
		return
	overlay("暫停","第 %d 波   ·   擊倒 %d   ·   本局增幅 %d"%[g.wave,g.defeated,g.augments.size()])
	for i in 3:
		var k=g.gear[i]
		var x=125+i*350
		box(Rect2(x,185,332,150),INK,bronze)
		if k:gear_icon(k,Vector2(x+46,232),62)
		else:vacant_slot(i,Vector2(x+46,232),18)
		label(k[0] if k else ["武器","防具","飾品"][i]+"欄空置",x+74,237,246,19,GOLD)
		if k:copy(k[1],Rect2(x+16,266,300,64),15,IVORY)
	for i in mini(13,g.augments.size()):
		var a=g.augments[i]
		sigil(int(a[2]),Vector2(171+i*78,384),55)
	button(Rect2(118,449,263,58),"增幅與疲勞","inventory",null,1)
	button(Rect2(395,449,476,58),"繼續守城","pause",null,13,true)
	button(Rect2(884,449,268,58),"設定","settings",null,4)
	button(Rect2(118,537,288,62),"儲存並離開","back","save",10)
	button(Rect2(486,537,294,62),"重新開始","restart",null,2)
	button(Rect2(856,537,296,62),"放棄本局","confirm",null,12)

func inventory():
	var fatigue=""
	for i in 4:fatigue+=SUITS[i]+" "+str(int(g.fatigue[i]))+"   "
	overlay("本局增幅","元素疲勞   "+fatigue+"   同屬性連用會降低傷害及 HIT 收益")
	back()
	for j in mini(8,g.augments.size()-app.page*8):
		var a=g.augments[app.page*8+j]
		var r=Rect2(112+(j%2)*532,172+int(j/2)*102,521,93)
		var idx=app.page*8+j
		var over=hit_area(r,"order",idx)
		var chosen=idx==app.driver.rules.marked or idx==app.grab_slot
		slash(r,Color("542694") if over or chosen else GRAPE,12,ABYSS)
		slash(Rect2(r.position,Vector2(11,93)),ICE if chosen else Color(a[3]),4)
		if idx<3:label(["I","II","III"][idx],r.position.x+73,r.position.y+24,26,14,GOLD)
		sigil(int(a[2]),r.position+Vector2(54,46),68)
		var cat=Market.family(a[0])
		var note=("   ·   "+Market.CONDITIONS[cat]+" +"+["4","6","10"][idx]+"%") if idx<3 else ("   ·   "+Market.FAMILIES[cat])
		label(a[0]+note,r.position.x+108,r.position.y+28,398,16,Color(a[3]),HORIZONTAL_ALIGNMENT_LEFT)
		copy(a[1],Rect2(r.position+Vector2(107,31),Vector2(398,39)),13,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
		var readout=Weave.readout(app.driver.rules.v_game,a[0])
		label(readout,r.position.x+108,r.position.y+85,402,13,ICE,HORIZONTAL_ALIGNMENT_LEFT)
		var swap=app.grab_slot if app.grab_slot!=-1 else app.driver.rules.marked
		if over and swap>=0 and idx!=swap and swap<g.augments.size():
			var source=g.augments[swap]
			var dest=Market.family(source[0])
			var note2="第 %d 槽    "%(idx+1)+source[0]+"    "+(Market.CONDITIONS[dest]+" +"+["4","6","10"][idx]+"%" if idx<3 else "離開連鎖")
			slash(Rect2(258,117,765,38),PLUM)
			label(note2,258,143,765,17,ICE)
	if app.grab_slot>=0 and app.grab_slot<g.augments.size():
		sigil(g.augments[app.grab_slot][2],app.pointing+Vector2(18,-20),49)
	pages(g.augments.size(),8)
	label("拖曳或點兩件互換  ·  三槽同響回 1 MP",103,622,330,15,GOLD)
	label("涉及元素各加 1 層，其餘減 1 層，上限 5。按牌數加權",118,645,1044,14,DIM)
	label("第 0–5 層   ·   傷害 100 / 100 / 95 / 90 / 85 / 80%    ·    HIT 100 / 90 / 70 / 50 / 30 / 20%",118,664,1044,14,AQUA)

const Weave=preload("res://resonance.gd")
var seal_time=-5.
var seal_name=""

func stamp_choice(i):
	if g.mode!="reward" or i==null or int(i)<0 or int(i)>=g.choices.size() or g.choices[i][1]:return
	seal_time=app.total_time
	seal_name=g.choices[i][0].split("\n")[0]

func offer():
	overlay("元素導流器" if g.choices.size()==4 else g.title,g.subtitle)
	var n=g.choices.size()
	var width=1056./maxi(n,1)
	var run=app.driver.rules.v_game
	for i in n:
		var option=g.choices[i]
		var col=Color(option[2])
		var parts=option[0].split("\n")
		var r=Rect2(122+i*width,185,width-18,413)
		var hot=hit_area(r,"choice" if not option[1] else "",i)
		if hot and selected_relic!=i:
			selected_relic=i
			select_changed=app.total_time
		var raise=12*smoothstep(0.,.115,app.total_time-select_changed) if hot and not app.reduce else 0.
		r.position.y-=raise
		var at=r.get_center()
		var pos=at-Vector2(0,93)
		slash(r.grow(3),SNOW if hot else Color(col,.78),23,PULSE)
		slash(r,Color("451b83") if hot else GRAPE,23,ABYSS)
		slash(Rect2(r.position+Vector2(18,7),Vector2(r.size.x-28,182)),Color(col,.16),12,Color(PULSE,.04))
		rose_window(pos,80 if hot else 70,Color(col,.65 if hot else .27),rhythm()*.12+i)
		glint(pos,135,Color(col,.51 if hot else .29))
		var icon=int(option[3])
		if g.mode=="equipment":gear_icon(["","",icon,"",option[4],option[5]],pos,138)
		else:sigil(icon,pos,137 if hot else 106)
		var x=r.position.x
		var w=r.size.x
		bold("%02d"%(i+1),x+29,r.position.y+39,24,ICE if hot else LILAC,-.06)
		slash(Rect2(x-3,at.y-17,w+8,44),SNOW if hot else PLUM,15)
		draw_string(app.font,Vector2(x,at.y+13),parts[0],1,w,24,ABYSS if hot else SNOW)
		if parts.size()>2:label(parts[1],x+14,at.y+52,w-28,16,col)
		var text="\n".join(parts.slice(2 if parts.size()>2 else 1))
		if parts[0] in Weave.FIXED:text="本章基傷 ×%.2f   "%Weave.scale(run)+text
		var body_size=14 if text.length()>85 else 15 if text.length()>68 else 16
		copy(text,Rect2(x+24,at.y+62,w-48,120),body_size,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
		var family=Market.family(parts[0])
		if family>=0:
			var link=Weave.synergy(run,parts[0],family)
			if not link:link="連鎖    "+Market.CONDITIONS[family]
			label(link,x+10,r.end.y-16,w-25,15,ICE)
		if hot:nova(r.end-Vector2(24,6),15,SNOW)
	label("點選一項繼續   /   方向鍵切換   /   Enter 確認",214,641,852,16,LILAC)

const Market=preload("res://bazaar.gd")
const INKS=["c69bff","97cdff","72f3d9","ffbf74","ffc987","a9ebae","ff887a","ffa0c7"]
var opened_at=-2.
var last_pack=null
func family_title(cat):
	return ("JOKER · " if cat==7 else "")+Market.FAMILIES[cat]

func counter_art():
	draw_rect(Rect2(-app.margin,0,1280+2*app.margin,720),Color("060511dd"))
	screen_print(true)
	var sheet=app.texture("masks")
	if sheet:draw_texture_rect_region(sheet,Rect2(68,42,308,636),Rect2(1026,0,508,1024))
	for i in 2:
		var cy=148.+i*281.
		glint(Vector2(283.-i*138.,cy),104,Color(1.,.62,.23,.18 if app.reduce else .24+.09*sin(app.total_time*4.+i*2)))
	slash(Rect2(77,57,290,136),Color("200a34f4"),14,Color("0b0415ef"))
	crest(222,77,152)
	label("裂隙商會",84,121,275,32,GOLD)
	var next=int((g.wave-1)/3)*3+4
	label("第 %d 波   ·   "%g.wave+("第 %d 波換貨"%next if next<=60 else "最後一批"),80,158,284,16,IVORY)
	button(Rect2(94,354,256,58),"命運牌坊","market",3,1,true)
	slash(Rect2(77,438,290,228),Color("170a27f6"),11,Color("090312f6"))
	tile("loot-relics",4,4,14,Vector2(119,478),50)
	label("局內金幣     %d"%g.gold,156,486,194,21,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	label("封印",87,535,77,18,AQUA)
	for i in 3:
		var p=Vector2(191+47*i,528)
		var lit=i<app.driver.rules.v_game.get("seals",0)
		if lit:glint(p,31,Color("3bf6ec80"))
		var pts=PackedVector2Array([p+Vector2.UP*15,p+Vector2.RIGHT*11,p+Vector2.DOWN*15,p+Vector2.LEFT*11])
		draw_colored_polygon(pts,AQUA if lit else Color("2d273e"))
		pts.append(pts[0])
		draw_polyline(pts,GOLD,1.4,true)
	label("第 5 波取得首枚封印" if g.wave<5 else "每 5 波獲 1 枚，最多 3 枚",83,581,283,16,DIM)
	label("增幅包消耗 1 枚及金幣",83,610,283,16,DIM)
	label("符鐵   %d"%g.shards,83,644,283,16,GOLD)

func seal_sprite(cat,tier,rect,alpha=1.):
	var sheet=app.texture("seals")
	var cx=[150,398,647,895,1142,1391][(cat%2)*3+tier]
	var cy=[130,384,638,892][int(cat/2)]
	if sheet:draw_texture_rect_region(sheet,rect,Rect2(cx-86,cy-119,172,238),Color(1,1,1,alpha))

func shop():
	var r=app.driver.rules
	var run=r.v_game
	var m=run.market
	if run.get("newCards"):
		card_offer(run)
		return
	if run.get("draft") or m.get("attune"):
		pack_table(r,run,m)
		return
	last_pack=null
	if r.counter==2:
		if app.forging>=0:catalogue(true)
		else:atelier_shop(run)
		return
	if r.counter==1:
		equipment_shop()
		return
	counter_art()
	button(Rect2(406,57,208,52),"裝備鍛造","market",1,24)
	var fee=12+8*m.rerolls
	button(Rect2(630,57,286,52),"刷新增幅   %d 金"%fee,"market" if g.gold>=fee else "",2,11)
	button(Rect2(957,57,228,52),"離開商店","pause",null,12)
	var tip=m.notice
	for i in m.items.size():
		var item=m.items[i]
		var o=r.v_rewards[item.id]
		var rare=r.v_rarities[item.grade]
		var col=Color(rare[1])
		var rect=Rect2(405+i*264,130,250,258)
		var x=rect.position.x
		var can=Market.valid(r,item)
		var hot=hit_area(rect,"market" if can else "",10+i)
		slash(rect.grow(2),SNOW if hot else Color(col,.72),12,PULSE)
		slash(rect,PLUM if hot else GRAPE,12,ABYSS)
		rose_window(Vector2(x+125,209),48,Color(col,.4),-.15*rhythm())
		if hot:tip=Weave.synergy(run,o.name,o.category)+"    "+("本章基傷 ×%.2f    "%Weave.scale(run) if o.name in Weave.FIXED else "")+Market.details(r,item)
		label(family_title(o.category),x+7,158,236,14,Color(INKS[o.category]))
		var mid=Vector2(x+125,209)
		glint(mid,85,Color(col,.38 if hot else .19))
		sigil(o.icon,mid,78 if hot else 70)
		label(o.name,x+6,271,238,20,col)
		copy(r._invoke(o.describe,[item.grade+1]),Rect2(x+14,280,222,59),14,IVORY)
		var price="已售出" if item.sold else "已達上限" if not can else "購入  ·  %d 金"%item.price
		slash(Rect2(x+34,343,182,33),Color("754224") if can and g.gold>=item.price else Color("151323"),11,Color("321b43"))
		label(price,x+36,366,178,16,GOLD if can and g.gold>=item.price else DIM)
	crest(796,411,742)
	for j in m.packs.size():
		var pack=m.packs[j]
		var rect=Rect2(405+j*397,436,383,164)
		var x=rect.position.x
		var hot=hit_area(rect,"market" if not pack.sold else "",20+j)
		var col=Color(INKS[pack.family])
		var can=not pack.sold and run.get("seals",0)>0 and g.gold>=pack.price
		slash(rect,PLUM if hot else GRAPE,18,ABYSS)
		slash(Rect2(rect.position,Vector2(rect.size.x,4)),col,4,PULSE)
		glint(rect.position+Vector2(72,83),85,Color(col,.41 if hot else .21))
		var dy=0. if app.reduce else 3.*sin(app.total_time*2.+j*2.)
		seal_sprite(pack.family,pack.grade,Rect2(x+15,444+dy,106,146),.42 if pack.sold else 1.)
		label(family_title(pack.family),x+122,470,248,17,col)
		label(Market.GRADES[pack.grade],x+122,506,248,24,IVORY)
		label(["三選一","五選一","五選二"][pack.grade],x+122,536,248,16,DIM)
		label("已售罄" if pack.sold else "開封   ·   %d 金   +   1 封印"%pack.price,x+121,575,250,17,GOLD if can else DIM)
		if hot:tip=("封印不足   ·   " if not run.get("seals",0) else "金幣不足   ·   " if g.gold<pack.price else "")+"只開出%s增幅。裝入連鎖槽後，%s可觸發。"%[family_title(pack.family),Market.CONDITIONS[pack.family]]
	copy(tip if tip else "每三波自動換貨   ·   暫停後可在增幅頁調整連鎖次序",Rect2(399,618,794,57),16,IVORY)

func pack_table(r,run,m):
	var attune=m.get("attune")
	var pack=run.get("draft")
	if attune:
		overlay("元素導流器","選擇一種偏向元素，之後補牌時生效")
		for i in 4:
			var x=167+i*242
			glint(Vector2(x+111,320),102,Color(pigment(1<<i),.38))
			tile("volume-"+str(1<<i),6,5,int(app.total_time*24)%30,Vector2(x+111,317),168)
			button(Rect2(x+8,439,211,62),SUITS[i],"market",40+i,16+i)
		return
	if not is_same(last_pack,pack):
		opened_at=app.total_time
		last_pack=pack
	var elapsed=app.total_time-opened_at if not app.reduce else 2.
	overlay(award_title(run) if run.get("freePack") else Market.GRADES[pack.grade],"  %s    ·    尚可選擇 %d 項"%[family_title(pack.family),pack.left])
	var count=pack.cards.size()
	var width=1040./maxi(1,count)
	for i in count:
		var it=pack.cards[i]
		var o=r.v_rewards[it.id]
		var col=Color(r.v_rarities[it.grade][1])
		var face=smoothstep(.14,.52,elapsed-i*.045)
		var rect=Rect2(126+i*width,195+22*(1.-face),width-12,374)
		var mid=rect.get_center()
		var hot=hit_area(rect,"market" if not it.sold else "",30+i)
		if face<.5:
			var w=137*(1.-face*2.)
			seal_sprite(pack.family,pack.grade,Rect2(mid.x-w*.5,mid.y-95,w,190))
			continue
		draw_set_transform(mid,0,Vector2(maxf(.01,face*2.-1.),1))
		var d=rect.size*.5
		box(Rect2(-d,rect.size),Color("312538" if hot else "171323"),col,9,3 if hot else 1)
		box(Rect2(-d,rect.size).grow(-6),Color.TRANSPARENT,Color(col,.35),6)
		glint(Vector2(0,-95),106,Color(col,.33+1.-face))
		rose_window(Vector2(0,-96),63,Color(col,.37),rhythm()*.12)
		sigil(o.icon,Vector2(0,-96),113 if hot else 101)
		label(r.v_rarities[it.grade][0],-d.x,-16,d.x*2,16,col)
		label(o.name,-d.x,15,d.x*2,18,GOLD)
		copy(Market.details(r,it),Rect2(-d.x+12,31,d.x*2-24,120),14,IVORY)
		var link=Weave.synergy(run,o.name,o.category)
		if not link and o.name in Weave.FIXED:link="本章基傷 ×%.2f"%Weave.scale(run)
		label(link if link else Market.CONDITIONS[o.category],-d.x,d.y-14,d.x*2,13,ICE)
		if it.sold:
			box(Rect2(-d,rect.size),Color("090818d9"),bronze,8)
			label("已取得",-d.x,10,d.x*2,22,GOLD)
		draw_set_transform(Vector2.ZERO)
	if elapsed<.55:
		var a=1.-smoothstep(.1,.55,elapsed)
		glint(Vector2(640,357),245,Color("ffbc59",a*.69))
		for side in [-1,1]:
			var half=app.texture("seals")
			var cx=[150,398,647,895,1142,1391][(pack.family%2)*3+pack.grade]
			var cy=[130,384,638,892][int(pack.family/2)]
			draw_texture_rect_region(half,Rect2(640+side*(1.-a)*240+(0 if side==1 else -95),221,95,264),Rect2(cx+(0 if side==1 else -86),cy-119,86,238),Color(1,1,1,a))
	pack_exit(run,true)

func pack_exit(run,ready):
	# Do not let the skip action take default focus before the first card flips.
	var free=run.get("freePack")
	var note="略過只放棄這包，原有掉落照常保留" if free else "已開封，略過不退回金幣" + ("及封印" if run.get("draft") else "")
	label(run.market.notice if run.market.notice else note,126,632,751,16,AQUA if run.market.notice else DIM)
	button(Rect2(909,598,244,52),"略過此包" if free or run.get("newCards") else "略過餘下選項","market" if ready else "",99,12)

func shop_key(rect,caption,icon,action,arg,selected=false):
	var hot=hit_area(rect,action,arg)
	var live=action!=""
	plaque(rect,hot,selected and live,live)
	var sheet="talent-relics" if icon>=16 else "menu-relics"
	var mark=minf(40.,rect.size.y-10.)
	var sz=20 if selected else 18
	var width=app.font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	while sz>13 and width+mark+28>rect.size.x:
		sz-=1
		width=app.font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var c=rect.get_center()
	var col=PLUM if hot else SNOW
	if not live:col=Color("928e9f")
	tile(sheet,4,4,icon%16,c-Vector2((width+10)*.5,0),mark,mark,Color.WHITE if live else Color("797487"))
	label(caption,rect.position.x+mark+10,c.y+sz*.35,rect.size.x-mark-10,sz,col)
	if hot:
		line(rect.position+Vector2(10,rect.size.y-4),rect.end-Vector2(10,4),IVORY,2.)

func shop_plate(x,item,slot,idx,heading,right,empty):
	var r=app.driver.rules
	var meta={slot:item}
	var gear=r.part_snapshot_227155(slot,meta)
	var accent=LILAC if right else ICE
	var ink=Color(r.v_gearColors[gear[3]]) if gear else DIM
	var face=Rect2(x,197,533,369)
	var shape=bevel_path(face,15.)
	var wash=Color("3d1468").lerp(ink,.14)
	draw_polygon(shape.slice(0,8),PackedColorArray([wash,wash,wash,INK,INK,INK,INK,wash]))
	draw_polyline(shape,Color(accent,.56),1.25,true)
	line(Vector2(x+19,198),Vector2(x+152,198),accent,2.)
	var left=HORIZONTAL_ALIGNMENT_LEFT
	inlay(Vector2(x+29,226),5.,accent)
	label(heading,x+44,233,280,19,accent,left)
	if gear:
		box(Rect2(x+433,211,77,30),Color(ink,.09),Color(ink,.5),4)
		label(gear[3],x+433,232,77,16,ink)
	var origin=Vector2(x+115,338)
	var hover=face.has_point(app.pointing) and not app.pad
	var glow=.58 if hover else .35 if gear else .085
	rose_window(origin,94,Color(ink,.34),rhythm()*.08)
	glint(origin,132,Color(ink,glow))
	ring(origin,78,Color(ink,.23))
	for i in 12:
		var a=TAU*i/12
		draw_arc(origin,84,a+.035,a+TAU/12-.035,10,Color(ink,.38),1.,true)
		inlay(origin+Vector2.from_angle(a)*84.,3.3 if i%3==0 else 1.6,Color(ink,.74))
	if gear:gear_icon(gear,origin,216. if hover and not app.reduce else 190.)
	else:tile("talent-relics",4,4,8+idx,origin,114.,114.,Color("c1b8c559"))
	var text_x=x+222
	var title=gear[0] if gear else r.v_slotLabels[slot]+"欄空置" if not right else empty
	var title_size=25
	while title_size>16 and app.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>292:title_size-=1
	label(title,text_x,292,292,title_size,ink,left)
	# Break at natural effect boundaries. Never clip a long single effect to one line.
	if gear:
		var parts=gear[1].replace(" · ","，").split("，",false)
		var size=17
		var y=307.
		for phrase in parts:
			if app.font.get_string_size(phrase,left,-1,size).x>269:
				size=16
		for phrase in parts:
			var rows=ceili(app.font.get_string_size(phrase,left,-1,size).x/269.)
			inlay(Vector2(text_x+4,y+11),3.,ink)
			copy(phrase,Rect2(text_x+16,y,269,rows*25),size,ink if phrase.begins_with("強化 ") else IVORY,left)
			y+=rows*25.+3.
	elif not right:label(empty,text_x,335,289,17,DIM,left)
	line(Vector2(x+21,437),Vector2(x+512,437),Color(accent,.25))
	return accent

func equipment_shop():
	var r=app.driver.rules
	var q=r.trade_quote
	var pending=r.v_pendingTrade
	var slot=r.v_shopSlot
	var idx=r.v_shopSlots.find(slot)
	var left=HORIZONTAL_ALIGNMENT_LEFT
	var next=int((g.wave-1)/3)*3+4
	var restock="第 %d 波換貨"%next if next<=60 else "最後一批"
	var now="第 %d 波     /     "%g.wave+restock
	screen_print(true)
	var frame=Rect2(60,34,1160,652)
	var art=app.texture("moon-keep")
	if art:
		var w=art.get_width()
		draw_texture_rect_region(art,Rect2(66,40,1148,134),Rect2(0,art.get_height()*.24,w,w*134./1148.),Color("be7cff89"))
	slash(Rect2(68,112,1136,3),PULSE,10,ICE)

	tile("menu-relics",4,4,6,Vector2(122,85),62)
	label("城門商店",163,96,180,32,GOLD,left)
	label(now,341,92,306,16,IVORY,left)
	for j in 2:
		var x=748+221*j
		box(Rect2(x,59,204,50),Color("0d0e1eef"),Color("675046"),8)
		tile("menu-relics" if j else "loot-relics",4,4,6 if j else 14,Vector2(x+31,84),38)
		label("符鐵" if j else "金幣",x+60,90,55,16,DIM,left)
		label(str(g.shards if j else g.gold),x+110,92,75,22,AQUA if j else GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	if pending:
		crest(640,123,418)
		label({"buy":"確認換裝" if q.held else "確認購買","sell":"確認出售","forge":"確認強化"}[pending],100,166,1080,25,IVORY)
	else:
		for i in 3:
			var k=r.v_shopSlots[i]
			shop_key(Rect2(94+i*368,126,356,52),r.v_slotLabels[k],24+i,"choice",i,idx==i)
	var selling=pending=="sell"
	var forging=pending=="forge"
	var offer=q.upgrade if forging else null if selling else q.offer
	shop_plate(94,q.held,slot,idx,"目前裝備",false,"買入後會直接裝備。")
	shop_plate(653,offer,slot,idx,"強化後" if forging else "出售後" if selling else "本期貨品",true,
		r.v_slotLabels[slot]+"欄空置" if selling else "本期售罄")
	if not offer:
		label("出售後失去裝備效果" if selling else restock,875,335,290,17,DIM,left)
	if offer and q.held:
		var values=[]
		var stat=["damage","guard","regen"][idx]
		for gear in [q.held,offer]:
			var fallback=10 if idx==0 and gear.get("element")==null else 6 if idx==0 else 0
			values.append(roundi(gear.get(stat,fallback)*(100 if idx==2 else 1)))
		var delta=values[1]-values[0]
		var suffix="%" if idx==2 else ""
		var txt=["主彈","減傷","回魔"][idx]+"  %d%s  →  %d%s    %s%d%s"%[values[0],suffix,values[1],suffix,"+" if delta>=0 else "",delta,suffix]
		slash(Rect2(502,424,276,29),ABYSS,10)
		label(txt,502,445,276,15,ICE if delta>=0 else PINK)
	var bonus=["主彈傷害 +2","受傷減免 +1","回魔速度 +5%"][idx]
	var improve="下級強化   "+bonus if q.upgrade else "已達強化上限  +9" if q.held else "未有裝備可強化"
	if pending=="buy":improve="換裝後自動折抵舊裝" if q.held else "買入後直接裝備"
	if selling:improve="出售裝備可得  %d 金幣"%q.sell
	if forging:improve="強化消耗   %d 金幣   /   %d 符鐵"%[q.coins,q.iron]
	label(improve,105,470,511,17,AQUA if q.held else DIM)
	var cost="原價  %d 金幣     −     舊裝折抵  %d 金幣"%[q.net+q.sell,q.sell] if q.held else "售價  %d 金幣"%q.net
	if selling:cost="收回  %d 金幣"%q.sell
	elif forging:cost="本次提升   "+bonus
	elif not offer:cost="每三波自動換貨"
	label(cost,664,470,511,17,GOLD if offer or selling else DIM)
	if pending:
		var delta=q.sell if selling else -q.coins if forging else -q.net
		label("金幣    %d   →   %d"%[g.gold,g.gold+delta],101,526,519,23,GOLD)
		label("符鐵    %d   →   %d"%[g.shards,g.shards-(q.iron if forging else 0)],660,526,519,23,AQUA if forging else DIM)
		shop_key(Rect2(258,593,310,61),"取消交易",12,"pause",null)
		var confirm="確認換裝" if pending=="buy" and q.held else g.choices[0][0]
		shop_key(Rect2(712,593,310,61),confirm,13,"choice",0,true)
		return
	var forge_cost="強化   %d 金  /  %d 符鐵"%[q.coins,q.iron]
	if not q.upgrade:forge_cost="強化已滿" if q.held else "強化"
	elif g.gold<q.coins:forge_cost="強化尚欠 %d 金"%[q.coins-g.gold]
	elif g.shards<q.iron:forge_cost="強化尚欠 %d 符鐵"%[q.iron-g.shards]
	shop_key(Rect2(113,489,271,56),forge_cost,6,"" if g.choices[5][1] else "choice",5)
	shop_key(Rect2(399,489,209,56),"出售   +%d 金"%q.sell if q.held else "出售",28,"" if g.choices[4][1] else "choice",4)
	var payment="實付 %d 金"%q.net if q.net>0 else "收回 %d 金"%-q.net if q.net<0 else "免費"
	var purchase=("換裝    " if q.held else "買入    ")+payment
	if not offer:purchase="售罄"
	elif g.gold<q.net:purchase="尚欠 %d 金幣"%(q.net-g.gold)
	shop_key(Rect2(672,489,495,56),purchase,5,"" if g.choices[3][1] else "choice",3,true)
	shop_key(Rect2(94,597,196,52),"增幅封包",1,"market",0)
	shop_key(Rect2(306,597,196,52),"命運牌坊",8,"market",3)
	label("吸收裝備或精英戰利品可得符鐵",514,630,449,16,DIM)
	shop_key(Rect2(978,597,208,52),"離開商店",12,"choice",6)

func result_page():
	overlay("裂縫已封閉" if g.mode=="win" else "守城失敗","第 %d 波    ·    Lv %d    ·    擊倒 %d    ·    出牌 %d 次"%[g.wave,g.level,g.defeated,g.played])
	tile("loot-relics",4,4,14,Vector2(640,285),170)
	label("帶走  +%d 金幣"%g.income,128,419,1024,34,GOLD)
	label("本局餘額 %d   ×   25%%       金庫現有 %d 金幣"%[g.gold,g.profile.gold],100,466,1080,19,AQUA)
	button(Rect2(167,543,301,63),"再守一局","restart_ok",null,2,true)
	button(Rect2(489,543,301,63),"戰況與傷害","report",null,10)
	button(Rect2(810,543,301,63),"返回主選單","back","forfeit",12)
	var detail="成功守住" if g.mode=="win" else ("法師倒下" if g.gate else "城門失守")
	label("%s  ·  %s    %02d:%02d   ·   城門 %d%%   ·   最佳守住 %d 波"%[app.db.roster[int(g.role)][0],detail,int(t/60),int(t)%60,g.gate,g.profile.best[int(g.role)]],153,502,974,18,IVORY)

const EMBLEM=["fire","water","earth","wind"]
const GUIDE={"single":"ffd88e","pair":"76dcff","triple":"d2a0ff","straight":"72efb8","flush":"ffa6cd","house":"ff926d","four":"93aaff","royal":"f5f895"}
func card(id:int,at:Vector2,angle,alpha,selected=false,valid=true,hint="",seal=false,slot=-1,focus=false,zoom=0.):
	var rank=int(id/4)
	var suit=id%4
	var c=Color(["ad301d","22608f","725024","216751"][suit])
	var accent=pigment(1<<suit)
	if id>=52:accent=Color("ff5662" if id==52 else "64dfff")
	var wave=0. if app.reduce else sin(7.*t)
	if selected:
		glint(at,118,Color(accent,alpha*(.78+.12*wave)))
		glint(at-Vector2(10,36),69,Color("ffdc70",alpha*(.7+.16*wave)))
	elif focus:glint(at,79,Color(AQUA,.55))
	draw_set_transform(at,angle,Vector2.ONE*(zoom if zoom>0 else hand_scale()))
	var paper=Rect2(-36,-46,72,92)
	var tint=Color(1,1,1,alpha)
	box(paper.grow(1),Color.TRANSPARENT,Color(IVORY if selected else bronze,alpha),5,2)
	if selected:
		for j in [9,6,3]:
			box(paper.grow(j),Color.TRANSPARENT,Color(accent,alpha*(.44+.14*wave)),7,3)
	elif focus:box(paper.grow(3),Color.TRANSPARENT,AQUA,7,2)
	if id>=52:
		var sheet=app.texture("masks")
		if sheet:draw_texture_rect_region(sheet,paper,Rect2(512*(id-52)+2,6,508,1008),tint)
		var badge=Color("8c1229" if id==52 else "112236",alpha)
		box(Rect2(-35,-44,23,39),badge,GOLD,3)
		label("紅" if id==52 else "黑",-35,-28,23,15,IVORY)
		label("王",-35,-11,23,15,GOLD)
	else:
		var art=app.paper(id)
		if art:
			var rect=Rect2(0,0,art.get_width(),art.get_height()) if id==51 else Rect2(rank*184,suit*236,184,236)
			draw_texture_rect_region(art,paper,rect,tint)
		var face=["3","4","5","6","7","8","9","10","J","Q","K","A","2"][rank]
		var ink=(1. if slot>=0 and alpha>=.34 else alpha)*(1. if valid else .55)
		draw_string(app.font,Vector2(-34,-23),face,HORIZONTAL_ALIGNMENT_CENTER,26,22,Color(c,ink))
		if slot>=0 and alpha<.6:
			draw_string_outline(app.font,Vector2(-34,-23),face,HORIZONTAL_ALIGNMENT_CENTER,26,22,4,Color("ffe7b9"))
			draw_string(app.font,Vector2(-34,-23),face,HORIZONTAL_ALIGNMENT_CENTER,26,22,c)
		image(EMBLEM[suit],Rect2(-28,-21,16,16),Color(1,1,1,ink))
		if seal:tile("device-sigils",4,4,suit,Vector2(-21,1),15)
	if hint!="":
		var edge=Color(GUIDE[hint],alpha)
		draw_rect(Rect2(-36,-45,4,90),edge)
		draw_rect(Rect2(-32,-45,4,90),Color(edge,.32*alpha))
	if selected:
		box(paper.grow(2),Color.TRANSPARENT,accent,5,3)
		box(paper.grow(4),Color.TRANSPARENT,Color("ffde74"),6,3)
		box(paper.grow(6),Color.TRANSPARENT,IVORY,6,1)
		if not app.reduce:
			var x=sin(5.*t+slot*.18)*31.
			draw_line(Vector2(x-8,-51),Vector2(x+8,-51),IVORY,3.)
			draw_line(Vector2(x,-57),Vector2(x,-45),IVORY,2.)
	if slot>=0 and not app.pad:
		var key="1234567890RTY"[slot]
		box(Rect2(-34,22,20,21),Color("30201b",.92),GOLD,4)
		label(key,-34,38,20,15,IVORY)
	draw_set_transform(Vector2.ZERO)

func over_object(pos):
	if absf(g.player[0]-pos.x)<63 and g.player[1]>pos.y-67:return true
	for list in [g.clones,g.units,g.towers,g.bullets,g.mortars,g.drops]:
		for a in list:
			if absf(a[0]-pos.x)<55 and a[1]>pos.y-63:return true
	return false

# Leave the original engravings intact. Raise the card size by hand count.
func hand_scale():
	var pixel_scale=clampf(get_window().size.y/720.,1.,1.5)
	var n=g.hand.size()
	return minf(1280*.063,90./pixel_scale)*.78/72.*(1.30 if n<=9 else 1.25 if n<=11 else 1.20)

func hand_position(k,frac,n):
	var scale=hand_scale()
	var dx=minf(49,361./maxf(1,n-1))
	return Vector2(1024+app.margin+k*dx,706-scale*(53+13*(1-frac*frac)))

func classic_hand():
	var age=t-g.release.time if g.release else 1.
	for i in g.hand.size():
		var v=g.hand[i]
		var k=i-(g.hand.size()-1)*.5
		var frac=k/maxf(1.,(g.hand.size()-1)*.5)
		var pos=hand_position(k,frac,g.hand.size())
		if v[1]:pos.y-=29
		var hot=hit_area(Rect2(pos-Vector2(36,50)*hand_scale(),Vector2(72,105)*hand_scale()),"select",i)
		var focus=(app.pad and app.cursor==i) or (not app.pad and hot and (app.pointing.x<pos.x+2 or i+1==g.hand.size()))
		if focus:pos.y-=8
		var opacity=.55 if over_object(pos) and not focus else 1.
		if not app.reduce and age<.5 and not focus and not v[1]:
			var f=smoothstep(i*.013,.30+i*.013,age)
			opacity*=.32+.68*f
			pos.y+=8*(1.-f)
			if f>0 and f<1:glint(pos+Vector2(-19,-24),23,Color(IVORY,sin(f*PI)*.65))
		card(int(v[0]),pos,frac*.145,opacity,v[1],v[2] or v[1],v[3],v[4],i,focus)
		if v[1] and g.type:
			glint(pos+Vector2(-14,-46),14,Color(1.,.94,.61,.79 if app.reduce else .69+.26*sin(t*8.)))
	if not g.release or app.reduce:return
	var total=g.release.hand.size()
	for i in total:
		var id=int(g.release.get("faces",g.release.hand)[i])
		var k=i-(total-1)*.5
		var frac=k/maxf(1.,(total-1)*.5)
		var pos=hand_position(k,frac,total)
		var index=g.release.used.find(g.release.hand[i])
		if index==-1:
			var ghost=smoothstep(.0,.39,age)
			pos.y-=19*ghost
			if not over_object(pos):card(id,pos,frac*.145,.50*(1.-ghost))
			continue
		var u=clampf((age-index*(.035 if g.release.get("type")=="straight" else .014))/.39,0,1)
		var lift=22 if absf(g.player[0]-pos.x)<91 else 48
		pos.y-=29+lift*smoothstep(0,.78,u)
		if u>=1. or over_object(pos):continue
		var alpha=1.-smoothstep(.14,1.,u)
		card(id,pos,frac*.145,alpha)
		var m=1<<(id%4)
		var pos2=pos+Vector2(0,30-60*u)
		tile("volume-"+str(m),6,5,int(u*29),pos2,68,74,Color(1,1,1,sin(PI*u)*.72))
		if not app.reduce:card_shards(pos,id,u)


const VESSELS=[Vector2(498,668),Vector2(782,668)]
var classic_film:VideoStreamPlayer
var glass=[]
var levels=[1.,1.]
var menu_shade=GradientTexture1D.new()

func _ready():
	var wash=Gradient.new()
	wash.offsets=PackedFloat32Array([0,.18,.45,.60,.85,1.])
	wash.colors=PackedColorArray([Color("070616ef"),Color("09071ae5"),Color("0c081cb9"),Color("0b071997"),Color("10092226"),Color("140a2400")])
	menu_shade.gradient=wash
	menu_shade.width=512
	for i in 2:
		var globe=ColorRect.new()
		globe.size=Vector2(92,92)
		globe.position=VESSELS[i]-globe.size/2
		globe.show_behind_parent=true
		globe.visible=false
		globe.mouse_filter=Control.MOUSE_FILTER_IGNORE
		globe.material=ShaderMaterial.new()
		globe.material.shader=preload("res://vessel.gdshader")
		globe.material.set_shader_parameter("mana",i==1)
		glass.append(globe)
		add_child(globe)

func update_state(state):
	var watch=app.classic and app.screen=="home" and not app.reduce and not state.has("player") and DisplayServer.get_name()!="headless"
	if watch and not classic_film:
		classic_film=VideoStreamPlayer.new()
		classic_film.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var film=VideoStreamTheora.new()
		film.file=app.driver.path+"invasion.ogv"
		classic_film.stream=film
		classic_film.loop=true
		classic_film.volume_db=-80
		classic_film.position=Vector2(-6000,-6000)
		add_child(classic_film)
	if classic_film:
		if watch and not classic_film.is_playing():classic_film.play()
		elif not watch and classic_film.is_playing():classic_film.stop()
	var fresh=not g.has("player") or state.get("time",0)<t
	var dt=state.get("time",0)-t
	super.update_state(state)
	for i in glass.size():
		glass[i].visible=g.has("player")
		if not glass[i].visible:continue
		var fraction=clampf(g.player[8]/float(g.player[9]) if i==0 else g.mana/float(g.maxMana),0,1)
		var snap=fresh or app.reduce or fraction==0 or dt<0
		levels[i]=fraction if snap else move_toward(levels[i],fraction,dt*6.25)
		glass[i].material.set_shader_parameter("level",levels[i])
		glass[i].material.set_shader_parameter("clock",0. if app.reduce else t)

func vitals():
	slash(Rect2(534,625,212,85),Color("0c0619fa"),6)
	slash(Rect2(536,625,200,2),PULSE,1,SNOW)
	for i in 2:
		var pos=VESSELS[i]
		finial(pos,2*i-1,Color("4cdcff") if i else Color("ff475f"))
		var val=str(ceili(g.player[8])) if i==0 else "%d/%d"%[g.mana,g.maxMana]
		var size=20 if val.length()<5 else 17
		draw_string_outline(app.font,pos+Vector2(-35,4),val,HORIZONTAL_ALIGNMENT_CENTER,70,size,3,Color("0c071cdd"))
		label(val,pos.x-35,pos.y+4,70,size,Color.WHITE)
		label(["HP","MP"][i],pos.x-35,pos.y+21,70,12,IVORY)
	var vitality=clampf(g.gate*.01,0.,1.)
	var warn=Color("ff365e") if vitality<=.3 else ICE
	var fx=clampf(1.-g.gateFlash*2.,0.,1.) if not app.reduce else 0.
	var gem=Vector2(558,644)
	rose_window(gem,16,Color(LILAC,.85),rhythm()*.12)
	for s in [-1,1]:
		lancet(gem+Vector2(s*6,6),Vector2(0,-16),3.,warn)
	lancet(gem+Vector2.DOWN*6,Vector2.UP*22,4,warn)
	glint(gem,23+fx*23,Color(warn,.5))
	label("城門 %d%%"%ceili(g.gate),572,644,93,16,warn)
	label("Lv. %d"%g.level,667,644,65,15,SNOW)
	slash(Rect2(577,648,150,8),Color("413159"),4)
	if vitality>0.:
		slash(Rect2(577,648,150*vitality,8),PINK if fx else PULSE,4,warn)
		nova(Vector2(577+150*vitality,652),5+6*fx,SNOW)
	for j in 4:line(Vector2(607+j*30,648),Vector2(604+j*30,656),ABYSS)
	bar(Vector2(652,659),150,2,g.xp,AMBER)
	var coin=Rect2(542,665,77,41)
	var pointed=hit_area(coin,"shop")
	slash(coin,Color("613ebb") if pointed else GRAPE,5)
	tile("loot-relics",4,4,14,Vector2(557,685),27)
	var amount=str(int(g.gold))
	label(amount,570,691,48,16 if amount.length()<5 else 12,AMBER)
	for i in g.gear.size():
		var a=g.gear[i]
		var r=Rect2(620+39*i,665,38,40)
		var hover=hit_area(r,"equipment_detail",i)
		slash(r,PULSE if hover else GRAPE,4)
		if a:gear_icon(a,r.get_center(),38)
		else:vacant_slot(i,r.get_center(),12)
	if pointed:
		slash(Rect2(522,588,120,31),ABYSS)
		label("H  城門商店",522,610,120,16,SNOW)

func shortcut(y,action,key,caption,index,cd=0):
	var r=Rect2(1190+app.margin,y,71,71)
	var hot=hit_area(r,action)
	if app.detail:hot=app.guide_actions()[app.guide_pos%app.guide_actions().size()]==action
	box(r,INK,IVORY if hot else GOLD,9,2)
	var art={"assist":"assist-cast","find":"find-hand","cancel":"cancel-hand"}
	if action=="extra" and not g.extraId:tile("talent-relics",4,4,11,r.get_center(),56)
	elif action=="extra" and g.extraId:image("academy-"+g.extraId,r.grow(-3))
	elif action in art:image(art[action],r.grow(-3))
	else:
		tile("hero-skills" if action=="skill" else "menu-relics",2 if action=="skill" else 4,2 if action=="skill" else 4,index,r.get_center(),61)
	if cd>0:
		box(r.grow(-3),Color("0b0918aa"),Color.TRANSPARENT)
		label(str(ceili(cd)),1190+app.margin,y+41,71,25,IVORY)
	if action=="skill":
		var ago=t-app.driver.rules.v_game.siege.get("rankGlowAt",-2.)
		if ago<1.5:
			var k=(1.-ago/1.5)*(.86 if app.reduce else .74+.26*cos(ago*17.))
			box(r.grow(3),Color(GOLD,k*.14),Color(GOLD,k),9,3)
			for edge in [r.position,r.end,Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.position.y)]:
				glint(edge,23.,Color(IVORY,k))
	box(Rect2(1186+app.margin,y+47,25,24),INK,bronze,4)
	label(key,1186+app.margin,y+65,25,15,GOLD)
	if hot or (action=="skill" and app.held and not app.detail):
		hover_tip(action,y,caption)

# Ground the list under the combo crest. Position follows the signed safe
# margin on wide displays. No button or hit box over the battlefield.
const FIELD_MASK={"fire":1,"frost":2,"quake":4,"gale":8,"sand":12}
func field_rack(top):
	var x=14-app.margin
	for f in g.fields:
		if f[2]<=0:continue
		var mask=FIELD_MASK[f[0]]
		var ink=pigment(mask)
		var royal=f.size()>4 and f[4]
		var rim=GOLD if royal else ink
		var nameplate=app.driver.rules.field_name(f[0],royal)
		var left=ceilf(f[2]*10.-.00001)*.1
		var fraction=f[2]/maxf(.001,f[1]+f[2])
		var p=Vector2(x+19,top+16)
		box(Rect2(x,top,193,32),Color("090d194d"),Color(rim,.48 if royal else .24),6)
		draw_circle(p,14,Color("11101bb0"))
		tile("volume-"+str(mask),6,5,14,p,34)
		if royal:
			var edge=PackedVector2Array([p+Vector2(-16,0),p-Vector2(0,16),p+Vector2(16,0),p+Vector2(0,16),p+Vector2(-16,0)])
			draw_polyline(edge,GOLD,1.25,true)
		label(nameplate,x+41,top+20,95,16,GOLD if royal else IVORY,HORIZONTAL_ALIGNMENT_LEFT)
		label("%.1fs"%left,x+135,top+20,49,16,Color("ffac76") if left<=1. else IVORY,HORIZONTAL_ALIGNMENT_RIGHT)
		bar(Vector2(x+112,top+25),142,2,fraction,ink)
		top+=36

func battle():
	if g.transition:
		for item in glass:item.visible=false
		transition_panel()
		return
	var clock=app.total_time
	if g.time<last_battle_time or g.played==0 and not g.hit:
		mark_at=-1.
		rate_pop=0.
		rise_at=-1.
		last_mult=1.
	last_battle_time=g.time
	if g.hit!=last_hit:
		last_hit=g.hit;hit_pop=clock
	if g.ratio!=last_mult:
		if g.ratio>last_mult:rise_at=clock
		if floori(g.ratio)>floori(last_mult) and g.ratio>=2.:
			mark_at=clock
			top_mark=floori(g.ratio)
		if floorf(g.ratio*2)>floorf(last_mult*2):
			ratio_show=g.ratio;rate_pop=clock
		last_mult=g.ratio
	var kick=clampf(1-(clock-hit_pop)*5,0,1) if not app.reduce else 0
	button(Rect2(16-app.margin,15,57,50),"","pause",null,4)
	button(Rect2(81-app.margin,15,63,50),"","mute",null,6 if app.muted else 5)
	button(Rect2(152-app.margin,15,57,50),"","speed",null,9,g.speed>1)
	var impact=clampf(1.-(clock-hit_pop)/.22,0.,1.)
	var bump=clampf(1.-(clock-rise_at)/.3,0.,1.)
	if impact>0:glint(Vector2(132-app.margin,126),58,Color(GOLD,.46*impact))
	image("combo-crest",Rect2(9-app.margin,83,206,98))
	if bump>0:
		line(Vector2(78-app.margin,145),Vector2(196-app.margin,145),Color(GOLD,bump),2.)
	if kick>0:combo_type(str(int(g.hit)),132-app.margin,128,30+kick*20,121,true,kick*.35)
	combo_type("HIT",132-app.margin,100,19,92,true)
	combo_type(str(int(g.hit)),132-app.margin,129,30+kick*15,112,false)
	bar(Vector2(132-app.margin,145),110,2,(int(g.hit)%20)/20.,GOLD)
	combo_type("×%.2f"%g.ratio,132-app.margin,158,21+(0. if app.reduce else bump*6.),103,true)
	if clock-mark_at<.58:milestone(clock-mark_at)
	if rate_pop>0 and clock-rate_pop<.7:
		var a=(clock-rate_pop)/.7
		var swell=1. if app.reduce else 1.-.37*exp(-a*9.)*cos(19*a)
		combo_type("×%.1f"%ratio_show,640,326,139*swell,586,true,.30*minf(1.,(1.-a)*2.3))
	# Keep the time readable without a strip of light through the lettering.
	var lip=64 if g.map<3 else 28
	var crossing=false
	for foe in g.enemies:
		if absf(foe[0]-640)<100 and absf(foe[1]-lip)<42:
			crossing=true
			break
	box(Rect2(550,lip-18,180,30),Color("0d0b1954" if crossing else "0d0b19ca"),Color("ac875951" if crossing else "ac8759aa"),12)
	for side in [-1,1]:
		var tip=Vector2(640+side*90,lip-3)
		draw_colored_polygon(PackedVector2Array([tip+Vector2(-4,0),tip+Vector2(0,6),tip+Vector2(4,0),tip-Vector2(0,6)]),GOLD)
	label("第 %d 波    %02d:%02d"%[g.wave,int(t/60),int(t)%60],550,lip+4,180,17,Color(IVORY,.69 if crossing else 1.))
	if g.trial and not g.transition and g.wave<60:button(Rect2(768,17,118,37),"跳波  N","skip",null,1)
	var odds=app.driver.rules.v_biasText()
	if odds:label(odds,9-app.margin,202,206,16,AQUA)
	if g.fields:field_rack(213 if odds else 185)
	if g.mask:
		box(Rect2(408,80,464,38),Color("0d0b1c4d"),Color(pigment(g.mask),.72),7)
		var s=g.castName+"    "+g.hint if g.type else "繼續揀牌"
		if not g.type and g.hand:
			for v in g.hand:
				if v[3]!="":
					s="跟光揀"+app.db.spells[v[3]].name+"   ·   %d MP"%app.db.spells[v[3]].cost
					break
		if g.get("joker")==2:
			s="雙王夜宴   ·   2 MP   ·   清彈並轟擊全場" if g.hintCards.size()==2 else "黑王反噬   ·   1 MP   ·   吞彈反擊"
		elif g.get("joker")==1 and not g.type:s="紅王   ·   加入普通牌補成牌型"
		else:s=app.db.spellMaterials[int(g.mask)].name+"   ·   "+s
		label(s,409,105,462,17,IVORY)
		label("   ".join(g.hintCards)+("   +%d%%"%roundi(100*g.ratioBonus) if g.ratioBonus else ""),377,136,526,15,IVORY)
	if g.slow:
		label("慢速   × %.1f"%(app.focus_pct/100.),869,80,150,16,AQUA)
	var clear=not g.transition and app.driver.rules.v_game.get("intermission")!=null
	var message=g.notice if g.notice else ""
	if clear:message="本波已清場"+("  ·  "+message if message else "")
	if message:
		var baseline=(158 if g.mask else 136) if g.map<3 else (231 if g.mask else 69)
		var sz=17
		while sz>13 and app.font.get_string_size(message,HORIZONTAL_ALIGNMENT_CENTER,-1,sz).x>776.:sz-=1
		if clear:
			var width=minf(800.,app.font.get_string_size(message,HORIZONTAL_ALIGNMENT_CENTER,-1,sz).x+24.)
			box(Rect2(640-width*.5,baseline-19,width,26),Color("100e184d"),Color("bca27191"),8)
		label(message,248,baseline,784,sz,GOLD)
	vitals()
	if app.peek_range and g.role==3 and g.units.is_empty():
		ring(Vector2(g.player[0],514),g.towerReach,Color(AQUA,.76),2)
	hand()
	shortcut(18,"skill","Q",g.roleTitle+"  Lv.%d"%g.tier,int(g.role),g.wait if g.role==0 else 0)
	if g.role>=1:
		box(Rect2(1215+app.margin,67,49,23),INK,bronze,4)
		label("自動" if g.role==1 else "%d/%d"%[g.charge,g.cap],1216+app.margin,84,47,14,AQUA)
	shortcut(105,"extra","E",g.extra if g.extra else "未裝備第二技能",6 if g.extra else 11,g.extraWait)
	if g.role>=2 and g.chargeWait>0:label("%.1f"%g.chargeWait,1163+app.margin,45,41,15,GOLD)
	if g.projector:shortcut(191,"field","G","元素力場",5,g.zoneWait)
	if app.assist:shortcut(279,"assist","F","一鍵出牌",2,g.cool)
	shortcut(368,"find","C","找牌型",4)
	shortcut(457,"cancel","X","取消選牌",12)
	var run=app.driver.rules.v_game
	if t-run.get("relicBeat",-10.)<1.2:
		var id=run.augments.find_custom(func(a):return a.name==run.relicName)
		if id>=0:
			var spot=Vector2(43-app.margin,514)
			slash(Rect2(21-app.margin,494,186,38),PLUM,10,Color(ABYSS,.5))
			sigil(run.augments[id].iconIndex,spot,42)
			label(run.relicName,70-app.margin,520,136,16,SNOW)
	var elapsed=app.total_time-seal_time
	if elapsed<.62 and g.mode=="playing" and app.screen=="":
		var left=418.+(0. if app.reduce else 60.*pow(1.-smoothstep(0.,.14,elapsed),2))
		slash(Rect2(left,148,444,53),PULSE,26,Color("280964"))
		bold("刻印   /   "+seal_name,left+40,186,28,SNOW,-.034,4)
	var pulse=run.get("runePulse")
	if pulse and t-pulse.time<1.1:
		if pulse.slots.size()==3:
			slash(Rect2(29-app.margin,614,192,31),PULSE,14,ABYSS)
			bold("三連鎖   ×1.213",42-app.margin,636,18,SNOW,-.024)
		for idx in pulse.slots:
			var spot=Vector2(65+42*idx-app.margin,596)
			glint(spot,29,Color(GOLD,.48))
			sigil(run.augments[idx].iconIndex,spot,32)
			label(["+4%","+6%","+10%"][idx],spot.x-20,spot.y-22,40,13,GOLD)
	if g.type and not app.pad:label("左鍵 / SPACE 施法   ·   右鍵返回" if g.aim else "SPACE   瞄準",695+app.margin,552,338,15,AQUA)
	var current=app.driver.rules.v_game.siege
	var remaining=(current.get("protectUntil") if g.role==1 else current.get("phaseEnd") if g.role==2 else null)
	if remaining and remaining>t:label(("護城 " if g.role==1 else "虛化 ")+str(ceili(remaining-t))+"s",589,597,102,16,AQUA)
	if g.role==2 and g.guard:label("護盾 %d"%g.guard,492,619,107,15,AQUA)
	if g.wave<=3 and app.assist and not g.notice and not g.mask and t<8:
		label("多用不同牌型。重複單張或一對，法術威力會下降。",270,94,740,17,GOLD)
func transition_panel():
	if g.transition:
		var step=int(g.transition.chapter)
		var age=g.transition.elapsed
		var shade_alpha=.18+.69*(1.-smoothstep(0.,.65,absf(age-2.55))) if app.reduce else .17
		draw_rect(Rect2(-app.margin,0,1280+app.margin*2,720),Color(.035,.024,.1,shade_alpha))
		if not app.reduce:invasion(step,age)
		var gain=smoothstep(2.55,2.96,age)*(1.-smoothstep(4.34,4.8,age))
		if gain>0:
			var y=0. if app.reduce else 14.*(1.-gain)
			draw_rect(Rect2(340,256+y,600,148),Color(.03,.02,.09,.52*gain))
			line(Vector2(640-215*gain,266+y),Vector2(640+215*gain,266+y),Color(GOLD,gain))
			label("第 %d 章"%(step+1),350,307+y,580,22,Color(AQUA,gain))
			label(app.db.chapters[step],226,375+y,828,43,Color(GOLD,gain))
		buttons.clear()
		button(Rect2(1023,616,186,57),"略過  SPACE","skip",null,1)


const WEATHER=[
	["天火雨","火同花  ·  3 MP","5 秒，5 次。火雨逐秒增強，出手清彈。",1],
	["暴風雪","水同花  ·  3 MP","5 秒，5 次。地面怪減速 50%，無需增幅。",2],
	["裂地震波","土同花  ·  3 MP","2.5 秒，14／22／30。延後射擊和攻城。",4],
	["逆風嘯","風同花  ·  3 MP","4 秒，4 次。每秒清彈，命中向北推 20，最多 80。",8],
	["沙塵暴","沙塵暴增幅  ·  土風蛇","兩土三風或三土兩風。8 秒致盲，地面怪減速 20%。",12],
	["焚天星雨","火同花順  ·  5 MP","10 秒，10 次。火雨逐漸增強，每次雙倍傷害。",1],
	["凜冬天幕","水同花順  ·  5 MP","10 秒，10 次雙倍傷害。地面怪減速 50%，無需增幅。",2],
	["地脈崩裂","土同花順  ·  5 MP","5 秒，28／36／44／52／60。延後射擊和攻城。",4],
	["白虎風暴","風同花順  ·  5 MP","8 秒，8 次雙倍傷害。每秒清彈，向北推 20，最多 160。",8]]
const TECH=[
	["主角","幻影分身","分身在側後方出現，複製施放時的能力、裝備及增幅。獨立 HP，造成 90% 傷害，承傷 110%，同步跟牌。",0],
	["女主角","超頻操偶","沿牆巡守 18 個身位，射程 450。火找密集敵群、水追快敵、土打重甲、風優先對空。五張牌使對應傀儡超頻 3 秒，射程 550、攻速加 50%。",1],
	["宿敵","元素地雷","短按投到牆前，蓄力最遠 400。碰雷往北彈 112，直到空位或邊界。投一格 1 枚，紫增幅 3 枚，配倍化 6 枚。",2],
	["跟班","元素戰塔","短按在牆前架塔，長按查射程。向敵人出牌指揮照射，最多 11 跳。空地出牌封鎖路線。Lv.2 起每塔獨立減傷 60–80%。",3],
	["緊急護城","城牆前 150 內有 5 敵","全隊攻速加 40%，普攻對周圍 72 內其他目標追加 25%。持續 5 秒，冷卻 15 秒。",1],
	["傀儡合擊","基礎傀儡限定","相距 200 內有同伴可命中同一敵人，30% 合擊。先打 150%，半徑 300 再爆 100%，冷卻 2 秒。進階傀儡獨立行動。",1],
	["虛空反饋","蓄滿元素雷攔兩發普通彈","命中每次回盾 4 點，每秒最多 14 點，上限為 HP 的 35%。14 秒未命中才衰減。HP 低於 25% 虛化 3 秒並補至 6 格。",2],
	["連鎖爆破","相距 180 內的蓄滿地雷","最多四爆，順序為 150%、135%、120%、105%。每秒增加基礎半徑的 10%，5 秒長滿。",2]]
func reference_page():
	var data=WEATHER if app.chapter==3 else TECH
	var per=5 if app.chapter==3 else 4
	app.page=clampi(app.page,0,ceili(data.size()/float(per))-1)
	var count=mini(per,data.size()-app.page*per)
	for j in count:
		var row=data[per*app.page+j]
		var y=222+(73 if count==5 else 91)*j
		box(Rect2(114,y,1052,69 if count==5 else 87),Color("181b2b"),Color("554653"))
		if count==5:y-=9
		var p=Vector2(164,y+43)
		if app.chapter==3:tile("volume-"+str(row[3]),6,5,14,p,65 if count==5 else 80)
		else:tile("hero-skills",2,2,row[3],p,69)
		label(row[0],215,y+34,292,20,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
		label(row[1],215,y+63,310,16,AQUA,HORIZONTAL_ALIGNMENT_LEFT)
		if app.chapter==3:label(row[2],522,y+48,618,17,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
		else:copy(row[2],Rect2(522,y+7,620,77),16,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
	pages(data.size(),per)

func hover_tip(action,y,caption):
	var d=""
	match action:
		"skill":
			d=TECH[int(g.role)][2]
			if g.role==3:d="射程 %d　每 %.2f 秒照射。"%[g.towerReach,app.driver.rules.v_towerInterval(app.driver.rules.v_game.siege)]+d
		"extra":d=g.extraDetail if g.extra else "在天賦與技能解鎖並裝備。"
		"field":d="最多兩座。兩個不同元素注入交界處會觸發融合。"
		"assist":d="優先打出所選牌型，未選時自動找牌對敵施法。"
		"cancel":d="取消手牌、蓄力或瞄準，恢復正常時間。"
		"find":d="選出可用牌型，再按可切換。按空白鍵瞄準，再按施法。"
	var r=Rect2(787+app.margin,minf(362,y+2),388,148)
	box(r,Color(shade,.30),bronze,7,2)
	label(caption,r.position.x+18,r.position.y+32,350,19,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	copy(d,Rect2(r.position+Vector2(18,42),Vector2(353,98)),15,IVORY,HORIZONTAL_ALIGNMENT_LEFT)

func menu_motion(art):
	var clock=app.total_time
	var factor=art.size/Vector2(1881,836)
	var base=art.position
	for entry in [[937,190,183,-.24,.49,.28,AQUA],[985,390,62,1.04,.66,-1.1,GOLD],[657,478,75,-1.19,.50,.88,GOLD]]:
		var at=base+Vector2(entry[0],entry[1])*factor
		glint(at,105,Color(entry[6],.22+.09*sin(3*clock)))
		draw_set_transform(at,entry[3],factor*Vector2(1,entry[4]))
		for j in 12:
			var a=clock*entry[5]+TAU*j/12.
			draw_arc(Vector2.ZERO,entry[2],a+.05,a+.44,12,Color(entry[6],.63),2,true)
			draw_circle(Vector2.from_angle(a)*entry[2],4,IVORY)
		draw_set_transform(Vector2.ZERO)
	for j in 4:
		var u=fposmod(clock*.68+.27*j,1.)
		var pt=Vector2(1512+20*j,68-5*j).lerp([Vector2(1489,230),Vector2(1543,267),Vector2(1582,255),Vector2(1662,284)][j],u)
		glint(base+pt*factor,21,GOLD)
	for lid in [[1383,341,30,-.44,0,4.76],[1335,369,19,-.59,0,4.76],[1665,118,22,-.47,1.7,5.2],[1641,135,11,-.61,1.7,5.2],[1178,157,19,-.36,3.3,4.47],[780,448,14,-.56,2.8,6.1]]:
		var u=fposmod(clock+lid[4],lid[5])
		if u>.18:continue
		var depth=sin(PI*u/.18)
		draw_set_transform(base+Vector2(lid[0],lid[1])*factor,lid[3],factor*lid[2])
		draw_rect(Rect2(-.48,-.21,.96,.47*depth),Color("db966e"))
		line(Vector2(-.48,.4*depth-.2),Vector2(.48,.4*depth-.2),Color("491b20"),.08)
		draw_set_transform(Vector2.ZERO)

var ritual_body=preload("res://enemy_motion.gd").new()
func invasion(step,age):
	var alpha=smoothstep(0.,.62,age)*(1.-smoothstep(2.61,3.42,age))
	if alpha<=0:return
	var charge=smoothstep(.66,2.49,age)*(1.-smoothstep(2.49,2.66,age))
	var snap=maxf(0.,age-2.55)
	var impulse=sin(minf(1.,snap/.44)*PI)
	var p=Vector2(640,208.-53.*charge+30.*impulse+22.*(1.-alpha))
	var c=pigment([0,2,1,8,4,10][step])
	var id=[0,8,12,13,25,37][step]
	var slot=app.driver.rules.v_wingIds.find(id)
	var w=35.+7.*alpha
	var at=p+Vector2.UP*44.
	glint(at,190.+100.*charge,Color(c,.59*alpha))
	for i in 3:
		var r=92.+i*25.-24.*charge+impulse*98.
		var a=age*(1.+i*.4)*(1. if i%2 else -1.)
		for j in 6:
			draw_arc(at,r,a+j*PI/3.,a+(j+.86)*PI/3.,19,Color(c,.56*alpha),2.,true)
	var rig=[640,p.y,id,w,1.,age*2.,false,true,"",0,false,snap if age>=2.55 else 5.,PI/2,0,0,.07,0,null,charge,[],PI/2]
	var tint=Color(1.+impulse*.55,1.+impulse*.36,1.+impulse*.6,alpha)
	if slot>=0:app.flight.draw(self,slot,rig,p+Vector2.DOWN*35.,tint,age)
	else:ritual_body.draw(self,rig,p,tint,age)
	for side in [-1.,1.]:
		var palm=at+Vector2(side*(56.+26.*charge-38.*impulse),14.-52.*charge+49.*impulse)
		glint(palm,54.+37.*charge,Color(c,.8*alpha))
		tile("volume-"+str([0,2,1,8,4,10][step]),6,5,int(age*30)%30,palm,49.+33.*charge,0,Color(1.,1.,1.,alpha))
		for i in 10:
			var a=age*2.+i*2.4
			var star=palm+Vector2(cos(a)*side,sin(a))*(22.+fposmod(i*51.-age*70.,134.)*(1.-charge))
			glint(star,7.+i,Color(c,alpha*.8))
	if snap>0:
		var u=1.-pow(1.-minf(snap/.75,1.),3.)
		draw_arc(at,30.+u*295.,0,TAU,90,Color(c,alpha*(1.-u)),6.,true)

func gear_icon(a,pos,w):
	draw_equipment(a[2],a[4],a[5],pos,w)

func sigil(index,pos,w):
	if index>=66 and index<=70:
		var col=Color(["ff5521","80ecff","f8d575","e55afb","ad86ff"][index-66])
		rose_window(pos,w*.48,Color(col,.78),rhythm()*.22)
		if index in [66,67]:
			var key="volume-1" if index==66 else "volume-10"
			tile(key,6,5,13 if app.reduce else 9+int(rhythm()*12)%10,pos,w*.97)
		elif index==70:
			tile("hero-skills",2,2,0,pos+Vector2(-w*.13,-w*.04),w*.68)
			tile("hero-skills",2,2,0,pos+Vector2(w*.14,w*.06),w*.62,w*.62,Color("bd8cffb9"))
		elif index==68:
			tile("menu-relics",4,4,2,pos,w*.71)
			draw_arc(pos,w*.37,.15,5.19,25,SNOW,2,true)
			lancet(pos+Vector2(.11,-.36)*w,Vector2(.21,.05)*w,w*.063,col)
		else:
			for j in 3:
				tile("menu-relics",4,4,8,pos+Vector2((j-1)*w*.156,abs(j-1)*w*.1),w*.52,w*.55,SNOW,(j-1)*.32)
			nova(pos+Vector2(0,-w*.2),w*.18,SNOW)
		for i in index-63:
			var angle=TAU*i/(index-63.)+.31
			lancet(pos+Vector2.from_angle(angle)*w*.29,Vector2.from_angle(angle+.47)*w*.25,w*.045,col)
	elif index>=46:tile("sigils",5,4,index-46,pos,w)
	elif index in [44,45]:tile("siege-legends",2,1,index-44,pos,w)
	elif index>=32:tile("treasury",6,4,index-32,pos,w)
	elif index>=20:tile("device-sigils",4,4,index-20,pos,w)
	else:tile("augment-sigils",4,5,index,pos,w)


func report():
	var damage=app.driver.rules.v_game.damageTotals.items.duplicate()
	damage.sort_custom(func(a,b):return a[1]>b[1])
	var total=0.
	for row in damage:total+=row[1]
	var equipment=[]
	for item in g.gear:
		if item:equipment.append(item[0])
	overlay("戰況與傷害","裝備   ·   "+("、".join(equipment) if equipment else "未裝備"))
	back()
	label("總傷害  %d"%roundi(total),128,193,612,23,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	label("本局增幅  %d"%g.augments.size(),775,193,358,23,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	var counts={}
	for a in g.augments:counts[a[0]]=counts.get(a[0],0)+1
	var names=counts.keys()
	var n=app.page*8
	for i in 8:
		var y=226+46*i
		if n+i<damage.size():
			var a=damage[n+i]
			var frac=a[1]/maxf(1.,total)
			bar(Vector2(425,y+9),590,5,frac,GOLD)
			label(a[0],130,y,352,17,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
			label("%d   ·   %d%%"%[roundi(a[1]),roundi(100*frac)],482,y,240,17,AQUA,HORIZONTAL_ALIGNMENT_RIGHT)
		if n+i<names.size():
			var key=names[n+i]
			label(key+(" × %d"%counts[key] if counts[key]>1 else ""),775,y,375,17,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
	pages(maxi(damage.size(),names.size()),8)

func import_page():
	var p=app.proposed.profile
	overlay("帶入網頁版金庫","只會寫入這部電腦的全新玩家金庫。網頁版繼續獨立存檔。")
	tile("loot-relics",4,4,14,Vector2(640,256),128)
	label("金幣  %d   ·   已購項目  %d"%( [p.gold,p.owned.size()] ),141,364,998,27,GOLD)
	label("四角最佳波數   %d  /  %d  /  %d  /  %d"%p.best,145,416,990,20,AQUA)
	label("只帶入長期進度，未完的一局仍可在網頁版繼續。請先核對金額。",140,469,1000,18,IVORY)
	button(Rect2(339,532,287,66),"取消","settings",null,12)
	button(Rect2(653,532,287,66),"確認匯入","accept_vault",null,14,true)

func combo_type(text,x,y,height,width,gold,opacity=1.):
	var letters=app.texture("combo-letters")
	var crop={".":[21,24],"I":[3,36],"H":[0,63],"T":[0,61]}
	var count=0
	for c in text:count+=crop.get(c,[0,59])[1]
	var k=minf(height/84.,width/float(count))
	var left=x-count*k*.5
	for c in text:
		var glyph=crop.get(c,[0,59])
		var uv=Rect2("0123456789×.HIT".find(c)*144+glyph[0]*2,168 if gold else 0,glyph[1]*2,168)
		draw_texture_rect_region(letters,Rect2(left,y-42*k,glyph[1]*k,84*k),uv,Color(1,1,1,opacity))
		left+=glyph[1]*k

func tree_anchor(item):
	if not item.has("column"):return Vector2(158,397)
	return Vector2(284+int(item.depth)*115,257+int(item.column)*93)

func tree_branches(ids):
	var locations={}
	for idx in ids:
		var s=app.db.studies[idx]
		locations[s.id]=tree_anchor(s)
	for idx in ids:
		var s=app.db.studies[idx]
		if not s.has("requires") or not locations.has(s.requires):continue
		var a=locations[s.requires]
		var b=tree_anchor(s)
		var c=GOLD if s.requires in g.profile.owned else Color("545369")
		var mid=(a.x+b.x)*.5
		var points=PackedVector2Array([a,Vector2(mid,a.y),Vector2(mid,b.y),b])
		draw_polyline(points,Color("0c0b18"),6,true)
		draw_polyline(points,c,2,true)
		var q=Vector2(mid,b.y)
		draw_circle(q,4.5,c)
		if s.requires in g.profile.owned:glint(q,13.,Color(GOLD,.74))

func tree_node(idx,item):
	var p=tree_anchor(item)
	var r=Rect2(p-Vector2(47,39),Vector2(94,78))
	var hot=hit_area(r,"inspect",idx)
	var got=owned(item)
	var open=not item.has("requires") or item.requires in g.profile.owned
	var c=GOLD if hot or app.examine==idx else AQUA if got else bronze if open else Color("484759")
	if app.examine==idx:glint(p,65,Color(GOLD,.3))
	box(r,Color("203742") if got else INK,c,7,2 if hot or app.examine==idx else 1)
	if item.has("column"):
		tile("specialty-"+str(int(item.hero)),5,4,int(item.column)*5+int(item.depth),p+Vector2.UP*18,37,0,Color.WHITE if open else Color("8e859e"))
	else:tile("talent-relics",4,4,int(item.hero),p+Vector2.UP*18,36)
	var size=mini(15,floori(88./item.name.length()))
	label(item.name,p.x-46,p.y+16,92,size,IVORY if open else DIM)
	if not got:tile("loot-relics",4,4,14,p+Vector2(-17,28),16)
	label("已解鎖" if got else str(int(item.cost)),p.x-46+(0 if got else 9),p.y+33,92,13,AQUA if got else GOLD)

func spell_map(i,p):
	box(Rect2(p-Vector2(105,32),Vector2(210,64)),Color("0b101d"),bronze,5)
	var c=AQUA
	if i in [4,7]:
		draw_rect(Rect2(p-Vector2(97,25),Vector2(194,50)),Color(c,.14))
		for j in (4 if i==7 else 1):
			ring(p+Vector2((j-1.5)*47 if i==7 else 0,0),16.,c)
		return
	var a=p-Vector2(86,0)
	if i==6:
		for j in 4:line(a+Vector2(80+j*26,-25+j*5),a+Vector2(80+j*26,25-j*5),GOLD,9)
	elif i==5:
		draw_colored_polygon(PackedVector2Array([a,p+Vector2(77,-26),p+Vector2(85,0),p+Vector2(77,26)]),Color(c,.44))
	else:
		for spread in ([-1,0,1] if i==2 else [0]):
			var path=PackedVector2Array()
			for j in 59:
				var u=j/58.
				path.append(a+Vector2(172.*u,sin(u*TAU)*19 if i==3 else spread*u*22))
			draw_polyline(path,Color(c,.26),19 if i==1 else 9,true)
			draw_polyline(path,c,2.,true)
	draw_circle(a,5,GOLD)

func reaction(mat,fallback):
	var lines=[]
	for key in ["pull","push","root","blind","slow","scorch","delay"]:
		if mat.get(key):
			var title={"pull":"牽引","push":"擊退","root":"定身","blind":"致盲","slow":"減速 45%","scorch":"灼燒","delay":"延遲射擊"}[key]
			lines.append(title+" "+str(mat[key])+(" 單位" if key in ["pull","push"] else " 秒"))
	return " · ".join(lines) if lines else fallback

func recipe(mask,y):
	var suits=[]
	for i in 4:
		if mask&(1<<i):suits.append(i)
	for j in 2:
		var seq=[2,2,2,2,3] if mask==12 and j else suits
		var n=5 if j else suits.size()
		var x=1059 if j else 936
		label("蛇" if j else ["","","一對","三條","四條"][n],x,y+19,94,13,GOLD)
		for k in n:
			var suit=seq[k%seq.size()]
			var rank=k if j else 4
			var r=Rect2(x+47-9*n+k*18,y+26,26,42)
			draw_texture_rect_region(app.paper(rank*4+suit),r,Rect2(rank*184,suit*236,184,236))
			label(str(rank+3),r.position.x,r.position.y+15,15,14,INK)
			image(EMBLEM[suit],Rect2(r.position+Vector2(2,18),Vector2(13,13)))

func milestone(age):
	var at=Vector2(131-app.margin,133)
	var u=age/.58
	var k=1.-smoothstep(.5,1.,u)
	if app.reduce:
		line(at+Vector2(-54,33),at+Vector2(54,33),Color(GOLD,k),3.)
		return
	glint(at,85,Color(GOLD,k*.39))
	if u<.13:return
	var p=at+Vector2(0,60)
	var kick=sin(minf(1.,(u-.13)*3.7)*PI)
	for j in 17:
		var a=TAU*j/17.+.11
		var d=Vector2.from_angle(a)*Vector2(1.,.61)
		var r=42.+44.*u
		draw_arc(at,r*.78,a,a+.2,6,Color(GOLD,k*.63),1.8,true)
		line(at+d*r,at+d*(r+5.+j%5),Color(GOLD,k*.85),2.)
	combo_type("×"+str(top_mark),p.x,p.y,31+kick*18,113,true,k)

func card_shards(p,id,u):
	var suit=id%4
	var c=pigment(1<<suit)
	var alpha=sin(u*PI)
	for j in (4 if app.frugal else 8):
		var k=fposmod(j*1.619+id*.29,1.)
		var base=p+Vector2(44.*k-22.,16.-j*4)
		match suit:
			0:glint(base+Vector2(sin(k*15.+u*6.)*6.,-u*42.),8+9*k,Color(c,alpha))
			1:draw_circle(base+Vector2(0,u*u*(12+31*k)),2.+k*2.,Color(c,alpha))
			2:
				var pt=base+Vector2(58.*(k-.5),j*7.-32.)*u
				draw_colored_polygon(PackedVector2Array([pt,pt+Vector2(-6,3),pt+Vector2(3,9)]),Color(c,alpha))
			3:
				var pt=base+Vector2(26.*u,-12.*u)
				draw_arc(pt,6.+12.*k,u*4.,u*4.+2.2,9,Color(c,alpha),1.5,true)

func joker_guide():
	for i in 3:
		var x=126+347*i
		var c=[Color("ff8c78"),AQUA,GOLD][i]
		box(Rect2(x,234,333,330),Color("161424"),c,9)
		glint(Vector2(x+166,325),84,Color(c,.27))
		for j in ([0,1] if i==2 else [i]):
			var dx=(j-.5)*91. if i==2 else 0.
			draw_texture_rect_region(app.texture("masks"),Rect2(x+122+dx,251,88,138),Rect2(512*j+1,1,510,1022))
		label(["紅王 · 百搭","黑王 · 1 MP","雙王夜宴 · 2 MP"][i],x+5,425,323,22,c)
		copy(["搭配一至四張普通牌，自動補成合法牌型，按完成牌型扣費。紅王不能單打。","吞掉全場敵彈，反擊最前 1＋吞彈數名敵人，傷害 18＋每發 10，最多計 6 發。","兩王同出，清彈後對全場造成 86＋每發 10 傷害，最多計 6 發。可用幻面詭術強化。"][i],Rect2(x+21,443,291,112),16,IVORY)

const Atelier=preload("res://atelier.gd")
const RELICS=[Rect2(136,36,286,410),Rect2(606,24,319,436),Rect2(1050,20,450,452),Rect2(8,521,491,433),Rect2(556,510,415,456),Rect2(1077,512,411,453)]
var fan_u=0.
var last_fan_time=0.
var shuffle_at=-2.
var old_spent=0

func relic(idx,pos,w,tilt=0.,alpha=1.):
	var art=app.texture("codex-tools")
	var region=RELICS[idx]
	var d=Vector2(w,w*region.size.y/region.size.x)
	draw_set_transform(pos,tilt)
	if art:draw_texture_rect_region(art,Rect2(-d*.5,d),region,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func fan_obscures(pos,scale):
	var bounds=Rect2(pos-Vector2(40,52)*scale,Vector2(80,104)*scale)
	for list in [g.bullets,g.mortars,g.enemies,g.drops,g.units,g.towers,g.clones,[g.player]]:
		for a in list:
			if bounds.grow(16).has_point(Vector2(a[0],a[1])):return true
	for a in g.mortars:
		var u=clampf(1.-a[3]/1.08,0.,1.)
		if bounds.grow(16).has_point(Vector2(a[4]+13,a[5]-24).lerp(Vector2(a[0],a[1]),u)+Vector2.UP*110.*sin(PI*u)):return true
	return false

func stack_icon():
	var tip=Vector2(1148+app.margin,632 if app.central else 547)
	var hot=hit_area(Rect2(tip-Vector2(110,51),Vector2(165,122 if app.central else 105)),"ledger")
	if old_spent>g.spentCards:shuffle_at=app.total_time
	old_spent=g.spentCards
	var u=clampf((app.total_time-shuffle_at)/.5,0.,1.)
	var pulse=0. if app.reduce else .15*sin(app.total_time*2.8)+.32*sin(u*PI)
	glint(tip,86,Color("ffb754",(.87 if hot else .52)+pulse))
	var size=67 if app.central else 47
	for i in range(4,-1,-1):
		var theta=-.115+i*.03
		if u<1 and not app.reduce:theta+=sin(PI*u)*i*.31
		relic(0,tip+Vector2(i*2.7,i*1.2),size,theta)
	if not app.reduce:glint(tip,17,Color("94e7ff",.45+pulse))
	var x=tip.x-107
	box(Rect2(x,tip.y-25,69,55),shade,GOLD if hot else bronze,6,1)
	label("牌庫 %d"%g.drawLeft,x,tip.y-5,69,14,GOLD)
	label("棄牌 %d"%g.spentCards,x,tip.y+18,69,13,DIM)
	label("TAB   檢視" if hot or not app.central else "SPACE   展開" if not g.spread else "TAB   檢視",tip.x-90,tip.y+68 if app.central else tip.y+49,174,15,IVORY)
	return tip

func hand():
	if not app.central:
		fan_u=0.
		classic_hand()
		stack_icon()
		return
	var source=stack_icon()
	var showing=g.spread and not g.aim and not g.placing and not g.wall
	var dt=minf(.05,app.total_time-last_fan_time)
	last_fan_time=app.total_time
	if app.reduce or g.mode!="playing":fan_u=1. if showing else 0.
	else:fan_u=move_toward(fan_u,1. if showing else 0.,dt*4.2)
	var age=t-g.release.time if g.release else 1.
	if g.release and age<.42 and not app.reduce:
		var n=g.release.hand.size()
		var u=clampf(age/.42,0,1)
		for i in n:
			var face=int(g.release.get("faces",g.release.hand)[i])
			var j=g.release.used.find(g.release.hand[i])
			var off=i-(n-1)*.5
			var pos=Vector2(907+app.margin+off*16,649+absf(off)*2)
			pos+=Vector2(off*u*2,-smoothstep(.0,1.,u)*(74 if j>=0 else 26))
			var alpha=1.-smoothstep(.08,.92,u)
			if over_object(pos):alpha*=.35
			card(face,pos,off*.034,alpha*(1. if j>=0 else .5),false,true,"",false,-1,false,.84)
			if j>=0:
				var mask=1<<(face%4)
				tile("volume-"+str(mask),6,5,int(u*29),pos,67,78,Color(1,1,1,sin(u*PI)*alpha))
				card_shards(pos,face,u)
	if g.aim:
		# Keep the aim centre clear while maintaining visual ownership of the cast.
		var chosen=g.hand.filter(func(v):return v[1])
		for i in chosen.size():
			var k=i-(chosen.size()-1)*.5
			var mini_pos=Vector2(905+app.margin+k*41,639+abs(k)*4)
			card(chosen[i][0],mini_pos,k*.07,.42 if over_object(mini_pos) else .95,false,true,"",false,-1,false,.82)
	if fan_u<=0:return
	var n=g.hand.size()
	var spacing=minf(92.,864./maxi(1,n-1))
	var scale=1.78 if n<=9 else 1.68 if n<=11 else 1.58
	var covered=[]
	for i in n:
		var v=g.hand[i]
		var k=i-(n-1)*.5
		var f=k/maxf(1.,(n-1)*.5)
		var target=Vector2(640+k*spacing,363+48*f*f-(42 if v[1] else 0))
		var u=smoothstep(i*.009,.89+i*.009,fan_u)
		var zoom=lerpf(.72,scale,u)
		var pos=source.lerp(target,u)+Vector2.UP*76.*sin(u*PI)
		var rect=Rect2(pos-Vector2(36,46)*zoom,Vector2(72,92)*zoom)
		var hot=showing and hit_area(rect,"select",i)
		var focus=showing and ((app.pad and app.cursor==i) or (not app.pad and hot and (app.pointing.x<pos.x+spacing-36*zoom or i==n-1)))
		if focus:pos.y-=10
		var opacity=.35 if fan_obscures(pos,zoom) else 1.
		if u>0:
			card(v[0],pos,lerpf(-.11,f*.18,u),opacity*u,v[1],v[1] or v[2],v[3],v[4],i,focus,zoom)
			if v[1]:glint(pos+Vector2(-22,-44*zoom),22,Color("ffdd80",.65))
		covered.append(rect)
	# Enemy shot centres and warning rims stay in front of the fan.
	for a in g.bullets:
		var point=Vector2(a[0],a[1])
		for rect in covered:
			if rect.has_point(point):
				glint(point,13,Color("ff863880"))
				draw_circle(point,maxf(2.,a[2]*.68),Color("fff5ba"))
				break
	for a in g.mortars:ring(Vector2(a[0],a[1]),a[2],Color("ffa547"),1.7)

func award_title(run):
	return "小王戰利品   ·   三選一" if run.freePack==3 else "大王戰利品   ·   五選一"

func card_offer(run):
	var prize=run.get("freePack")
	var faces=run.newCards
	overlay(award_title(run) if prize else "星軌牌包   ·   三選一","選一張加入本局牌庫   ·   "+("免費獎勵，無需封印" if prize else "已付金幣，未選前可中斷續玩"))
	if not is_same(last_pack,faces):
		last_pack=faces
		opened_at=app.total_time
	var w=1030./faces.size()
	for i in faces.size():
		var face=faces[i]
		var center=Vector2(640+(i-(faces.size()-1)*.5)*w,349)
		var rect=Rect2(center-Vector2(95,149),Vector2(190,298))
		var u=1. if app.reduce else smoothstep(.03*i,.26+.03*i,app.total_time-opened_at)
		var active=hit_area(rect,"atelier" if u>.55 else "",["take",i])
		var col=pigment(1<<(face%4))
		box(rect,Color("302442" if active else "111521"),GOLD if active else Color(col,.6),12,2)
		glint(center,110,Color(col,.45 if active else .18))
		if u<=.5:relic(0,center,115,u*.2)
		else:card(face,center+Vector2.UP*(16 if active else 8),0.,1.,false,true,"",false,-1,false,1.89*u)
		label(Atelier.title(face),center.x-90,476,180,21,GOLD if active else IVORY)
	crest(640,537,330)
	label("只增加牌庫張數，手牌上限維持 %d 張"%run.handLimit,170,575,940,18,DIM)
	pack_exit(run,app.reduce or app.total_time-opened_at>=.26+(faces.size()-1)*.03)

func atelier_shop(run):
	overlay("命運牌坊","局內金幣   %d     ·     牌庫共 %d 張     ·     每批各限購一次"%[g.gold,Atelier.amount(run)])
	button(Rect2(105,66,194,49),"裂隙商會","market",0,1)
	button(Rect2(985,66,183,49),"離開商店","pause",null,12)
	for i in 5:
		var x=105+i*215
		var idx=i-1
		var cost=Atelier.PACK_COST if i==0 else Atelier.price(run,idx)
		var sold=not run.market.booster if i==0 else idx in run.market.spent
		var allow=not sold and (i==0 or Atelier.available(run,idx))
		var can=allow and run.gold>=cost
		var rect=Rect2(x,178,207,369)
		var hot=hit_area(rect,("atelier" if i==0 else "forge") if can else "",["buy"] if i==0 else idx)
		var mid=rect.get_center()
		var col=[AQUA,Color("ff8380"),Color("d896ff"),Color("81f4d4"),GOLD][i]
		box(rect,Color("302740" if hot else "141725"),IVORY if hot else Color(col,.72 if allow else .2),10,2)
		box(rect.grow(-6),Color.TRANSPARENT,Color(col,.26),8,1)
		label("隨機補充包" if i==0 else "單次術具",x,222,207,15,col)
		glint(mid+Vector2.UP*53,94,Color(col,.32 if hot else .14))
		relic(i+1,Vector2(mid.x,303),97 if i==0 else 137,0,1. if not sold else .35)
		label("星軌牌包" if i==0 else Atelier.TOOLS[idx],x,426,207,23,IVORY)
		label("三選一加入牌庫" if i==0 else Atelier.VERBS[idx],x,456,207,16,DIM)
		box(Rect2(x+20,480,167,45),Color("72422d" if can else "191923"),bronze,6)
		label("已售罄" if sold else "未有合適牌" if not allow else ("開封" if i==0 else "選牌")+"   %d 金"%cost,x,510,207,18,GOLD if can else DIM)
	label(run.market.notice if run.market.notice else "術具選定目標後先確認，取消不扣款。兩張王牌不適用。",110,601,1060,17,AQUA)
	label("每三波換貨   ·   只消耗本局金幣   ·   牌庫至少保留 30 張",110,639,1060,15,DIM)

func catalogue(edit):
	var run=app.driver.rules.v_game
	var op=app.forging
	var piles=[run.deck,run.hand,run.discard]
	var bins={}
	var totals=[0,0,0,0]
	for j in 3:
		for c in piles[j]:
			var key=Atelier.face(c)
			if j==0 and key<52:totals[c.element]+=1
			if not bins.has(key):bins[key]=[[],[],[]]
			bins[key][j].append(c)
	var caption=Atelier.TOOLS[op] if edit else "星軌牌庫"
	overlay(caption,"")
	button(Rect2(100,68,155,46),"返回" if edit else "繼續","forge" if edit else "ledger",-1,12)
	label("本局  %d 張"%Atelier.amount(run),950,100,203,19,GOLD)
	var groups=["全部","待抽","手牌","已棄"]
	var sizes=[Atelier.amount(run),g.drawLeft,g.hand.size(),g.spentCards]
	for j in 4:
		button(Rect2(151+246*j,127,235,40),groups[j]+"  %d"%sizes[j],"zone",j,[1,10,2,12][j],app.album_tab==j)
	var weight=g.drawLeft*13
	var bias=run.get("bias")
	if bias!=null:weight+=8*totals[bias]
	for suit in 4:
		var color=pigment(1<<suit)
		var y=223+suit*91
		var pct=100.*totals[suit]*(21 if bias==suit else 13)/maxi(weight,1)
		box(Rect2(95,y-43,1089,86),Color(color,.055),Color(color,.22),6)
		image(EMBLEM[suit],Rect2(109,y-32,28,28))
		label(Atelier.SIGNS[suit]+"  %d"%totals[suit],135,y-9,56,17,IVORY)
		label("%.1f%%"%pct,99,y+23,93,16,color)
	for k in 54:
		var id=int(k/13)+4*(k%13) if k<52 else k
		var pos=Vector2(230+(k%13)*67,int(k/13)*91+223) if k<52 else Vector2(1124,260+176*(k-52))
		var stack=bins.get(id,[[],[],[]])
		var list=stack[0]+stack[1]+stack[2] if app.album_tab==0 else stack[app.album_tab-1]
		var first=list.front() if list else null
		var zoom=.78 if k<52 else 1.18
		var rect=Rect2(pos-Vector2(37,48)*zoom,Vector2(74,96)*zoom)
		var active=edit and first and Atelier.valid_target(run,op,first)
		var hot=hit_area(rect,"target" if active else "",first.id if first else null)
		var held=stack[1] and app.album_tab in [0,2]
		var marked=first and app.chosen_id==first.id
		var dim=not first or (edit and not active)
		var used=first and not held and first in run.discard
		if first and (not edit or active) and (held or hot or marked):
			box(rect.grow(3),Color("312938"),IVORY if hot else GOLD if marked else AQUA,5,2)
		if first:
			card(id,pos,0.,.18 if dim else .39 if used else 1.,false,true,"",false,-1,false,zoom)
			if list.size()>1:
				box(Rect2(pos.x+4,pos.y+9,27,24),INK,GOLD,5)
				label("×%d"%list.size(),pos.x+4,pos.y+26,27,14,GOLD)
		else:
			box(rect,Color("0c101c88"),Color("55495c"),4)
			label(Atelier.title(id),pos.x-42,pos.y+5,84,14,Color("797783"))
		if k>=52:
			label("待抽" if stack[0] else "手牌" if stack[1] else "已棄",pos.x-51,pos.y+78,102,16,GOLD)
	if edit:
		var loc=Atelier.locate(run,app.chosen_id)
		var target=loc[1] if loc else null
		var note=Atelier.VERBS[op]+"   ·   請揀選目標"
		if target:
			var key=Atelier.face(target)
			var origin="待抽" if target in run.deck else "手牌" if target in run.hand else "已棄"
			note=origin+" "+Atelier.title(key)
			if op==0:note+="    移除後剩 %d 張"%(Atelier.amount(run)-1)
			elif op==1:note+="    複製一張放入待抽區"
			elif op==3:note+="    →    "+Atelier.title(key+4)
			else:
				for suit in 4:
					button(Rect2(342+124*suit,576,113,50),Atelier.SIGNS[suit],"suit" if suit!=target.element else "",suit,16+suit,app.desired_suit==suit)
		label(note,116,608,220 if target and op==2 else 699,17,IVORY)
		var confirm=target and (op!=2 or app.desired_suit>=0)
		button(Rect2(860,576,300,50),"確認使用   %d 金"%Atelier.price(run,op),"atelier" if confirm else "",["edit",op,app.chosen_id,app.desired_suit],1,true)
		label("同款優先處理待抽牌。可切換分頁指定手牌或棄牌。",121,651,1038,15,DIM)
	else:
		label("青框為手牌   ·   暗色為棄牌   ·   角標顯示同款張數   ·   牌庫不顯示抽牌順序",112,599,1056,17,IVORY)
		label("百分比為待抽區元素權重，含導流。王牌另計，強牌限制或重洗會影響結果。" if g.drawLeft else "下次補牌將重洗棄牌。",107,639,1066,16,DIM)
		hit_area(Rect2(1038+app.margin,575 if app.central else 495,179,137),"ledger")

func menu_cards(x):
	var entries=[["開始守城","roster",0],["天賦與技能","academy",11],["法術圖鑑","library",2],["敵人圖鑑","bestiary",3],["設定","settings",4]]
	if g.slot:
		entries[0]=["繼續守城","resume",0]
		entries.insert(1,["另開新局","replace",1])
	var n=entries.size()
	var step=100. if n==5 else 91.
	if deck_in<0:deck_in=app.total_time
	var age=app.total_time-deck_in
	var dt=clampf(app.total_time-last_paint,0.,.08)
	last_paint=app.total_time
	var focus=0
	var slots=[]
	var deck=Vector2(x+51,675)
	deck_anchor=deck
	for j in 4:
		draw_set_transform(deck-Vector2(j*1.4,j*3.),-.21)
		var edge=bevel_path(Rect2(-44,-20,89,126),6)
		draw_colored_polygon(edge,ABYSS)
		draw_polyline(edge,LILAC,1.2,true)
		rose_window(Vector2(0,28),35,Color("ab72ffd2"))
		draw_set_transform(Vector2.ZERO)
	for i in n:
		var k=i-(n-1)*.5
		var pos=Vector2(x+46+step*i,543+6*k*k)
		slots.append(pos)
		var area=Rect2(pos.x-step*.5-(24 if i==0 else 0),pos.y-96-(43 if lift.size()>i and lift[i]>.5 else 0),step+(24 if i==0 or i==n-1 else 0),230 if lift.size()>i and lift[i]>.5 else 188)
		if hit_area(area,entries[i][1]):focus=i
		if lift.size()<=i:lift.append(0.)
	slash(Rect2(x-14,392,342,42),Color("080416dc"),16,Color("32166947"))
	bold(["續寫上一局的戰況" if g.slot else "選擇法師，抵禦虛空","強化能力與解鎖法師","查閱牌型及元素配方","掌握敵人弱點","調整操作、畫面及聲音"][focus-(1 if g.slot and focus>0 else 0)] if not (g.slot and focus==1) else "重新挑戰第一波",x+15,421,19,SNOW,-.03)
	streak(Rect2(x+251,396,30,11),PULSE)
	deal_frames.clear()
	for i in n:
		var goal=1. if i==focus else 0.
		lift[i]=goal if app.reduce else lerpf(lift[i],goal,1.-exp(-dt*23.))
		var u=1. if app.reduce else smoothstep(i*.029,.265+i*.029,age)
		var heat=lift[i]
		var pos=deck.lerp(slots[i]+Vector2(signf(i-focus)*(17 if n==5 else 14),-heat*40),u)
		deal_frames.append([pos,lerpf(-.4,(i-(n-1)*.5)*.095*(1.-heat*.8),u),(.45+u*.55)*(1.+heat*.076)*(1. if n==5 else .92),heat,entries[i],i,rhythm()*.06])
	for i in n:
		if i!=focus:dispatch(deal_frames[i])
	glint(deal_frames[focus][0],161,Color("ac52ffb2"))
	dispatch(deal_frames[focus])
