extends "res://painter.gd"

var motion=preload("res://enemy_motion.gd").new()
var backdrop=Node2D.new()
var details=Node2D.new()
var landscape:Texture2D
var arrivals:Array[Vector3]=[]
var aperture:Rect2
var breach=ColorRect.new()
var fold=ColorRect.new()
var map_id=-1
var previous_wing=-1.

# Doorway outline, rise of the flanks, luminous core and its chapter material.
# Floor depths and origins come from the same immutable profiles as the spawns.
const Mouth=preload("res://ingress.gd")
const RIFTS=Mouth.RIFTS
func _ready():
	for node in [backdrop,details,breach]:
		node.show_behind_parent=true
		node.visible=false
		add_child(node)
	breach.mouse_filter=Control.MOUSE_FILTER_IGNORE
	breach.material=ShaderMaterial.new()
	breach.material.shader=preload("res://breach.gdshader")
	details.material=ShaderMaterial.new()
	details.material.shader=preload("res://rampart.gdshader")
	fold.show_behind_parent=true
	fold.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fold.material=ShaderMaterial.new()
	fold.material.shader=preload("res://fold.gdshader")
	fold.hide()
	add_child(fold)
	backdrop.draw.connect(draw_landscape)
	details.draw.connect(draw_details)

# Cache draw commands for piecewise-linear stretches of the original art.
# Pixel shaders need only cover the top seam, side scenery and actual flags.
func draw_landscape():
	if not landscape:return
	var cuts=[112,140,427,510,636,720]
	var heights=[112.,140.,410.,493.,605.,605.+84.*115./126.]
	var scale_px=landscape.get_width()/1280.
	for i in cuts.size()-1:
		var screen=Rect2(0,cuts[i],1280,cuts[i+1]-cuts[i])
		var source=Rect2(0,heights[i]*scale_px,landscape.get_width(),(heights[i+1]-heights[i])*scale_px)
		backdrop.draw_texture_rect_region(landscape,screen,source)

func draw_details():
	if not landscape:return
	var w=previous_wing
	details.draw_texture_rect(landscape,Rect2(-w,0,1280+2*w,112),false)
	if w>0:
		for start in [-w,1237.]:
			details.draw_texture_rect(landscape,Rect2(start,112,w+43.,608),false)
	for x in [251,460,797]:
		details.draw_texture_rect(landscape,Rect2(x-38,615,76,88),false)
	if map_id==0:details.draw_texture_rect(landscape,Rect2(1032,237,74,78),false)

# The approach slopes towards the viewer. Sample the full outer row at the
# feet of the rearmost pack, including the body inset and row staggering.
static func gate_rect(rules,chapter:int)->Rect2:
	return Mouth.gate_rect(rules,chapter)
static func gate_y(rect:Rect2,chapter:int,x:float)->float:
	return Mouth.gate_y(rect,chapter,x)

func update_state(state):
	super.update_state(state)
	update_terrain()
	if not backdrop.visible or app.reduce:
		arrivals.clear()
		return
	for i in range(arrivals.size()-1,-1,-1):
		var age=t-arrivals[i].z
		if age<0 or age>.46:arrivals.remove_at(i)
	for entry in app.driver.rules.ground_entries:
		arrivals.append(entry)

