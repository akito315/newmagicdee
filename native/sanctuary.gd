extends "res://painter.gd"

# Native UI kit. All rectangles are in the 1280 × 720 safe composition.
# The gold work is sampled at its own aspect ratio, separate from the type.
const ABYSS=Color("0d0b10")
const SNOW=Color("f2e8d6")
const LILAC=Color("c8b9ce")
const PINK=Color("e57a63")
const ICE=Color("aacabf")
const AMBER=Color("f5d392")
const BRASS=Color("aa8958")
const VELLUM=Color("e2ceab")
const DARK_METAL=Color("504234")
const RELIEF=Rect2(25,1,566,996)
const DRAGONS=Rect2(675,1,751,655)
const KEEP=Rect2(596,659,917,361)
const TRIM=[Rect2(8,40,1520,226),Rect2(8,345,1520,163),Rect2(8,602,1520,162),Rect2(21,836,1494,109)]
const ARMOURY=[Rect2(0,0,720,732),Rect2(722,0,720,732),Rect2(1454,0,695,732)]

func rhythm():
	return 0. if app.reduce else app.total_time

func section(key:String,src:Rect2,dest:Rect2,tint=Color.WHITE):
	var tx=app.texture(key)
	if tx:draw_texture_rect_region(tx,dest,src,tint)

func metal(which:Rect2,mid:Vector2,width:float,colour=Color.WHITE):
	var size=Vector2(width,width*which.size.y/which.size.x)
	section("gothic-relics",which,Rect2(mid-size*.5,size),colour)

func flourish(c:Vector2,w:float,ornate=false,opacity=.94):
	var src=TRIM[0 if ornate else 3]
	var size=Vector2(w,w*src.size.y/src.size.x)
	section("chapter-gilt",src,Rect2(c-size*.5,size),Color(1.,.96,.88,opacity))

func weapon_stamp(index,center,size,tint=Color.WHITE):
	var src=ARMOURY[clampi(index,0,2)]
	var extent=src.size*(size/src.size.y)
	section("armoury",src,Rect2(center-extent*.5,extent),tint)

func inscription(s,x,y,w,sz=21,col=IVORY,align=HORIZONTAL_ALIGNMENT_CENTER):
	var face=app.display_face
	var pt=Vector2(x,y)
	var words=str(s)
	while sz>12 and face.get_string_size(words,align,-1,sz).x>w:sz-=1
	draw_string(face,pt+Vector2(0,2),words,align,w,sz,Color(0,0,0,col.a*.8))
	draw_string(face,pt,words,align,w,sz,col)

func wash_rect(r:Rect2,c0:Color,c1:Color,vertical=false):
	var p=r.position
	var e=r.end
	var cols=PackedColorArray([c0,c0,c1,c1]) if vertical else PackedColorArray([c0,c1,c1,c0])
	draw_polygon(PackedVector2Array([p,Vector2(e.x,p.y),e,Vector2(p.x,e.y)]),cols)

func fade_ink(r:Rect2,col:Color):
	var half=Vector2(r.size.x*.5,r.size.y)
	wash_rect(Rect2(r.position,half),Color(col,0.),col)
	wash_rect(Rect2(r.position+Vector2(half.x,0),half),col,Color(col,0.))

func hairline(x,y,w,colour=BRASS):
	fade_ink(Rect2(x,y,w,1.),colour)

func edge_cut(r:Rect2,d:float):
	var a=r.position
	var b=r.end
	return PackedVector2Array([a+Vector2(d,0),Vector2(b.x-d,a.y),Vector2(b.x,a.y+d),b-Vector2(0,d),b-Vector2(d,0),Vector2(a.x+d,b.y),Vector2(a.x,b.y-d),a+Vector2(0,d),a+Vector2(d,0)])

func recess(r:Rect2,hot=false,colour=BRASS,opacity=.94):
	# Oxidised metal lip over an ink wash, with a reflected top bevel.
	var path=edge_cut(r,minf(6.,r.size.y*.14))
	var base=Color("15121a").lerp(colour,.10 if hot else .015)
	var upper=Color(base.lightened(.068 if hot else .025),opacity)
	var lower=Color(ABYSS,opacity)
	draw_polygon(path.slice(0,8),PackedColorArray([upper,upper,upper,lower,lower,lower,lower,upper]))
	draw_polyline(path,Color(colour,.85 if hot else .41),1.,true)
	hairline(r.position.x+4,r.position.y+1.5,r.size.x-8,Color(colour,.64 if hot else .23))
	if hot:hairline(r.position.x+4,r.end.y-2.,r.size.x-8,Color(IVORY,.75))

