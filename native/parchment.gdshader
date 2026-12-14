shader_type canvas_item;
render_mode unshaded;

// The two display-only washes from game.css. Preserve the engraving's
// luminance under the radial color layer, then multiply the edge gradient.
// The deck and standalone tiger image stay byte-identical to the artwork.
uniform bool tiger = false;

float lum(vec3 c) {
	return dot(c, vec3(0.30, 0.59, 0.11));
}
vec3 keep_lightness(vec3 tint, float lightness) {
	vec3 c = tint + vec3(lightness - lum(tint));
	float lo = min(c.r, min(c.g, c.b));
	float hi = max(c.r, max(c.g, c.b));
	if (lo < 0.0) c = vec3(lightness) + (c-lightness) * lightness / max(0.00001,lightness-lo);
	if (hi > 1.0) c = vec3(lightness) + (c-lightness) * (1.0-lightness) / max(0.00001,hi-lightness);
	return clamp(c, vec3(0.0), vec3(1.0));
}
void fragment() {
	vec2 local = tiger ? UV : fract(UV * vec2(13.0,4.0));
	float row = tiger ? 3.0 : floor(4.0 * UV.y);
	vec3 tint;
	if (row < 1.0) tint = vec3(229.0,78.0,38.0);
	else if (row < 2.0) tint = vec3(49.0,141.0,218.0);
	else if (row < 3.0) tint = vec3(161.0,99.0,39.0);
	else tint = vec3(33.0,171.0,124.0);
	tint /= 255.0;
	float r = clamp(length((local-vec2(0.42,0.5))/vec2(0.58,0.50))*0.70710678,0.0,1.0);
	float radial = (r < 0.66) ? mix(0.08,0.36,r/0.66) : mix(0.36,0.56,(r-0.66)/0.34);
	vec2 axis = vec2(0.920505,0.390731) * vec2(1.0,1.28);
	float t = dot(local,axis)/(axis.x+axis.y);
	float edge = t<0.43 ? mix(0.24,0.06,t/0.43) : t<0.69 ? mix(0.06,0.02,(t-0.43)/0.26) : mix(0.02,0.19,(t-0.69)/0.31);
	vec3 tinted = mix(COLOR.rgb,keep_lightness(tint,lum(COLOR.rgb)),radial);
	COLOR.rgb = tinted * mix(vec3(1.0),tint,edge);
}