func update_terrain():
	backdrop.visible=g.has("player")
	details.visible=backdrop.visible
	breach.visible=backdrop.visible
	fold.visible=backdrop.visible and g.transition!=null and not app.reduce
	if fold.visible:
		var step=int(g.transition.chapter)
		fold.position=Vector2(-app.margin,0)
		fold.size=Vector2(1280+2*app.margin,465)
		fold.material.set_shader_parameter("age",g.transition.elapsed)
		fold.material.set_shader_parameter("aspect",fold.size.x/465.)
		fold.material.set_shader_parameter("style",[0,0,1,2,0,1][step])
		fold.material.set_shader_parameter("rune",Color(RIFTS[step][2]))
	if not backdrop.visible:return
	if map_id!=int(g.map) or previous_wing!=app.margin:
		if map_id!=int(g.map):arrivals.clear()
		map_id=int(g.map)
		previous_wing=app.margin
		landscape=app.texture(MAPS[map_id])
		details.material.set_shader_parameter("wing",app.margin)
		details.material.set_shader_parameter("chapter",map_id)
		details.material.set_shader_parameter("units_per_height",1280.*landscape.get_height()/landscape.get_width())
		details.material.set_shader_parameter("chapter_map",landscape)
		backdrop.queue_redraw()
		details.queue_redraw()
		var style=RIFTS[map_id]
		aperture=gate_rect(app.driver.rules,map_id)
		breach.position=aperture.position
		breach.size=aperture.size
		breach.material.set_shader_parameter("span",aperture.size)
		breach.material.set_shader_parameter("depth",style[0])
		breach.material.set_shader_parameter("flank",style[1])
		breach.material.set_shader_parameter("chapter",map_id)
		breach.material.set_shader_parameter("core",Color(style[2]))
		breach.material.set_shader_parameter("aura",Color(style[3]))
	details.material.set_shader_parameter("still",app.reduce)
	details.material.set_shader_parameter("clock",t)
	breach.material.set_shader_parameter("clock",0. if app.reduce else t)
	var pressure=app.driver.rules.v_game.get("pressure")
	var arrival=pressure.get("lastArrival") if pressure else null
	var pulse=0. if arrival==null or app.reduce else 1.-smoothstep(.0,.55,t-arrival)
	breach.material.set_shader_parameter("arrival",pulse)

func draw_arrivals():
	if arrivals.is_empty():return
	var aura=Color(RIFTS[map_id][3])
	var core=Color(RIFTS[map_id][2])
	for event in arrivals:
		var foot=Vector2(event.x,event.y)
		var u=clampf((t-event.z)/.46,0.,1.)
		var strength=1.-smoothstep(.08,1.,u)
		var start=Vector2(foot.x,gate_y(aperture,map_id,foot.x))
		var sign_x=signf(foot.x-640.)
		var split=PackedVector2Array([start, start.lerp(foot,.27)+Vector2(6*sign_x,0),start.lerp(foot,.69)-Vector2(4*sign_x,0),foot])
		if absf(start.y-foot.y)>4:
			draw_polyline(split,Color(aura,.5*strength),5.*strength,true)
			draw_polyline(split,Color(core,.82*strength),1.35,true)
		glint(foot,28.+u*16.,Color(aura,.64*strength))
		draw_set_transform(foot,0.,Vector2(1.,.28))
		draw_arc(Vector2.ZERO,11.+21.*u,.2,PI-.2,15,Color(core,.85*strength),1.8,true)
		draw_set_transform(Vector2.ZERO)

