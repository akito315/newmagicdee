extends "res://painter.gd"

var backdrop=Node2D.new()
var details=Node2D.new()
var landscape:Texture2D
var arrivals:Array[Vector3]=[]
var aperture:Rect2
var breach=ColorRect.new()
var map_id=-1
var previous_wing=-1.

# Doorway outline, rise of the flanks, luminous core and its chapter material.
# Floor depths and origins come from the same immutable profiles as the spawns.
const RIFTS=[
	[26.,3.,"d3acff","7f3cee"],
	[29.,8.,"acfffd","248fa9"],
	[28.,6.,"ffe4ac","f24316"],
	[52.,61.,"fce8ff","9a43ff"],
	[48.,62.,"daffff","32cde7"],
	[52.,64.,"fff4bf","ff921e"]
]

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
	var style=RIFTS[chapter]
	var rear=rules.v_floorProfiles[chapter][0][0]
	var y=rear+(10 if chapter>=3 else 0)
	var lane=rules.v_terrainLane(chapter,y+style[1]+(28 if chapter>=3 else 0),8)
	var left=maxf(222.,lane.lo)
	var right=minf(1145.,lane.hi)
	return Rect2(left-22,y-style[0]-12,right-left+44,style[0]*2+style[1]+30)

static func gate_y(rect:Rect2,chapter:int,x:float)->float:
	var fraction=(x-rect.get_center().x)/(rect.size.x*.5-22.)
	return rect.position.y+12.+RIFTS[chapter][0]+RIFTS[chapter][1]*fraction*fraction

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
	draw_arrivals()
	for x in [108,362,895,1174]:
		var flame=Vector2(x,484)
		glint(flame,55+sin(t*6+x)*4,Color("f59b503f"))
		tile("volume-1",6,5,int(30*t+x)%30,flame+Vector2.UP*9,24,40,Color(1,1,1,.86))
	if g.gateFlash<.46:glint(Vector2(640,673),96,Color(1,.36,.10,1-g.gateFlash/.46))
	if g.fence>0:
		for i in 12:tile("palisade",1,3,0,Vector2(170+i*85,466),110,76)
		bar(Vector2(640,463),235,4,minf(g.fence/128.,1),GOLD)
	for z in g.zones:
		var c=pigment(z[2])
		draw_circle(Vector2(z[0],z[1]),104,Color(c,.085))
		ring(Vector2(z[0],z[1]),104,Color(c,.64))
	var data=app.driver.rules.v_game
	if data:frontier_ground(data)
	for a in g.towers:
		var pos=Vector2(a[0],a[1])
		if a[2]=="cannon":
			tile("emplacements",4,1,0,pos+Vector2.UP*4,54)
			turret_head(pos,a[4],a[5],true)
		else:tile("watchtower",4,2,0,pos+Vector2.UP*12,65)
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
	for u in g.units:unit_art(u)
	for e in g.enemies:
		var pos=Vector2(e[0],e[1])
		var size=e[3]*4.15
		var id=int(e[2])
		var phase=e[5]*TAU
		if e[8]:
			tile("volume-"+str(1<<int(e[9])),6,5,int(30*t)%30,pos,58)
			ring(pos,19,RED)
			continue
		var frame=int(e[5]*4)%4
		if e[12]!=null:frame=4
		if e[11]<.31:frame=5
		if e[6]:frame=6
		var slot=app.driver.rules.v_wingIds.find(id)
		var tint=Color(1.52,1.25,1.18) if e[6] else Color.WHITE
		if slot>=0:
			app.flight.draw(self,slot,e,pos,tint)
		else:
			shadow(pos+Vector2(0,e[3]*.7),e[3])
			var bob=-abs(sin(phase))*2
			if e[11]<.3:bob+=sin(e[11]*10)*6
			monster(id,pos+Vector2(0,bob-size*.26),size,frame,e[16],tint)
		if e[14]:ring(pos-Vector2(0,9),size*.36,Color("a3cdf2ac"))
		if e[4]<.999 or e[7]:
			bar(pos+Vector2(0,maxf(17-pos.y,-size*.7)),size*.65,4 if e[7] else 3,e[4],GOLD if e[7] else RED)

func unit_art(u):
	var p=Vector2(u[0],u[1])
	var c=pigment(u[2])
	if int(g.role)==1:
		var dir=int(u[4])%8
		var advanced=int(u[2]) not in [1,2,4,8]
		var frame=4*mini(dir,8-dir)+int(u[11])+20*((2 if advanced else 0)+(1 if u[9]<.24 else 0))
		var start=Vector2(g.player[0],g.player[1]-21)
		var end=p+Vector2.UP*19
		var middle=start.lerp(end,.5)+Vector2(0,6+4*sin(t*3.+dir))
		draw_polyline(PackedVector2Array([start, middle, end]),Color(c,.87 if u[13] else .34),1.8 if u[13] else 1.,true)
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
		if not u[6]:
			draw_circle(p,u[5],Color(c,.035))
			ring(p,u[5],Color(c,.28))
		tile("rune-snare",4,2,int(t*10)%8,p,43,43,Color(c.lerp(Color.WHITE,.68)),t*5 if u[6] else 0.0)
	else:
		if u[8]>0:
			draw_circle(p-Vector2(0,12),31,Color("85ede122"))
			ring(p-Vector2(0,12),31,Color("bcfbe979"))
		tile("emplacements",4,1,2,p-Vector2(0,8),60)
		turret_head(p,u[7],u[9],false)
		glint(p-Vector2(0,9)+Vector2.UP.rotated(u[7])*18,19,Color(c,1. if u[14]>0 else .54))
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
