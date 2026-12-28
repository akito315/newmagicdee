extends RefCounted

# Row boundaries are in source pixels. Ground and airborne rosters have
# different orders. Slot 11 is reserved for scenery, never an actor.
const SHEETS=["flight-front","flight-se","flight-side","flight-ne","flight-back","grounded"]
const ROWS=[[0,340,680,1086],[0,362,724,1086],[0,350,689,1086],[0,362,724,1086],[0,345,685,1086],[0,354,702,1086]]
const GUTTER=[4,38,4,52,4,4]
# Shoulder position, sweep, phase, bank angle, landing compression, Hz.
const RIG=[
	[.22,.43,.70,.81,.13,4], [.24,.31,.33,.48,.10,2], [.16,.52,.61,.71,.085,6],
	[.32,.13,1.4,.12,.38,1], [.27,.32,.50,.45,.15,2], [.26,.18,.90,.69,.16,1],
	[.22,.55,.29,.90,.21,6], [.24,.30,.41,.59,.12,4], [.29,.19,1.2,.57,.21,2],
	[.28,.26,.77,.47,.13,7], [.32,.12,1.1,.13,.24,1]
]
const INDICES=[0,4,5,0,5,1, 1,5,6,1,6,2, 2,6,7,2,7,3, 4,8,9,4,9,5, 5,9,10,5,10,6, 6,10,11,6,11,7]
var painted={}
var cells={}
var indices=PackedInt32Array(INDICES)

func prepare(app):
	for i in [1,3]:
		var view=SubViewport.new()
		var paint=Sprite2D.new()
		paint.texture=app.texture(SHEETS[i])
		paint.centered=false
		paint.material=ShaderMaterial.new()
		paint.material.shader=preload("res://flight.gdshader")
		view.size=paint.texture.get_size()
		view.transparent_bg=true
		view.disable_3d=true
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		app.add_child(view)
		view.add_child(paint)
		painted[i]=view.get_texture()

func sheet(app,index):
	if painted.has(index):return painted[index]
	return app.texture(SHEETS[index])

static func region(index:int,slot:int)->Rect2:
	var y=int(slot/4)
	var rows=ROWS[index]
	return Rect2((slot%4)*362,rows[y],362,rows[y+1]-rows[y]).grow(-GUTTER[index])

func stamp(canvas,slot,center,size,index=0,tint=Color.WHITE):
	var tex=sheet(canvas.app,index)
	var extent=Vector2.ONE*size
	canvas.draw_texture_rect_region(tex,Rect2(center-extent*.5,extent),region(index,slot),tint)

# The body shares vertices with articulated left/right wing roots. Tips can
# bank and fold separately without a seam across the creature's chest.
func skin(index:int,slot:int):
	var key=index*12+slot
	if cells.has(key):return cells[key]
	var rect=region(index,slot)
	var shoulder=RIG[slot][0]
	var uv=PackedVector2Array()
	var rest=PackedVector2Array()
	for y in [0.,.34,1.]:
		for x in [0.,shoulder,1.-shoulder,1.]:
			uv.append((rect.position+Vector2(x,y)*rect.size)/Vector2(1448,1086))
			rest.append(Vector2(x-.5,y-.34))
	cells[key]=[rest,uv]
	return cells[key]

static func pose(f,now:float)->Vector4:
	if not f or now>=f.end:return Vector4(1,0,0,0)
	var fall=clampf((now-f.start)/maxf(.001,f.contact-f.start),0.,1.)
	var remain=f.end-now
	var rise=1.-clampf(remain/minf(.32,(f.end-f.start)*.32),0.,1.)
	var hit=now-f.contact
	var squash=sin(hit*PI/.19)*exp(-hit*6.) if hit>=0. and hit<.19 else 0.
	return Vector4(minf(1.,1.-fall*fall+rise*rise),fall,rise,squash)

