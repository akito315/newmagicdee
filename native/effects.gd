extends "res://painter.gd"
# Separate canvas passes keep full-map storms out of the battlements, and
# hostile telegraphs in front of every spell. No screen-sized readback.
var sky=false
var prev=-1

func _ready():
	var shader=Shader.new()
	shader.code="""
shader_type canvas_item;
render_mode blend_add, unshaded;
varying float floor_y;
void vertex(){floor_y=(MODEL_MATRIX*vec4(VERTEX,0.0,1.0)).y;}
void fragment(){
	float fade=1.0;
	""" + ("fade = smoothstep(0.0,32.0,floor_y)*(1.0-smoothstep(414.0,475.0,floor_y));" if sky else "") + """
	COLOR.a*=fade;
}"""
	var mat=ShaderMaterial.new()
	mat.shader=shader
	material=mat

func update_state(state):
	g=state
	var frame=int(g.get("time",0.0)*30)
	if frame==prev and g.has("player"):return
	prev=frame
	t=frame/30.
	queue_redraw()

func _draw():
	if not g.has("player"):return
	if sky:
		if app.driver.rules.v_game:eclipse(app.driver.rules.v_game)
		# Additive storms share one exposure budget. Weight their actual
		# fades so a storm entering or leaving never pops the others.
		var light=0.
		for f in g.fields:light+=weather_envelope(f)
		var exposure=1./maxf(1.,light)
		for f in g.fields:weather(f,exposure)
	for f in g.spells:
		if (f[0] in ["royal","flush"])==sky:spell(f)
	var particle_budget=2 if app.frugal else 7
	var accents_used=0
	for hit in g.sparks:
		if bool(hit[7])!=sky:continue
		var age=hit[3]-hit[6]
		var detail=not hit[4] and age>=.0 and age<.64 and accents_used<particle_budget
		contact_film(hit,detail)
		if detail:accents_used+=1
	for i in mini(g.specks.size(),34 if app.frugal else 96):
		var particle=g.specks[i]
		if bool(particle.mapOnly)!=sky:continue
		var color=Color.from_string(str(particle.color),GOLD)
		color.a=clampf(particle.life/particle.maxLife,0.,1.)
		draw_circle(Vector2(particle.x,particle.y),particle.size,color)
	for f in g.fx:
		if bool(f[6])==sky:signature(f)
	if sky:return
	var data=app.driver.rules.v_game
	if data:secondary(data)
	for f in g.projectiles:
		var age=t-f.at
		var k=1-smoothstep(0,.42,age)
		var at=Vector2(f.x,f.y)
		bloom(f.m,at,f.size*(1.3-k*.75),age,k)
		glint(at,f.size*.5,Color(pigment(f.m),k))
		if age<.32 and not app.reduce and not f.get("melee"):
			var u=clampf(age/.32,0.,1.)
			var tint=pigment(f.m)
			var forward=Vector2.from_angle(f.angle)
			var lead=at+forward*(f.size*.28*u)
			draw_arc(lead,3.+f.size*.31*u,f.angle-1.18,f.angle+1.18,19,Color(tint,k*.79),1.55,true)
			for j in (5 if app.frugal else 9):
				var angle=f.angle+sin(3.11*f.at+j*3.8)*1.31
				var ray=Vector2.from_angle(angle)
				var tip=at+ray*f.size*(.28+.48*fposmod(j*.618,1.))*(1.-pow(1.-u,2.6))
				var tail=tip-ray*(3.+f.size*.15)*(1.-u)
				line(tip,tail,Color(tint,k*.87),1.92)
				glint(tip,3.6,Color(IVORY,k))
	for f in g.shatter:
		var age=t-f.start
		if age>.36:continue
		var pos=Vector2(f.x,f.y)
		var fade=1.-age/.36
		ring(pos,4.+age*63.,Color(AQUA,fade))
		glint(pos,27,Color(IVORY,fade))
	for f in g.motes:
		bloom(maxi(1,int(f.get("mask",1))),Vector2(f.x,f.y),111,t-f.start)
	if data:tech(data)
	for b in g.beams:
		var p=Vector2(b[0],b[1])
		var q=Vector2(b[2],b[3])
		var u=b[5]/.4
		if u<0 or u>1:continue
		var c=pigment(b[4])
		flow(maxi(1,int(b[4])),p,q,13.0+13.0*sin(u*PI),b[5],.8*(1-u))
		line(p,q,Color(c,.48*(1-u)),5)
		line(p,q,Color(1,.98,.91,1-u),1.8)
		glint(q,21,Color(c,1-u))