func _draw():
	if not g.has("player"):return
	atmosphere()
	draw_arrivals()
	for x in [108,362,895,1174]:
		var flame=Vector2(x,484)
		glint(flame,55+sin(t*6+x)*4,Color("f59b503f"))
		tile("volume-1",6,5,int(30*t+x)%30,flame+Vector2.UP*9,24,40,Color(1,1,1,.86))
	if g.gateFlash<.46:glint(Vector2(640,673),96,Color(1,.36,.10,1-g.gateFlash/.46))
	var data=app.driver.rules.v_game
	if data and data.get("inkFx"):ink_effects(data)
	if data:
		frontier_ground(data)
		fence(data.siege)
		fields(data)
	for i in g.towers.size():
		var a=g.towers[i]
		var tower=data.siege.towers[i]
		var pos=Vector2(a[0],a[1])
		var hurt=t-tower.get("hitAt",-4.)<.20
		if a[2]=="cannon":
			tile("emplacements",4,1,0,pos+Vector2.UP*4,54)
			turret_head(pos,a[4],a[5],true)
		else:
			var frame=0
			if tower.get("aiming") and tower.next-t<.35:frame=2 if tower.next-t<.16 else 1
			var age=t-tower.get("firedAt",-3.)
			if age<.28:frame=3 if age<.1 else 4
			tile("watchtower",4,2,5 if hurt else frame,pos+Vector2.UP*12,65)
		if hurt:glint(pos,33,Color("ffb17eaa"))
		bar(pos+Vector2.DOWN*16,38,3,a[3],AQUA)
	if data:
		for d in data.drops:
			var gear=d.get("gear")
			var lift=sin(minf(1,d.get("age",0.)/.35)*PI)*8+2*sin(t*5+d.x*.01)
			var at=Vector2(d.x,d.y-7-lift)
			var w=34 if gear else 17
			if d.get("flight"):
				glint(at,w,Color("a4ffe486"))
				for i in 3:draw_circle(at+Vector2.from_angle(t*3+i*TAU/3)*w*Vector2(.68,.46),1.5,IVORY)
			else:shadow(Vector2(d.x,d.y+4),w*.34)
			if gear:
				var meta={}
				app.driver.rules.v_setGearArt(meta,gear)
				line(at+Vector2(-9,12),at+Vector2(9,12),Color(app.driver.rules.v_gearColors.get(gear.get("rarity"),"#ffcc77")),2)
				draw_equipment(meta.icon,meta.treasury,meta.relic,at,w)
			else:tile("loot-relics",4,4,15 if d.get("reward") or not d.get("gold") else 14,at,w)
	if data:
		relics(data)
		fallen(data.siege)
	for u in g.units:unit_art(u)
	for e in g.enemies:
		var pos=Vector2(e[0],e[1])
		var size=e[3]*4.15
		var id=int(e[2])
		if e[8]:
			var pose_clock=motion.sample_time(t)
			tile("volume-"+str(1<<int(e[9])),6,5,roundi(30*pose_clock)%30,pos,58)
			ring(pos,19,RED)
			continue
		var slot=app.driver.rules.v_wingIds.find(id)
		var tint=Color(1.52,1.25,1.18) if e[6] else Color.WHITE
		if e.size()>21:
			var unit=e[21]
			if unit.has("joltAt") and t-unit.joltAt<.23:
				var strength=(1.-(t-unit.joltAt)/.23)*unit.jolt
				var hue=pigment(unit.joltMask)
				glint(pos+Vector2.UP*e[3],size*.83,Color(hue,.43*strength))
				tint=tint.lerp(hue.lightened(.5),strength*.39)
			elif e[7]:
				glint(pos+Vector2.UP*e[3],size*.75,Color(pigment(1<<int(e[9])),.21))
		if slot>=0:
			app.flight.draw(self,slot,e,pos,tint)
		else:motion.draw(self,e,pos,tint)
		if e.size()>21:status_marks(e,pos)
		if e.size()>21 and e[21].has("formation"):squad_signal(e[21],pos)
		if e[14]:ring(pos-Vector2(0,9),size*.36,Color("a3cdf2ac"))
		if e[4]<.999 or e[7]:
			bar(pos+Vector2(0,maxf(17-pos.y,-size*.7)),size*.65,4 if e[7] else 3,e[4],GOLD if e[7] else RED)

