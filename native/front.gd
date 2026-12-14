extends "res://painter.gd"

func _draw():
	if not g.has("player"):return
	for f in g.floaters:
		var u=(t-f[4])/.62
		label(str(f[2]),f[0]-50,f[1]-26-u*41,100,17,Color(IVORY,1-u))
	for a in g.ghosts:
		var fade=clampf(1-(t-a.fadeAt)/.5,0,1)
		tile("apprentice-action",8,4,a.facing,Vector2(a.x,a.y-16-23*(1-fade)),78,78,Color(.56,.85,1,fade))
	for a in g.clones:actor(a,int(g.role),true)
	actor(g.player,int(g.role))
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
			for a in g.placing:
				var v=Vector2(a[0],a[1])
				line(Vector2(g.player[0],g.player[1]-30),v,Color(AQUA,.6),1.7)
				ring(v,30,AQUA)
	for e in g.enemies:
		var p=Vector2(e[0],e[1])
		if e[12]!=null:line(p,p+Vector2.RIGHT.rotated(e[12])*540,Color("ffab619a"),1.3)
	var data=app.driver.rules.v_game
	if data:hazards(data)
	for a in g.mortars:
		var p=Vector2(a[0],a[1])
		danger(p,a[2],a[3])
		var u=clampf(1-a[3]/1.08,0,1)
		draw_circle(Vector2(a[4],a[5]).lerp(p,u)+Vector2.UP*100*sin(PI*u),7,Color("ff995a"))
	for a in g.bullets:
		var p=Vector2(a[0],a[1])
		var vec=Vector2.RIGHT.rotated(a[4])
		var hue=pigment(1<<int(a[3]))
		var rr=a[2]+1.4
		var tail=p-vec*rr*2
		var side=vec.orthogonal()
		tile("volume-"+str(1<<int(a[3])),6,5,int(t*30)%30,tail,rr*6,rr*5,Color(1,1,1,.83),vec.angle())
		match int(a[3]):
			1:line(tail-vec*7,tail+vec*7,Color("83e1ff"),4)
			2:draw_colored_polygon(PackedVector2Array([p,tail+side*4,tail-vec*8,tail-side*4]),hue)
			3:
				for signum in [-1,1]:
					line(p,tail+side*signum*7,Color("b3ffdd"),2)
		line(p-vec*24,p,Color("fa4f2777"),5)
		line(p-vec*14,p,Color(hue,.94),3)
		draw_circle(p,rr+2.2,Color("491233"))
		draw_circle(p,rr+1,Color("ff633d"))
		draw_circle(p,rr*.74,hue)
		draw_circle(p,rr*.38,Color("fffad7"))

func danger(p,r,u):
	draw_circle(p,r,Color("f95a1a26"))
	ring(p,r,Color("ff7732"),2)
	ring(p,r*clampf(1.-u/1.8,.01,1),Color("ffcd67"),2.3)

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
			tile("flight-se",4,3,11,bell-Vector2(0,9),54,54,Color.WHITE,0,20)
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
