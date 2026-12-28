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
var shade=Color("100c14f7")
var bronze=Color("947952")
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
	# A draft keeps the real HUD visible. Only its cards own input and focus.
	if g.get("mode")=="reward" and action not in ["choice","retry"]:return false
	var hot=(app.nav==buttons.size()) if app.pad else r.has_point(app.pointing)
	if action!="":buttons.append([r,action,arg])
	return hot and action!=""

func button(r,title,action,arg=null,icon=1,active=false):
	var hot=hit_area(r,action,arg)
	var primary=action=="deploy" or (active and action in ["pause","menu","home","resume","restart_ok"])
	if primary:plaque_face(r,hot)
	else:press_rect(r,hot,active,action!="")
	var size=minf(r.size.y-10,44 if title.is_empty() else 32)
	if primary:size=minf(size,r.size.x*.093)
	var textsize=20 if primary else 17 if r.size.y>42 else 15
	var offset=size+9 if icon>=0 and not title.is_empty() else 0.
	var limit=r.size.x*(.62 if primary else .94)-offset-8
	var chars=app.display_face
	while textsize>12 and chars.get_string_size(title,0,-1,textsize).x>limit:textsize-=1
	var tw=minf(chars.get_string_size(title,0,-1,textsize).x,maxf(0,limit))
	var start=r.get_center().x-(offset+tw)*.5
	if icon>=0:
		var sheet="menu-relics"
		if action in ["mute","pause"]:sheet="talent-relics"
		elif icon==14:sheet="loot-relics"
		elif icon>=16:
			sheet="talent-relics"
			icon-=16
		var location=r.get_center() if title.is_empty() else Vector2(start+size*.5,r.get_center().y)
		var dest=Rect2(location-Vector2.ONE*size*.5,Vector2.ONE*size)
		if action=="speed":
			emblem(action,dest)
			label(str(int(g.speed))+"×",dest.position.x,dest.position.y+.855*size,size,12,IVORY)
		elif action=="skip" or (action=="market" and arg==99):emblem("skip",dest)
		elif title=="返回":image("return-gate",dest)
		elif action=="market" and arg==1:weapon_stamp(1,location,size)
		elif action=="central_opt" or title.begins_with("命運牌坊") or action=="zone":relic(0,location,size*.6)
		elif action=="atelier" and app.forging>=0:relic(app.forging+2,location,size*.82)
		elif title in Atelier.SIGNS:image(EMBLEM[Atelier.SIGNS.find(title)],dest.grow(-4))
		else:tile(sheet,4,4,icon,location,size,size,Color.WHITE if action else DIM)
	if not title.is_empty():
		var ink=Color("a19b97") if not action else Color("342114") if primary and hot else IVORY if hot or active else VELLUM
		inscription(title,start+offset-3,r.get_center().y+textsize*.36,tw+6,textsize,ink)

func crest(x,y,w):
	flourish(Vector2(x,y),w)

func overlay(title,sub=""):
	screen_print()
	inscription(title,265,91,750,35,IVORY)
	flourish(Vector2(640,111),375)
	fitted_copy(sub,Rect2(116,128,1048,34),16,VELLUM)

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
	long_detail=""
	if not g.has("mode"):return
	if app.screen=="home" and not g.has("player"):
		var painting=app.texture("four-heroes-menu" if app.classic else "void-court")
		if app.classic and classic_film and classic_film.is_playing():
			var frame=classic_film.get_video_texture()
			if frame and frame.get_width()>1 and frame.get_height()>1:painting=frame
		var art=scenery(painting)
		if not app.reduce and not app.classic:menu_motion(art)
		title()
	elif app.screen=="" and g.has("player"):
		match g.mode:
			"paused":paused()
			"reward":
				if app.central_draft():
					battle(true)
					draft_triptych()
				else:watch_field()
			"equipment":watch_field()
			"shop":
				if app.spoils:watch_field()
				else:shop()
			"win","lose":result_page()
			_:battle()
	match app.screen:
		"ledger":watch_field()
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

func court_button(r,caption,route,icon):
	var hot=hit_area(r,route)
	press_rect(r,hot,false)
	tile("menu-relics",4,4,icon,Vector2(r.position.x+23,r.get_center().y),26)
	inscription(caption,r.position.x+37,r.get_center().y+5,r.size.x-46,15,IVORY if hot else VELLUM)

func title():
	var x=38.-app.margin*.74
	var cx=x+225
	var now=rhythm()
	draw_texture_rect(menu_shade,Rect2(-app.margin-1,0,x+app.margin+592,720),false)
	for i in 21:
		var h=fposmod(i*.653+now*(.009+i%9*.001),1.)
		var p=Vector2(x+fposmod(177*i,437)+8*sin(h*5),696-h*666)
		var a=sin(h*PI)
		glint(p,6+i%6,Color(BRASS,.47*a))
		draw_circle(p,.6+i%3*.27,Color(AMBER,.68*a))
	# Gilt title and celestial seal live on the curtain, never on the figures.
	rose_window(Vector2(cx,234),136,Color(BRASS,.165),now*.008)
	metal(KEEP,Vector2(cx,115),119)
	inscription("鋤  DEE",x,232,450,88,Color("5b381e"))
	inscription("鋤  DEE",x,229,450,88,Color("f7deb0"))
	inscription("魔 法 守 城",x,322,450,73,Color("593720"))
	inscription("魔 法 守 城",x,319,450,73,Color("f4d193"))
	inscription("C A S T L E      M A G I C",x,357,450,16,VELLUM)
	flourish(Vector2(cx,384),363)
	menu_cards(x)
	court_button(Rect2(x+159,24,135,37),"切換主圖","art",10)
	court_button(Rect2(x+301,24,135,37),"操作指南","guide",8)
	fade_ink(Rect2(x,24,147,37),Color("0e0912d7"))
	tile("loot-relics",4,4,14,Vector2(x+40,42),28)
	label(str(int(g.profile.gold)),x+57,48,84,16,AMBER)
	label("v"+str(ProjectSettings.get_setting("application/config/version")),x,700,450,12,DIM)

func roster_page():
	overlay("選擇守城法師","選擇角色後確認出戰")
	back()
	for i in 4:
		var selected=i==app.pick
		var r=Rect2(151+i*250,179,228,355)
		var hot=hit_area(r,"role",i)
		var unlocked=not i or g.trial or app.db.rolePurchases[i] in g.profile.owned
		if selected or hot:
			glint(r.get_center(),245,Color(BRASS,.54 if selected else .25))
			if not app.reduce:r.position.y-=7
		recess(r,hot or selected,GOLD if selected else BRASS)
		var tx=app.texture("hero-"+str(i))
		var inner=r.grow(-5.)
		var frame=Vector2(tx.get_width(),tx.get_width()*inner.size.y/inner.size.x)
		draw_texture_rect_region(tx,inner,Rect2(Vector2.ZERO,frame),Color.WHITE if unlocked else Color("706875"))
		wash_rect(Rect2(inner.position+Vector2(0,145),Vector2(inner.size.x,200)),Color("0d091000"),Color("08070c"),true)
		draw_rect(Rect2(inner.position.x,r.end.y-78,inner.size.x,73),Color("09070da8"))
		var mid=r.get_center()
		if selected:
			draw_rect(r.grow(-3),Color(GOLD,.91),false,1.)
			flourish(Vector2(mid.x,r.position.y),190,true)
			flourish(Vector2(mid.x,r.end.y),178)
		if not unlocked:
			var py=r.end.y-108
			fade_ink(Rect2(r.position.x,py-23,228,45),Color("08070cf8"))
			tile("miracles",3,2,5,Vector2(mid.x-40,py),33)
			tile("loot-relics",4,4,14,Vector2(mid.x-6,py),23)
			label("150",mid.x+9,py+6,45,16,GOLD)
		inscription(app.db.roster[i][0],r.position.x,r.end.y-48,228,24,IVORY if selected else GOLD)
		label(app.db.roster[i][1],r.position.x+4,r.end.y-21,220,15,VELLUM)
	fade_ink(Rect2(98,546,1084,45),Color("0c0812e6"))
	label(app.db.roster[app.pick][2],110,575,1060,17,SNOW)
	var locked=app.pick!=0 and not g.trial and not app.db.rolePurchases[app.pick] in g.profile.owned
	button(Rect2(454,604,372,63),"前往解鎖" if locked else "確認出戰","deploy",null,13,true)