func unit_art(u):
	var p=Vector2(u[0],u[1])
	var unit=u[15] if u.size()>15 else {}
	var c=pigment(u[2])
	if int(g.role)==1:
		p.y=foot_y(p.y)
		var dir=int(u[4])%8
		var advanced=int(u[2]) not in [1,2,4,8]
		var frame=4*mini(dir,8-dir)+int(u[11])+20*((2 if advanced else 0)+(1 if u[9]<.24 else 0))
		var side=-1. if p.x<g.player[0] else 1.
		var pulse=0. if app.reduce else sin(t*3.+dir)
		var start=Vector2(g.player[0]+side*9.,foot_y(g.player[1])-35+side*3.*pulse)
		var end=p+Vector2.UP*19
		var curve=PackedVector2Array()
		var pull=5.+minf(11.,start.distance_to(end)*.037)+3.*pulse
		for k in 9:
			var f=k*.125
			curve.append(start.lerp(end,f)+Vector2.DOWN*(pull*4.*f*(1.-f)))
		draw_polyline(curve,Color(c,.87 if u[13] else .34),1.8 if u[13] else 1.,true)
		if u[13] and not app.reduce:
			var v=fposmod(t*1.4+dir*.21,1.)
			glint(start.lerp(end,v)+Vector2.DOWN*(pull*4.*v*(1.-v)),9.,Color(c,.91))
		shadow(p,11)
		glint(p-Vector2(0,13),26,Color(c,.32))
		var kick=sin(u[9]*PI/.30)*4. if u[9]>=0 and u[9]<.3 else 0.
		var center=p+Vector2(0,-22+sin(t*6+dir)*2)-Vector2.UP.rotated(dir*PI/4.)*kick
		var size=58 if advanced else 54
		if u[10]:
			var step=int(u[12]*2)%8
			tile("puppet-gait",20,32,frame%20+(int(frame/20)*8+step)*20,center,-size if dir>4 else size,size)
		else:tile("puppet-directions",20,4,frame,center,-size if dir>4 else size,size)
		if u[13]:glint(center,17.+sin(t*13)*3,Color(c,.78))
	elif g.role==2:
		if u[6] and unit.get("flight"):
			var f=unit.flight
			var progress=clampf((t-f.release)/f.duration,0.,1.)
			shadow(Vector2(p.x,lerpf(f.y,unit.y,progress)),11.-4.*sin(progress*PI))
		if not u[6]:
			draw_circle(p,u[5],Color(c,.035))
			ring(p,u[5],Color(c,.28))
		tile("rune-snare",4,2,int(t*10)%8,p,43,43,Color(c.lerp(Color.WHITE,.68)),t*5 if u[6] else 0.0)
	else:
		if unit.get("toss") and t-unit.placed<.32 and not app.reduce:
			var k=clampf((t-unit.placed)/.32,0.,1.)
			var q=Vector2(unit.toss.x,unit.toss.y).lerp(p,k)
			shadow(q,11.+8.*k)
			tile("emplacements",4,1,2,q-Vector2.UP*(-34.*sin(PI*k)-8.),45+15*k,0,Color.WHITE,.35*(1.-k))
			return
		if u[8]>0:
			draw_circle(p-Vector2(0,12),31,Color("85ede122"))
			ring(p-Vector2(0,12),31,Color("bcfbe979"))
		tile("emplacements",4,1,2,p-Vector2(0,8),60)
		turret_head(p,u[7],u[9],false)
		glint(p-Vector2(0,9)+Vector2.UP.rotated(u[7])*18,19,Color(c,1. if u[14]>0 else .54))
		if t-unit.get("hitAt",-1.)<.2:glint(p,29,Color("ff8d57b0"))
		if app.peek_range:ring(p,g.towerReach,Color("a5eeda8a"),2)
		bar(p+Vector2(0,17),35,3,u[3],AQUA)


func turret_head(p,angle,age,cannon):
	var recoil=sin(age*PI/.23)*4. if age>=0 and age<.23 else 0.
	tile("turret-heads",2,1,1 if cannon else 0,p-Vector2(0,9)+Vector2.DOWN.rotated(angle)*recoil,56,56,Color.WHITE,angle)