# Share the projectile's contact, phase and tangent with the ground response.
# Only a compact glint marks a repeat hit. Never restart a full eruption.
func contact_film(hit,detail):
	var mask=int(hit[2])
	if mask<1 or mask>15:return
	var col=pigment(mask)
	var age=hit[3]
	var delay=hit[6]
	var p=Vector2(hit[0],hit[1])
	var dir=Vector2.from_angle(hit[5])
	var size=40. if hit[4] else 82.
	var phase0=hit[9] if hit.size()>9 and hit[9]!=null else p.x*.14
	var elapsed=age-delay
	if elapsed<0.:
		glint(p-dir*minf(9.,-elapsed*51.),12,Color(col,.18))
		return
	var u=clampf(elapsed/.68,0.,1.)
	var pulse=hit[8] if hit.size()>8 else age
	if pulse>=0. and pulse<.12 and elapsed>pulse+.02:
		glint(p,17*(1.+pulse*3.),Color(col,.43*(1.-pulse/.12)))
	if u>=1.:return
	var rise=smoothstep(.0,.25,u)
	var decay=1.-smoothstep(.37,1.,u)
	var core=(1.-smoothstep(.025,.20,u))
	var scale=size*(.1+.80*rise+.16*u)
	var steam=mask in [3,11]
	var pivot=p+dir*(rise*6.+4.*u)
	var faint=.64 if app.reduce else 1.
	glint(pivot,size*(.14+.33*rise),Color(col,(.25*decay+.47*core)*faint))
	if core>0. and not app.reduce:glint(pivot,6.+11.*rise,Color(IVORY,core*.77))
	bloom(mask,pivot,scale,elapsed,.82*decay*faint)
	if hit[4] or app.reduce:return
	if not app.frugal:crown(mask,pivot,scale*1.16,elapsed,.57*decay)
	if not detail:return
	var lift=Vector2.UP*rise*(6.+u*18.)
	var halo=rise*decay
	var n=dir.orthogonal()
	match mask:
		1,3,7:
			# Ember, steam and volcanic updraught peel up from the same root.
			var tail=pivot+lift*(1.4 if steam else 2. if mask==7 else 1.)
			mist(mask,tail,scale*(.94 if steam else .64),elapsed,.84*halo)
			if mask==7:flow(mask,pivot,tail+lift,41.*rise,elapsed,.76*decay)
			elif mask==1:
				var ash=tail+Vector2(sin(phase0+u*6.)*6.,-11.*u)
				glint(ash,11.*rise,Color(Color("ffce76"),halo*.56))
		2,6,14:
			var spread=rise*(13. if mask==2 else 19.)
			var crest=pivot+dir*(9.*u if mask!=14 else -8.*u)
			for side in [-1,1]:
				var rim=crest+n*spread*side
				flow(mask,pivot,rim,scale*.54,elapsed,.63*halo)
				if mask==14:mist(mask,rim+lift*.7,scale*.47,elapsed,.69*halo)
		4,5,13:
			for j in (3 if mask!=4 else 2):
				var f=clampf((u-.045*j)*1.38,0.,1.)
				var end=pivot+Vector2.from_angle(phase0+j*2.25)*Vector2(31.,14.)*smoothstep(0.,.47,f)
				flow(mask,pivot,end,19.,elapsed,.77*halo)
				if mask==13:flow(mask,end+Vector2(12,-23)*decay,end,19.,elapsed,.74*halo)
				else:mist(mask,end+lift*.22,scale*.39,elapsed,.71*halo)
		8,9,10,11,12:
			var turn=phase0+u*(7.9 if mask==8 else -5.6)
			var drift=dir*(19.*u if mask==12 else 3.*u)
			var updraft=lift*(1.43 if mask in [9,10] else .48)
			for side in [-1,1]:
				var arm=Vector2.from_angle(turn)*Vector2(17.,9.)*side
				var point=pivot+updraft+drift+arm*rise
				var prev=pivot+updraft*.69+drift+arm.rotated(-.94)*rise
				flow(mask,prev,point,31.,elapsed,.73*halo)
				if mask==11:mist(mask,point,scale*.6,elapsed,.45*halo)
		15:
			for j in 4:
				var ray=Vector2.from_angle(phase0+j*PI*.5-u*1.77)
				var end=pivot+ray*29.*sin(PI*u)
				flow(1<<j,pivot,end,20.,elapsed,.77*halo)
				glint(end,11.,Color(pigment(1<<j),.81*halo))
	if not steam:ejecta(pivot,mask,u,phase0,52.)