const MIX_LEFT=863.
const MIX_RIGHT=1052.
func setting_line(x,y,caption,route,value,icon,arg=null):
	var r=Rect2(x,y-28,437,57)
	var hot=hit_area(r,route,arg) or (route=="volume" and app.fader==arg)
	if hot:fade_ink(r,Color("7050319a"))
	hairline(x,r.end.y,437,Color(BRASS,.89 if hot else .38))
	if route=="central_opt":relic(0,Vector2(x+28,y),21)
	else:tile("talent-relics" if route=="volume" else "menu-relics",4,4,icon,Vector2(x+28,y),30)
	inscription(caption,x+58,y+6,140,17,IVORY if hot else VELLUM,HORIZONTAL_ALIGNMENT_LEFT)
	if route=="volume":
		var percent=clampf(app.score.gains[arg],0.,1.)
		var at=Vector2(lerpf(MIX_LEFT,MIX_RIGHT,percent),y)
		line(Vector2(MIX_LEFT,y),Vector2(MIX_RIGHT,y),Color("675444"),2)
		if percent>0:line(Vector2(MIX_LEFT,y),at,GOLD,2)
		for j in 6:
			var k=Vector2(lerpf(MIX_LEFT,MIX_RIGHT,.2*j),y)
			line(k+Vector2.UP*4,k+Vector2.DOWN*4,BRASS)
		inlay(at,6 if hot else 5,IVORY)
		if hot:glint(at,15,Color(GOLD,.51))
		label("%d%%"%roundi(percent*100.),x+369,y+6,55,15,VELLUM,HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		label(value,x+205,y+6,196,16,IVORY if hot else GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
		inlay(Vector2(x+421,y),4. if hot else 2.,AMBER if hot else BRASS)

func settings():
	overlay("設定",app.message if app.message else "拖曳滑桿調整音量，或用方向鍵選擇後按 Enter 切換")
	back()
	button(Rect2(914,69,256,47),["1280 × 720","1920 × 1080","2560 × 1440"][app.display_preset],"resolution",null,3)
	var opt=[[1,"一鍵出招",app.assist,"assist_opt"],[2,"子彈時間",app.slow,"slow_opt"],[9,"減少動態",app.reduce,"reduce"],[3,"全螢幕",DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN,"fullscreen"]]
	for i in 2:
		var x=142+i*554
		inscription(["操作與畫面","聲音與語言"][i],x,207,437,21,GOLD)
		flourish(Vector2(x+218,226),306)
	for i in 4:
		var y=265+i*61
		setting_line(142,y,opt[i][1],opt[i][3],(str(app.focus_pct)+"%" if i==1 else "開啟") if opt[i][2] else "關閉",opt[i][0])
		if i<3:setting_line(696,y,["背景音樂","戰鬥音效","角色語音"][i],"volume","",i+5,i)
	setting_line(696,448,"語音","voice","日本語" if app.score.language=="ja" else "English",10)
	setting_line(142,509,"手牌","central_opt","中央展開" if app.central else "經典常駐",1)
	button(Rect2(696,481,437,56),"取消靜音" if app.muted else "全部靜音","mute",null,6 if app.muted else 5,app.muted)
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
	inscription(app.pin if app.screen=="gold" else "• ".repeat(app.pin.length()),406,216,468,32,AQUA)
	for i in 12:
		var k=(i+1)%11
		button(Rect2(458+124*(i%3),263+80*int(i/3),116,63),("刪除" if i==9 else "確認" if i==11 else str(k)),("del" if i==9 else "pin_ok" if i==11 else "digit"),k,12 if i==9 else 13 if i==11 else -1,i==11)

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
		recess(r,hot or idx==app.examine,GOLD if hot or idx==app.examine else AQUA if got else BRASS,.72)
		if item.has("role"):tile("hero-skills",2,2,int(item.role),r.get_center()-Vector2(0,25),48)
		elif item.has("column"):tile("specialty-"+str(int(item.hero)),5,4,int(item.column)*5+int(item.depth),r.get_center()-Vector2(0,25),49)
		elif item.has("hero"):tile("talent-relics",4,4,int(item.hero),r.get_center()-Vector2(0,25),49)
		else:image("academy-"+item.id,Rect2(r.get_center()-Vector2(25,50),Vector2(50,50)))
		label(item.name,r.position.x,r.position.y+76,129,16,IVORY)
		if not got:tile("loot-relics",4,4,14,r.position+Vector2(41,95),20)
		label("已解鎖" if got else str(int(item.cost)),r.position.x+(0 if got else 13),r.position.y+101,129,14,AQUA if got else GOLD)
	recess(Rect2(824,224,337,355),false,BRASS,.77)
	flourish(Vector2(992,223),231,true)
	if not app.examine in ids:app.examine=ids[0]
	var k=app.db.studies[app.examine]
	inscription(k.name,835,269,318,25,GOLD)
	hairline(862,281,260)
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
		wash_rect(Rect2(114,y,1052,82),Color("0c0910d4"),Color("100d16b9"))
		hairline(114,y+82,1052,Color(BRASS,.73))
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
	weapon_stamp(i,at,radius*2,Color("c6bcaa"))

func paused():
	if app.inspected_slot>=0:
		var i=app.inspected_slot
		var item=g.gear[i]
		var slot=["武器","防具","飾品"][i]
		overlay(item[0] if item else slot+"欄",item[3]+" · "+slot if item else "尚未裝備")
		glint(Vector2(640,295),157,Color(BRASS,.25))
		rose_window(Vector2(640,295),108,Color(GOLD,.43),rhythm()*.031)
		if item:gear_icon(item,Vector2(640,295),154)
		else:vacant_slot(i,Vector2(640,295),67)
		copy(item[1] if item else "拾取後自動裝備",Rect2(299,419,682,102),22,IVORY)
		button(Rect2(470,528,340,62),"繼續守城","pause",null,13,true)
		return
	overlay("暫停","第 %d 波   ·   擊倒 %d   ·   本局增幅 %d"%[g.wave,g.defeated,g.augments.size()])
	for i in 3:
		var k=g.gear[i]
		var x=125+i*350
		recess(Rect2(x,185,332,150),false,BRASS,.75)
		if k:gear_icon(k,Vector2(x+46,232),62)
		else:vacant_slot(i,Vector2(x+46,232),26)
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
	var lesson="同一手亮起兩類，以最右亮槽合奏。冷卻 5 秒，三槽同亮為 3 秒。"
	var accent=VELLUM
	for j in mini(8,g.augments.size()-app.page*8):
		var a=g.augments[app.page*8+j]
		var r=Rect2(112+(j%2)*532,172+int(j/2)*102,521,93)
		var idx=app.page*8+j
		var over=hit_area(r,"order",idx)
		var chosen=idx==app.driver.rules.marked or idx==app.grab_slot
		recess(r,over or chosen,GOLD if chosen else Color(a[3]).lerp(GOLD,.38),.79)
		if chosen:flourish(Vector2(r.get_center().x,r.position.y),230)
		if idx<3:label(["I","II","III"][idx],r.position.x+73,r.position.y+24,26,14,GOLD)
		sigil(int(a[2]),r.position+Vector2(54,46),68)
		var cat=Market.family(a[0])
		if over and cat>=0:
			var key=Weave.FINISH[cat]
			lesson=Weave.MOTIFS[key]+"  ·  "+Weave.FULL[key]
			accent=Color(a[3])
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
			recess(Rect2(103,117,1074,38))
			lesson=note2+"   ·   "+Weave.MOTIFS[Weave.FINISH[dest]]
	if app.grab_slot<0:hairline(183,155,915,Color(accent,.56))
	inscription(lesson,215,144,850,16,accent)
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

func fitted_copy(text,r,sz=16,col=IVORY,align=HORIZONTAL_ALIGNMENT_CENTER):
	var flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
	while sz>12 and app.font.get_multiline_string_size(text,align,r.size.x,sz,-1,flags).y>r.size.y:sz-=1
	draw_multiline_string(app.font,r.position+Vector2(0,sz),text,align,r.size.x,sz,-1,col,flags)

# Three self-contained, full-aspect illuminations. Shape the text once for
# each offer, leaving separate space for recipes and the lower jewel.
const DRAFT_CARD=Vector2(232,408)
const DRAFT_INNER=176.
var draft_snapshot=[]
var draft_rows=[]

func draft_paragraph(words:String,pt:int):
	var paragraph=TextParagraph.new()
	paragraph.width=DRAFT_INNER
	paragraph.alignment=HORIZONTAL_ALIGNMENT_CENTER
	paragraph.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
	if not words.is_empty():paragraph.add_string(words,app.font,pt)
	return paragraph

func prepare_draft_row(item,run):
	var bits=item[0].split("\n")
	var title=bits[0]
	var rank=bits[1] if bits.size()>2 else ""
	var body=bits[2] if bits.size()>2 else "\n".join(bits.slice(1))
	var hint=" ".join(bits.slice(3)).strip_edges().trim_prefix("·").strip_edges()
	if title in Weave.FIXED:rank+="   基傷×%.2f"%Weave.scale(run)
	var family=Market.family(title)
	var link=""
	var pair=""
	if item[1]:link="不可選擇"
	elif family>=0:
		link=Weave.MOTIFS[Weave.FINISH[family]]+"  ·  "+Market.CONDITIONS[family]
		pair=Weave.synergy(run,title,family)
	var available=110. if not pair else 93.
	var gap=5. if hint else 0.
	var detail
	var recipe
	var height=0.
	for size in range(16,10,-1):
		detail=draft_paragraph(body,size)
		recipe=draft_paragraph(hint,clampi(size-1,11,14))
		height=detail.get_size().y+gap+(recipe.get_size().y if hint else 0.)
		if height<=available:break
	var factor=minf(1.,available/maxf(1.,height))
	return {"title":title,"rank":rank,"link":link,"pair":pair,"detail":detail,
		"recipe":recipe if hint else null,"zoom":factor,"offset":(available-height*factor)*.5}

func draft_triptych():
	if not is_same(draft_snapshot,g.choices):
		draft_snapshot=g.choices
		draft_rows.clear()
		selected_relic=-1
		for item in draft_snapshot:
			draft_rows.append(prepare_draft_row(item,app.driver.rules.v_game))
	for i in 3:
		var item=draft_snapshot[i]
		var row=draft_rows[i]
		var center=Vector2(640+(i-1)*(DRAFT_CARD.x+22.),360)
		var rect=Rect2(center-DRAFT_CARD*.5,DRAFT_CARD)
		var hot=hit_area(rect,"choice" if not item[1] else "",i)
		if hot and selected_relic!=i:
			selected_relic=i
			select_changed=app.total_time
		var ease=1. if app.reduce else smoothstep(0.,.13,app.total_time-select_changed)
		var tint=DIM if item[1] else Color(item[2])
		var x=center.x-DRAFT_INNER*.5
		var y=rect.position.y
		var focus_ink=Color("fff0bd") if hot else IVORY
		# Local rim light only. No blackout, extra panel, header or instructions.
		if hot:glint(rect.get_center(),DRAFT_CARD.x*.88,Color(GOLD,.40))
		section("gothic-relics",RELIEF,rect,Color("837c78") if item[1] else Color(1.23,1.14,1.03) if hot else Color.WHITE)
		var spot=Vector2(center.x,y+124.)
		glint(spot,73,Color(tint,.46 if hot else .22))
		if hot:
			rose_window(spot,43.,Color(tint,.61),rhythm()*.14)
			glint(Vector2(center.x,y+54.),23,Color(AMBER,.8))
			glint(Vector2(center.x,y+375.),20,Color(tint,.82))
		sigil(int(item[3]),spot,66.+(7.*ease if hot else 0.))
		inscription(row.title,x,y+179.,DRAFT_INNER,20,focus_ink)
		inscription(row.rank,x,y+199.,DRAFT_INNER,14,tint)
		hairline(x,y+205.,DRAFT_INNER,Color(tint,.68))
		draw_set_transform(Vector2(center.x-DRAFT_INNER*.5*row.zoom,y+209.+row.offset),0.,Vector2.ONE*row.zoom)
		row.detail.draw(get_canvas_item(),Vector2.ZERO,SNOW)
		if row.recipe:
			row.recipe.draw(get_canvas_item(),Vector2(0,row.detail.get_size().y+5.),VELLUM)
		draw_set_transform(Vector2.ZERO)
		var foot=y+(323. if row.pair else 340.)
		if row.link:
			hairline(x+4.,foot-17.,DRAFT_INNER-8.,Color(BRASS,.63))
			inscription(row.link,x,foot,DRAFT_INNER,14,RED if item[1] else AQUA)
		if row.pair:inscription(row.pair,x,foot+17.,DRAFT_INNER,13,AMBER)

# Sealed shop packs have their own actions and sold state.
# Text begins below the reliquary and ends before the lower jewel.
func reward_leaf(rect,hot,col,icon,title,rank,body,link,gear=null,sold=false):
	var x=rect.position.x
	var y=rect.position.y
	var w=rect.size.x
	var h=rect.size.y
	var cx=x+w*.5
	var focus=hot and not sold
	if focus:glint(rect.get_center(),w*.99,Color(BRASS,.41))
	section("gothic-relics",RELIEF,rect,Color("978d88") if sold else Color(1.19,1.1,1.) if focus else Color.WHITE)
	var pos=Vector2(cx,y+h*.331)
	var sz=minf(w*.46,h*.226)
	glint(pos,sz*.91,Color(col,.45 if focus else .23))
	if focus:rose_window(pos,sz*.57,Color(col,.48),rhythm()*.18)
	if gear:gear_icon(gear,pos,sz)
	else:sigil(icon,pos,sz)
	inscription(title,x+w*.11,y+h*.503,w*.78,23 if w>220 else 18,IVORY)
	inscription(rank,x+w*.12,y+h*.563,w*.76,15,col)
	hairline(x+w*.11,y+h*.584,w*.78,Color(BRASS,.9))
	var space=Rect2(x+w*.115,y+h*.601,w*.77,h*(.196 if link else .235))
	var small=app.font.get_multiline_string_size(body,HORIZONTAL_ALIGNMENT_CENTER,space.size.x,12).y>space.size.y
	if small:
		copy(body,space,12,SNOW)
		if focus:long_detail=body
	else:fitted_copy(body,space,15 if w>=220 else 14,SNOW)
	if link:inscription(link,x+w*.11,y+h*.837,w*.78,14,AQUA)
	if focus:glint(Vector2(cx,y+.913*h),20,Color(AMBER,.54))
	if sold:
		fade_ink(Rect2(x,y+h*.37,w,h*.23),ABYSS)
		inscription("已取得",x,y+h*.506,w,21,GOLD)

# Battle book. Keep pausing rules separate from the view, including read-only
# stock. This panel owns every interactive region until it is dismissed.
func watch_field():
	var w=app.folio_width
	var side=1280.+app.margin-w
	var room=side+app.margin
	var mid=room*.5-app.margin
	var pad_y=app.arena.transform.origin.y
	var pad_end=pad_y+720.*app.arena.transform.x.x
	var ledger=app.screen=="ledger"
	var run=app.driver.rules.v_game
	var cover=app.texture("star-vault" if not ledger else "crescent-wall")
	if pad_y>0.:
		for top in [0.,pad_end]:
			var gutter=Rect2(-app.margin,top,room,pad_y if top==0. else 720.-pad_end)
			draw_rect(gutter,ABYSS)
			if cover:
				var cut=cover.get_size()
				var height=minf(cut.y,cut.x*gutter.size.y/room)
				draw_texture_rect_region(cover,gutter,Rect2(0,0 if top==0. else cut.y-height,cut.x,height),Color("765968"))
			draw_rect(gutter,Color("100b17a8"))
			hairline(-app.margin, pad_y-1 if top==0. else top,room,BRASS)
	# At full width only the already non-playable parapet receives these readings.
	var y=maxf(22.,pad_y*.5)
	var base=(pad_end+720.)*.5
	var lead="第 %d 波    ·    %02d:%02d"%[g.wave,int(t/60),int(t)%60]
	var head=Rect2(mid-144,y-18,288,36)
	recess(head,false,DARK_METAL,.89)
	tile("talent-relics",4,4,4,Vector2(mid-116,y),23)
	inscription(lead,mid-98,y+6,156,17,IVORY)
	inscription("暫停",mid+66,y+6,61,15,AMBER)
	if pad_y>60.:
		flourish(Vector2(mid-233,y),138)
		flourish(Vector2(mid+233,y),138)
	var footer=Rect2(mid-306,base-30,612,60)
	recess(footer,false,BRASS,.96)
	var px=mid-293
	for slot in 3:
		var value=[g.player[8],g.mana,g.gate][slot]
		var cap=[g.player[9],g.maxMana,100.][slot]
		var colour=[Color("e04564"),Color("449aea"),RED if g.gate<31 else AQUA][slot]
		var text="%d / %d"%[ceili(value),cap] if slot<2 else "%d%%"%ceili(value)
		inscription(["HP","MP","城門"][slot],px,base,35,15,colour.lightened(.47))
		label(text,px+37,base,78,15,SNOW)
		bar(Vector2(px+58,base+12),111,4,clampf(value/float(cap),0.,1.),colour)
		px+=124
	tile("loot-relics",4,4,14,Vector2(px+14,base),26)
	label(str(g.gold),px+27,base+5,51,15,AMBER)
	for i in 3:
		var at=Vector2(px+98+39*i,base)
		var item=g.gear[i]
		if not item:vacant_slot(i,at,15)
		elif maxi(int(item[2]),maxi(int(item[4]),int(item[5])))<0:weapon_stamp(i,at,33)
		else:gear_icon(item,at,36)
	if 720.-pad_end>115.:
		flourish(Vector2(mid,base-32),192,true)
		inscription("Lv. %d     ·     %d HIT     ×%.2f"%[g.level,g.hit,g.ratio],mid-164,base+52,328,15,VELLUM)
	# Spine with narrow gold inlay. Crop the art once inside this folio only.
	var rect=Rect2(side,0,w,720)
	draw_rect(rect,ABYSS)
	if cover:
		var source=cover.get_size()
		var crop=rect.size/maxf(w/source.x,720./source.y)
		draw_texture_rect_region(cover,rect,Rect2((source-crop)*.5,crop),Color("f4dee4"))
	wash_rect(rect,Color("110b1662"),Color("0e0914e6"),true)
	wash_rect(Rect2(side-12,0,13,720),Color("100c1700"),Color("100a13df"))
	for inset in [1,5,10,w-8]:
		draw_line(Vector2(side+inset,0),Vector2(side+inset,720),Color(BRASS,.79 if inset==5 else .34))
	for sy in [28,692]:
		glint(Vector2(side+5,sy),18,Color(BRASS,.54))
		draw_circle(Vector2(side+5,sy),2,AMBER)
	if app.spoils:gift_leaf(run,side+23,w-42)
	elif ledger:book_stock(run,side+23,w-42)
	else:watch_choices(run,side+23,w-42)

func gift_leaf(run,x,w):
	var rules=app.driver.rules
	var pack=run.get("draft")
	var faces=run.get("newCards")
	var tune=run.market.get("attune")
	var heading="元素導流器" if tune else award_title(run)
	var family="之後補牌偏向所選元素" if tune else "選一張加入牌庫" if faces else family_title(pack.family)
	var count=4 if tune else faces.size() if faces else pack.cards.size()
	inscription(heading,x,41,w,23,AMBER)
	flourish(Vector2(x+w*.5,55),w*.64)
	inscription(family,x,82,w,15,VELLUM)
	var step=540./count
	var faint=AQUA
	var tip="只放棄這一包，其他掉落會保留。"
	var left=HORIZONTAL_ALIGNMENT_LEFT
	var candidate=faces if faces else pack
	if not is_same(last_pack,candidate):
		last_pack=candidate
		opened_at=app.total_time
	for i in count:
		var y=96+step*i
		var rect=Rect2(x,y,w,step-7)
		var item=null if faces or tune else pack.cards[i]
		var opt=rules.v_rewards[item.id] if item else null
		var allowed=not item or Market.valid(rules,item)
		var action="atelier" if faces else "market"
		var arg=["take",i] if faces else 40+i if tune else 30+i
		var hot=hit_area(rect,action if allowed else "",arg)
		var pos=Vector2(x+46,rect.get_center().y)
		var ink=pigment(1<<i) if tune else pigment(1<<(faces[i]%4)) if faces else Color(rules.v_rarities[item.grade][1])
		var progress=1. if app.reduce else smoothstep(0.,.23,app.total_time-opened_at-.026*i)
		recess(rect,hot,ink)
		wash_rect(rect.grow(-6),Color(ink,.19 if hot else .08),Color(ink,0))
		glint(pos,56.,Color(ink,.2+progress*.17))
		if not tune and progress<1.:
			hairline(x,y+rect.size.y*progress,w,Color(AMBER,.82*(1.-progress)))
		if tune:
			tile("volume-"+str(1<<i),6,5,int(rhythm()*24)%30,pos,72)
			inscription(SUITS[i]+"系",x+107,pos.y+6,w-164,20,ink,left)
		elif faces:
			var id=faces[i]
			card(id,pos,0.,1.,false,true,"",false,-1,false,.91 if count==5 else 1.16)
			var counts=[0,0,0]
			var piles=[run.deck,run.hand,run.discard]
			for pile in 3:
				for c in piles[pile]:
					if Atelier.face(c)==id:counts[pile]+=1
			inscription(Atelier.title(id),x+105,pos.y-5,w-165,21,ink,left)
			label("同款    待抽 %d   手牌 %d   已棄 %d"%counts,x+105,pos.y+22,w-153,15,IVORY,left)
		else:
			sigil(opt.icon,pos,67 if hot else 62)
			var rank=rules.v_rarities[item.grade][0]
			inscription(opt.name+"   ·   "+rank,x+91,y+26,w-150,18,ink,left)
			var body=Market.details(rules,item)
			fitted_copy(body,Rect2(x+91,y+35,w-117,step-52),15,SNOW,left)
			if hot:tip=Market.CONDITIONS[opt.category]+"   ·   "+Weave.GIFTS[Weave.FINISH[opt.category]]
		inscription(str(i+1),x+w-46,y+26,29,15,AMBER)
	if tune:
		inscription("依牌庫餘量變動，現有手牌維持原樣。",x,679,w,15,VELLUM)
	else:
		fitted_copy(tip,Rect2(x,653,w-151,56),14,faint,left)
		button(Rect2(x+w-142,652,142,44),"略過此包","market",99,12)

func salvage_line(run,x,w):
	var rules=app.driver.rules
	var next=run.get("offerGear")
	if not next:return
	var old=run.siege.get(next.slot)
	var idx=rules.v_shopSlots.find(next.slot)
	if not old or idx<0:return
	var values=compare_gear(old,next,idx)
	var ink=ICE if values[1]>=0 else PINK
	flourish(Vector2(x+w*.5,491),w*.73,true)
	inscription("換裝後",x,542,w,17,VELLUM)
	inscription(values[0],x,579,w,22,ink)
	inscription("只比較主要數值，特殊效果見上方。",x,620,w,14,DIM)

func compare_gear(old,next,idx):
	var values=[]
	var stat=["damage","guard","regen"][idx]
	for gear in [old,next]:
		var fallback=10 if idx==0 and gear.get("element")==null else 6 if idx==0 else 0
		values.append(roundi(gear.get(stat,fallback)*(100 if idx==2 else 1)))
	var net=values[1]-values[0]
	var suffix="%" if idx==2 else ""
	var text=["主彈","減傷","回魔"][idx]+"  %d%s  →  %d%s    %s%d%s"%[values[0],suffix,values[1],suffix,"+" if net>=0 else "",net,suffix]
	return [text,net]

func watch_choices(run,x,w):
	var n=g.choices.size()
	var mid=x+w*.5
	var left=HORIZONTAL_ALIGNMENT_LEFT
	var equipment=g.mode=="equipment"
	inscription("元素導流器" if n==4 else g.title,x,50,w,26,IVORY)
	flourish(Vector2(mid,64),minf(310.,w*.84))
	inscription(g.subtitle,x,93,w,15,VELLUM)
	var step=546./maxi(3,n)
	for i in n:
		var item=g.choices[i]
		var parts=item[0].split("\n")
		var h=step-10
		var y=112+step*i
		var rect=Rect2(x,y,w,h)
		var hot=hit_area(rect,"choice" if not item[1] else "",i)
		if hot and selected_relic!=i:
			selected_relic=i
			select_changed=app.total_time
		var ease=1. if app.reduce else smoothstep(0.,.145,app.total_time-select_changed)
		var ink=Color(item[2]) if not item[1] else DIM
		var icon=int(item[3])
		var origin=Vector2(x+45,y+h*.415)
		recess(rect,hot,AMBER if hot else ink.darkened(.28),.92)
		wash_rect(rect.grow(-6),Color(ink,.16 if hot else .073),Color(ink,0))
		if hot:
			hairline(x+5,y+2,w-10,Color(AMBER,.88*ease))
			hairline(x+5,y+h-2,w-10,Color(AMBER,.88*ease))
			glint(Vector2(x+13+ease*(w-26),y+3),28,Color(AMBER,.57))
		glint(origin,64,Color(ink,.45 if hot else .21))
		rose_window(origin,37,Color(ink,.47 if hot else .23),.08*rhythm() if hot else 0.)
		var size=60.+(6.*ease if hot else 0.)
		if equipment:gear_icon(["","",icon,"",item[4],item[5]],origin,size)
		else:sigil(icon,origin,size)
		inscription(str(i+1),x+25,origin.y+52,40,15,AMBER if hot else VELLUM)
		var title=parts[0]
		var family=Market.family(title) if not equipment else -1
		var rank=parts[1] if parts.size()>2 else ""
		var body="\n".join(parts.slice(2 if rank else 1))
		if title in Weave.FIXED:body="本章基傷 ×%.2f  "%Weave.scale(run)+body
		var tx=x+91
		var tw=w-105
		inscription(title,tx,y+31,tw,21,IVORY if not hot else AMBER,left)
		if rank:inscription(rank,tx,y+53,tw,14,ink,left)
		var note=""
		if item[1]:note="不可選擇"
		elif family>=0:
			note=Weave.MOTIFS[Weave.FINISH[family]]+" · "+Market.CONDITIONS[family]
			var pair=Weave.synergy(run,title,family)
			if pair:note+="    "+pair
		if n==4 and not body:
			body="向"+SUITS[i]+"系導流，依待抽牌剩餘數量加權。"
		var dy=61 if rank else 41
		var floor_y=h-(36 if note else 10)
		fitted_copy(body,Rect2(tx,y+dy,tw,floor_y-dy),16 if n<4 else 14,SNOW,left)
		if note:
			hairline(tx-8,y+h-32,tw+8,Color(ink,.47))
			inscription(note,tx,y+h-12,tw,14,AQUA if not item[1] else RED,left)
	if equipment:salvage_line(run,x,w)
	inscription("方向鍵切換    ·    B 確認" if app.pad else "1 – %d  選取    ·    方向鍵切換    ·    Enter 確認"%n,x,691,w,15,VELLUM)

func book_stock(run,x,w):
	var piles=[run.deck,run.hand,run.discard]
	var bins={}
	var counts=[0,0,0,0]
	for zone in 3:
		for piece in piles[zone]:
			var key=Atelier.face(piece)
			if zone==0 and key<52:counts[piece.element]+=1
			if not bins.has(key):bins[key]=[0,0,0]
			bins[key][zone]+=1
	var names=["全部","待抽","手牌","已棄"]
	var sizes=[Atelier.amount(run),run.deck.size(),run.hand.size(),run.discard.size()]
	var weight=sizes[1]*13
	var bias=run.get("bias")
	if bias!=null:weight+=8*counts[bias]
	inscription("星軌牌庫",x,49,w,25,IVORY)
	button(Rect2(x,20,100,39),"繼續","ledger",null,12)
	inscription("%d 張"%sizes[0],x+w-91,46,87,17,GOLD)
	flourish(Vector2(x+w*.5,64),w*.55)
	for j in 4:
		var cell=Rect2(x+j*w*.25,79,w*.25-3,37)
		var hot=hit_area(cell,"zone",j)
		recess(cell,hot or app.album_tab==j,AMBER if app.album_tab==j else DARK_METAL)
		relic(0,Vector2(cell.position.x+17,97),13)
		inscription(names[j]+"  "+str(sizes[j]),cell.position.x+25,103,cell.size.x-32,15,AMBER if app.album_tab==j else SNOW)
	var dx=(w-68)/13.
	var zoom=minf(.598,(dx-5.)/74.)
	for s in 4:
		var cy=167+s*84
		var col=pigment(1<<s)
		wash_rect(Rect2(x,cy-40,w,80),Color(col,.148),Color(col,0.))
		hairline(x,cy+41,w,Color(BRASS,.53))
		image(EMBLEM[s],Rect2(x+3,cy-23,20,20))
		label("%s %d"%[Atelier.SIGNS[s],counts[s]],x+21,cy-7,44,14,SNOW)
		label("%.1f%%"%(100.*counts[s]*(21 if bias==s else 13)/maxi(weight,1)),x+1,cy+19,62,14,col)
	var focus_id=0
	for k in 54:
		var joker=k>=52
		var id=int(k/13)+4*(k%13) if not joker else k
		var pos=Vector2(x+68+(k%13+.5)*dx,int(k/13)*84+160) if not joker else Vector2(x+32+(k-52)*109,518)
		var z=zoom if not joker else .67
		var rect=Rect2(pos-Vector2(37,47)*z,Vector2(74,94)*z)
		var stack=bins.get(id,[0,0,0])
		var n=stack[0]+stack[1]+stack[2] if app.album_tab==0 else stack[app.album_tab-1]
		var held=stack[1]>0 and app.album_tab in [0,2]
		if not app.folio_pad and rect.grow(2).has_point(app.pointing):app.folio_face=k
		var picked=k==app.folio_face
		if picked:focus_id=id
		var used=n>0 and not held and (app.album_tab==3 or stack[0]==0)
		if picked:glint(pos,39,Color(AMBER,.68))
		if held or picked:draw_rect(rect.grow(1.5),AMBER if picked else AQUA,false,2.)
		if n>0:card(id,pos,0.,.34 if used else 1.,false,true,"",false,-1,false,z)
		else:draw_rect(rect,Color("53445280"),false,1.)
		if n>1:
			var tag=Rect2(rect.end.x-22,rect.end.y-16,24,17)
			draw_rect(tag,ABYSS)
			label("×%d"%n,tag.position.x,tag.end.y-3,24,12,AMBER)
		if not joker:
			label(Atelier.RANKS[k%13],pos.x-16,pos.y+37,32,14,AMBER if picked else AQUA if held else SNOW if n else Color("827685"))
		else:
			inscription("紅王" if id==52 else "黑王",pos.x+26,pos.y-5,51,15,IVORY)
			label("待抽" if stack[0] else "手牌" if stack[1] else "已棄" if stack[2] else "移除",pos.x+26,pos.y+16,51,14,AQUA if held else DIM)
	var stock=bins.get(focus_id,[0,0,0])
	# A full-size inspection uses exactly the same face as the hand.
	var fx=x+234
	card(focus_id,Vector2(fx+31,522),0.,1. if bins.has(focus_id) else .4,false,true,"",false,-1,false,.87)
	inscription(Atelier.title(focus_id),fx+68,514,w-305,20,GOLD)
	label("待抽 %d   手牌 %d   已棄 %d"%stock,fx+68,543,w-305,14,IVORY)
	flourish(Vector2(x+w*.5,583),w*.79)
	label("青框為手牌，暗牌已棄。角標為同款張數。",x,614,w,15,SNOW)
	fitted_copy("左側為待抽數與元素權重，含導流及王牌權重。強牌限制及重洗可影響實際抽牌。",Rect2(x+9,627,w-18,44),14,DIM)
	inscription("十字鍵檢視    ·    LB / RB 分頁    ·    View 返回" if app.pad else "滑鼠或方向鍵檢視    ·    滾輪或 Q / E 分頁    ·    Tab 返回",x,696,w,15,GOLD)

const Market=preload("res://bazaar.gd")
const INKS=["c5acd8","9dbed7","99cebc","d8a86a","ebc887","a6bd95","e48069","d192ae"]
var opened_at=-2.
var last_pack=null
var long_detail=""
func family_title(cat):
	return ("JOKER · " if cat==7 else "")+Market.FAMILIES[cat]

func counter_art():
	screen_print(true)
	var next=Market.next_restock(g.wave)
	var run=app.driver.rules.v_game
	var left=HORIZONTAL_ALIGNMENT_LEFT
	metal(KEEP,Vector2(112,81),101)
	inscription("裂隙商會",179,90,216,34,IVORY,left)
	label("第 %d 波   ·   "%g.wave+("第 %d 波換貨"%next if next<=60 else "最後一批"),373,88,281,16,DIM,left)
	tile("loot-relics",4,4,14,Vector2(694,80),36)
	label(str(int(g.gold)),724,87,100,20,GOLD,left)
	tile("menu-relics",4,4,6,Vector2(856,80),32)
	label("符鐵  %d"%g.shards,885,87,106,17,VELLUM,left)
	inscription("封印",1021,86,62,17,VELLUM)
	for i in 3:
		var lit=i<run.get("seals",0)
		var spot=Vector2(1109+i*36,80)
		if lit:glint(spot,23,Color("dabd7970"))
		rose_window(spot,12,AMBER if lit else Color("756961"))
		if lit:inlay(spot,5,IVORY)
	hairline(68,113,1144)
	button(Rect2(79,125,220,46),"命運牌坊   O","market",3,1)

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
	button(Rect2(313,125,225,46),"裝備鍛造   U","market",1,24)
	var fee=12+8*m.rerolls
	button(Rect2(558,125,283,46),"刷新增幅   %d 金"%fee,"market" if g.gold>=fee else "",2,11)
	button(Rect2(969,125,230,46),"離開商店","pause",null,12)
	var tip=m.notice
	if app.total_time-receipt_at<2. and receipt_slot<0:tip=receipt+"    "+tip
	var left=HORIZONTAL_ALIGNMENT_LEFT
	inscription("增幅",92,216,137,21,GOLD,left)
	hairline(159,209,538,BRASS)
	inscription("封包",754,216,155,21,GOLD,left)
	label("每五波取得一枚封印，最多三枚",866,215,315,14,DIM,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in m.items.size():
		var item=m.items[i]
		var o=r.v_rewards[item.id]
		var rare=r.v_rarities[item.grade]
		var col=Color(rare[1]).lerp(VELLUM,.16)
		var y=231+i*119
		var rect=Rect2(80,y,629,111)
		var can=Market.valid(r,item)
		var hot=hit_area(rect,"market" if can else "",10+i)
		recess(rect,hot,col,.79)
		if hot:tip=("購入後餘 %d 金" % (g.gold-item.price) if g.gold>=item.price else "尚欠 %d 金"%(item.price-g.gold))+"   ·   "+Weave.MOTIFS[Weave.FINISH[o.category]]+"   "+Weave.synergy(run,o.name,o.category)+"    "+("本章基傷 ×%.2f    "%Weave.scale(run) if o.name in Weave.FIXED else "")+Market.details(r,item)
		var mid=Vector2(139,y+54)
		glint(mid,62,Color(col,.31 if hot else .16))
		sigil(o.icon,mid,82 if hot and not app.reduce else 76)
		inscription(o.name,202,y+35,194,21,col if can else DIM,left)
		inscription(rare[0]+"   ·   "+family_title(o.category),390,y+34,175,14,VELLUM)
		fitted_copy(r._invoke(o.describe,[item.grade+1]),Rect2(202,y+46,362,58),15,SNOW if can else DIM,left)
		var price="已售出" if item.sold else "已達上限" if not can else "%d 金"%item.price
		hairline(573,y+54,119)
		inscription(price,569,y+43,120,19,GOLD if can and g.gold>=item.price else DIM)
		if can:label(("購入   "+str(i+1) if g.gold>=item.price else "欠 %d 金"%(item.price-g.gold)),569,y+80,120,14,IVORY if hot else DIM)
	for j in m.packs.size():
		var pack=m.packs[j]
		var y=231+j*179
		var rect=Rect2(740,y,460,170)
		var hot=hit_area(rect,"market" if not pack.sold else "",20+j)
		var col=Color(INKS[pack.family])
		var can=not pack.sold and run.get("seals",0)>0 and g.gold>=pack.price
		recess(rect,hot,col,.78)
		glint(Vector2(817,y+86),87,Color(col,.33 if hot else .18))
		var dy=0. if app.reduce else 2.*sin(app.total_time*2.+j*2.)
		seal_sprite(pack.family,pack.grade,Rect2(762,y+11+dy,107,148),.42 if pack.sold else 1.)
		inscription(Market.GRADES[pack.grade],891,y+49,280,23,IVORY,left)
		label(family_title(pack.family)+"    ·    "+["三選一","五選一","五選二"][pack.grade],891,y+83,288,16,col,left)
		hairline(881,y+101,292)
		inscription("已售罄" if pack.sold else "開封   ·   %d 金   +   1 封印"%pack.price,891,y+136,287,17,GOLD if can else DIM,left)
		if hot:tip=("封印不足   ·   " if not run.get("seals",0) else "尚欠 %d 金   ·   "%(pack.price-g.gold) if g.gold<pack.price else "開封後餘 %d 金、%d 封印   ·   "%[g.gold-pack.price,run.get("seals",0)-1])+"只開出%s增幅。裝入連鎖槽後，%s可觸發。"%[family_title(pack.family),Market.CONDITIONS[pack.family]]
	flourish(Vector2(640,608),319)
	fitted_copy(tip if tip else "每三波自動換貨   ·   暫停後可在增幅頁調整連鎖次序",Rect2(146,629,988,52),16,VELLUM)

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
	var width=minf(314.,1120./maxi(1,count))
	for i in count:
		var it=pack.cards[i]
		var o=r.v_rewards[it.id]
		var col=Color(r.v_rarities[it.grade][1])
		var face=smoothstep(.14,.52,elapsed-i*.045)
		var cw=minf(246.,width-13.)
		var rect=Rect2(640+(i-(count-1)*.5)*width-cw*.5,173+22*(1.-face),cw,418)
		var mid=rect.get_center()
		var hot=hit_area(rect,"market" if not it.sold else "",30+i)
		if face<.5:
			var w=137*(1.-face*2.)
			seal_sprite(pack.family,pack.grade,Rect2(mid.x-w*.5,mid.y-95,w,190))
			continue
		draw_set_transform(mid,0,Vector2(maxf(.01,face*2.-1.),1))
		var d=rect.size*.5
		var link=Weave.synergy(run,o.name,o.category)
		if not link and o.name in Weave.FIXED:link="本章基傷 ×%.2f"%Weave.scale(run)
		reward_leaf(Rect2(-d,rect.size),hot,col,o.icon,o.name,r.v_rarities[it.grade][0],Market.details(r,it),link if link else Market.CONDITIONS[o.category],null,it.sold)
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
	fitted_copy(long_detail if long_detail else run.market.notice if run.market.notice else note,Rect2(106,607,774,54),16,IVORY if long_detail else AQUA if run.market.notice else DIM)
	button(Rect2(909,598,244,52),"略過此包" if free or run.get("newCards") else "略過餘下選項","market" if ready else "",99,12)

func shop_key(rect,caption,icon,action,arg,selected=false):
	var hot=hit_area(rect,action,arg)
	var live=action!=""
	var primary=live and selected and action=="choice" and arg in [0,3] and (app.driver.rules.v_pendingTrade or arg==3)
	if primary:plaque_face(rect,hot)
	else:press_rect(rect,hot,selected and live,live)
	var mark=minf(31.,rect.size.y-10.)
	var sz=19 if selected else 17
	var limit=rect.size.x*(.66 if primary else .94)-mark-16
	while sz>12 and app.display_face.get_string_size(caption,0,-1,sz).x>limit:sz-=1
	var width=app.display_face.get_string_size(caption,0,-1,sz).x
	var c=rect.get_center()
	var col=Color("352419") if primary and hot else IVORY if hot or selected else VELLUM
	if not live:col=Color("9a9092")
	var center=c-Vector2((width+10)*.5,0)
	if icon in [24,25,26]:weapon_stamp(icon-24,center,mark,Color.WHITE if hot or selected else DIM)
	else:tile("talent-relics" if icon>=16 else "menu-relics",4,4,icon%16,center,mark,mark,Color.WHITE if live else Color("797487"))
	inscription(caption,center.x+mark*.5+6,c.y+sz*.35,width+8,sz,col)

func shop_plate(x,item,slot,idx,heading,right,empty):
	var r=app.driver.rules
	var meta={slot:item}
	var gear=r.part_snapshot_227155(slot,meta)
	var accent=GOLD if right else VELLUM
	var ink=Color(r.v_gearColors[gear[3]]) if gear else DIM
	var face=Rect2(x,197,533,369)
	recess(face,false,BRASS,.82)
	hairline(x+22,249,488,Color(accent,.46))
	var left=HORIZONTAL_ALIGNMENT_LEFT
	inlay(Vector2(x+29,226),5.,accent)
	inscription(heading,x+44,233,280,19,accent,left)
	if gear:
		box(Rect2(x+433,211,77,30),Color(ink,.09),Color(ink,.5),4)
		label(gear[3],x+433,232,77,16,ink)
	var origin=Vector2(x+115,338)
	var hover=face.has_point(app.pointing) and not app.pad
	var glow=.28 if hover else .18 if gear else .04
	rose_window(origin,94,Color(ink,.34),rhythm()*.08)
	glint(origin,132,Color(ink,glow))
	ring(origin,78,Color(ink,.23))
	for i in 12:
		var a=TAU*i/12
		draw_arc(origin,84,a+.035,a+TAU/12-.035,10,Color(ink,.38),1.,true)
		inlay(origin+Vector2.from_angle(a)*84.,3.3 if i%3==0 else 1.6,Color(ink,.74))
	if gear:gear_icon(gear,origin,216. if hover and not app.reduce else 190.)
	else:weapon_stamp(idx,origin,134,Color("aa9c88"))
	var text_x=x+222
	var title=gear[0] if gear else r.v_slotLabels[slot]+"欄空置" if not right else empty
	var title_size=25
	while title_size>16 and app.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>292:title_size-=1
	inscription(title,text_x,292,292,title_size,ink,left)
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
	var next=Market.next_restock(g.wave)
	var restock="第 %d 波換貨"%next if next<=60 else "最後一批"
	var now="第 %d 波     /     "%g.wave+restock
	screen_print(true)
	hairline(68,112,1136)
	tile("menu-relics",4,4,6,Vector2(122,85),62)
	inscription("城門商店",163,96,180,32,IVORY,left)
	label(now,341,92,306,16,IVORY,left)
	for j in 2:
		var x=748+221*j
		fade_ink(Rect2(x,59,204,50),Color("0d0b10ce"))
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
		var values=compare_gear(q.held,offer,idx)
		var txt=values[0]
		var delta=values[1]
		recess(Rect2(502,424,276,29))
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
	if app.total_time-receipt_at<2.45 and receipt_slot==idx:
		hairline(512,597,456)
		inscription(receipt,513,629,451,16,ICE)
		var age=app.total_time-receipt_at
		if not app.reduce and age<.41:
			glint(Vector2(210,338),98,Color(AMBER,.31*(1.-age/.41)))
	else:label("吸收裝備或精英戰利品可得符鐵",514,630,449,16,DIM)
	shop_key(Rect2(978,597,208,52),"離開商店",12,"choice",6)

func result_page():
	overlay("裂縫已封閉" if g.mode=="win" else "守城失敗","第 %d 波    ·    Lv %d    ·    擊倒 %d    ·    出牌 %d 次"%[g.wave,g.level,g.defeated,g.played])
	reckoning()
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
	if selected:glint(Vector2(0,-44),30,Color(accent,alpha*.66))
	elif focus:box(paper.grow(3),Color.TRANSPARENT,GOLD,4,1)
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
		box(paper.grow(2),Color.TRANSPARENT,Color(accent,alpha),4,3)
		box(paper.grow(4),Color.TRANSPARENT,Color(IVORY,alpha),5,1)
		flourish(Vector2(0,-49),83,true,alpha)
		if not app.reduce:glint(Vector2(30*sin(4.*t+slot*.18),-49),17,Color(AMBER,alpha*(.74+.19*wave)))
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
	var dx=minf(48,330./maxf(1,n-1))
	return Vector2(1067+app.margin+k*dx,706-scale*(53+13*(1-frac*frac)))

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


const VESSELS=[Vector2(476,661),Vector2(804,661)]
var classic_film:VideoStreamPlayer
var glass=[]
var levels=[1.,1.]
var menu_shade=GradientTexture1D.new()

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var wash=Gradient.new()
	wash.offsets=PackedFloat32Array([0,.18,.45,.60,.85,1.])
	wash.colors=PackedColorArray([Color("08070bf9"),Color("0d0a12f5"),Color("100c15e4"),Color("0d0a11b7"),Color("10092226"),Color("140a2400")])
	menu_shade.gradient=wash
	menu_shade.width=512
	for i in 2:
		var globe=ColorRect.new()
		globe.size=Vector2(79,79)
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
	update_restock(state)
	accounting(state)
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
		glass[i].visible=g.has("player") and app.screen=="" and (g.mode=="playing" or app.central_draft())
		if not g.has("player"):continue
		var fraction=clampf(g.player[8]/float(g.player[9]) if i==0 else g.mana/float(g.maxMana),0,1)
		var snap=fresh or app.reduce or fraction==0 or dt<0
		levels[i]=fraction if snap else move_toward(levels[i],fraction,dt*6.25)
		glass[i].material.set_shader_parameter("level",levels[i])
		glass[i].material.set_shader_parameter("clock",0. if app.reduce else t)

func vitals():
	# The liquid lives in two unscaled shader quads behind the crest.
	# Only the bridge between their clear apertures receives an opaque fill.
	var fraction=clampf(g.gate*.01,0.,1.)
	var danger=fraction<=.30
	var damage_flash=clampf(1.-g.gateFlash*2.,0.,1.) if not app.reduce else 0.
	var warn=Color("e25b44") if danger else Color("7ab5ac")
	var gate_colour=warn.lerp(IVORY,damage_flash*.52)
	recess(Rect2(522,619,236,94),false,BRASS,.95)
	var crest_at=Vector2(640,621)
	glint(crest_at,34,Color(gate_colour,.15+damage_flash*.50))
	metal(KEEP,crest_at,88)
	inscription("城門",541,637,40,15,VELLUM)
	label("%d%%"%ceili(g.gate),579,637,47,15,RED if danger else IVORY)
	label("Lv. %d"%g.level,668,637,64,15,GOLD)
	var gutter=Rect2(542,644,196,9)
	draw_rect(gutter.grow(1),DARK_METAL)
	draw_rect(gutter,ABYSS)
	if fraction>0.:
		var fill=Rect2(gutter.position+Vector2(1,1),Vector2(194*fraction,7))
		wash_rect(fill,gate_colour.lightened(.25),gate_colour.darkened(.46),true)
		hairline(fill.position.x,fill.position.y,fill.size.x,IVORY)
		glint(fill.end-Vector2(0,3.5),8+damage_flash*15,Color(gate_colour,.62))
	for i in 4:
		var x=542+39.2*(i+1)
		draw_line(Vector2(x,644),Vector2(x,653),Color("0e0b10a6"),1.)
	bar(Vector2(640,657),194,2.5,g.xp,GOLD)
	var coin=Rect2(542,664,75,41)
	var pointed=hit_area(coin,"shop")
	recess(coin,pointed)
	tile("loot-relics",4,4,14,Vector2(557,684),26)
	var amount=str(int(g.gold))
	label(amount,570,690,45,15 if amount.length()<5 else 12,AMBER)
	var tip="H   城門商店" if pointed else ""
	for i in 3:
		var item=g.gear[i]
		var slot=Rect2(620+40*i,664,38,41)
		var hover=hit_area(slot,"equipment_detail",i)
		recess(slot,hover,BRASS if not item else GOLD)
		if item:
			glint(slot.get_center(),22,Color(BRASS,.25))
			if maxi(int(item[2]),maxi(int(item[4]),int(item[5])))<0:weapon_stamp(i,slot.get_center(),32)
			else:gear_icon(item,slot.get_center(),37)
		else:vacant_slot(i,slot.get_center(),15)
		if hover:
			tip=["武器","防具","飾品"][i]+"   ·   "+(item[0]+"   "+item[3] if item else "尚未裝備")
	for i in 2:
		var pos=VESSELS[i]
		metal(DRAGONS,pos,118)
		var val=str(ceili(g.player[8])) if i==0 else "%d/%d"%[g.mana,g.maxMana]
		var size=21 if val.length()<4 else 18 if val.length()<5 else 16
		draw_string_outline(app.font,pos+Vector2(-34,4),val,HORIZONTAL_ALIGNMENT_CENTER,68,size,4,Color("07050bed"))
		label(val,pos.x-34,pos.y+4,68,size,IVORY)
		inscription(["HP","MP"][i],pos.x-30,pos.y+20,60,12,SNOW)
	if tip:
		fade_ink(Rect2(422,550,436,44),Color(shade,.30))
		inscription(tip,440,578,400,17,IVORY)

func shortcut(y,action,key,caption,index,cd=0):
	var side=54. if action in ["assist","find","cancel"] else 60.
	var r=Rect2(1260+app.margin-side,y,side,side)
	var hot=hit_area(r,action)
	if app.detail:hot=app.guide_actions()[app.guide_pos%app.guide_actions().size()]==action
	recess(r,hot,GOLD if hot else BRASS)
	draw_rect(r.grow(-2.),Color(BRASS,.47 if hot else .22),false,1.)
	var art={"assist":"assist-cast","find":"find-hand","cancel":"cancel-hand"}
	if action=="extra" and not g.extraId:tile("miracles",3,2,5,r.get_center(),47)
	elif action=="extra" and g.extraId:image("academy-"+g.extraId,r.grow(-3))
	elif action in art:image(art[action],r.grow(-3))
	else:
		tile("hero-skills" if action=="skill" else "menu-relics",2 if action=="skill" else 4,2 if action=="skill" else 4,index,r.get_center(),side-8)
	if cd>0:
		box(r.grow(-3),Color("0b0918aa"),Color.TRANSPARENT)
		label(str(ceili(cd)),r.position.x,r.get_center().y+7,side,22,IVORY)
	if action=="skill":
		var ago=t-app.driver.rules.v_game.siege.get("rankGlowAt",-2.)
		if ago<1.5:
			var k=(1.-ago/1.5)*(.86 if app.reduce else .74+.26*cos(ago*17.))
			box(r.grow(3),Color(GOLD,k*.14),Color(GOLD,k),9,3)
			for edge in [r.position,r.end,Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.position.y)]:
				glint(edge,23.,Color(IVORY,k))
	var cap=Rect2(r.position.x-11,r.end.y-17,21,19)
	recess(cap,hot)
	label(key,cap.position.x,cap.position.y+14,21,13,GOLD)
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

# Watch the same rotation as both shop counters. Never roll merchandise or
# spend the run's RNG on a notice. Suspend its real-time clock in menus and
# cinematics. A restored snapshot cannot announce an already-open batch.
const STOCK_DURATION=2.5
var stock_age=STOCK_DURATION

func update_restock(state):
	if not state.has("player") or not g.has("player") or state.time<t or state.mode in ["win","lose"]:
		stock_age=STOCK_DURATION
		return
	if g.mode=="playing" and state.wave==g.wave+1 and state.wave==Market.next_restock(g.wave):
		# Make room for the wave cue, particularly the boss warning.
		stock_age=-.86 if int(state.wave)%10==0 else -.35
	if stock_age>=STOCK_DURATION or state.mode!="playing" or state.transition or app.screen!="":return
	var was_waiting=stock_age<0.
	stock_age+=get_process_delta_time()
	if was_waiting and stock_age>=0.:
		app.score.play_events([["restock"]])

func restock_ribbon():
	if stock_age<0. or stock_age>=STOCK_DURATION:return
	var arrival=smoothstep(0.,.20,stock_age)
	var alpha=arrival*(1.-smoothstep(2.06,STOCK_DURATION,stock_age))
	# Use the space between the speed control and the clock. This never
	# replaces the centre warning, even during an aimed cast or a boss wave.
	var x=362.
	var y=37.-(0. if app.reduce else (1.-arrival)*5.)
	fade_ink(Rect2(x-132,y-18,264,36),Color(ABYSS,.86*alpha))
	hairline(x-112,y+16,224,Color(BRASS,.75*alpha))
	inscription("城門商店已補貨",x-77,y+6,154,18,Color(AMBER,alpha))
	var flash=0. if app.reduce else 1.-smoothstep(.20,.73,stock_age)
	for d in [-1.,1.]:
		var p=Vector2(x+85.*d,y)
		glint(p,14.+12.*flash,Color(GOLD,alpha*(.33+.52*flash)))
		draw_colored_polygon(PackedVector2Array([p+Vector2.UP*6,p+Vector2.RIGHT*3,p+Vector2.DOWN*6,p+Vector2.LEFT*3]),Color(IVORY,alpha))

func battle(drafting=false):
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
	if not drafting and clock-mark_at<.58:milestone(clock-mark_at)
	if not drafting and rate_pop>0 and clock-rate_pop<.7:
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
	fade_ink(Rect2(514,lip-19,252,32),Color(ABYSS,.29 if crossing else .89))
	hairline(518,lip+13,244,Color(BRASS,.32 if crossing else .89))
	for side in [-1,1]:
		var tip=Vector2(640+side*90,lip-3)
		draw_colored_polygon(PackedVector2Array([tip+Vector2(-4,0),tip+Vector2(0,6),tip+Vector2(4,0),tip-Vector2(0,6)]),GOLD)
	label("第 %d 波    %02d:%02d"%[g.wave,int(t/60),int(t)%60],550,lip+4,180,17,Color(IVORY,.69 if crossing else 1.))
	if not drafting:restock_ribbon()
	if g.trial and not drafting and not g.transition and g.wave<60:button(Rect2(768,17,118,37),"跳波  N","skip",null,1)
	var odds=app.driver.rules.v_biasText()
	if odds:label(odds,9-app.margin,202,206,16,AQUA)
	if g.fields:field_rack(213 if odds else 185)
	if g.mask and not drafting:
		fade_ink(Rect2(335,80,610,38),Color(ABYSS,.30))
		hairline(360,118,560,Color(pigment(g.mask),.73))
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
		inscription(s,373,105,534,17,IVORY)
		label("   ".join(g.hintCards)+("   +%d%%"%roundi(100*g.ratioBonus) if g.ratioBonus else ""),377,136,526,15,IVORY)
	if g.slow and not drafting:
		label("慢速   × %.1f"%(app.focus_pct/100.),869,80,150,16,AQUA)
	var clear=not g.transition and app.driver.rules.v_game.get("intermission")!=null
	var message=g.notice if g.notice else ""
	if clear:message="本波已清場"+("  ·  "+message if message else "")
	if message and not drafting:
		var baseline=(158 if g.mask else 136) if g.map<3 else (231 if g.mask else 69)
		var sz=17
		while sz>13 and app.font.get_string_size(message,HORIZONTAL_ALIGNMENT_CENTER,-1,sz).x>776.:sz-=1
		if clear:
			var width=minf(800.,app.font.get_string_size(message,HORIZONTAL_ALIGNMENT_CENTER,-1,sz).x+24.)
			fade_ink(Rect2(607-width*.5,baseline-19,width+66,26),Color(ABYSS,.30))
		label(message,248,baseline,784,sz,GOLD)
	vitals()
	if app.peek_range and g.role==3 and g.units.is_empty():
		ring(Vector2(g.player[0],514),g.towerReach,Color(AQUA,.76),2)
	if drafting and app.central:stack_icon()
	else:hand()
	shortcut(18,"skill","Q",g.roleTitle+"  Lv.%d"%g.tier,int(g.role),g.wait if g.role==0 else 0)
	if g.role>=1:
		recess(Rect2(1215+app.margin,65,48,22))
		label("自動" if g.role==1 else "%d/%d"%[g.charge,g.cap],1216+app.margin,81,47,14,AQUA)
	shortcut(98,"extra","E",g.extra if g.extra else "未裝備第二技能",6 if g.extra else 11,g.extraWait)
	if g.role>=2 and g.chargeWait>0:label("%.1f"%g.chargeWait,1163+app.margin,45,41,15,GOLD)
	if g.projector:shortcut(172,"field","G","元素力場",5,g.zoneWait)
	if app.assist:shortcut(258 if g.projector else 192,"assist","F","一鍵出牌",2,g.cool)
	var assist_y=(258 if g.projector else 192)+(68 if app.assist else 0)
	shortcut(assist_y,"find","C","找牌型",4)
	shortcut(assist_y+68,"cancel","X","取消選牌",12)
	var run=app.driver.rules.v_game
	if drafting:
		chord_line(run)
		return
	if t-run.get("relicBeat",-10.)<1.2:
		var id=run.augments.find_custom(func(a):return a.name==run.relicName)
		if id>=0:
			var spot=Vector2(43-app.margin,514)
			fade_ink(Rect2(3-app.margin,493,234,41),Color(ABYSS,.76))
			sigil(run.augments[id].iconIndex,spot,42)
			label(run.relicName,70-app.margin,520,136,16,SNOW)
	var elapsed=app.total_time-seal_time
	if elapsed<.95 and app.total_time-loot_at>=2. and g.mode=="playing" and app.screen=="":
		var left=8.-app.margin
		fade_ink(Rect2(left,653,225,42),Color(ABYSS,.83))
		inscription("刻印   ·   "+seal_name,left+6,680,213,16,AMBER)
	takings()
	chord_line(run)
	if g.type and not app.pad:label("左鍵 / SPACE 施法   ·   右鍵返回" if g.aim else "SPACE   瞄準",695+app.margin,552,338,15,AQUA)
	var current=app.driver.rules.v_game.siege
	var remaining=(current.get("protectUntil") if g.role==1 else current.get("phaseEnd") if g.role==2 else null)
	if remaining and remaining>t:label(("護城 " if g.role==1 else "虛化 ")+str(ceili(remaining-t))+"s",589,597,102,16,AQUA)
	if g.role==2 and g.guard:label("護盾 %d"%g.guard,492,597,107,15,AQUA)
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
		recess(Rect2(114,y,1052,69 if count==5 else 87),false,DARK_METAL,.79)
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
	var r=Rect2(770+app.margin,minf(362,y+2),388,148)
	recess(r,false,BRASS,.30)
	inscription(caption,r.position.x+18,r.position.y+32,350,19,AMBER,HORIZONTAL_ALIGNMENT_LEFT)
	hairline(r.position.x+6,r.position.y+39,r.size.x-12)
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
		tile("miracles",3,2,index-66,pos,w)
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
	overlay("戰況與傷害")
	for i in 3:
		var equipped=g.gear[i]
		var x=202+i*302
		if equipped:gear_icon(equipped,Vector2(x+26,143),45)
		else:vacant_slot(i,Vector2(x+26,143),17)
		inscription(equipped[0] if equipped else ["武器","防具","飾品"][i]+"欄空置",x+59,149,223,17,VELLUM if equipped else DIM,HORIZONTAL_ALIGNMENT_LEFT)
	back()
	inscription("總傷害  %d"%roundi(total),128,193,612,23,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	inscription("本局增幅  %d"%g.augments.size(),775,193,187,21,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	if g.wave>=31:inscription("固定追擊 ×%.2f"%Weave.scale(app.driver.rules.v_game),954,193,187,15,AQUA)
	var counts={}
	var motifs={}
	for a in g.augments:
		counts[a[0]]=counts.get(a[0],0)+1
		motifs[a[0]]=a[2]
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
			sigil(int(motifs[key]),Vector2(794,y-5),38)
			inscription(key+(" × %d"%counts[key] if counts[key]>1 else ""),825,y-7,321,16,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
			inscription(Weave.readout(app.driver.rules.v_game,key),825,y+13,335,13,AQUA,HORIZONTAL_ALIGNMENT_LEFT)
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
	recess(r,hot or app.examine==idx,c,.9)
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
		recess(Rect2(x,234,333,330),false,c,.74)
		flourish(Vector2(x+166,234),195,true)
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
	fade_ink(Rect2(x-25,tip.y-27,126,58),Color(ABYSS,.86))
	hairline(x,tip.y+2,69,GOLD if hot else BRASS)
	label("牌庫 %d"%g.drawLeft,x,tip.y-5,69,14,GOLD)
	label("棄牌 %d"%g.spentCards,x,tip.y+18,69,13,DIM)
	if g.mode=="playing":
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
			var pos=Vector2(949+app.margin+off*16,649+absf(off)*2)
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
			var mini_pos=Vector2(949+app.margin+k*41,639+abs(k)*4)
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
		recess(rect,active,GOLD if active else BRASS,.7)
		flourish(Vector2(center.x,rect.position.y),156,true)
		glint(center,110,Color(col,.45 if active else .18))
		if u<=.5:relic(0,center,115,u*.2)
		else:card(face,center+Vector2.UP*(16 if active else 8),0.,1.,false,true,"",false,-1,false,1.89*u)
		inscription(Atelier.title(face),center.x-90,476,180,21,GOLD if active else IVORY)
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
		var col=[VELLUM,Color("d08873"),LILAC,AQUA,GOLD][i]
		if hot:glint(mid,139,Color(BRASS,.49))
		section("gothic-relics",RELIEF,rect,Color("938787") if sold else Color(1.2,1.10,.98) if hot else Color.WHITE)
		var glyph=Vector2(mid.x,320)
		glint(glyph,83,Color(col,.37 if hot else .16))
		relic(i+1,glyph,63 if i==0 else 97,0,1. if not sold else .38)
		inscription("星軌牌包" if i==0 else Atelier.TOOLS[idx],x+23,401,161,21,IVORY)
		hairline(x+34,416,139)
		inscription("三選一加入牌庫" if i==0 else Atelier.VERBS[idx],x+19,441,169,15,VELLUM)
		inscription("已售罄" if sold else "未有合適牌" if not allow else ("開封" if i==0 else "選牌")+"   %d 金"%cost,x+22,478,163,17,GOLD if can else DIM)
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
		wash_rect(Rect2(95,y-43,1089,86),Color(color,.104),Color(color,0))
		hairline(95,y+43,1090,Color(BRASS,.43))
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
	var step=94. if n==5 else 80.
	if deck_in<0:deck_in=app.total_time
	var age=app.total_time-deck_in
	var dt=clampf(app.total_time-last_paint,0.,.08)
	last_paint=app.total_time
	var focus=0
	var slots=[]
	deck_anchor=Vector2(x+225,554)
	for i in n:
		var k=i-(n-1)*.5
		var pos=Vector2(x+225+step*k,518+4*k*k)
		slots.append(pos)
		var area=Rect2(pos.x-step*.5,pos.y-111,step,202)
		if hit_area(area,entries[i][1]):focus=i
		if lift.size()<=i:lift.append(0.)
	deal_frames.clear()
	for i in n:
		var goal=1. if i==focus else 0.
		lift[i]=goal if app.reduce else lerpf(lift[i],goal,1.-exp(-dt*23.))
		var u=1. if app.reduce else smoothstep(i*.029,.265+i*.029,age)
		var heat=lift[i]
		var pos=deck_anchor.lerp(slots[i]+Vector2(0,-heat*19),u)
		var tilt=(i-(n-1)*.5)*.053*(1.-heat*.8)
		deal_frames.append([pos,lerpf(-.18,tilt,u),(.55+u*.45)*(1.+heat*.078)*(.91 if n==5 else .79),heat,entries[i],i])
	for i in n:
		if i!=focus:dispatch(deal_frames[i])
	glint(deal_frames[focus][0],115,Color(BRASS,.36))
	dispatch(deal_frames[focus])
	var hints={"resume":"繼續上一次守城","replace":"由第一波重新開始","roster":"選擇法師，抵禦虛空","academy":"修習天賦與解鎖法師","library":"查閱牌型及元素配方","bestiary":"查閱敵人弱點與反制方法","settings":"調整操作、畫面及聲音"}
	fade_ink(Rect2(x-10,635,470,40),Color("08070ce6"))
	inscription(hints[entries[focus][1]],x,661,450,16,VELLUM)

func chord_line(run):
	if not run.augments:return
	var x=12-app.margin
	var pulse=run.get("runePulse")
	var hot=pulse and t>=pulse.time and t-pulse.time<1.32
	var age=t-pulse.time if hot else 0.
	var wear=clampf(run.get("motifNext",0.)-t,0.,5.)
	var cap=mini(3,run.augments.size())
	var w=54.*cap+15
	# Evaluate only the chosen hand. There is no search, random draw or
	# payment until the original cast accepts its cost and target.
	var forecast=[]
	var categories=[]
	if g.type or g.get("joker")==2:
		var flags=Market.matching(app.driver.rules,g.type,g.hintCards.size(),int(g.mask),g.get("joker")==1)
		for i in cap:
			var cat=Market.family(run.augments[i].name)
			if cat>=0 and (cat==7 if g.get("joker")==2 else flags[cat]):
				forecast.append(i)
				categories.append(cat)
	var preview=not forecast.is_empty()
	if preview:hot=false
	var bright=hot or preview
	fade_ink(Rect2(x-13,549,w+26,60),Color(ABYSS,.83 if bright else .55))
	for n in cap:
		var at=Vector2(x+34+54*n,576)
		var lit=n in forecast if preview else hot and n in pulse.slots
		var col=AQUA if preview and lit else AMBER if lit else Color(BRASS,.74)
		if n>0:
			line(at-Vector2(32,0),at-Vector2(21,0),col,1.)
			if lit and hot and not app.reduce:glint(at-Vector2(32.-11.*smoothstep(0.,.19,age),0),8.,col)
		var lift=sin(PI*minf(age/.32,1.))*4. if lit and hot and not app.reduce else 0.
		at.y-=lift
		if lit:glint(at,32,Color(AMBER,.48))
		draw_circle(at,19.,Color(ABYSS,.9))
		draw_arc(at,19.,0,TAU,24,col,1.3,true)
		var icon=run.augments[n].iconIndex
		if hot and lit and pulse.has("icons"):icon=pulse.icons[pulse.slots.find(n)]
		sigil(icon,at,33.+lift)
		if lit:label(["+4%","+6%","+10%"][n],at.x-23,at.y-21,46,13,AMBER)
	if preview or hot or (wear>0 and cap>=2):
		var msg=pulse.get("coda","") if hot else ""
		if preview:
			var bonus=1.
			for slot in forecast:bonus*=1.+[.04,.06,.10][slot]
			msg="連鎖  +%.1f%%"%((bonus-1.)*100.)
			if categories.any(func(c):return c!=categories.back()):
				msg+="  ·  "+(Weave.MOTIFS[Weave.FINISH[categories.back()]] if wear<=0 else "%.1f 秒"%wear)
		if not msg and hot and pulse.slots.size()==3:msg="三連鎖  ×1.213"
		if not msg and wear>0.:msg="合奏  %.1f 秒"%wear
		if msg:
			fade_ink(Rect2(x-10,603,228,27),Color(ABYSS,.86))
			inscription(msg,x,622,208,15,AQUA if preview else AMBER)
		if hot and pulse.slots.size()==3 and pulse.has("coda"):
			inscription("三連鎖   ×1.213",x,644,208,14,ICE)

var receipt_at=-12.
var receipt=""
var receipt_slot=-1
var settle_at=-12.
var loot_at=-12.
var loot_title=""
var loot_art=[]
var loot_slot=-1

# Never infer a purchase from a hot button. Wait until the simulation accepts
# it and compare the two immutable HUD snapshots, including exchange credit.
func accounting(state):
	if not state.has("player") or not g.has("player") or state.get("time",0)<t:
		receipt_at=-12.
		seal_time=-12.
		loot_at=-12.
		return
	if state.mode in ["win","lose"] and state.mode!=g.mode:settle_at=app.total_time
	if state.mode=="shop" and g.mode!="shop":receipt_at=-12.
	if g.mode not in ["shop","equipment","playing"]:return
	var coins=state.gold-g.gold
	var iron=state.shards-g.shards
	var changed=-1
	if state.mode=="shop" or state.mode=="playing":
		for i in 3:
			if g.gear[i]!=state.gear[i]:
				changed=i
				break
	if g.mode=="shop" and state.mode=="shop" and (coins or iron or changed>=0):
		var detail=[]
		receipt_slot=changed
		if changed>=0:
			var fresh=state.gear[changed]
			detail.append("裝備 "+fresh[0] if fresh else "售出 "+g.gear[changed][0])
		if coins:detail.append("金幣 "+("+" if coins>0 else "")+str(int(coins)))
		if iron:detail.append("符鐵 "+("+" if iron>0 else "")+str(int(iron)))
		receipt="    ·    ".join(detail)
		receipt_at=app.total_time
	if state.mode=="playing" and (changed>=0 or g.mode=="equipment"):
		loot_slot=changed
		loot_title="已裝備" if changed>=0 else "保留原裝備"
		loot_art=state.gear[changed] if changed>=0 else []
		if g.mode=="equipment":loot_title+="   +%d 金   +%d 鐵"%[coins,iron]
		loot_at=app.total_time

func takings():
	var dt=app.total_time-loot_at
	if dt<0 or dt>2.:return
	var alpha=1.-smoothstep(1.47,2.,dt)
	var x=8-app.margin
	var y=662.-(0. if app.reduce else 7.*smoothstep(0.,.21,dt))
	fade_ink(Rect2(x-7,y-4,259,58),Color(ABYSS,.91*alpha))
	if loot_art:
		var spot=Vector2(x+31,y+22)
		glint(spot,34,Color(GOLD,alpha*.47))
		gear_icon(loot_art,spot,41)
		inscription(loot_art[0],x+50,y+15,185,16,Color(GOLD,alpha))
		inscription(loot_title,x+50,y+39,185,14,Color(IVORY,alpha))
	else:inscription(loot_title,x+4,y+29,224,15,Color(IVORY,alpha))

func reckoning():
	var run=app.driver.rules.v_game
	var elapsed=app.total_time-settle_at
	var u=1. if app.reduce else smoothstep(.05,.72,elapsed)
	var peak=""
	var strikes=0
	for a in g.augments:
		var count=run.get("relicBook",{}).get(a[0],{}).get("link",0)
		if count>strikes:
			peak=a
			strikes=count
	var best=""
	var top=0.
	for row in run.damageTotals.items:
		if row[1]>top:
			best=row[0]
			top=row[1]
	for i in 2:
		var x=153.+660.*i
		var center=Vector2(x+157,264)
		fade_ink(Rect2(x-19,185,352,207),Color(ABYSS,.72))
		inscription("最常連鎖" if i==0 else "最高傷害來源",x,211,314,17,VELLUM)
		flourish(Vector2(x+157,223),203)
		glint(center,51,Color(BRASS,.32))
		if i==0 and peak:sigil(peak[2],center,59.)
		else:tile("menu-relics",4,4,10 if i else 1,center,51)
		inscription((peak[0] if peak else "尚未連鎖") if i==0 else (best if best else "未有命中"),x,328,314,22,IVORY)
		var sub="連鎖 %d 次   ·   合奏共 %d 次"%[strikes,run.get("motifCount",0)] if i==0 else "%d 傷害   ·   破防共 %d 次"%[roundi(top),run.get("breaks",0)]
		inscription(sub,x,361,314,16,AQUA)
	glint(Vector2(640,271),127+u*12,Color(BRASS,.29+u*.21))
	rose_window(Vector2(640,270),83,Color(BRASS,.71),rhythm()*.033)
	tile("loot-relics",4,4,14,Vector2(640,273),94+14*u)
	flourish(Vector2(640,365),301)
	var pocket=roundi(g.income*u)
	inscription("帶走  +%d 金幣"%pocket,268,419,744,31,AMBER)
	var paid=run.get("payout",g.income)
	var bank="作者試玩金庫" if g.trial else "金庫"
	var note="餘額 %d 金  ×  %d%%     ·     %s  %d  →  %d"%[g.gold,app.driver.rules.v_carryPercent,bank,g.profile.gold-paid,g.profile.gold]
	if app.driver.save_failed:note="結算資料尚未寫入，請保留遊戲視窗"
	label(note,100,462,1080,18,RED if app.driver.save_failed else AQUA)
