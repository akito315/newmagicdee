extends RefCounted

# Ledger values are plain save data. Never retain a reference to a monster or a card here.
const FIRE="赤焰地獄"
const STORM="雷暴君主"
const KEEP="時隙回卷"
const FATE="逆轉命運"
const TWIN="禁忌雙生"
const FIXED=["發條夜鶯","散場小丑","遠航羅盤","冰之書","雙星引線","城巡飛輪","巡天星環","棄火風箱","透支稜鏡"]

static func scale(g):
	if g.get("legacyDevices",false):return 1.
	# Base in the first keep. Six steps, capped to avoid runaway multipliers.
	var base=[1.,1.45,2.,2.9,4.,5.25][clampi(int(g.wave/10.),0,5)]
	var steps=clampi(int(g.get("breaks",0)/3.),0,5) if g.wave>=30 else 0
	return base*(1.+.02*steps)

static func record(g,title,metric="",amount=0.,activate=true):
	if not g.has("relicBook"):g.relicBook={}
	var item=g.relicBook.get(title,{"n":0})
	if activate and metric!="link":
		item.n+=1
		item.time=g.time
		if g.time-g.get("relicBeat",-2.)>.12:
			g.relicBeat=g.time
			g.relicName=title
	if metric and amount>0:item[metric]=item.get(metric,0.)+amount
	g.relicBook[title]=item

static func burst(g,e,kind,mask=1,amount=0.):
	if not g.has("inkFx"):g.inkFx=[]
	if g.inkFx.size()>=18:g.inkFx.pop_front()
	g.inkFx.append([g.time,e.x,e.y,kind,mask,roundi(amount)])

static func accent(r,k):
	var g=r.v_game
	if g.get("inkSound",-2.)<=g.time:
		g.inkSound=g.time+.13
		r.v_sounds.append(["relic",k])

static func prepare(r,kind):
	var g=r.v_game
	var flags=g.get("runes",{})
	g.kept=false
	if flags.has("loop") and g.handsPlayed%3==0 and r.v_runRandom()<.4:
		g.kept=true
		record(g,KEEP,"cards",g.hand.size())
		accent(r,1)
	if not flags.has("turn"):return false
	if g.get("oneCount",0)==3:
		g.oneCount=0
		record(g,FATE)
		accent(r,3)
		return true
	g.oneCount=g.get("oneCount",0)+1 if kind=="single" else 0
	return false

static func clone(r,parent,side,n):
	var g=r.v_game
	if not g.get("runes",{}).has("twinEcho") or parent.get("child") or g.siege.role!=0:return
	var child=r.v_summonClone(g.time+2.5)
	child.merge(r.v_cloneSite(parent,-side,n+1,g.siege.clones),true)
	child.merge({"bornAt":g.time,"child":true,"idlePhase":2.16+n},true)
	g.siege.clones.append(child)
	record(g,TWIN)
	burst(g,child,"twin",10)
	accent(r,1)

static func activate(r,e,mask,kind,boost):
	if e.hp<=0:return
	e.lastInk=mask
	e.empowered=boost
	r.Director.counter(r,e,kind)

static func impact(r,e,amount,source):
	var g=r.v_game
	if amount<=0 or not source:
		if e.get("empowered"):e.empowered=false
		if e.get("lastInk"):e.lastInk=0
		return
	if source in SOURCES:record(g,source,"damage",amount)
	if source=="焰芯火漆":e.lastInk=1
	if source in FIXED or source in [FIRE,STORM]:
		record(g,source,"damage",amount,source in FIXED)
	if e.get("empowered"):
		e.empowered=false
		record(g,FATE,"damage",amount*.5,false)
		burst(g,e,"critical",e.get("lastInk",1),amount)
		accent(r,3)
	if e.hp>0:
		if e.get("lastInk"):e.lastInk=0
		return
	var mask=e.get("lastInk",0)
	if source in ["餘燼","發條夜鶯","棄火風箱","透支稜鏡"]:mask=1
	if e.get("boss") or e.get("captain") or e.get("rare"):
		burst(g,e,"elite",mask if mask else 11)
		accent(r,2)
	elif mask:
		burst(g,e,"kill",mask)
		accent(r,0)
	if not (mask&1) or e.get("part") or not g.get("runes",{}).has("hell"):return
	var depth=e.get("chainDepth",0)
	if depth>=3:return
	if not g.has("cinders"):g.cinders=[]
	if g.cinders.size()<20:g.cinders.append([e.x,e.y,depth+1,g.time+.08])