func draw(canvas,slot:int,e,pos:Vector2,tint:Color,timeline=-1.):
	var now=preload("res://enemy_motion.gd").sample_time(canvas.t if timeline<0 else timeline)
	var still=canvas.app.reduce
	var rig=RIG[slot]
	var f=e[17]
	var motion=pose(f,now)
	var down=motion.y>=1. and motion.z<.38
	var r=e[3]
	var size=r*4.05
	var charge=smoothstep(0.,.9,e[18]) if e.size()>18 else 0.
	var phase=e[15]+now*TAU*rig[5]
	var side=-1. if e[16]<0 else 1.
	var height=motion.x*r*(.87 if still else .87+.08*cos(now*7.+e[15]))
	var center=pos+Vector2(0.,.61*r-height)
	if not still and e[11]>=0 and e[11]<.32:center.y+=sin(PI*e[11]/.32)*.3*r
	canvas.shadow(pos+Vector2(0.,.58*r),1.08*r-.35*height)
	if down:
		var bounce=0. if still else motion.w*rig[4]
		var breath=0. if still else .017*sin(now*6.+e[15])
		canvas.draw_set_transform(center+Vector2(0,.14*size),0.,Vector2(side*(1.+bounce),1.-bounce+breath))
		stamp(canvas,slot,Vector2(0,-size*.33),size,5,tint)
		canvas.draw_set_transform(Vector2.ZERO)
	else:
		var index=absi(int(e[16]))%5
		var tex=sheet(canvas.app,index)
		var bank=0. if still or not f else sin(motion.y*PI)*rig[3]*f.side*(1.-motion.z)
		center.y+=size*(-.44+(0. if still else .014*sin(phase)))
		if not still:
			center.y-=charge*r*.37
			bank+=charge*.125*side
			var strike=sin(PI*clampf(e[11]/.32,0.,1.))
			var aim=e[21].signal.angle if e.size()>21 and e[21].get("signal") else e[12] if e[12]!=null else e[20] if e.size()>20 else PI/2.
			center+=Vector2.from_angle(aim)*r*(.48*strike-.24*charge)
			bank-=side*.14*strike
			if e.size()>21 and e[21].has("joltAt"):
				var u=clampf((now-e[21].joltAt)/.25,0.,1.)
				bank+=.25*side*sin(PI*u)*e[21].jolt
		var mesh=skin(index,slot)
		var verts:PackedVector2Array=mesh[0].duplicate()
		for wing in [-1,1]:
			var pivot=(.5-rig[0])*wing
			var angle=0. if still else rig[1]*(sin(phase+wing*rig[2])*.72-charge*.62+motion.y*(1.-motion.z)*wing*.96)
			var stretch=1.-.23*(1.-cos(angle*2.))
			var dx=wing*rig[0]*stretch
			for j in [0,4,8]:
				var i=j+(3 if wing>0 else 0)
				# Move the wing tip most at the leading edge. Keep the
				# shared shoulder vertical even on a quick recovery stroke.
				var tip=Vector2(dx,verts[i].y*.42).rotated(wing*angle)
				verts[i]=Vector2(pivot+tip.x,verts[i].y*.58+tip.y)
		canvas.draw_set_transform(center,side*bank,Vector2(size*side,size))
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),indices,verts,PackedColorArray([tint]),mesh[1],PackedInt32Array(),PackedFloat32Array(),tex.get_rid())
		canvas.draw_set_transform(Vector2.ZERO)
	if f and f.get("electric") and now<f.end:
		var gain=clampf((f.end-now)*6.,0.,1.)
		if down or still:
			for j in 3:
				var a=TAU*j/3.+(0. if still else now*6.)
				canvas.glint(pos+Vector2(r*cos(a),-1.36*r+r*.37*sin(a)),r*.43,Color(.69,.95,1.,gain))
		else:
			for k in [-1,1]:
				var arc=PackedVector2Array()
				for j in 6:
					var u=j*.2
					arc.append(center+Vector2(k*r*(.25+1.21*u),r*(-.52-u+.25*sin(j*17.+floor(now*15.)))))
				canvas.draw_polyline(arc,Color(.22,.64,1.,gain*.54),3.3,true)
				canvas.draw_polyline(arc,Color(.86,.98,1.,gain),1.1,true)
