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
	var pull=smoothstep(0.,.88,charge)
	var release=age<.32
	var recoil=sin(minf(1.,age/.32)*PI)*exp(-age*5.)
	var angle=e[12] if e[12]!=null else (e[20] if release and e.size()>20 else PI/2)
	var firing=e[12]!=null or release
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
	var lunge=-pull*.052+kick*.19
	var lean=Vector2.from_angle(angle)*lunge*Vector2(side,1.)
	# Reuse the same skeletal sample across high-refresh draws, while world
	# translation, collision feedback and hit bars continue every render.
	if tick!=now:
		sample_cache.clear()
		tick=now
	var key=Vector3(id,e[15],cel)
	var verts:PackedVector2Array
	if sample_cache.has(key):
		verts=sample_cache[key]
	else:
		verts=bend(sheet[2],id,lean,lift,gait,sweep,pull,kick,k[1],phase,still,wave)
		sample_cache[key]=verts
	canvas.shadow(pos+Vector2(0,e[3]*.7),e[3])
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