func mist(m,p,d,age,a=1.0):
	if d<1 or a<=0:return
	tile("volume-"+str(int(m)),6,5,int(age*30)%30,p-Vector2(0,d*.09),d,d,Color(1,1,1,a))

func bloom(m,p,d,age,a=1.0):
	if age<0 or age>=.8 or d<1 or a<=0:return
	tile("bloom-"+str(int(m)),6,4,int(age*30),p-Vector2(0,d*.14),d,d,Color(1,1,1,a))

func flow(m,p,q,w,age,opacity=1.0):
	var delta=q-p
	if delta.length()<1 or opacity<=0:return
	tile("flow-"+str(m),5,6,int(age*30)%30,(p+q)*.5,delta.length()+2,w,Color(1,1,1,opacity),delta.angle())

func trail(m,start,angle,reach,w,age,u,seed,snake=false):
	var f=.025+.975*smoothstep(0,.39 if snake else .255,u)
	var k=smoothstep(.26,1.07,u)
	var ahead=Vector2.RIGHT.rotated(angle)
	var normal=ahead.orthogonal()
	var last=start+ahead*k*reach-normal*(sin(k*TAU)*65 if snake else 0)
	var n=22 if snake else 1
	var alpha=1.0-smoothstep(.50,1.,u)
	for i in n:
		var dist=lerpf(k,f,(i+1.0)/n)
		var end=start+ahead*(reach*dist)-normal*(sin(dist*TAU)*65 if snake else 0)
		flow(m,last,end,w*2.5,age+i*.013,alpha)
		last=end
	var diameter=w*(1.04+1.36*smoothstep(0.,.14,u))
	if not app.reduce and not app.frugal and not snake:
		var lit=smoothstep(0.,.12,u)*alpha
		var tip=last-ahead*minf((last-start).length(),w*1.9)
		for side in [-1,1]:
			var edge=normal*side*w*.48
			flow(m,tip+edge,last,w*.61,age,lit*.74)
	mist(m,last,diameter+22,age,alpha)
	glint(last,diameter*.63,Color(pigment(m),.66*alpha))
	if app.reduce or app.frugal:return
	for i in 9:
		var phase=fmod(float(i)*.356+seed*.27+u,1.)
		var dist=lerpf(k,f,phase)
		var bend=sin(dist*TAU)*65 if snake else 0.
		var side=sin(seed+i*7.)*w*(1.-phase)
		var a=start+ahead*reach*dist-normal*(bend+side)
		glint(a,3.5+4*phase,Color(pigment(m),alpha*.8))

