extends "res://painter.gd"
# A single orthographic 3D pass for the solid fragments of material impacts.
# Shared mesh, shader and depth buffer. Disable the pass on empty frames.
var viewport3
var batches
var used=0
var canvas
var prev=-1
const LIMIT=240

func _ready():
	viewport3=SubViewport.new()
	viewport3.size=Vector2i(800,450)
	viewport3.transparent_bg=true
	viewport3.render_target_update_mode=SubViewport.UPDATE_DISABLED
	viewport3.own_world_3d=true
	add_child(viewport3)
	var camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=720
	camera.far=2000
	camera.position=Vector3(640,360,800)
	viewport3.add_child(camera)
	camera.current=true
	var shards=MultiMeshInstance3D.new()
	batches=MultiMesh.new()
	batches.transform_format=MultiMesh.TRANSFORM_3D
	batches.use_colors=true
	batches.instance_count=LIMIT
	batches.visible_instance_count=0
	var crystal=CylinderMesh.new()
	crystal.radial_segments=5
	crystal.rings=1
	crystal.top_radius=.055
	crystal.bottom_radius=.56
	crystal.height=1.8
	batches.mesh=crystal
	var shader=Shader.new()
	shader.code="""
shader_type spatial;
render_mode unshaded;
varying vec3 hue;
void vertex(){hue=COLOR.rgb;}
void fragment(){
	vec3 n=normalize(NORMAL);
	float face=.45+.52*max(0.,dot(n,normalize(vec3(-.5,.8,.6))));
	float gleam=pow(1.-max(0.,dot(n,VIEW)),3.);
	ALBEDO=hue*face+vec3(.95,.95,1.)*gleam*.54;
}"""
	var mat=ShaderMaterial.new()
	mat.shader=shader
	shards.material_override=mat
	shards.multimesh=batches
	viewport3.add_child(shards)
	canvas=Sprite2D.new()
	canvas.texture=viewport3.get_texture()
	canvas.position=Vector2(640,360)
	canvas.scale=Vector2(1.6,1.6)
	canvas.visible=false
	add_child(canvas)

func burst(p,m,age,span,weather):
	if age<0 or age>.61 or used>=LIMIT:return
	var u=age/.61
	var hue=pigment(m)
	var rocky=m&4
	var k=sin(PI*u)
	for j in (7 if rocky else 4):
		if used==LIMIT:return
		var angle=p.x*.032+j*2.4
		var ray=span*sqrt(u)*(.45+.16*(j%4))
		var z=(.45+.15*(j%3))*span*4.*u*(1.-u)
		var center=p+Vector2(cos(angle)*ray,sin(angle)*ray*.43-z*.84)
		if weather and center.y>457:continue
		var rad=(.13 if rocky else .051)*span*k
		var scale3=Vector3(rad,rad*(1.6 if rocky else 3.2),rad)
		var basis=Basis.from_euler(Vector3(2.6*u+j,angle+u,-angle+4*u))*Basis.from_scale(scale3)
		batches.set_instance_transform(used,Transform3D(basis,Vector3(center.x,720-center.y,z)))
		batches.set_instance_color(used,hue.lightened(.42*(1-u)))
		used+=1

func update_state(state):
	var frame=int(state.get("time",0)*30)
	if frame==prev and state.has("player"):return
	prev=frame
	used=0
	if not app.reduce and state.has("player"):
		for h in state.sparks:burst(Vector2(h[0],h[1]),int(h[2]),h[3]-h[6],26 if h[4] else 48,h[7])
		for f in state.fields:
			if f[0]=="quake":
				var beat=floori(f[1])
				for j in (12 if app.frugal else 22):
					var point=Vector2(186+fmod(j*221.+beat*127.,916.),70+fmod(195.*j+beat*63.,296.))
					burst(point,4,f[1]-beat-j*.016,96 if f.size()>4 and f[4] else 83,true)
	batches.visible_instance_count=used
	canvas.visible=used>0
	if used:viewport3.render_target_update_mode=SubViewport.UPDATE_ONCE
