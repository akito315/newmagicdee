extends RefCounted

# A 30 Hz pose track driven by battle time. Positions and collisions stay at
# simulation precision. The rig shares vertices at every joint, no crossfade.
const FPS=30.
const X=[-.5,-.285,-.14,0.,.14,.285,.5]
const Y=[-.5,-.31,-.14,.025,.17,.33,.5]
# shoulder sweep, leg lift, breathing, gesture speed. Negative sweep = claws.
const GAITS=[
	[.052,.072,.015,3.8],[.043,.056,.013,3.1],[],[.066,.074,.017,5.2],
	[.046,.047,.021,2.6],[.075,.024,.017,2.5],[.03,.044,.016,2.2],[.068,.022,.019,3.2],
	[.064,.025,.016,2.3],[-.056,.051,.022,4.7],[-.077,.08,.013,4.8],[.084,.012,.023,2.7],
	[],[.086,.021,.025,2.1],[.022,.029,.013,2.4],[],[],[-.079,.075,.012,5.2],
	[.037,.016,.018,3.6],[-.046,.036,.023,2.5],[],[-.079,.045,.016,4.8],
	[-.043,.032,.022,2.8],[.054,.034,.031,2.6],[-.045,.07,.018,3.7],[.058,.019,.026,2.2],
	[.064,.042,.018,3.8],[],[.035,.019,.021,2.4],[],[.051,.047,.012,2.5],[],
	[.074,.024,.019,3.4],[.043,.047,.016,4.1],[.041,.034,.018,2.2],[],[],[]]
var cells={}
var tick=-1.
var sample_cache={}
var indices=PackedInt32Array()
var archer_indices=PackedInt32Array()

func _init():
	for y in Y.size()-1:
		for x in X.size()-1:
			var i=y*X.size()+x
			var j=i+X.size()
			var faces=PackedInt32Array([i,i+1,j,j,i+1,j+1])
			indices.append_array(faces)
			if y>=4 or x<4:archer_indices.append_array(faces)

static func sample_time(t):
	return floor(t*FPS+.00001)/FPS

func cell(canvas,id,pose):
	var key=id*8+pose
	if cells.has(key):return cells[key]
	var tex
	var rect:Rect2
	if id<14:
		tex=canvas.app.atlas(canvas.MONSTERS[id] if id<6 else "invaders")
		var cell_size=tex.get_size()/Vector2(4,2)
		var k=pose if id<6 else id-6
		rect=Rect2(Vector2(k%4,int(k/4))*cell_size,cell_size).grow(-2 if id<6 else -9)
	else:
		tex=canvas.app.texture("crystal-clan" if id<26 else "crown-clan")
		var rows=[0,356,684,1086] if id<26 else [0,348,693,1086]
		var k=(id-14)%12
		var y=int(k/4)
		rect=Rect2(k%4*362,rows[y],362,rows[y+1]-rows[y]).grow(-4)
	var uv=PackedVector2Array()
	var rig=[]
	for y in Y:
		for x in X:
			var side=signf(x)
			var arm=smoothstep(.1,.36,absf(x))*(1.-smoothstep(.03,.29,y))
			var foot=smoothstep(.08,.45,y)
			rig.append([Vector2(x,y),arm,side,foot,1.-foot])
			var edge=.082 if id==1 and pose==4 and x==.14 and y<-.14 else x
			uv.append((rect.position+(Vector2(edge,y)+Vector2(.5,.5))*rect.size)/tex.get_size())
	cells[key]=[tex.get_rid(),uv,rig]
	return cells[key]

# Render the bow as its own articulated limb. Keep the original skull, robe,
# quiver and planted stance from the wind-up cel. The exposed weapon follows
# the locked angle instead of inheriting the sideways weapon in the source.
func archer(canvas,c,size,angle,pull,kick,tint):
	var d=Vector2.from_angle(angle)
	var n=d.orthogonal()
	var shoulder=c+Vector2(.094,-.15)*size
	var grip=shoulder+d*size*(.31+.063*pull+.046*kick)
	var elbow=shoulder.lerp(grip,.46)+n*size*.043
	var bone=Color("d5b487")*tint
	for start in [shoulder,grip]:
		canvas.line(start,elbow,Color("251422"),size*.072)
		canvas.line(start,elbow,bone,size*.039)
		canvas.line(start+n*.7,elbow+n*.7,Color("fff2ca"),size*.014)
	var back=grip-d*size*(.11+.22*pull-.055*kick)
	for side in [-1.,1.]:
		var arc=PackedVector2Array()
		for j in 10:
			var u=j/9.
			var bend=.16*u*u+pull*.048*u-smoothstep(.76,1.,u)*.069
			arc.append(grip+size*(n*side*u*(.34-.045*pull)-d*bend))
		canvas.draw_polyline(arc,Color("301422"),3.6,true)
		canvas.draw_polyline(arc,Color("b56d27"),2.35,true)
		canvas.draw_polyline(arc,Color("ffe797"),.92,true)
		canvas.line(arc[-1],back,Color("ffe6accc"),.83)
		canvas.draw_circle(arc[6],1.44,Color("ffe4a0"))
	canvas.draw_circle(grip,2.8,Color("643527"))
	canvas.draw_circle(grip,1.64,Color("fff2c6"))
	if pull>0:
		var tip=grip+d*size*.14
		canvas.line(back,tip,Color("863115"),2.6)
		canvas.line(back,tip,Color("ffd08e"),1.)
		canvas.glint(tip,5.+pull*8.,Color(1,.34,.06,.64))
		canvas.draw_circle(tip,1.8,Color("fff4ae"))

