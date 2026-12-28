extends "res://sanctuary.gd"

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

func inlay(at:Vector2,w:float,col:Color):
	var p=PackedVector2Array([at-Vector2(w,0),at-Vector2(0,w),at+Vector2(w,0),at+Vector2(0,w)])
	draw_colored_polygon(p,col)
	draw_colored_polygon(PackedVector2Array([p[0],p[1],p[2]]),col.lightened(.36))

var deck_anchor=Vector2(65.,676.)
var deck_in=-2.
var deck_out=-2.
var deck_choice=""
var deal_frames=[]
var lift=[]
var last_paint=0.

func recall(route):
	if app.reduce or not deal_frames or not deal_frames.any(func(card):return card[4][1]==route):return
	deck_choice=route
	deck_out=app.total_time

func dispatch(deck):
	var heat=deck[3]
	var entry=deck[4]
	draw_set_transform(deck[0],deck[1],Vector2.ONE*deck[2])
	var tone=Color("c6bfc0").lerp(Color(1.2,1.12,.97),heat)
	box(Rect2(-51,-89,103,184),Color("050308db"),Color.TRANSPARENT,6,0)
	metal(RELIEF,Vector2.ZERO,110,tone)
	var c=Vector2(0,-12)
	glint(c,53,Color(GOLD,.14+.19*heat))
	tile("menu-relics",4,4,entry[2],c,56+heat*7)
	hairline(-38,22,76,Color(BRASS,.85))
	inscription(entry[0],-45,46,90,19,IVORY.lerp(AMBER,heat))
	if heat>.01:
		glint(Vector2(0,-73),23,Color(AMBER,heat*.72))
		flourish(Vector2(0,62),71,false,heat)
	draw_set_transform(Vector2.ZERO)

func return_deck():
	var t0=app.total_time-deck_out
	if app.reduce or t0>=.29:return
	for a in deal_frames:
		var u=smoothstep(0.,.215+a[5]*.012,t0)
		if u>=1.:continue
		var data=a.duplicate()
		var chosen=a[4][1]==deck_choice
		data[0]=a[0].lerp(a[0]+Vector2(72,-155) if chosen else deck_anchor+Vector2(0,12),u)
		data[1]=lerpf(a[1],.47 if chosen else -.42,u)
		data[2]=a[2]*(1.-u)
		dispatch(data)