func frontier_ground(data):
	var state=data.get("frontier")
	if state and data.wave<50:
		for c in state.columns:
			var p=Vector2(c.x,c.y)
			shadow(p+Vector2(0,3),28)
			for side in [-1,1,0]:
				var h=33 if side else 65
				var base=p+Vector2(side*13,0)
				var tip=base+Vector2(side*9,-h)
				var edge=base+Vector2(side*6,-h*.6)
				var left=edge+Vector2.LEFT*11
				var right=edge+Vector2.RIGHT*11
				draw_colored_polygon(PackedVector2Array([base,left,tip,edge]),Color("4487a9"))
				draw_colored_polygon(PackedVector2Array([base,edge,tip,right]),Color("a5e6fa"))
				line(edge,tip,IVORY,1.4)
			glint(p-Vector2(0,37),38,Color("89e9ffa0"))
		for c in state.shells.slice(-6):
			if t<c.until:tile("crystal-clan",4,3,0,Vector2(c.x,c.y),40,40,Color(1,1,1,.41))
	elif state:
		if state.get("slide") and t-state.slide.start<3:
			var hit=Vector2(state.slide.x,state.slide.y)
			line(hit,hit+Vector2(145,110),Color("7ae9f660"),21)
		for i in 7:
			var sim=app.driver.rules
			var k=fposmod(i*.17+t*.16,1)
			var pos=Vector2(lerpf(sim.v_LEFT,sim.v_RIGHT,k),133+i*34+sin(i+t)*9)
			line(pos,pos+Vector2.RIGHT*9,Color("ffde8585"),2.4)
	var active=data.get("rampart")
	var wall=active if active else data.get("ruins")
	if not wall or (not active and t-wall.start>=.36):return
	for i in range(-3,4):
		var pos=Vector2(wall.x+i*56.5,wall.y)
		var u=clampf((t-wall.start-abs(i)*.031)/.23,0.,1.)
		var height=1.-pow(1.-u,3) if active else 1.-u
		if app.reduce:height=1. if active else 0.
		if height<.01:continue
		shadow(pos,31)
		tile("flight-front",4,3,11,pos-Vector2(0,24*height),66,61*height,Color.WHITE,0,14)
		if height<1. or (wall.get("hit") and t-wall.hit<.22):tile("volume-4",6,5,int(t*30)%30,pos,49)
		if wall.hp<30 and i%2==0:line(pos-Vector2(4,height*30),pos+Vector2(6,-7),INK,3)
	if active:bar(Vector2(wall.x,wall.y-53),110,5,wall.hp/48.,GOLD)

func status_marks(e,p):
	var unit=e[21]
	if unit.get("breacher") and not unit.get("breachSpent"):
		var q=p-Vector2(0,minf(p.y-9,e[3]*3.24))
		var charging=unit.get("breachStart")!=null
		var c=Color("ff973e") if charging else GOLD
		draw_polyline(PackedVector2Array([q+Vector2(-7,-6),q,q+Vector2(7,-6)]),c,3.,true)
		if charging:draw_arc(p,e[3]+7,-PI/2,-PI/2+TAU*e[18],40,c,3.,true)
	if e[2]==6 and not unit.get("broken"):line(p+Vector2(-14,5),p+Vector2(14,5),GOLD,3.)
	var at=p+Vector2(-9,8)
	var tags=[unit.get("ember"),unit.get("chillUntil",0)>t or unit.get("mineSlowUntil",0)>t,unit.get("crackUntil",0)>t,unit.get("fusionBlindUntil",0)>t,unit.get("rootUntil",0)>t]
	for i in tags.size():
		if tags[i]:
			draw_circle(at,4.4,INK)
			draw_circle(at,3.2,Color(["ff8355","6acfff","ffda7c","d390ff","a7ffcf"][i]))
			at.x+=9.
	if unit.get("bellUntil",0)>t:
		var top=p-Vector2(0,e[3]*2.85)
		glint(top,16.,GOLD)
		tile("menu-relics",4,4,6,top,15)
	var age=t-unit.get("phaseShift",-3.)
	if age<.65:
		var c=pigment(1<<int(e[9]))
		tile("volume-"+str(1<<int(e[9])),6,5,int(age*45),p,179,0,Color(1,1,1,1.-age))
		ring(p,18.+94.*sin(age*2.3),Color(c,1.-age/.65),2.5)
	if unit.get("siegingGate") and e[11]<.23:
		var pt=p+Vector2.DOWN*18.
		glint(pt,42,Color(1.,.58,.17,1.-e[11]/.23))
		for j in 6:
			var d=Vector2.UP.rotated((j-2.5)*.54)
			line(pt+d*e[11]*127.,pt+d*(7.+e[11]*127.),Color(GOLD,1.-e[11]/.23),1.6)

