extends RefCounted
const RIFTS=[
	[26.,3.,"d3acff","7f3cee"],
	[29.,8.,"acfffd","248fa9"],
	[28.,6.,"ffe4ac","f24316"],
	[52.,61.,"fce8ff","9a43ff"],
	[48.,62.,"daffff","32cde7"],
	[52.,64.,"fff4bf","ff921e"]
]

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

# The portal shader uses this same parabola. Re-clamp at the new depth
# before stamping the feet, especially on the stepped late chapter slopes.
static func place(r,e):
	var chapter=r.v_mapChapter()
	var rect=gate_rect(r,chapter)
	var half=rect.size.x*.5-22.
	var mid=rect.get_center().x
	var room=half*.888
	var span=r.v_RIGHT-r.v_LEFT
	e.x=mid+clampf((e.x-r.v_W*.5)*2./span,-1.,1.)*room
	var gap=clampf(e.radius*.88,12.,33.)+(10. if r.v_airborne(e) else 0.)
	# Resolve simultaneous drops along the seam first, before feet start
	# moving. A crowded mouth still resolves to a legal tile in the portal.
	var desired=e.x
	var best=-INF
	var landing=Vector2.ZERO
	var nearby=[]
	for other in r.v_game.enemies:
		if is_same(e,other) or not other.get("entrant") or other.hp<=0:continue
		if other.y>rect.end.y+100 or r.v_airborne(other)!=r.v_airborne(e):continue
		nearby.append(other)
	for slot in 31:
		var off=ceilf(slot*.5)*maxf(18.,e.radius*1.12)*(-1 if slot%2 else 1)
		e.x=clampf(desired+off,mid-room,mid+room)
		for step in 8:
			e.y=gate_y(rect,chapter,e.x)+gap
			var last=e.x
			r.v_constrainEntry(e)
			e.x=clampf(e.x,mid-room,mid+room)
			if absf(e.x-last)<.001:break
		var clearance=1000.
		for other in nearby:
			clearance=minf(clearance,Vector2(e.x-other.x,e.y-other.y).length()-other.radius-e.radius)
		if clearance>best:
			best=clearance
			landing=Vector2(e.x,e.y)
		if best>=3.:break
	e.x=landing.x
	e.y=landing.y
	e.entryX=e.x
	e.entryY=e.y
	r.ground_entries.append(Vector3(e.x,e.y,r.v_game.time))