static func tick(r):
	var g=r.v_game
	discharge(r)
	if g.get("inkFx") and g.time-g.inkFx[0][0]>.65:
		while g.inkFx and g.time-g.inkFx[0][0]>.65:g.inkFx.pop_front()
	if not g.hit and g.get("stormPeak"):g.stormPeak=0
	var flags=g.get("runes")
	if not flags:return
	var stage=floori(g.hit/30.)
	if flags.has("storm") and stage>g.get("stormPeak",0):
		var target=null
		for e in g.enemies:
			if e.hp>0 and not e.get("part") and (not target or e.y>target.y):target=e
		if target:
			g.stormPeak=g.get("stormPeak",0)+1
			record(g,STORM)
			accent(r,2)
			burst(g,target,"lightning",10)
			r.v_queueBattleSpell({"x":target.x,"y":0},target,"single",3,10,true,37)
			r.v_markImpact(target,10)
			target.lastInk=10
			r.v_strike(target,roundi(r.v_ordinaryHealth()*.70),"#cffbff",0,STORM)
	if not g.get("cinders"):return
	for j in 3:
		if not g.cinders or g.cinders[0][3]>g.time:break
		var v=g.cinders.pop_front()
		var spot={"x":v[0],"y":v[1]}
		record(g,FIRE)
		accent(r,0)
		burst(g,spot,"fire",1)
		r.v_queueBattleSpell(spot,spot,"pair",0,1,true,98)
		for e in r.v_nearbyEnemies(spot,98,6):
			if e.hp<=0:continue
			r.v_markImpact(e,1)
			e.lastInk=1
			e.chainDepth=v[2]
			r.v_strike(e,roundi(r.v_ordinaryHealth()*.27*(1.+r.v_affinityFor(0,e))),"#ff7734",0,FIRE)
			e.erase("chainDepth")

static func readout(g,name):
	var line=[]
	var state=status(g,name)
	if state:line.append(state)
	var entry=g.get("relicBook",{}).get(name,{})
	if name in FIXED:
		line.append("基傷 ×%.2f"%scale(g))
		if g.wave>=30:line.append("破防 %d/15"%mini(15,g.get("breaks",0)))
	if name==FATE:line.append("已就緒" if g.get("oneCount",0)==3 else "單張 %d/3"%g.get("oneCount",0))
	if name==STORM:line.append("%d/%d HIT"%[g.hit,(g.get("stormPeak",0)+1)*30])
	if name in [KEEP,"發條夜鶯"]:line.append("下一手就緒" if g.handsPlayed%3==2 else "進度 %d/3"%(g.handsPlayed%3))
	if entry:
		if entry.n:line.append("觸發 %d"%entry.n)
		elif not line:line.append("等待觸發")
		var labels={"damage":"傷害","mp":"回魔","hp":"回血","gate":"修城","money":"金幣","control":"控制","cards":"留牌","link":"連鎖","motif":"合奏"}
		for metric in labels:
			if entry.get(metric,0)>0:line.append(labels[metric]+" %d"%roundi(entry[metric]))
	elif not line:line.append("等待觸發")
	return "   ".join(line)

static func synergy(g,name,family):
	var pairs=[[FIRE,"焰芯火漆","發條夜鶯","棄火風箱","赤焰銘文"],["冰之書","水偶・寒鎖","潮汐水印","深潮銘文"],["深淵笑面","千面魔鏡","鴉羽王盾","夜星瓶"],[TWIN,"倍化術式","時輪刻印"],["無限魔雷陣","陷阱升級","倍化術式"],["元素力場發生裝置","戰塔","雙塔金橋","炮塔"],[FATE,"魔力泉源","連詠刻印"],[STORM,"連詠刻印","法術連擊"]]
	for group in pairs:
		if name not in group:continue
		for a in g.augments:
			if a.name!=name and a.name in group:return "呼應    "+a.name
	for a in g.augments.slice(0,3):
		if a.name!=name and family==preload("res://bazaar.gd").family(a.name):return "同槽條件    "+a.name
	return ""

# Track direct events separately from always-on changes. A linked slot is
# credited once for each link, not for every target in the area.
const PASSIVE=["擴充牌匣","空間牌庫","無限魔典","時輪刻印","連詠刻印","遊擊步法","聚能","元素導流器"]
const SOURCES=["戰塔","炮塔","焰芯火漆","晝夜雙面","群星手札","熔心界碑","萬絲交響曲","火偶・散焰","土偶・裂片","風偶・穿雲"]
const ITEMS=["時隙回卷","雷暴君主","赤焰地獄","禁忌雙生","逆轉命運"]
static func acquired(g,name):
	if name in PASSIVE:record(g,name)
	if name=="魔力泉源" or name=="護身藥囊":record(g,name)
	if name in ITEMS:
		g.relicName=name
		g.relicBeat=g.time
	if name==STORM:g.stormPeak=floori(g.hit/30.)