func press_rect(r:Rect2,hot,active,enabled=true):
	if not enabled:
		fade_ink(r,Color("18161bc9"))
		hairline(r.position.x,r.end.y-1,r.size.x,Color("675c534f"))
		return
	if r.size.x<82:
		recess(r,hot or active,GOLD if hot or active else BRASS,.86)
		return
	var on=hot or active
	fade_ink(r,Color("6c5031af") if hot else Color("513a595c") if active else Color("130f17c9"))
	var a=Color(GOLD,.89 if on else .35)
	hairline(r.position.x,r.position.y+1,r.size.x,a)
	hairline(r.position.x,r.end.y-1,r.size.x,a)
	if on:
		var c=r.get_center()
		var drift=sin(rhythm()*2.3)*2. if hot else 0.
		for side in [-1,1]:
			var at=c+Vector2(side*(r.size.x*.5-6.+drift),0)
			var v=Vector2(side*6,0)
			draw_polyline(PackedVector2Array([at+v+Vector2.UP*6,at,at+v+Vector2.DOWN*6]),GOLD,1.2,true)
			glint(at,12,Color(GOLD,.44))

func plaque_face(r,hot):
	var h=minf(r.size.y,r.size.x*.137)
	var ink=Color("ffedcb") if hot else Color("e0d1cc")
	section("chapter-gilt",TRIM[2 if hot else 1],Rect2(r.position.x,r.get_center().y-h*.5,r.size.x,h),ink)
	if hot:glint(r.get_center(),h*.76,Color("ffdf9029"))

func backdrop(key,tint):
	var texture=app.texture(key)
	if not texture:return
	var w=1280.+app.margin*2.
	var size=texture.get_size()
	var bounds=Vector2(w,720)
	var src=(bounds/maxf(w/size.x,720./size.y)).min(size)
	draw_texture_rect_region(texture,Rect2(-app.margin,0,w,720),Rect2((size-src)*.5,src),tint)

func screen_print(wide=false):
	# The painted ceiling sits on a single plane. No boxes around the whole screen.
	var bounds=Rect2(-app.margin,0.,1280.+app.margin*2.,720.)
	var vault=app.screen in ["roster","academy","inventory","pin","gold","report"] or (app.screen=="" and g.mode in ["reward","equipment","paused","win","lose"])
	draw_rect(bounds,ABYSS)
	backdrop("star-vault" if vault else "crescent-wall",Color("c5afc2") if vault else Color("e0cedf"))
	draw_rect(bounds,Color("0a07138e") if vault else Color("0a081050"))
	wash_rect(Rect2(-app.margin,0,bounds.size.x,210),Color("08060fd6"),Color("0d071100"),true)
	wash_rect(Rect2(-app.margin,485,bounds.size.x,235),Color("09061000"),Color("05040bec"),true)
	if not wide:
		fade_ink(Rect2(5,156,1270,444),Color("0a07146d"))
	if not app.reduce:
		for j in 19:
			var u=fposmod(rhythm()*(.022+.002*(j%4))+.379*j,1.)
			var point=Vector2(-app.margin+fposmod(j*371.,bounds.size.x)+12*sin(j+5*u),704.-674.*u)
			var col=Color(GOLD,.43*pow(sin(PI*u),2.))
			glint(point,6,col)
			draw_circle(point,.85,col)
	hairline(116,28,1048,Color(BRASS,.56))
	hairline(125,695,1030,Color(BRASS,.65))

func rose_window(c,r,ink,angle=0.):
	# Restrained quatrefoil tracery for currently active magic only.
	ring(c,r,Color(ink,ink.a*.77),.9)
	ring(c,r*.932,ink,.7)
	for i in 8:
		var a=angle+i*TAU*.125
		var mid=c+Vector2.from_angle(a)*r*.602
		draw_arc(mid,r*.324,a-2.07,a+2.07,16,ink,.88,true)