func fence(s):
	var fall=0. if g.fence>0 else (t-s.get("fenceFellAt",-1.))/.65
	if fall>=1.:return
	var age=t-s.get("fenceHitAt",-3.)
	for i in 11:
		var x=128.+(i+.5)*1024./11.
		if age<.3 and not app.reduce and absf(x-s.get("fenceHitX",0))<93.:x+=sin(age*75.)*3.*(1.-age/.3)
		if fall>0:fragments(Vector2(x,462),fall,5)
		var state=2 if fall>.4 else 1 if fall>0 or app.driver.rules._has(s.chippedFence,i) else 0
		tile("palisade",1,3,state,Vector2(x,462+fall*15.),96,68,Color(1,1,1,1.-fall),fall*(.28 if i%2 else -.28))
	if g.fence>0:bar(Vector2(640,463),235,4,minf(g.fence/128.,1),GOLD)

func fallen(s):
	for f in s.falls:
		var k=clampf((t-f.start)/.6,0.,1.)
		var u=f.unit
		var p=Vector2(u.x,u.y)
		if f.kind in ["tower","cannon","turret"]:fragments(p,k,13)
		var c=Color(1.,1.-.35*k,1.-.48*k,1.-k*k)
		match f.kind:
			"enemy":
				var id=int(u.skin)
				var slot=app.driver.rules.v_wingIds.find(id)
				var r=u.radius*app.driver.rules.v_enemyZoom.call(u)
				motion.collapse(self,u,p,r,slot,k)
			"tower":tile("watchtower",4,2,6 if k<.38 else 7,p+Vector2.UP*10,63,0,c)
			"trap":tile("rune-snare",4,2,6 if k<.32 else 7,p,45.+k*24,0,c)
			_:
				var index=0 if f.kind=="cannon" else 2
				tile("emplacements",4,1,index+int(k>.45),p,56,56,c,k*.56)
	for f in s.landings:
		var u=clampf((t-f.start)/.46,0.,1.)
		var p=Vector2(f.x,f.y)
		glint(p,44.*(1.-u),Color(1.,.75,.34,1.-u))
		ring(p,7.+31.*u,Color(GOLD,1.-u),2.)

func fields(data):
	for z in g.zones:
		var p=Vector2(z[0],z[1])
		var c=pigment(z[2])
		draw_circle(p,104,Color(c,.055))
		ring(p,104,Color(c,.6))
		label((app.db.spellMaterials[int(z[2])].name if z[2] else "待注入"),p.x-57,p.y-61,114,14,c)
	if g.zones.size()!=2:return
	var a=g.zones[0]
	var b=g.zones[1]
	if not a[2] or not b[2] or a[2]==b[2]:return
	var p=Vector2(a[0],a[1])
	var q=Vector2(b[0],b[1])
	var d=p.distance_to(q)
	if d>=207.99:return
	var mask=int(a[2])|int(b[2])
	var c=pigment(mask)
	var arc=acos(d/208.)
	var pts=PackedVector2Array()
	for j in 2:
		var center=p if j==0 else q
		var angle=(q-p).angle()+j*PI
		for i in 25:pts.append(center+Vector2.from_angle(angle-arc+2.*arc*i/24.)*104.)
	draw_colored_polygon(pts,Color(c,.14))
	pts.append(pts[0])
	draw_polyline(pts,Color(c,.94),2.,true)
	label(app.db.spellMaterials[mask].name,(p.x+q.x)/2.-60,p.y+5,120,15,IVORY)