static func discharge(r):
	var g=r.v_game
	if g.get("relicBeat",-10.)<=g.get("lastChime",-10.):return
	g.lastChime=g.relicBeat
	accent(r,1)

static func ward(g,step):
	if step<=0:return
	var n=g.devices.levels.get("supply",0)
	if n>0:record(g,"城門補給站","gate",minf(step,n*(4 if g.gate-step<50 else 3)))

static func status(g,name):
	if name in PASSIVE:return "常駐"
	if name=="法術連擊":return "施法時有機會發動"
	if name=="沙塵暴":return "等待風土蛇"
	if name=="凝時沙漏" and (not g.devices.get("freezeReady") or g.devices.freezeReady<=g.time):return "已就緒"
	if name=="陷阱升級" and g.siege.deployCharges>0:return "已就緒"
	if name=="元素力場發生裝置" and (not g.get("zoneReady") or g.zoneReady<=g.time):return "已就緒"
	if name==TWIN and g.siege.get("cloneReady")!=null and g.siege.cloneReady<=g.time:return "已就緒"
	return ""

# A chord belongs to the rightmost lit socket, not the last augment owned.
# Resolve exactly once, never from a field tick, a copy or a summoned unit.
const FINISH=[0,1,0,1,1,2,2,0]
const MOTIFS=["裂印","遲奏","守誓"]
const GIFTS=["雷擊近城一敵，優先破盾","延遲一敵蓄力或射擊","修城 1 或回血 4"]
const FULL=["打碎一敵護盾，追加普通敵人基準生命 18% 雷擊。","延後一敵蓄力或下次射擊 0.9 秒，首領 0.35 秒。","每波最多修城兩次，每次 1 點。其餘改為回復 4 HP。"]

static func cadence(r,hits,cats):
	var g=r.v_game
	g.runePulse={"time":g.time,"slots":hits,"icons":[]}
	for slot in hits:g.runePulse.icons.append(g.augments[slot].iconIndex)
	if hits.size()==3:g.trios=g.get("trios",0)+1
	if hits.size()<2 or g.time<g.get("motifNext",0.):return
	var last=hits.back()
	if not cats or not cats.any(func(c):return c!=cats.back()):return
	var name=g.augments[last].name
	var effect=FINISH[cats.back()]
	var report=""
	if effect==2:
		if g.get("mendWave")!=g.wave:
			g.mendWave=g.wave
			g.mendCount=0
		if g.gate>0 and g.gate<100 and g.mendCount<2:
			var heal=minf(1.,100.-g.gate)
			g.gate+=heal
			g.mendCount+=1
			record(g,name,"gate",heal,false)
			report="城門 +1"
			burst(g,{"x":640.,"y":r.v_WALL_TOP-8},"mend",8)
		else:
			var heal=minf(4.,g.player.maxHp-g.player.hp)
			if heal<=0. or g.player.hp<=0:return
			g.player.hp+=heal
			record(g,name,"hp",heal,false)
			report="HP +%d"%ceili(heal)
			burst(g,g.player,"mend",8)
	else:
		var chosen=null
		var best=-INF
		for e in g.enemies:
			if e.hp<=0 or e.get("part"):continue
			var score=e.y
			if effect==0:
				if r._value(e.get("shield"))>0:score+=1000.
			else:
				if e.get("signal"):score+=2000.
				elif not e.get("shooter"):continue
				elif e.get("aimAngle")!=null:score+=1000.
			if score>best:
				best=score
				chosen=e
		if not chosen:return
		if effect==1:
			var pause=.35 if chosen.get("boss") else .9
			if chosen.get("signal"):
				chosen.signal.end+=pause
				chosen.signal.delay+=pause
			else:chosen.shot+=pause
			burst(g,chosen,"delay",2)
			record(g,name,"control",1,false)
			report="延遲 %s 秒"%pause
		else:
			var shatter=r._value(chosen.get("shield"))>0.
			if shatter:
				chosen.shield=0.
				chosen.warded=false
			var before=chosen.hp
			burst(g,chosen,"lightning",10)
			r.v_markImpact(chosen,10)
			chosen.lastInk=10
			r.v_strike(chosen,roundi(.18*r.v_ordinaryHealth()),"#ccdeff",0,MOTIFS[effect])
			var actual=clampf(before-chosen.hp,0.,before)
			record(g,name,"damage",actual,false)
			report=("破盾 · " if shatter else "")+"雷擊 %d"%roundi(actual)
	g.motifNext=g.time+(3. if hits.size()==3 else 5.)
	g.motifCount=g.get("motifCount",0)+1
	g.runePulse.coda=MOTIFS[effect]+"   "+report
	record(g,name,"motif",1,false)
