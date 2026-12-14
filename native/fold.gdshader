shader_type canvas_item;
render_mode unshaded;
uniform sampler2D field : hint_screen_texture, filter_linear, repeat_disable;
uniform float age;
uniform int style;
uniform float aspect;
uniform vec4 rune : source_color;
void fragment(){
	vec2 ratio=vec2(aspect,1.);
	vec2 p=(UV-vec2(.5,.34))*ratio;
	float r=length(p);
	float g=smoothstep(.63,2.49,age)*(1.-smoothstep(2.59,4.22,age));
	float inv=age<2.55?1.:-1.;
	float a=atan(p.y,p.x+.00001);
	float index=style==2?(a+3.141593)/6.283185:(style==1?UV.x:UV.y);
	float strip=floor(index*22.);
	float edge=abs(fract(index*22.)-.5);
	float seam=smoothstep(.469,.5,edge);
	float displacement=sin(strip*23.7+age*3.);
	float fade=(1.-smoothstep(.81,.996,UV.y))*smoothstep(.0,.09,UV.y)*smoothstep(.0,.06,min(UV.x,1.-UV.x));
	float k=g*fade;
	vec2 source=p;
	if(style==0){
		source.x+=sin(p.y*14.+age*5.6)*.19*k;
		source.y+=cos(p.x*6.-age*4.)*.054*k;
	}else if(style==1){
		source.y+=k*((mod(strip,2.)-.5)*.46+.046*displacement);
	}else{
		float theta=(1.28*exp(-r*1.25)+displacement*.146)*k*inv;
		source=mat2(vec2(cos(theta),sin(theta)),vec2(-sin(theta),cos(theta)))*p;
	}
	source*=1.-k*(.55+.28*displacement);
	vec2 coord=clamp(source/ratio+vec2(.5,.34),vec2(.002),vec2(.998));
	vec2 st=SCREEN_UV+(coord-UV)*vec2(dFdx(SCREEN_UV.x)/dFdx(UV.x),dFdy(SCREEN_UV.y)/dFdy(UV.y));
	float crest=exp(-abs(r-abs(age-2.55)*1.5)*36.);
	vec3 scene=textureLod(field,st,0.).rgb;
	float veil=1.-smoothstep(0.,.52,abs(age-2.55));
	scene*=1.-.65*veil-.17*k;
	scene+=rune.rgb*k*(crest*.48+seam*.28+.32*exp(-r*5.));
	COLOR=vec4(scene,1.);
}
