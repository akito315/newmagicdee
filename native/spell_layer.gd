extends Node2D
# Keep normal desktop rendering at window resolution. During sustained slow
# frames accumulate both additive passes once per VFX frame, then composite
# over the native map. Hostile shots, aiming, units and UI never enter this pass.
const Effect=preload("res://effects.gd")
var app
var direct=[]
var buffered=[]
var target=SubViewport.new()
var result=Sprite2D.new()
var last=-1

func _ready():
	target.size=Vector2i(960,540)
	target.transparent_bg=true
	target.disable_3d=true
	target.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(target)
	target.canvas_transform=Transform2D().scaled(Vector2(.75,.75))
	for sky in [true,false]:
		for batch in [false,true]:
			var effect=Effect.new()
			effect.app=app
			effect.sky=sky
			if batch:
				buffered.append(effect)
				target.add_child(effect)
			else:
				direct.append(effect)
				add_child(effect)
	result.texture=target.get_texture()
	result.scale=Vector2(1280,720)/Vector2(target.size)
	result.centered=false
	result.visible=false
	result.material=ShaderMaterial.new()
	var additive=Shader.new()
	additive.code="""
shader_type canvas_item;
render_mode blend_add, unshaded;
void fragment(){ COLOR.a=1.0; }
"""
	result.material.shader=additive
	add_child(result)

func update_state(state):
	var batch=app.frugal and state.has("player") and DisplayServer.get_name()!="headless"
	var frame=int(state.get("time",0.)*30)
	if result.visible!=batch:
		last=-1
		result.visible=batch
		for item in direct:item.visible=not batch
		for item in buffered+direct:item.prev=-1
	if batch:
		if frame==last:return
		last=frame
		target.render_target_update_mode=SubViewport.UPDATE_ONCE
		for item in buffered:item.update_state(state)
	else:
		for item in direct:item.update_state(state)
