extends "res://painter.gd"

var focus=ColorRect.new()
var shots=Node2D.new()
var intensity=0.

func _ready():
	focus.mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus.show_behind_parent=true
	focus.material=ShaderMaterial.new()
	focus.material.shader=preload("res://focus.gdshader")
	focus.hide()
	add_child(focus)
	shots.material=ShaderMaterial.new()
	shots.material.shader=preload("res://hostile.gdshader")
	shots.draw.connect(draw_shots)
	add_child(shots)

func update_state(state):
	super.update_state(state)
	shots.queue_redraw()
	shots.visible=g.has("player")
	if not shots.visible or g.mode!="playing" or g.transition:
		intensity=0.
		shots.material.set_shader_parameter("focus",0.)
		focus.hide()
		return
	focus.position=Vector2(-app.margin,0)
	focus.size=Vector2(1280+app.margin*2,720)
	focus.material.set_shader_parameter("aspect",focus.size.x/720.)
	for node in [focus,shots]:
		node.material.set_shader_parameter("quiet",app.reduce)
		node.material.set_shader_parameter("clock",t if node==focus else floor(t*30.)/30.)

func _process(dt):
	if not g.has("player") or g.mode!="playing" or g.transition or app.screen=="ledger":return
	var target=1. if g.slow else 0.
	if intensity==target:return
	intensity=target if app.reduce else move_toward(intensity,target,dt/.18)
	focus.visible=intensity>0.
	focus.material.set_shader_parameter("strength",intensity)
	shots.material.set_shader_parameter("focus",intensity if not app.reduce else 0.)

func draw_shots():
	if not g.has("player"):return
	# Shared shader, one tiny oriented patch per shot. Vertex data encodes
	# element, available tail length, and a stable phase per projectile.
	for a in g.bullets:
		var r=a[2]
		var age=t-a[5] if a.size()>5 else 1.
		shots.draw_set_transform(Vector2(a[0],a[1]),a[4])
		shots.draw_texture_rect(app.glow,Rect2(-11.5*r,-3.5*r,15.*r,7.*r),false,Color(a[3]/3.,clampf(age*4.4,0.,1.),fposmod(a[4]*7.,1.),1.))
	shots.draw_set_transform(Vector2.ZERO)

func forecast(p,angle,offsets,u,boss):
	var near=35. if boss else 23.
	var far=(102. if boss else 70.)*(.89+.11*u)
	for off in offsets:
		var d=Vector2.from_angle(angle+off)
		var n=d.orthogonal()
		var end=p+d*far
		var head=p+d*near
		var ember=Color(1.,.48+.37*u,.15+.39*u,.66+.34*u)
		line(head,end,Color(.21,.066,.05,.44),3.3)
		line(head,end,Color(1.,.51,.22,.64),1.25)
		line(head,head.lerp(end,u),ember,1.8)
		draw_colored_polygon(PackedVector2Array([end+d*3.,end-d*6.+n*2.8,end-d*4.,end-d*6.-n*2.8]),ember)
		if not app.reduce:glint(end,6.+u*4.,Color(1.,.42,.12,u*.59))

func charge_art(e):
	var p=Vector2(e[0],e[1])
	var angle=e[12]
	var u=e[18] if e.size()>18 else 0.
	var id=int(e[2])
	var burst=e[11]>=0. and e[11]<.21
	if e.size()>21 and e[21].get("siegingGate"):return
	if angle==null and not burst and u==0.:return
	var tint=pigment(1<<int(e[9]))
	var d=Vector2.from_angle(angle if angle!=null else (e[20] if e.size()>20 else PI/2))
	var origin=p+Vector2.UP*e[3]*1.27
	if id==1:origin=p+Vector2(signf(d.x) if absf(d.x)>.01 else 1.,-4.4)*e[3]*.39+d*1.56*e[3]
	if id==7:origin+=Vector2(.91,-.82*u)*e[3]
	if id==11:origin+=Vector2.UP*e[3]*.46
	if burst:
		var a=e[11]/.21
		var energy=1.-a
		glint(origin,26.+12.*a,Color(tint,energy))
		if id==11:
			for i in 2:
				draw_arc(origin+d*(9.+15*i)*a,9.+a*(22.+i*9),d.angle()-1.12,d.angle()+1.12,22,Color("b3faff",energy*.86),1.85,true)
		if e.size()>20 and id in [1,5,7,11,12,13] and a<.58 and id!=7:
			line(origin,p+d*e[11]*210,Color(tint,.7*energy),2.6)
			line(origin,p+d*e[11]*210,Color(1.,.97,.84,.88*energy),1.1)
	if u>0.:
		glint(origin,10.+e[3]*1.1*u,Color(tint,.27+.6*u))
		if not app.reduce:
			for j in (7 if e[7] else 4):
				var ray=Vector2.from_angle(j*2.4+u*2.75)
				var mote=origin+ray*(1.-u)*e[3]*1.3
				line(mote,mote+ray*4,Color(tint,.27+u*.72),1.55)
		glint(origin,3.+u*7.,Color(1.,.98,.9,.85))
	if angle!=null and e.size()>19:
		forecast(p,angle,e[19],u,e[7] and e[19].size()>3)

