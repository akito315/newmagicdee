extends Node2D
const GOLD=Color("dfbe85")
const IVORY=Color("fff0d0")
const AQUA=Color("a4cabb")
const DIM=Color("bdb6b4")
const INK=Color("15121b")
const RED=Color("fa7657")
const COLORS=["e3b883","ff7734","72caff","c8f4ff","d79950","ff5726","a8ca96","ff8d46","72dec0","ff9575","51ebfa","c6befa","efd698","ffd593","7bd7c3","fff4c2"]
const SUITS=["火","水","土","風"]
const HERO=["apprentice","puppeteer","trap-mage","artificer"]
const MAPS=["ruined-pass","chapter-2","chapter-3","chapter-4","chapter-5","chapter-6"]
const MONSTERS=["raider","archer","void-bat","void-wolf","siege-ogre","overlord"]
var app
var g: Dictionary
var t=0.0

func pigment(mask):
	return Color(COLORS[clampi(int(mask),0,15)])

func tile(key:String,cols:int,rows:int,id:int,c:Vector2,w:float,h:float=0,tint:Color=Color.WHITE,theta:float=0,margin:float=1):
	var tex=app.atlas(key)
	if tex==null:return
	var cell=tex.get_size()/Vector2(cols,rows)
	var src=Rect2(Vector2(id%cols,int(id/cols)%rows)*cell,cell).grow(-margin)
	var size=Vector2(w,h if h else w)
	if theta:
		draw_set_transform(c,theta)
		draw_texture_rect_region(tex,Rect2(-size/2,size),src,tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(tex,Rect2(c-size/2,size),src,tint)

func image(key,box,tint=Color.WHITE):
	var tx=app.texture(key)
	if tx:draw_texture_rect(tx,box,false,tint)

func line(a,b,color,width=1.0):
	draw_line(a,b,color,width,true)

func box(r,fill=INK,edge=GOLD,rad=5,weight=1):
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(weight)
	style.set_corner_radius_all(rad)
	style.corner_detail=5
	draw_style_box(style,r)

func label(s,x,y,w,sz=18,color=IVORY,align=HORIZONTAL_ALIGNMENT_CENTER):
	var font=app.font
	var a=Vector2(x,y)
	draw_string(font,a+Vector2(1,2),str(s),align,w,sz,Color(0,0,0,.82))
	draw_string(font,a,str(s),align,w,sz,color)

func copy(s,r,sz=16,color=DIM,align=HORIZONTAL_ALIGNMENT_CENTER):
	draw_multiline_string(app.font,r.position+Vector2(0,sz),str(s),align,r.size.x,sz,
		maxi(1,int(r.size.y/(sz*1.36))),color,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE)

func glint(at,r,color):
	var tex=app.glow
	draw_texture_rect(tex,Rect2(at-Vector2.ONE*r,Vector2.ONE*2*r),false,color)

func bar(at,w,h,amount,col):
	draw_rect(Rect2(at-Vector2(w*.5+1,1),Vector2(w+2,h+2)),Color("0b0913d9"))
	draw_rect(Rect2(at-Vector2(w*.5,0),Vector2(w*clampf(amount,0,1),h)),col)

func ring(at,r,color,width=1.4):
	draw_arc(at,r,0,TAU,48,color,width,true)

func shadow(at,w):
	draw_set_transform(at,0,Vector2(1,.36))
	draw_circle(Vector2.ZERO,w,Color("0c0a1399"))
	draw_set_transform(Vector2.ZERO)

const LIDS=[
	[[102,31],[87,30,96],[76,32,87],[63,30,72],[58,31]],
	[[60,17],[51,15,57],[45,15,51],[39,15,45],[36,17]],
	[[100,28],[82,26,91],[78,28,88],[69,26,78],[60,28]],
	[[103,32],[85,34,94],[74,35,86],[66,34,75],[57,32]]]

func pose_region(key,rows,frame,foot,top,base,tilt,tint):
	var tex=app.texture(key)
	if not tex:return
	var cell=tex.get_size()/Vector2(8,rows)
	var source=Rect2(Vector2(frame%8,int(frame/8)+top)*cell,cell*Vector2(1,base-top))
	source.position.x+=2
	source.size.x-=4
	draw_texture_rect_region(tex,Rect2(foot+Vector2(-39,-56+78*top)+tilt,Vector2(78,(base-top)*78)),source,tint)

# The actor coordinate is a floor contact. Preserve the logical wall and
# draw the sprite from its boot pivot, including the southern perspective.
func foot_y(y):
	return y-smoothstep(548.,622.,y)*19.

func actor(a,role,echo=false):
	var at=Vector2(a[0],foot_y(a[1])-15.)
	var time=t+a[13]
	var summon=role==1 and a[14]<a[6]
	var age=a[14] if summon else a[6]
	var kind="fixed" if summon else a[7]
	var moving=a[4]
	var acting=age>=0 and age<.36
	var cue=.043 if kind=="auto" else .09 if kind=="fixed" and role==2 else [.068,.084,.072,.081][role]
	var release=acting and age>=cue and age<(.183 if kind=="auto" else .245)
	var prep=acting and age<cue and age>=cue*.33 and not moving and kind!="auto"
	var tint=Color("a1eaffdc") if echo else Color.WHITE
	if echo and a[11]-a[10]<1.:
		var u=echo_gate(at,a[11]-a[10],false)
		tint.a*=.23+.77*u
	var dir=int(a[2])%8
	var feet=int(a[3])%8 if moving else dir
	var idle=fposmod(time+role*.51,6.75+.64*role)
	var accent=not moving and not acting and not app.reduce and idle>4. and idle<4.84
	var row=2 if prep else 3 if release else 1 if accent or acting and age<.318 else 0
	var pace=TAU*a[5]
	var gait_gain=[1.35,.74,1.09,1.17][role]
	var habit=sin(time*.83+role)*.51+sin(time*1.45)*.56
	var shift=(sin(pace)*gait_gain if moving else habit)
	if accent:shift+=sin(PI*(idle-4.)/.84)*[-1.8,1.11,-1.5,1.87][role]
	var lift=sin(pace)*sin(pace)*1.82 if moving else 1.1*sin(time*2.95+role)
	if app.reduce:
		shift=0.
		lift=0.
	var delta=Vector2(shift,-lift)
	var shoulder=Vector2.UP.rotated(dir*PI/4.)
	if acting:
		var ease=smoothstep(0.,cue+.04,age)*(1.-smoothstep(cue+.06,.36,age))
		var windup=sin(PI*minf(1.,age/cue))
		if not app.reduce:
			delta+=shoulder*([3.1,1.7,3.45,2.47][role]*ease-1.28*windup)
			delta+=Vector2(0.,windup*(1.41 if role==2 else -.52))
		glint(at+Vector2.UP*17+shoulder*23,28,Color(pigment(a[12]),.65))
	shadow(at+Vector2(0,15),16)
	if kind=="fixed" and release and not moving:
		tile("cast-directions",8,4,role*8+(dir+4)%8,at+Vector2(0,-20),76,76,tint)
	else:
		var seam=.67 if role==1 else .64
		var key=HERO[role]
		var gait="puppeteer-conduct" if role==1 else key+("-stride" if moving else "-action")
		var rows=12 if role==1 else 10 if moving else 4
		var frame=feet+8*(int(a[5]*rows)%rows if moving else 0)
		pose_region(gait,rows,frame,at,seam,1.,Vector2.ZERO,tint)
		var upper=key+"-action"
		var upper_rows=4
		var index=dir+8*row
		if role==1:
			upper="puppeteer-conduct"
			upper_rows=12
			var flourish=4*pow(sin(PI*age/.36),2.) if acting else 0.
			index=(feet if moving and not acting else dir)+8*(int((a[5]*12 if moving else t*9)+flourish)%12)
		elif moving and not acting and feet==dir:
			upper=gait
			upper_rows=rows
			index=frame
		pose_region(upper,upper_rows,index,at,0.,seam+.04,delta,tint)
		if not app.reduce and not moving and row==0 and dir>=2 and dir<=6 and not echo:
			var blink=fposmod(time+role*.47,3.53+.28*role)
			if blink>2.7 and blink<2.83:
				var eye=LIDS[role][dir-2]
				for ex in [eye[0],eye[2] if eye.size()==3 else 0]:
					if ex:
						var q=at+delta+Vector2(-39,-56)+Vector2(ex,eye[1])*78./(96. if role==1 else 160.)
						draw_circle(q,1.6,Color("e3ab8a"))
						line(q-Vector2(1.5,0),q+Vector2(1.5,0),Color("431e28"))
	if acting:gesture(at+delta,shoulder,role,kind,age,int(a[12]),echo)
	if echo:
		bar(at-Vector2(0,63),46,3,a[8]/maxf(1,a[9]),AQUA)
		bar(at-Vector2(0,69),46,2,a[10]/maxf(1,a[11]),GOLD)

func monster(id:int,center,size,pose=0,dir=0,color=Color.WHITE):
	var slot=app.driver.rules.v_wingIds.find(id)
	if slot>=0:
		app.flight.stamp(self,slot,center,size,absi(int(dir))%5,color)
	elif id<6:tile(MONSTERS[id],4,2,pose,center,size,size,color,0,2)
	elif id<14:tile("invaders",4,2,id-6,center,size,size,color,0,9)
	else:
		var tex=app.texture("crystal-clan" if id<26 else "crown-clan")
		var rows=[0,356,684,1086] if id<26 else [0,348,693,1086]
		var cell=(id-14)%12
		var y=int(cell/4)
		var src=Rect2(cell%4*362,rows[y],362,rows[y+1]-rows[y]).grow(-4)
		var extent=Vector2(size,size)
		draw_set_transform(center,0.,Vector2(-1. if dir<0 else 1.,1.))
		draw_texture_rect_region(tex,Rect2(-extent*.5,extent),src,color)
		draw_set_transform(Vector2.ZERO)

func update_state(state):
	g=state
	t=g.get("time",0.0)
	queue_redraw()

# The same cell number refers to different items in the three original atlases.
func draw_equipment(ordinary,vault,relic,pos,w):
	if vault>=0:tile("treasury",6,4,int(vault),pos,w)
	elif relic>=0:tile("reliquary",4,6,int(relic),pos,w)
	elif ordinary>=0:tile("loot-relics",4,4,int(ordinary),pos,w)

func echo_gate(p,age,outgoing):
	var frame=clampi(floori(age*12.),0,11)
	var k=frame/11.
	if app.reduce:return k
	var life=sin(k*PI)
	var c=Color(.43,.92,1.,life)
	glint(p+Vector2.UP*21,57.*life,c)
	for side in [-1.,1.]:
		var path=PackedVector2Array()
		for i in 10:
			var a=k*TAU+i*.38
			path.append(p+Vector2(side*cos(a)*(18.+life*12.),13.-i*7.-(k if outgoing else 1.-k)*17.))
		draw_polyline(path,c,1.5,true)
		glint(path[-1],17,c)
	return smoothstep(.0,.86,k)

# Individual release beats, registered to the eight directions of the torso.
# Nothing in this layer can move an entity or extend a skill's duration.
func gesture(at,d,role,kind,age,mask,echo):
	if age<0. or age>.36 or app.reduce:return
	var u=age/.36
	var strength=sin(PI*pow(u,.8))*(.41 if echo else .94)
	var right=Vector2(-d.y,d.x)
	var wrist=at+Vector2.UP*18.+d*15.
	var hue=pigment(mask)
	var length=1.-pow(1.-u,3.)
	if kind=="auto":
		glint(wrist+d*(5.+12.*length),11,Color(hue,strength*.63))
		return
	match role:
		0:
			# The seal leaves the casting hand with a short forward snap.
			var dir=d.rotated((length-.88)*.94)
			var lead=wrist+dir*(5.+14.*length)
			var size=8.+6.*sin(PI*u)
			if not echo:tile("crest-"+str(clampi(mask,1,15)),5,3,int(u*14),lead,size*2.2,size*2.2,Color(1,1,1,strength*.79),dir.angle())
			glint(lead,16.,Color(hue,strength))
			if kind=="fixed":
				for side in [-1,1]:
					var spark=at-Vector2(0,21)-d*14.+right*side*(9.+25.*length)
					glint(spark,20,Color(AQUA,strength*.72))
		1:
			for side in [-1,1]:
				var hand=wrist+right*(side*11.)+Vector2.UP*(4.+side*8.*sin(u*TAU))
				glint(hand,11.,Color(GOLD,strength))
				for thread in [-1,1]:
					var end=hand+d*(9.+length*15.)+right*thread*4.
					line(hand,end,Color(AQUA,strength*.72),.85)
		2:
			var palm=wrist+right*9.*(1.-length)
			var knot=palm+d*(5.+11.*length)
			glint(knot,16.,Color("c696ff",strength))
			if kind!="fixed":
				tile("rune-snare",4,2,mini(5,int(6.*u)),knot,19.,19.,Color(1,1,1,strength),u*PI)
		3:
			for side in [-1,1]:
				var nozzle=wrist+right*(side*(9.-6.*length))
				glint(nozzle,10.,Color("83ffee",strength))
				var tip=nozzle+d*(15.*length)
				line(nozzle,tip,Color(GOLD,strength),1.)
