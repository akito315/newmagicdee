shader_type canvas_item;
render_mode unshaded,blend_disabled;
// Key out the faint grey board still present behind the wolf and ogre.
// Once on load, before the frame grid is sampled, preserving opaque detail.
void fragment(){
	vec4 c=texture(TEXTURE,UV);
	c.a*=smoothstep(.105,.46,c.a);
	COLOR=c;
}