func relics(data):
	var d=data.devices
	for key in ["thread","bridge"]:
		var active=d.get(key)
		if not active or active.end<=t or active.charges<=0:continue
		var a=Vector2(active.a.x,active.a.y)
		var b=Vector2(active.b.x,active.b.y)
		var col=pigment(8 if key=="thread" else 4)
		line(a,b,INK,6)
		line(a,b,col,2)
		for p in [a,b]:
			glint(p,17,col)
			tile("volume-8" if key=="thread" else "volume-4",6,5,int(t*30)%30,p,32)
		glint(a.lerp(b,.5 if app.reduce else fposmod(t*1.3,1.)),17,IVORY)
	if d.get("portal"):
		var p=Vector2(d.portal.x,d.portal.y)
		glint(p,28,Color("ab83fca2"))
		for j in 3:
			var a=(0 if app.reduce else t*1.65)+j*TAU/3.
			draw_arc(p,21.,a,a+1.63,16,Color("edcaff"),2.,true)
	if d.get("beacon") and d.beacon.end>t:
		var p=Vector2(d.beacon.x,d.beacon.y)
		tile("volume-5",6,5,int(t*30)%30,p,54)
		ring(p,15,GOLD)
	if d.get("shade") and d.shade.hp>0 and d.shade.end>t:
		tile(HERO[int(g.role)]+"-action",8,4,int(g.player[2])%8,Vector2(d.shade.x,d.shade.y-25),75,0,Color(.57,.79,1.,.6))
	var watch=d.get("guard") and data.siege.get("charm") and data.siege.charm.get("passive")=="watch"
	if watch or (d.get("crystal") and data.siege.get("armor") and data.siege.armor.get("passive")=="plate"):
		glint(Vector2(g.player[0]+20,foot_y(g.player[1])-33),14,AQUA if watch else GOLD)

# Keep the play surface fixed. Only non-interactive mist/embers have
# independent depth and drift. The main layer stays below the telegraphs.
const HAZE=["9189b1","67d3e0","ff9438","cb88ff","c8efff","ffb456"]
func atmosphere():
	var c=Color(HAZE[map_id])
	var time=0. if app.reduce else t
	for i in (3 if app.frugal else 7):
		var phase=i*1.47+time*(.22+.04*(i%3))
		var point=Vector2(85+((i*287)%1120)+58.*sin(phase),80+(67*i)%304+24.*cos(.7*phase))
		draw_set_transform(point,sin(phase*.46)*.17,Vector2(2.65,.55))
		glint(Vector2.ZERO,123.,Color(c,.054+.015*cos(phase)))
	draw_set_transform(Vector2.ZERO)
	for x in [108,362,895,1174]:
		var p=Vector2(x,512)
		draw_set_transform(p,0.,Vector2(1.34,.64))
		glint(Vector2.ZERO,68.,Color(1.,.52,.22,.27+.031*sin(9.*time+x)))
		draw_set_transform(Vector2.ZERO)
	if app.reduce:return
	for i in (13 if app.frugal else 42):
		var z=.55+fposmod(i*.618,1.)
		var age=fposmod(i*.233+time*(.146 if map_id==4 else .107)*z,1.)
		var x=fposmod(i*197.-time*18.*z+11.*cos(i+age*TAU),1240.)+20.
		var rising=map_id in [2,3,5]
		var y=(451.-age*400. if rising else 45.+age*395.)
		var k=sin(PI*age)
		var at=Vector2(x,y)
		if i%4==0:glint(at,8.*z,Color(c,.34*k))
		draw_circle(at,1.17*z,Color(c.lightened(.24),.57*k),true,-1,true)

func fragments(at:Vector2,u:float,count:int):
	if app.reduce or u>=1. or u<0.:return
	var a=1.-smoothstep(.55,1.,u)
	for j in count:
		var dir=Vector2.from_angle(2.4*j+at.x)
		var footprint=at+dir*Vector2(53,21)*u*(.62+.4*sin(j*7.1))
		var point=footprint+Vector2.UP*(27.+14.*cos(j*3.4))*4.*u*(1.-u)
		draw_circle(footprint,2.,Color(0,0,0,.32*a))
		var step=Vector2.from_angle(u*8.+j*3.)*(2.1+j%3)
		draw_line(point-step,point+step,Color("5b3225",a),3.,true)
		draw_line(point-step+Vector2.UP,point+step+Vector2.UP,Color("ffbf67",a),1.2,true)

