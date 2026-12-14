shader_type canvas_item;
render_mode unshaded, blend_disabled;

// A single pass into a straight-alpha atlas. Both diagonal paintings contain
// a bright neutral backing and registration lines. Neither belongs in play.
void fragment(){
	vec2 cell=fract(UV*vec2(4.,3.));
	vec2 edge=min(cell,vec2(1.)-cell);
	float floor_rgb=min(COLOR.r,min(COLOR.g,COLOR.b));
	float coverage=COLOR.a*clamp((220.-255.*floor_rgb)/49.,0.,1.);
	COLOR.a=clamp((coverage-24./255.)*1.105,0.,1.)*smoothstep(.073,.108,min(edge.x,edge.y));
}
