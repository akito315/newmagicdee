shader_type canvas_item;
render_mode unshaded;
uniform float strength;
uniform float clock;
uniform float aspect=1.77778;
uniform bool quiet=false;

// Soft peripheral chronometer. No screen copy, refraction, or displaced
// gameplay pixels. All tick marks fade before they reach the hand and HUD.
void fragment(){
	vec2 p=UV*2.0-1.0;
	float edge=smoothstep(.35,1.2,length(p));
	float rim=pow(max(abs(p.x),abs(p.y)),8.0);
	float haze=.095+.22*edge+.15*rim;
	vec3 ink=mix(vec3(.09,.37,.69),vec3(.3,.75,.98),.19*edge+rim*.45);
	if(!quiet && edge>.01){
		vec2 radial=p*vec2(aspect,1.);
		float a=atan(radial.y,radial.x)*9.549297+clock*.11;
		float i=floor(a+.5);
		float hash=fract(sin(i*49.13)*732.73);
		float r=length(p);
		float travel=fract(clock*.46+hash);
		float line=1.-smoothstep(.002,.028,abs(a-i));
		float wave=smoothstep(.55,1.,r)*(1.-smoothstep(1.04,1.31,r));
		float scatter=1.-smoothstep(.012,.084,abs(r-(.74+.43*travel)));
		float dash=(1.-smoothstep(.021,.027,abs(a-i)))*smoothstep(.965,1.,r);
		float ticks=wave*(line*(.34+scatter*.6)+dash*.34);
		float arc=(1.-smoothstep(.0009,.004,abs(r-.985)))*(.11+.06*sin(i*.62));
		float streak=1.-smoothstep(.003,.031,abs(a-i-.29));
		float inward=length(radial);
		float band=1.-smoothstep(.0,.103,abs(inward-(.66+.41*hash+.12*travel)));
		float gleam=ticks+arc+streak*band*.52;
		ink=mix(ink,vec3(.8,.96,1.),min(1.,gleam*2.8));
		haze+=gleam;
	}
	COLOR=vec4(ink,clamp(haze,0.,.81)*strength);
}