func spell(f):
	var type=f[0]
	var m=int(f[1])
	var life=app.db.handLifetimes.get(type,.74)
	var age=floor(f[2]*30.0)/30.0
	if age<0 or age>=life:return
	var u=age/life
	var strength=1-smoothstep(.6,1.,u)
	var p=Vector2(f[3],f[4])
	var q=Vector2(f[5],f[6])
	var a=f[7]
	var seed=f[8]
	var c=pigment(m)
	if a.is_empty():
		if not f[10]:ejecta(q,m,u,seed,clampf(f[9]*1.2,32.,105.))
		bloom(m,q,maxf(50,f[9]*2.1),age,strength)
		if p.distance_to(q)>70:flow(m,p,q,23,age,.6*strength)
		return
	p=Vector2(a[0],a[1])
	var theta=a[2]
	var reach=a[3]
	var size=a[4]
	if type not in ["royal","flush"]:glint(p,64,Color(c,.7*(1.-smoothstep(0,.48,u))))
	match type:
		"single","pair","straight":trail(m,p,theta,reach,size,age,u,seed,type=="straight")
		"triple":
			for b in [-.32,0,.32]:trail(m,p,theta+b,reach,size,age,u,seed)
		"four":
			if age<.18:flow(m,p,p-Vector2(0,minf(300,300*age/.14)),32,age)
			for i in f[11].size():
				var j=age-f[11][i]
				if j<0:continue
				var center=p-Vector2(0,300+50*i)
				var span=size*(2.1-.4*i)*smoothstep(0,.085,j)
				for signum in [-1,1]:
					var end=center+Vector2(span*signum,0)
					flow(m,center,end,78,j,strength)
					mist(m,end,58,j,strength)
				bloom(m,center,117,j)
				if not app.frugal and j<.31:
					for side in [-1,0,1]:
						var width=size*(2.1-.4*i)
						crown(m,center+Vector2(side*width*.66,0),minf(148,width*.86),j*.45/.31,.78)
		"house":
			var edge=1.-smoothstep(.3,1.,u)
			if not app.reduce:
				var front=1.-pow(1.-clampf(u*5.5,0.,1.),3.)
				# Feather the actual outside edge instead of a hard wedge.
				for seg in 10:
					var d0=Vector2.from_angle(theta+size*(seg*.2-1.))
					var d1=Vector2.from_angle(theta+size*((seg+1)*.2-1.))
					flow(m,p+d0*reach*front,p+d1*reach*front,32+9*front,age,.66*edge)
			for i in 17:
				var d=Vector2.RIGHT.rotated(theta+size*(i/8.-1.))
				var tail=p+d*reach*smoothstep(.04,1.02,u)
				var rim=p+d*reach
				if i%2==0:flow(m,tail,rim,reach*.18,age+i*.154,.56*edge)
				bloom(m,rim,(100+sin(i*7.+seed)*26)*(.43+.57*smoothstep(0.,.14,u)),age,.79*edge)
		"royal":
			for j in (14 if app.frugal else 19):
				var z=age-.022*j
				var target=Vector2(187+fposmod(seed*91+j*551,920),64+fposmod(77*j+seed*23,337))
				if z>0:bloom(m,target,187,z,strength)
		_:bloom(m,q,size*2.2,age,strength)

func weather_envelope(f):
	return smoothstep(-.08,.2,f[1])*smoothstep(0,.38,f[2])

func weather(f,exposure):
	var kind=f[0]
	var age=f[1]
	var seed=f[3]
	var royal=f.size()>4 and f[4]
	var gain=weather_envelope(f)*exposure
	var cycle=floori(age)
	var phase=age-cycle
	# A single seeded weather system lives across the whole cast. Only
	# impact accents follow the one-second beat. Never restart the storm.
	if royal and cycle>0 and not app.reduce:
		var mask={"fire":1,"frost":2,"quake":4,"gale":8}[kind]
		for i in (6 if app.frugal else 10):
			var stamp=phase-.025*i
			var p=Vector2(167+fposmod(seed*91+i*551+cycle*137,950),80+fposmod(77*i+seed*23+cycle*91,318))
			if stamp>0 and stamp<.76:bloom(mask,p,138,stamp,.62*gain)
	var n=12 if app.reduce else 19 if app.frugal else 31
	match kind:
		"gale":
			if gale_seed!=seed:prepare_gale(seed)
			var path=gale[clampi(roundi(age*30.),0,gale.size()-1)]
			for i in 4:
				var pos=path[i]
				tile("tempest-gale",5,6,(int(30*age)+i*7)%30,pos,216,248,Color(1,1,1,gain))
				mist(8,pos+Vector2.DOWN*55,148,age+i*.2,gain)
				var wake=pos+Vector2.UP*phase*80.
				if not app.reduce:
					flow(8,wake+Vector2.DOWN*47,wake,32,age+i*.2,gain*(1.-phase))
					if royal:glint(wake,58,Color(.54,1.,.88,gain*.32))
		"quake":
			var epicentre=Vector2(632+sin(seed*92+cycle*2.5)*134,237+cos(seed*63+cycle*1.8)*53)
			if not app.reduce:
				mist(4,epicentre,215,age,gain*.63)
				bloom(4,epicentre,252,phase,gain)
			if not app.frugal and not app.reduce:
				var rise=smoothstep(.02,.30,phase)
				for crack in 6:
					var theta=seed+crack*2.4
					var terr=epicentre+Vector2.from_angle(theta)*Vector2(259.,126.)*rise
					var root=terr+Vector2.UP*rise*(21+9*cycle%31)
					flow(4,terr,root,112.,phase,.80*gain*(1.-phase))
					crown(4,root,115.+17.*crack,phase-.08,.68*gain)
			for i in (10 if app.frugal else 14):
				var start=epicentre
				for j in 8:
					var pos=start+Vector2.RIGHT.rotated(TAU*i/(10 if app.frugal else 14)+sin(seed*180+j*73+i+cycle)*.34)*81*Vector2(1,.57)
					if phase>j*.034:
						line(start,pos,Color(.96,.42,.12,.62*gain*(1.-smoothstep(.34,.99,phase))),2.6)
						if j%2:bloom(4,pos,156,phase-j*.034,gain)
					start=pos
		_:
			var ice=kind=="frost"
			var sand=kind=="sand"
			var m=2 if ice else (12 if sand else 1)
			for j in n:
				var pos=Vector2(app.driver.rules.v_LEFT+fposmod(553*j+seed*1831,app.driver.rules.v_RIGHT-app.driver.rules.v_LEFT),52+fposmod(77*j+seed*211,382))
				var u=fposmod(age*(1.36 if ice else .96)+j*.218,1)
				var d=146+sin(5*j+seed*61)*54
				if kind=="fire":d*=.87+.32*age/maxf(.01,age+f[2])
				if royal:d*=1.13
				if sand:
					pos.x=88+fposmod(pos.x+age*185,1100)
					tile("tempest-sand",5,6,(int(age*30)+j*7)%30,pos,d*1.7,d,Color(1,1,1,.32*gain))
				elif u<.37:
					var v=Vector2(179 if ice else -68,-247)*(1-u/.37)
					var tip=pos+v
					flow(m,tip+v*.4,tip,14 if ice else 38,u,gain)
					mist(m,tip,36 if ice else 67,u,gain)
				else:
					bloom(m,pos,d,u-.37,gain)
					if ice:
						var expansion=.22+.78*smoothstep(.37,.63,u)
						var thaw=1.-smoothstep(.68,1.,u)
						tile("tempest-frost",5,6,int((u-.37)*30),pos,d*1.4*expansion,d*.75*expansion,Color(1,1,1,.60*gain*thaw))
			if ice:
				for i in (18 if app.reduce else 44 if app.frugal else 106):
					var a=Vector2(fposmod(174*i-age*155,1198),fposmod(i*99+age*224,490))
					line(a,a+Vector2(-5,7),Color(.65,.88,1,.62*gain),1.3)