func mortar(a):
	var p=Vector2(a[0],a[1])
	var u=clampf(1.-a[3]/1.08,0.,1.)
	var start=Vector2(a[4],a[5])+Vector2(13,-24)
	var c=pigment(1<<int(a[6])) if a.size()>6 else AQUA
	warn(p,a[2],u)
	if a.size()>7 and a[7]:
		var w=sin(t*12.) if not app.reduce else .25
		glint(p,58,Color(1.,.22,.04,.48+.17*w))
		for side in [-1,1]:
			var tip=p+Vector2(side*(42.-u*20.),0)
			draw_polyline(PackedVector2Array([tip+Vector2(side*8,-7),tip,tip+Vector2(side*8,7)]),GOLD,2.4,true)
		label("攻城",p.x-45,p.y-48,90,15,Color("ffcd95"))
	ring(p,a[2]*(1.-u),Color(1.,.77,.34,.96),1.7)
	if u<=0.:return
	var point=start.lerp(p,u)+Vector2.UP*110.*sin(PI*u)
	var tangent=p-start-Vector2.DOWN*110.*PI*cos(PI*u)
	shadow(start.lerp(p,u),6.+3.*sin(PI*u))
	if not app.reduce:
		for j in range(1,10):
			var v=maxf(0.,u-j*.011)
			var crest=start.lerp(p,v)+Vector2.UP*110.*sin(PI*v)
			var offset=tangent.normalized().orthogonal()*sin(j*.67+t*18.)*j*.74
			for side in [-1,1]:
				glint(crest+side*offset,10.-.48*j,Color(c,.8-.068*j))
	glint(point,18.,Color(c,.69))
	tile("volume-"+str(1<<int(a[6])),6,5,int(u*28.),point,37.,34.,Color.WHITE,tangent.angle())
	draw_circle(point,6.5,Color("21182c"))
	draw_circle(point,5.7,c)
	draw_circle(point+Vector2(-1,-1),3.6,IVORY)
	draw_arc(point,8.,t*11.,t*11.+4.25,23,Color("ffd483"),1.75,true)

func _draw():
	if not g.has("player"):return
	for f in g.floaters:
		var u=(t-f[4])/.62
		label(str(f[2]),f[0]-50,f[1]-26-u*41,100,17,Color(IVORY,1-u))
	for a in g.ghosts:
		var p=Vector2(a.x,foot_y(a.y)-15)
		var u=echo_gate(p,t-a.fadeAt,true)
		tile("apprentice-action",8,4,int(a.facing)+8*int(u*3.),p+Vector2.UP*(20+18*u),78,78,Color(.56,.85,1.,1.-u))
	for a in g.clones:actor(a,int(g.role),true)
	actor(g.player,int(g.role))
	wall_lip()
	if g.shield or g.guard>0:
		ring(Vector2(g.player[0],g.player[1]-15),36,AQUA,2.2)
	if g.hurt>0:draw_rect(Rect2(0,0,1280,720),Color(1,.2,.1,g.hurt*1.6),false,22)
	if g.aim:
		aim_art()
	if g.placing:
		if g.wall:
			var p=Vector2(g.placing[0],g.placing[1])
			var sim=app.driver.rules
			p.y=clampf(p.y,sim.v_WALL_TOP*.5,sim.v_WALL_TOP-8)
			draw_rect(Rect2(sim.v_LEFT,sim.v_WALL_TOP*.5,sim.v_RIGHT-sim.v_LEFT,sim.v_WALL_TOP*.5),Color("70fbd20e"))
			draw_dashed_line(Vector2(sim.v_LEFT,sim.v_WALL_TOP*.5),Vector2(sim.v_RIGHT,sim.v_WALL_TOP*.5),AQUA,1.2,8)
			box(Rect2(p-Vector2(200,8),Vector2(400,16)),Color("ffda882a"),AQUA if g.placing[2] else RED)
		else:
			for a in g.placing:mine_route(Vector2(a[0],a[1]))
	for e in g.enemies:charge_art(e)
	var data=app.driver.rules.v_game
	if data:
		hazards(data)
		signals(data)
		if g.role==3:tactics(data.siege)
		for pending in data.get("volley",[]):
			if pending.due<=t or pending.due-t>.26 or pending.e.hp<=0:continue
			if app.driver.rules.v_blinded(pending.e) or app.driver.rules.v_stunned(pending.e):continue
			forecast(xy(pending.e),pending.angle,app.driver.rules.followup_offsets(pending.e),1.-(pending.due-t)/.26,pending.e.get("boss",false))
	for a in g.mortars:mortar(a)

