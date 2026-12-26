extends "res://painter.gd"

# Portraits and local effects use a single source-pixel to canvas transform.
# The width of the physical display only controls placement and scenery.
static func painting_rect(source:Vector2,margin:float) -> Rect2:
	var size=source*(720./source.y)
	# Trim only the outer streamers of the panorama on narrow displays.
	var right=1280.+margin+maxf(0.,size.x-1504.-2.*margin)
	return Rect2(Vector2(right-size.x,0.),size)

func scenery(painting:Texture2D):
	var src=painting.get_size()
	var art=painting_rect(src,app.margin)
	var left=-app.margin
	var t0=0. if app.reduce else app.total_time
	var fade=art.size.x*.20
	if art.position.x+fade>left:
		# An independent, full-height landscape behind the clear part of the sky.
		var keep=app.texture("moon-keep")
		var w=maxf(720.*keep.get_width()/keep.get_height(),(art.position.x-left+40.)/.74)
		var h=w*keep.get_height()/keep.get_width()
		var right=art.position.x+w*.22
		var tint=Color("c6aeed") if app.classic else Color("779ee3")
		draw_texture_rect(keep,Rect2(right-w,(720.-h)*.32,-w,h),false,tint)
		for i in 4:
			var point=Vector2(art.position.x-110.-169.*i+57.*sin(.116*t0+i),393.+26.*i+17.*cos(.24*t0+i))
			draw_set_transform(point,.07,Vector2(1.,.18))
			glint(Vector2.ZERO,420.,Color(.68,.60,1.,.10))
		draw_set_transform(Vector2.ZERO)
	# Feather only the landscape edge. The furthest character starts beyond 20%.
	var corners=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
	var pts=PackedVector2Array()
	var uv=PackedVector2Array()
	var colors=PackedColorArray([Color(1,1,1,0),Color.WHITE,Color.WHITE,Color(1,1,1,0)])
	for corner in corners:
		pts.append(art.position+corner*Vector2(fade,art.size.y))
		uv.append(corner*Vector2(.20,1.))
	draw_polygon(pts,colors,uv,painting)
	draw_texture_rect_region(painting,Rect2(art.position+Vector2(fade,0),Vector2(art.size.x-fade,720.)),Rect2(src.x*.20,0,src.x*.8,src.y))
	return art

func bevel_path(r:Rect2,d:float):
	var a=r.position
	var b=r.end
	return PackedVector2Array([a+Vector2(d,0),Vector2(b.x-d,a.y),Vector2(b.x,a.y+d),b-Vector2(0,d),b-Vector2(d,0),Vector2(a.x+d,b.y),Vector2(a.x,b.y-d),a+Vector2(0,d),a+Vector2(d,0)])

func inlay(at:Vector2,w:float,col:Color):
	var p=PackedVector2Array([at-Vector2(w,0),at-Vector2(0,w),at+Vector2(w,0),at+Vector2(0,w)])
	draw_colored_polygon(p,col)
	draw_colored_polygon(PackedVector2Array([p[0],p[1],p[2]]),col.lightened(.36))

func plaque(r:Rect2,hot:bool,active:bool,enabled=true):
	var edge=Color("fbe2a2") if hot or active else Color("99805f") if enabled else Color("51495a")
	var hi=Color("874525") if active else Color("313450") if hot else Color("202337") if enabled else Color("171826")
	var low=Color("391124") if active else Color("090c1b")
	var d=minf(8.,r.size.y*.17)
	var rim=bevel_path(r,d)
	var inside=rim.slice(0,8)
	var bg=PackedColorArray()
	for p in inside:bg.append(hi.lerp(low,(p.y-r.position.y)/r.size.y))
	draw_polygon(inside,bg)
	draw_polyline(rim,Color("080813"),4,true)
	draw_polyline(rim,edge,1.35,true)
	draw_polyline(bevel_path(r.grow(-3.),d-1.),Color(edge,.46 if active or hot else .18),1.,true)
	if hot or active:
		for x in [r.position.x,r.end.x]:
			inlay(Vector2(x,r.get_center().y),4.,edge)
		line(r.position+Vector2(16,1),Vector2(r.end.x-16,r.position.y+1),Color(IVORY,.44))

func royal_button(r:Rect2,caption:String,hot:bool):
	var now=0. if app.reduce else app.total_time
	var c=r.get_center()
	glint(c,230.,Color(1.,.42,.12,.15 if hot else .07))
	plaque(r,hot,true)
	var gold=Color("fff3b8") if hot else GOLD
	# Warm embossed border, inset wing engraving and animated seal.
	for side in [-1.,1.]:
		draw_set_transform(c,0.,Vector2(side,1.))
		var end=r.size.x*.5
		for a in [-1.,1.]:
			draw_polyline(PackedVector2Array([Vector2(end-70,a*29),Vector2(end-25,a*29),Vector2(end-10,a*14),Vector2(end-10,a*6)]),gold,1.1,true)
			draw_polyline(PackedVector2Array([Vector2(end-36,a*25),Vector2(end-26,a*25),Vector2(end-15,a*14)]),Color(gold,.76),1.,true)
			inlay(Vector2(end-73,a*29),2.,gold)
		inlay(Vector2(end-11,0),4.,gold)
		draw_set_transform(Vector2.ZERO)
	var origin=c-Vector2(106,0)
	glint(origin,53,Color(1.,.6,.18,.35+.11*sin(now*2.)))
	for i in 8:
		var angle=TAU*i/8.+now*.19
		draw_arc(origin,24.,angle+.09,angle+.68,9,Color(gold,.56),1.,true)
		inlay(origin+Vector2.from_angle(angle)*24.,1.7,gold)
	tile("menu-relics",4,4,0,origin,45.)
	if not app.reduce:
		var u=fposmod(now*(.36 if hot else .17),1.)
		var v=sin(PI*u)
		var x=lerpf(r.position.x+24,r.end.x-24,u)
		draw_set_transform(Vector2(x,c.y),.38)
		var pts=PackedVector2Array([Vector2(-17,-28),Vector2(17,-28),Vector2(17,28),Vector2(-17,28)])
		draw_colored_polygon(pts,Color(1.,.80,.48,v*(.16 if hot else .075)))
		draw_set_transform(Vector2.ZERO)
		glint(Vector2(x,r.position.y+2),24.,Color(1.,.87,.46,.80*v))
	label(caption,c.x-72,c.y+10,170,27,IVORY)
	for i in 2:
		var x=c.x+122+i*7
		draw_polyline(PackedVector2Array([Vector2(x,c.y-7),Vector2(x+6,c.y),Vector2(x,c.y+7)]),Color(gold,.5+.44*i),2,true)