func squad_signal(e,at):
	if e.get("breachUntil",0)>t:
		var u=clampf((e.breachUntil-t)/(2.2 if e.formation=="leader" else 1.35),0.,1.)
		draw_arc(at,28,-PI*.5,TAU*u-PI*.5,32,Color("7ffafc"),3.,true)
		return
	var sig=e.get("signal")
	if not sig:return
	var progress=1.-clampf((sig.end-t)/sig.delay,0.,1.)
	var col=Color("ff9446") if sig.move=="fire" else Color("72faff") if sig.move=="ward" else Color("ffc66d")
	draw_arc(at,27,-PI*.5,TAU*progress-PI*.5,32,col,2.6,true)
	if sig.move=="fire":
		for d in sig.fan:
			var n=Vector2.from_angle(sig.angle+d)
			var stop=at+n*minf(820.,maxf(0.,(590.-at.y)/maxf(.15,n.y)))
			line(at+n*15,stop,Color(col,.26),1.4)
			line(at+n*15,at+n*51,col,2.4)
			for sign0 in [-1,1]:line(at+n*53,at+n*43+n.orthogonal()*5*sign0,col,2)
	var boss=e.formation=="leader"
	if e.get("mantle"):
		var crown=at-Vector2(0,16)
		for side in [-1,1]:
			var arc=side*PI*.5
			draw_arc(crown,32.+4.*(1.-progress),arc-.92,arc+.92,20,Color("e3bd79bb"),2.,true)
			glint(crown+Vector2.from_angle(arc)*32,10.,Color("f0ce8ca6"))
	if sig.move=="siege":
		var gate=Vector2(640,app.driver.rules.v_WALL_TOP-8.)
		line(at,gate,Color("ff8a4050"),1.8)
		draw_arc(gate,42,0.,TAU,36,Color("ff8c42"),2.,true)
	if boss or sig.move!="fire" or sig.get("reply"):
		var title=("攻城" if sig.move=="siege" else "增援" if sig.move=="call" else "護陣" if sig.move=="ward" else "蓄勢")+("  /  三條" if boss else "  /  對子")
		if sig.get("reply"):title="交叉射擊"
		elif e.get("mantle"):title="護甲 · 三條"
		var y=maxf(60,at.y-54)
		draw_rect(Rect2(at.x-45,y-14,90,19),Color("0d071bf3"))
		label(title,at.x-45,y,90,12,col)

func ink_effects(data):
	for event in data.get("inkFx",[]):
		var age=(t-event[0])/.65
		if age<0 or age>=1.:continue
		var c=Vector2(event[1],event[2])
		var k=event[3]
		if k=="mend" or k=="delay":
			var m=8 if k=="mend" else 2
			tile("crest-"+str(m),5,3,mini(14,int(age*15)),c+Vector2.UP*15,87,66,Color(1,1,1,1.-age))
			continue
		var col=pigment(event[4])
		var u=1.-pow(1.-age,3.) if not app.reduce else .5
		var a=1.-age
		var s=98 if k=="fire" else 54 if k in ["elite","break","twin"] else 24
		glint(c,s*1.37,Color(col,.36*a))
		if k=="critical" or k=="break" or k=="elite":
			var text="破防" if k=="break" else "擊破" if k=="elite" else "×2  %d"%event[5]
			label(text,c.x-65,c.y-19-u*30,130,21,Color(GOLD if k=="critical" else AQUA,a))
		if app.reduce:continue
		if k=="lightning":
			for i in 9:
				var p=c+Vector2(12*sin(i*7.),-i*24.)
				var q=c+Vector2(12*sin((i+1)*7.),-(i+1)*24.)
				line(p,q,Color("9b60fc",a*.8),6.*a)
				line(p,q,Color("fffdf9",a),2.*a)
		for i in 7:
			var angle=i*TAU/7.+event[1]
			var n=Vector2.from_angle(angle)
			var p=c+n*s*u
			line(p-n*14*a,p,Color(col,a),2.2*a)
			if k!="kill":draw_arc(c,s*u,angle,angle+.64,6,Color(col,a*.63),2.3*a,true)