func aim_art():
	var a=g.aim
	var pos=Vector2(a[0],a[1])
	var angle=a[2]
	var reach=a[3]
	var size=a[4]
	var col=AQUA if a[7] else RED
	var fill=Color(col,.19)
	var at=Vector2(a[5],a[6])
	if g.type in ["royal","flush"] or g.castName=="沙塵暴":
		draw_rect(Rect2(app.driver.rules.v_LEFT,22,app.driver.rules.v_RIGHT-app.driver.rules.v_LEFT,450),fill)
		draw_rect(Rect2(app.driver.rules.v_LEFT,22,app.driver.rules.v_RIGHT-app.driver.rules.v_LEFT,450),col,false,2)
	elif g.type=="four":
		for i in 4:
			var w=size*(2.1-.4*i)
			var band=Rect2(pos.x-w,pos.y-324-i*50,w*2,48)
			draw_rect(band,fill)
			draw_rect(band,col,false,2)
	elif g.type=="house":
		var points=PackedVector2Array([pos])
		for j in 33:points.append(pos+Vector2.from_angle(angle+size*(j/16.-1))*reach)
		draw_colored_polygon(points,fill)
		points.append(pos)
		draw_polyline(points,col,2,true)
	else:
		for off in ([-.32,0,.32] if g.type=="triple" else [0.]):
			var pts=PackedVector2Array()
			for j in 33:
				var u=j/32.
				pts.append(pos+Vector2(reach*u,65*sin(u*TAU) if g.type=="straight" else 0).rotated(angle+off))
			draw_polyline(pts,fill,size*2,true)
			draw_polyline(pts,col,1.7,true)
	if g.type not in ["four","flush","royal"] and g.castName!="沙塵暴":ring(pos,reach,Color(col,.42))
	ring(at,10,col,2)


# Read live, game-time windups. A moving caster must not drag a locked lane
# or redirect a shell. These marks are drawn above all ambient spell layers.
func xy(v):
	return Vector2(v.x,v.y)

func warn(p,r,u,color=Color("ff9941")):
	draw_circle(p,r,Color(color,.105))
	ring(p,r,Color(color,.52),1.1)
	if u>0:draw_arc(p,r,-PI*.5,-PI*.5+TAU*minf(u,1),44,color,2.6,true)

func lane(source,reflector,x,half_width,u):
	var sim=app.driver.rules
	var top=Vector2(x,sim.v_WALL_TOP)
	var bottom=Vector2(x,sim.v_WALL_BOTTOM)
	if reflector:
		line(source,xy(reflector),Color("92faffaf"),2)
		line(xy(reflector),top,Color("cbffffc9"),2)
	line(top,bottom,Color("ff812237"),2*half_width)
	for side in [-1,1]:
		var off=Vector2(half_width*side,0)
		line(top+off,bottom+off,Color("ffb456d9"),1.5)
	line(top,top.lerp(bottom,u),GOLD,2)