func draw(canvas,e,pos,tint,timeline=-1.):
	var id=int(e[2])
	var now=sample_time(canvas.t if timeline<0 else timeline)
	var still=canvas.app.reduce
	var size=e[3]*4.15
	var age=maxf(0.,now-((canvas.t if timeline<0 else timeline)-e[11]))
	var charge=e[18] if e.size()>18 else 0.
	var unit=e[21] if e.size()>21 else {}
	var sig=unit.get("signal")
	var pull=smoothstep(.035,.82,charge)
	var cast=sig and sig.move in ["ward","call"]
	var heavy=e[7] or id in [4,6,9,13,14,18,21,26,30,33]
	var hunter=id in [3,10,17,21,24,28,32]
	var release_time=.43 if heavy else .245 if hunter else .32
	var release=age<release_time
	var recoil=sin(PI*pow(minf(1.,age/release_time),.64))*exp(-age*3.4)
	var angle=e[12] if e[12]!=null else (e[20] if release and e.size()>20 else PI/2)
	if sig:angle=sig.angle if sig.move!="siege" else atan2(canvas.app.driver.rules.v_WALL_TOP-pos.y,640.-pos.x)
	var firing=e[12]!=null or release or sig or charge>0.
	var side=-1. if (cos(angle)<-.01 if firing else e[16]<0) else 1.
	var k=GAITS[id]
	var phase=e[15]*TAU+now*k[3]
	var step=e[5]*PI
	var cel=0
	if id<6:
		cel=posmod(floori(e[5]*2.),4)
		if charge>0:cel=4
		if release:cel=5
		if e[6] and not firing:cel=6
	var bow=id==1 and firing
	if bow:cel=4
	var sheet=cell(canvas,id,cel)
	var wave=0. if still or e[10] else sin(phase)
	var gait=0. if still or e[10] or firing else sin(step)
	var lift=k[2]*wave
	var sweep=k[0]*(wave*.42+gait*.54)
	var kick=0. if still else recoil
	var lunge=0. if still else -pull*(.082 if heavy else .055)+kick*(.205 if hunter else .165)
	if not still:
		if cast:
			lunge*=.25
			lift-=.057*pull
			sweep+=.025*sin(phase*1.5)*pull
		elif heavy:
			lift+=.044*pull-.039*kick
			sweep+=.043*pull-.068*kick
		elif hunter:
			lift+=.056*pull-.054*kick
			sweep-=.037*kick
		if unit.has("joltAt"):
			var hit=clampf((now-unit.joltAt)/.23,0.,1.)
			var flinch=sin(PI*sqrt(hit))*(1.-hit)*unit.jolt*(.041 if heavy else .078)
			lift-=flinch*.38
			sweep-=flinch*.36
			lunge-=flinch
	var lean=Vector2.from_angle(angle)*lunge*Vector2(side,1.)
	# Reuse the same skeletal sample across high-refresh draws, while world
	# translation, collision feedback and hit bars continue every render.
	if tick!=now:
		sample_cache.clear()
		tick=now
	var key=Vector4(id,e[15],cel,pull+kick*3.)
	var verts:PackedVector2Array
	if sample_cache.has(key):
		verts=sample_cache[key]
	else:
		verts=bend(sheet[2],id,lean,lift,gait,sweep,pull,kick,k[1],phase,still,wave)
		sample_cache[key]=verts
	canvas.shadow(pos+Vector2(0,e[3]*.7),e[3]*(1.15 if heavy else 1.))
	var center=pos+Vector2.UP*size*.26
	canvas.draw_set_transform(center,0.,Vector2(size*side,size))
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),archer_indices if bow else indices,verts,PackedColorArray([tint]),sheet[1],PackedInt32Array(),PackedFloat32Array(),sheet[0])
	canvas.draw_set_transform(Vector2.ZERO)
	if bow:archer(canvas,center+Vector2(lean.x*side,lean.y+lift)*size,size,angle,pull,kick,tint)


