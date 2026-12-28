extends "res://painter.gd"

const PULSE=Color("9352ff")
const LILAC=Color("c8abff")
const SNOW=Color("fcf9ff")
const ABYSS=Color("0b071c")
const ICE=Color("6cfff5")
const PLUM=Color("331169")
const PINK=Color("ff478d")
const GRAPE=Color("21123e")
const AMBER=Color("ffde7a")

func rhythm():
	return 0. if app.reduce else app.total_time

func slash(r:Rect2,col:Color,lean=10.,end=null):
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	var l=minf(lean,w*.33)
	var path=PackedVector2Array([Vector2(x+l,y),Vector2(x+w,y),Vector2(x+w-l,y+h),Vector2(x,y+h)])
	if end==null:draw_colored_polygon(path,col)
	else:draw_polygon(path,PackedColorArray([col,end,end,col]))
	return path

func nova(c:Vector2,ray:float,col:Color,skew=0.):
	var pts=PackedVector2Array()
	for i in 8:
		var dir=Vector2.from_angle(skew+TAU*i/8.)
		pts.append(c+dir*ray*(.24 if i%2 else 1.))
	draw_colored_polygon(pts,col)

func streak(r,col):
	for i in 5:
		slash(Rect2(r.position.x+i*9,r.position.y,10,r.size.y),Color(col,1.-i*.16),7)

func bold(s,x,y,sz,col,tilt=0.,border=0,out=ABYSS):
	var mat=Transform2D(tilt,Vector2.ONE,-.13,Vector2(x,y))
	# Give large type a forward lean without distorting the illustrations.
	mat.y.x-=.26
	draw_set_transform_matrix(mat)
	if border:draw_string_outline(app.font,Vector2.ZERO,s,0,-1,sz,border,out)
	draw_string(app.font,Vector2.ZERO,s,0,-1,sz,col)
	draw_set_transform(Vector2.ZERO)

func wave_ink(x,y,width,span,col,phase):
	var pts=PackedVector2Array()
	for j in 33:
		var u=j/32.
		pts.append(Vector2(x+width*u,y-95*u+span*sin(u*5+phase)))
	for j in range(32,-1,-1):
		var u=j/32.
		pts.append(Vector2(x+width*u,y-95*u+span*sin(u*5+phase)+3+span*.6*sin(u*PI)))
	draw_colored_polygon(pts,col)

func press_rect(r:Rect2,hot,active,enabled=true):
	var d=minf(14.,r.size.y*.25)
	var hi=SNOW if hot else Color("8835fa") if active else Color("36205d") if enabled else Color("241b36")
	var low=Color("dbd1ff") if hot else Color("5a24dd") if active else Color("1a102f") if enabled else Color("181327")
	slash(Rect2(r.position+Vector2(2,4),r.size),PULSE if hot else ABYSS,d)
	slash(r,hi,d,low)
	if hot or active:
		var x=r.position.x+8+(0. if app.reduce else 4*sin(rhythm()*7))
		slash(Rect2(x-8,r.position.y+4,d+6,r.size.y-8),ICE if active else PINK,d)
		nova(Vector2(r.end.x-6,r.position.y+5),9.,PULSE if hot else SNOW,.17)
	else:
		draw_line(r.position+Vector2(d,0),Vector2(r.end.x,r.position.y),Color("906ec67e"),1.,true)

func screen_print(wide=false):
	var x=-app.margin
	var w=1280+2*app.margin
	var t0=rhythm()*.55
	draw_rect(Rect2(x,0,w,720),Color("0b061bf5"))
	slash(Rect2(x-260,-10,w+520,750),Color("351078"),260,Color("110824"))
	glint(Vector2(1118,554),570,Color("8236ff8d"))
	for j in 6:
		wave_ink(x,680+j*21,w,56.,Color("9e5bff35"),t0+.15*j)
	for j in 2:
		var c=Vector2(1162,166)
		draw_arc(c,202+j*9,.63,-3.1,60,Color("b972ff62"),1.8,true)
		for i in 12:
			var p=c+Vector2.from_angle(.44-i*.26+t0*.14)*(202+j*9)
			nova(p,8. if i%4==0 else 3.,Color("d6aaff6d"))
	for j in 10:
		for i in 8-j/2:
			draw_circle(Vector2(x+8+i*11+j%2*5,25+j*11),maxf(.6,3.2-.25*i),Color("b58bff7b"))
	var r=Rect2(74,43,1132,636) if not wide else Rect2(60,34,1160,652)
	slash(r.grow(4.),Color("9455ff"),32,Color("621bdd55"))
	slash(r,Color("130929f9"),32,Color("0d091ff5"))
	# Ribbed arch and recessed metal corner bosses share the gate's crest.
	for side in [-1,1]:
		var x0=640.+side*(553. if wide else 540.)
		for i in 3:
			lancet(Vector2(x0,57+i*5),Vector2(-side*(185.-28*i),-8),1.65,LILAC)
			lancet(Vector2(x0,654-i*5),Vector2(-side*(170.-28*i),8),1.5,LILAC)
		lancet(Vector2(x0,67),Vector2(-side*18,-29),5.,PULSE)
	streak(Rect2(1165,41,34,12),ICE)
	nova(Vector2(82,662),20,SNOW,.17)
	nova(Vector2(104,671),7,PULSE)

# Faceted tracery shared by the sanctuary, the choice seals and the gate.
func lancet(c,axis,w,base,lit=SNOW):
	var s=axis.orthogonal().normalized()*w
	var p=c+axis*.36
	draw_polygon(PackedVector2Array([c,p+s,c+axis,p-s]),PackedColorArray([ABYSS,lit,base,Color("40256a")]))
	line(c+axis,p,Color(lit,.62),.8)

func rose_window(c,r,ink,angle=0.):
	for a in [.44,.89,1.]:
		draw_arc(c,r*a,0,TAU,48,ink,1.2,true)
	for i in 12:
		var d=Vector2.from_angle(i*TAU/12.+angle)
		var side=d.orthogonal()
		var p=c+d*r*.88
		line(c+side*r*.24,p,ink)
		line(c-side*r*.24,p,ink)
		if i%3==0:nova(c+d*r,r*.127,ink,angle)
		else:line(c+d*r*.96,c+d*r*1.04,ink,2)

func finial(c,side,accent):
	for j in 4:
		var a=(.58-j*.34)
		var n=Vector2(cos(a)*side,-sin(a))
		lancet(c+n*37,Vector2((23-j*3)*side,-35+j*5),6-j*.65,accent)
	for i in 12:
		var angle=i*PI/6
		var n=Vector2.from_angle(angle)
		line(c+41*n,c+43*n,LILAC,1.5)
	var top=c+Vector2.UP*42
	lancet(top+Vector2.DOWN*7,Vector2.UP*24,8,accent)
	nova(top+Vector2.UP*2,5,accent)
	glint(top,13,Color(accent,.52))