func part_warning(e,p):
	var u=clampf((t-e.start)/maxf(.001,e.until-e.start),0,1)
	if e.part in ["hive","root"] and e.get("owner"):
		var owner=xy(e.owner)
		line(owner,p,Color("ecc380") if e.part=="hive" else Color("b28d56"),2 if e.part=="hive" else 6)
		if e.part=="root" or e.get("arrived"):warn(p,30,u)
		if e.part=="root":glint(owner.lerp(p,clampf((t-e.start)/2.2,0,1)),22,GOLD)
	if e.part=="pod":
		if u<.16:warn(p,24,u/.16)
		var track=PackedVector2Array([p])
		for j in range(1,17):track.append(xy(app.driver.rules.v_podPoint(e,u+(1-u)*j/16.)))
		draw_polyline(track,Color("ffb756aa"),2,true)
	elif e.get("to"):line(p,xy(e.to),Color("ffcb8569"),1.4)

func hazards(data):
	var sim=app.driver.rules
	for s in data.get("icicles",[]):
		if t<s.start or t>=s.at or not s.target:continue
		var u=clampf((t-s.start)/(s.at-s.start),0,1)
		var impact=xy(s.target)+Vector2.UP*12
		var ice=impact+Vector2(s.side*32,-99)*(1.-u*u)
		glint(impact,24,Color("66bfff",.21+.43*u*u))
		if not app.reduce:
			tile("volume-2",6,5,int(29*u),ice,39,51,Color(1,1,1,minf(1,u*5)),s.side*.31)
			line(ice,ice+Vector2(s.side*9,-28),Color("b4f3ff"),3.3)
	for e in data.enemies:
		var p=xy(e)
		if e.get("prayer"):warn(p,145,1.-(e.prayer.end-t)/1.6,AQUA)
		if e.get("fuse"):warn(p,83,1.-(e.fuse-t)/1.8)
		if e.get("dashAt") and t<e.dashAt and e.dashAt-t<.7:warn(p,30,1.-(e.dashAt-t)/.7)
		if e.skin<14:continue
		if e.get("part"):
			part_warning(e,p)
			continue
		if e.get("switchAt") and e.switchAt>t:glint(Vector2(e.lane,e.y+45),18,GOLD)
		var a=e.get("telegraph")
		if not a:continue
		var u=clampf((t-a.start)/maxf(.001,a.at-a.start),0,1)
		if a.get("gills"):
			for b in a.gills:
				if b.get("done") or b.charge>=e.maxHp*.06:continue
				glint(xy(b),37,Color("72f4f9"))
				warn(xy(b),24,b.charge/(e.maxHp*.06),AQUA)
				lane(xy(b),b.column,b.target,48,u)
		elif a.get("column") and not a.get("bite"):lane(p,a.column,a.x,32,u)
		elif e.skin==24:
			var path=PackedVector2Array()
			for j in 25:path.append(xy(sim.v_bellPoint(a,a.at+j*1.12/24.)))
			draw_polyline(path,Color("fd832d33"),71)
			draw_polyline(path,Color("ffc274"),2,true)
			var bell=xy(sim.v_bellPoint(a,t))
			var joint=p-Vector2(a.sign*e.radius,e.radius)
			for side in [-1,0,1]:line(joint+Vector2(side*16,0),bell,Color("ffebbbbe"),1.5)
			glint(bell,36,Color("ff9944b0"))
			app.flight.stamp(self,11,bell-Vector2(0,9),54,1)
		elif a.get("columns"):
			for i in range(int(a.get("step",0)),a.columns.size()):
				var x=a.columns[i]
				if e.skin==32:warn(Vector2(x,a.y-44+i*33),32,(t-a.start)/(a.at+.22*i-a.start))
				else:lane(p,null,x,15 if e.skin==17 else 20,u)
		elif e.skin==30:line(p,xy(a),Color("dc9a48"),3+u*3)
		elif e.skin==21 or a.get("bite"):warn(p,70,u)
		elif e.skin in [23,31,29]:
			line(xy(a.shell) if a.get("shell") else p,xy(a),Color("ffb1589c"),2)
			warn(xy(a),47 if e.skin==31 else 40,u)
		elif e.skin==37:
			if not a.get("pod"):line(p,Vector2(a.x,sim.v_WALL_TOP),Color("f99758b0"),6)
			else:
				for i in [-1,0,1]:warn(Vector2(clampf(a.x+i*123,sim.v_LEFT,sim.v_RIGHT),sim.v_WALL_BOTTOM),25,u)
		elif e.skin==36:
			for i in [-1,1]:line(p,Vector2(a.x+i*110,sim.v_WALL_TOP),Color("ffc958c9" if i==1 or a.half else "ecd29439"),3)
		else:glint(p,36,Color(pigment(1<<int(e.element)),.56+u*.3))