func crown(mask,point,diameter,age,alpha=1.):
	if age<0 or age>=.5 or diameter<=0 or mask<=0:return
	var frame=5 if app.reduce else int((age+.000001)*30.)
	var gain=alpha*.42*(1.-2*age) if app.reduce else alpha
	tile("crest-"+str(int(mask)),5,3,frame,point-Vector2(0,diameter*.04),diameter,diameter,Color(1,1,1,gain))

func secondary(data):
	for beam in data.get("rays",[]):
		crown(beam.mask,Vector2(beam.x,app.driver.rules.v_WALL_TOP),96,t-beam.start,.82)
	for f in data.devices.get("bursts",[]):crown(f.m,Vector2(f.x,f.y),f.r,t-f.start)
	for f in data.siege.get("duoFx",[]):
		var age=t-f.start
		if age<0 or age>=.77:continue
		var u=age/.77
		var c=pow(1.-u,1.2)
		var m=int(f.get("mask",15))
		var p=Vector2(f.x,f.y)
		if f.kind=="chorus":
			var radius=app.driver.rules.v_fusionRadius
			var swell=1. if app.reduce else 1.-pow(1.-u,7.)
			glint(p,radius,Color(pigment(m),.28*c))
			crown(m,p,265,age,.82*c)
			for i in 42:draw_arc(p,radius,i*TAU/42,(i+.43)*TAU/42,4,Color(pigment(m),c),1.3,true)
			var count=6 if app.reduce or app.frugal else 14
			for i in count:
				var a=TAU*i/count+f.start
				var q=p+Vector2.from_angle(a)*radius*swell*(.93+.07*sin(i*5.8+u*6))
				mist(1<<(i%4) if f.get("encore") else m,q,61,age,c)
		elif f.kind=="parry":
			var axis=Vector2(f.dx,f.dy).normalized().orthogonal()
			glint(p,33,Color(IVORY,c))
			for signum in [-1,0,1]:
				var at=p+axis*signum*(18+u*12)
				draw_arc(at,(9 if signum else 14)*(1+u*.78),0,TAU,7,Color("b3afff",c),2)
		else:
			glint(p,58,Color(pigment(m),.64*c))
			if f.kind=="birth":mist(14,p,74,age,c)
			else:
				for i in 8:
					var q=p+Vector2(38,13)*Vector2.from_angle(i*TAU/8+(0 if app.reduce else u*2))-Vector2(0,u*55)
					mist(m,q,23,age,c)

