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
	return [1.,1.45,2.,2.9,4.,5.25][clampi(int(g.wave/10.),0,5)]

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
	if name in FIXED:line.append("基傷 ×%.2f"%scale(g))
	if name==FATE:line.append("已就緒" if g.get("oneCount",0)==3 else "單張 %d/3"%g.get("oneCount",0))
	if name==STORM:line.append("%d/%d HIT"%[g.hit,(g.get("stormPeak",0)+1)*30])
	if name in [KEEP,"發條夜鶯"]:line.append("下一手就緒" if g.handsPlayed%3==2 else "進度 %d/3"%(g.handsPlayed%3))
	if entry:
		if entry.n:line.append("觸發 %d"%entry.n)
		elif not line:line.append("等待觸發")
		var labels={"damage":"傷害","mp":"回魔","hp":"回血","gate":"修城","money":"金幣","control":"控制","cards":"留牌","link":"連鎖"}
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