# Occlude the boots only at the near battlement. Use the same source
# projection as world.gd, leaving banner cloth on the animated pass.
func wall_lip():
	var world=app.layers[0]
	var tex=world.landscape
	if not tex:return
	var px=tex.get_width()/1280.
	for i in 17:
		var x=120.+i*64.
		var d=absf(x+32.-640.)
		var y=609. if d>80. else (598. if d<45. else 605.)
		var h=636.-y
		var sy=493.+(y-510.)*112./126.
		draw_texture_rect_region(tex,Rect2(x,y,64.,h),Rect2(x*px,sy*px,64.*px,h*px*112./126.))

func mine_route(site):
	var r=app.driver.rules
	var prev=Vector2(g.player[0],foot_y(g.player[1])-31.)
	var next={"x":site.x,"y":site.y}
	while next:
		var p=xy(next)
		var after=r.v_bouncePoint(next)
		var col=GOLD if after else AQUA
		var path=PackedVector2Array()
		for j in 17:
			var u=j/16.
			path.append(prev.lerp(p,u)+Vector2(18.*sin(PI*u),-10.*sin(PI*u)))
		draw_polyline(path,Color(col,.72),1.8,true)
		glint(p,20,col)
		ring(p,12 if after else 30,col,1.7)
		if after:line(p+Vector2(-5,1),p+Vector2(0,-5),IVORY,2.)
		prev=p
		next=after

func signals(data):
	var p=Vector2(g.player[0],foot_y(g.player[1])-22.)
	var age=t-data.get("levelGlowAt",-4.)
	if age<1.2:
		var k=1.-age/1.2
		glint(p+Vector2.UP*19,68,Color(GOLD,.85*k))
		if not app.reduce:
			for j in 13:
				var a=j*2.4+age*3.
				var q=p+Vector2(30.*cos(a),9.*sin(a)-75.*fposmod(age*.96+j*.4,1.))
				line(q,q+Vector2.UP*(4.+k*17.),Color(GOLD,k*.83),1.5)
				glint(q,8.,Color(IVORY,k))
	var charged=t-data.get("clearedAt",-2.)
	if charged<.45:
		var u=charged/.45
		var c=Color(AQUA,(1.-u)*.74)
		var y=468.-430.*(1.-pow(1.-u,3.)) if not app.reduce else 462.
		line(Vector2(145,y),Vector2(1135,y),c,1.9)
		for x in range(160,1130,74):glint(Vector2(x,y),17,c)
	if data.devices.get("glassEnd",0.)>t:
		for shot in data.bullets:
			if shot.get("freezeUntil",0.)<=t:continue
			var q=xy(shot)
			draw_arc(q,12,t*2.,t*2.+TAU,6,AQUA,2.,true)
			glint(q,16,Color(AQUA,.6))

func tactics(s):
	var preview=g.aim!=null and not g.aim.is_empty()
	if not preview and (s.focusUntil<=t or not s.get("focusPoint")):return
	var p=Vector2(g.aim[5],g.aim[6]) if preview else xy(s.focusPoint)
	var sim=app.driver.rules
	var target=sim.v_nearest({"x":p.x,"y":p.y},sim.v_game.enemies,100 if sim.v_trained("lock") else 80) if preview else s.get("focusEnemy")
	var lane_order=(not target and not sim.v_nearest({"x":p.x,"y":p.y},s.units,30) and g.type not in ["flush","royal"] and g.castName!="沙塵暴") if preview else s.get("laneOrder")
	if target and target.hp>0:p=xy(target)
	var top=INF
	var last=0.
	for unit in s.units:
		var a=xy(unit)
		if not preview and lane_order and not unit.get("guardLane"):continue
		if a.distance_to(p)>g.towerReach:continue
		var c=Color(AQUA if lane_order else GOLD,.74 if preview else .48)
		draw_dashed_line(a+Vector2.UP*13,p,c,1.6,7.)
		ring(a,22,c)
		top=minf(top,maxf(24.,a.y-g.towerReach))
		last=a.y
	if top==INF:return
	if lane_order:
		var rect=Rect2(p.x-52,top,104,last-top)
		draw_rect(rect,Color(AQUA,.07))
		draw_rect(rect,Color(AQUA,.45),false,1.)
	else:ring(p,21,Color(GOLD,.85),1.9)