func signature(f):
	var p=Vector2(f[0],f[1])
	var m=int(f[2])
	var r=f[4]
	var age=f[3]
	if age<.34:
		mist(m,p,r*(.19+.46*age/.34),age)
		return
	var k=age-.34
	var tint=pigment(m)
	bloom(m,p,r*2.,k)
	for j in (5 if app.frugal else 9):
		var d=Vector2.from_angle(f[7]+j*2.4)
		var q=p+d*r*(1.-exp(-k*8.))
		glint(q,20,Color(tint,maxf(0.,1.-k/.67)))
	if f[5]==0 and k>=.18:
		crown(m,p,2.*r,k-.18)
		bloom(m,p,r*1.45,k-.18,.76)

func tech(data):
	var f=data.get("techEffect")
	if f and t-f.start<.65:
		var age=t-f.start
		var decay=1.-age/.65
		if f.kind=="surge":
			var center=Vector2(f.x,f.y-f.depth*(1.-pow(decay,3.)))
			for i in 13:
				var v=(i-6.)/6.
				mist(8,center+Vector2(v*f.width,v*v*22.),66,age+i*.05,decay)
			flow(8,center-Vector2.RIGHT*f.width,center+Vector2.RIGHT*f.width,64.,age,decay)
		elif f.kind=="arc":
			for j in range(1,f.points.size()):
				var a=Vector2(f.points[j-1].x,f.points[j-1].y)
				var b=Vector2(f.points[j].x,f.points[j].y)
				var path=PackedVector2Array()
				for i in 15:
					var u=i/14.
					path.append(a.lerp(b,u)+(a-b).normalized().orthogonal()*sin(u*PI)*sin(i*143.7+floor(age*25.)*2.4)*11.)
				flow(10,a,b,24,age,decay)
				draw_polyline(path,Color(.54,.5,1.,decay*.74),6.*decay+.1,true)
				draw_polyline(path,Color(.94,1.,1.,decay),1.65,true)
				crown(10,b,77.,age)
	if data.get("frostOrigin") and t-data.frostPulse<.8:
		var o=data.frostOrigin
		var age=t-data.frostPulse
		var k=age/.8
		var p=Vector2(o.x,o.y)
		var r=o.radius*(1.-pow(1.-k,5.))
		ring(p,r,Color(AQUA,1.-k),2.)
		for i in (13 if app.frugal else 27):
			var q=p+Vector2.from_angle(TAU*i/(13 if app.frugal else 27))*r
			if q.y<713:mist(2,q,93,age+i*.13,1.-k)

# Cache 121 samples from one local simulation, independent of frame rate and
# game RNG. Seek the largest remaining coverage gap after each impact.
var gale_seed=null
var gale=[]
func prepare_gale(seed_value):
	gale_seed=seed_value
	gale=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=hash(str(seed_value))
	var positions=[Vector2(218,123),Vector2(1055,361),Vector2(795,127),Vector2(480,352)]
	var speeds=[Vector2(1,.68),Vector2(-1,-.44),Vector2(-1,.89),Vector2(1,-.36)]
	var visits=[]
	visits.resize(40)
	visits.fill(0)
	for j in 4:speeds[j]=speeds[j].rotated(rng.randf_range(-.24,.24)).normalized()
	for step in 241:
		gale.append(positions.duplicate())
		for j in 4:
			var p=positions[j]
			var u=speeds[j]
			var next=p+u*(14.7+j*.85)
			var edge=next.x<185. or next.x>1095. or next.y<109. or next.y>384.
			for i in range(j):
				var normal=(next-positions[i]).normalized()
				if next.distance_squared_to(positions[i])<8600. and (u-speeds[i]).dot(normal)<0.:
					speeds[i]=speeds[i].bounce(normal).rotated(rng.randf_range(-.27,.27))
					u=u.bounce(normal).rotated(rng.randf_range(-.32,.32))
			var far=-INF
			var aim=Vector2.ZERO
			if not edge:
				var cell=clampi(roundi((p.x-190)/100.),0,9)+10*clampi(roundi((p.y-111)/89.),0,3)
				visits[cell]+=1
			for cell in (40 if edge else 0):
				var delta=Vector2(190+cell%10*100,111+int(cell/10)*89)-p
				var dist=delta.length_squared()
				if dist<7600.:visits[cell]+=1
				if edge:
					var score=dist/(1.+visits[cell])+rng.randf()*71000.
					if score>far:
						far=score
						aim=delta
			if edge:
				u=aim.normalized().rotated(rng.randf_range(-.32,.32))
				if next.x<185. or next.x>1095.:u.x=signf(640.-p.x)*maxf(.32,absf(u.x))
				if next.y<109. or next.y>384.:u.y=signf(248.-p.y)*maxf(.45,absf(u.y))
			speeds[j]=u.normalized()
			positions[j]=(p+speeds[j]*(14.7+j*.85)).clamp(Vector2(185,109),Vector2(1095,384))