func bend(rig:Array,id:int,lean:Vector2,lift:float,gait:float,sweep:float,pull:float,kick:float,step:float,phase:float,still:bool,wave:float):
	var verts=PackedVector2Array()
	verts.resize(rig.size())
	var j=0
	for q in rig:
		var v:Vector2=q[0]
		var arm:float=q[1]
		var s:float=q[2]
		var foot:float=q[3]
		var body:float=q[4]
		v+=lean*body
		v.x+=s*(lift*.26+arm*(.55*sweep+pull*.046-kick*.096))
		v.y+=body*(lift-.018*absf(gait))+arm*(s*sweep-pull*.085+kick*.156)
		v.x+=foot*s*gait*step*.33
		v.y-=foot*maxf(0.,s*gait)*step
		if id==7 and s>0:
			v.y+=arm*(-pull*.092+.22*kick)
			v.x+=arm*(pull*.064-.12*kick)
		if id==11 or id==13:
			v.y+=arm*.057*sin(phase*1.66+s)*float(not still)
			v.x+=s*foot*wave*.042
		verts[j]=v
		j+=1
	return verts

# The feet enter the ground plane last. Keep the torso and head rigid while
# the knees fold, then put the original figure down around its heel.
func collapse(canvas,unit,pos,r,slot,u):
	var id=int(unit.skin)
	var still=canvas.app.reduce
	var weight=1. if unit.get("boss") or unit.get("captain") else .76
	var aim=unit.get("joltAngle",-PI/2.)
	var sign_x=-1. if cos(aim)<-.05 else 1. if cos(aim)>.05 else signf(sin(unit.get("phase",.4)*71.))
	var mirror=-1. if unit.get("direction",0)<0 else 1.
	var fall=smoothstep(.11,.73,u) if not still else 0.
	var landing=smoothstep(.61,.72,u)*(1.-smoothstep(.72,.97,u)) if not still else 0.
	var end=1.-smoothstep(.53,1.,u)
	var flash=1.-smoothstep(.0,.19,u)
	var mask=int(unit.get("joltMask",0))
	var col=canvas.pigment(mask) if mask else canvas.GOLD
	var tint=Color.WHITE.lerp(col,.58*u).lerp(Color("ffefd6"),flash*.43)
	tint.a=end
	var impact=Vector2.from_angle(aim)*(r*.41*smoothstep(.0,.39,u)) if not still else Vector2.ZERO
	var ground=pos+Vector2(0,r*.62)+impact
	var size=r*4.15
	if not still and u<.85:
		canvas.shadow(ground+Vector2(sign_x*r*fall*.8,0),r*(1.-smoothstep(.52,.85,u)))
	var bank=sign_x*(fall*(.96 if slot>=0 else 1.31)*weight+landing*.125)
	if slot>=0:
		var drop=1.-fall if not still and not unit.get("fallState") else 0.
		var cel=absi(int(unit.get("direction",0)))%5 if drop>.45 else 5
		canvas.draw_set_transform(ground+Vector2(0,-r*drop),bank*.6,Vector2(mirror,1.))
		canvas.app.flight.stamp(canvas,slot,Vector2(0,-size*(.19+.24*drop)),size,cel,tint)
	else:
		var cel=(6 if u<.24 else 7) if id<6 else 0
		var sheet=cell(canvas,id,cel)
		var verts=PackedVector2Array()
		verts.resize(sheet[2].size())
		var idx=0
		for part in sheet[2]:
			var v=part[0]-Vector2(0.,.41)
			var body=part[4]
			v.y+=body*(.146*fall-.038*sin(u*TAU)*float(not still))
			v.x+=part[1]*part[2]*(.045*flash-.099*fall)
			verts[idx]=v
			idx+=1
		canvas.draw_set_transform(ground,bank if id>=6 else bank*.23,Vector2(mirror*size,size))
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,verts,PackedColorArray([tint]),sheet[1],PackedInt32Array(),PackedFloat32Array(),sheet[0])
	canvas.draw_set_transform(Vector2.ZERO)
	if still:return
	if landing>0:
		var at=ground+Vector2(sign_x*r*.8,-r*.17)
		canvas.glint(at,r*1.9,Color(col,.32*landing))
		canvas.tile("volume-4",6,5,clampi(floori((u-.6)*54.),0,29),at,r*4.1,r*1.68,Color(.64,.49,.43,landing*.59))
	if canvas.app.frugal or u<.18:return
	for j in (7 if weight==1. else 3):
		var pulse=clampf((u-.18-.07*(j%3))/.62,0.,1.)
		var seed0=unit.get("phase",.71)*7.+j*2.4
		var drift=Vector2(cos(seed0)*(1.-exp(-3.*pulse)),.2*sin(seed0)-pulse*pulse)
		var p=ground+drift*r*1.7+Vector2.UP*r*.42
		var k=sin(pulse*PI)
		if k>.02:canvas.glint(p,(4.+j%3)*k,Color(col,.87*k))