# Depth, height, launch velocity and drag are evaluated at the same age
# as the 30-frame atlas. No additional scheduling, hit tests or gameplay RNG.
func ejecta(at:Vector2,mask:int,u:float,phase:float,radius:float):
	if u<=0. or u>=1. or app.reduce:return
	var tint=pigment(mask)
	var mix=mask&(mask-1)
	var count=5 if app.frugal else (15 if mix else 10)
	var drift=Vector3(0.,0.,0.)
	if mask&8:drift.x=17.
	if mask&1:drift.z=22.
	for j in count:
		var progress=clampf(u*1.18-fposmod(j*.271,.18),0.,1.)
		if progress<=0. or progress>=1.:continue
		var spin=phase+2.4*j+(.94*progress if mask&8 else 0.)
		var dir=Vector3(cos(spin),sin(spin),0.)
		var fan=dir*radius*(.57+.41*sin(2.8*j+.32*phase))
		var height=(20.+14.*sin(phase+7.*j))*(1.23 if mix else 1.)
		var pos=fan*(1.-pow(1.-progress,2.))+drift*progress
		pos.z+=height*4.*progress*(1.-progress)
		var vel=fan*2.*(1.-progress)+drift
		vel.z+=height*4.*(1.-2.*progress)
		var spot=at+Vector2(pos.x,pos.y*.52-pos.z)
		var a=smoothstep(.0,.1,progress)*(1.-smoothstep(.42,1.,progress))
		var ray=Vector2(vel.x,.52*vel.y-vel.z).normalized()
		var weight=clampf(1.+pos.y*.007,.58,1.6)
		var extent=(3.+float(j%4))*weight
		if mask&4:
			var width=ray.orthogonal()*2.*weight
			draw_colored_polygon(PackedVector2Array([spot+ray*extent,spot+width,spot-ray*extent,spot-width]),Color(tint,a*.8))
		else:draw_line(spot-ray*extent,spot,Color(tint,a*.81),1.3*weight,true)
		if j%3==0:glint(spot,9.*weight,Color(tint,a*.65))
		draw_circle(spot,weight,Color(tint.lightened(.63),a),true,-1,true)

func eclipse(data):
	var pulse=data.get("maskFlash")
	if not pulse:return
	var u=(t-pulse.time)/.93
	if u<0 or u>=1:return
	var n=2 if pulse.dual else 1
	var core=Vector2(640.,248.)
	var amount=smoothstep(0.,.19,u)*(1.-smoothstep(.47,1.,u))
	for i in n:
		var col=Color("ff585a" if i else "61cfff")
		var dir=1. if i else -1.
		var d=0. if app.reduce else 305.*(1.-smoothstep(0.,.37,u))
		var point=core+Vector2(dir*d,-52.*sin(PI*u))
		glint(point,165.,Color(col,amount*.68))
		if not app.reduce:
			for k in 3:
				var v=u-k*.06
				if v<=0 or v>.8:continue
				draw_set_transform(point,dir*.31,Vector2(1.,.35+.05*k))
				draw_arc(Vector2.ZERO,26.+147.*v,dir*u*8.,dir*u*8.+4.1,44,Color(col,amount*.43),2.2,true)
				draw_set_transform(Vector2.ZERO)
	if u>.24:
		var v=(u-.24)/.76
		for j in (8 if pulse.dual else 4):
			var end=Vector2(210.+fposmod(351.*j,855.),93.+fposmod(j*219.,310.))
			flow(1 if pulse.dual and j%2 else 10,core,core.lerp(end,smoothstep(0.,.38,v)),46,u*.93,.78*amount)
		ejecta(core,15 if pulse.dual else 10,v,1.8,263.)
