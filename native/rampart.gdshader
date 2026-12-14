shader_type canvas_item;
render_mode unshaded;

uniform float wing;
uniform sampler2D chapter_map : source_color, filter_linear, repeat_disable;
varying vec2 pixel;
void vertex(){
	pixel=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy-vec2(wing,0.);
}
uniform float clock;
uniform bool still;
uniform float units_per_height;
uniform int chapter;

vec2 atlas(vec2 p){
	return p/vec2(1280.0,units_per_height);
}

// Keep each height landmark in the source painting registered with the original PC wall.
float art_y(float y){
	if(y<140.) return y;
	if(y<427.) return 140.+(y-140.)*270./287.;
	if(y<510.) return 410.+y-427.;
	if(y<636.) return 493.+(y-510.)*112./126.;
	return 605.+(y-636.)*115./126.;
}

// The outside is a darker, closer section of each chapter's own unwalkable
// material, composed in its original orientation with the same pixel aspect.
vec3 shoulder(float side,float outside,float y,vec3 inside){
	float edge=side*1280.;
	float direction=1.-2.*side;
	float d=max(0.,outside);
	float scale=min(.59,118./max(wing,210.));
	float crop=0.;
	if(chapter==0){crop=mix(201.,35.,side);scale=min(scale,.54);}
	if(chapter==1){crop=mix(126.,202.,side);scale=min(scale,.53);}
	if(chapter==2) crop=mix(101.,49.,side);
	if(chapter==3) crop=mix(67.,143.,side);
	if(chapter==4) crop=mix(119.,97.,side);
	if(chapter==5) crop=mix(69.,96.,side);
	float u=clamp(max(219.,wing)-outside,1.,max(219.,wing)+31.)*scale;
	// Never pick up a torch or the cliff pennant a second time.
	float v=y*min(scale,(446.-crop)/540.)+crop;
	vec3 far_wall=texture(chapter_map,atlas(vec2(edge+direction*u,v))).rgb;
	float haze=smoothstep(0.,215.,d);
	float stone=sin(y*.077+side*7.)*7.+sin(y*.36+side)*2.2;
	float overlap=smoothstep(-31.,18.,outside+stone);
	vec3 col=mix(inside,far_wall*(.62-.22*haze),overlap);
	// The end battlements are made of a single closed course, without a path.
	if(y>457.){
		float tile=mod(d,47.);
		vec3 wall=texture(chapter_map,atlas(vec2(edge+direction*(47.-tile),y))).rgb;
		col=mix(col,outside>0. ? wall : inside,smoothstep(457.,538.,y));
	}
	float vignette=smoothstep(-30.,116.,outside);
	float abyss=smoothstep(138.,min(480.,max(248.,wing)),outside);
	return mix(col*(1.-.37*vignette),vec3(.028,.024,.060),.84*abyss);
}

// Only the cloth below each crossbar moves. A wall sample reveals the
// masonry behind the old silhouette as the free end lifts.
vec3 banner(vec2 p,float anchor,float rod,vec3 base){
	float x=p.x-anchor;
	float h=clamp((p.y-rod)/56.,0.,1.);
	float phase=clock*3.18-anchor*.022-h*4.4;
	float wind=.64+.36*sin(clock*1.75-anchor*.006);
	float tilt=(7.1+sin(phase)*7.6+3.8*sin(phase*.71))*wind;
	float sway=tilt*h*h+1.2*h*sin(phase*1.7);
	float fold=sin(.32*x-phase+sin(phase)*.5);
	float rise=h*h*(abs(tilt)*.38+2.1*fold+1.5);
	vec2 old=vec2(x-sway,p.y+rise);
	vec3 cloth=texture(chapter_map,atlas(vec2(anchor+old.x,old.y))).rgb;
	float red=base.r-max(base.g,base.b);
	float red2=cloth.r-max(cloth.g,cloth.b);
	float oldflag=(1.-smoothstep(10.,15.,abs(x)))*smoothstep(.026,.075,red);
	float flag=(1.-smoothstep(10.,15.,abs(old.x)))*smoothstep(.026,.075,red2);
	vec3 stone=texture(chapter_map,atlas(vec2(anchor-23.+x*.32,p.y))).rgb;
	vec3 wall=mix(base,stone,oldflag);
	float silk=1.+h*(.25*fold+.15*sin(phase*1.7+x*.12));
	vec3 woven=cloth*silk+vec3(.048,.014,.006)*h*pow(max(fold,0.),3.);
	return mix(base,mix(wall,woven,flag),smoothstep(0.,.13,h));
}

void fragment(){
	vec2 p=vec2(pixel.x,art_y(pixel.y));
	float d=max(-p.x,p.x-1280.);
	// Retire the fixed streak baked into the very top of the source art.
	float trim=smoothstep(55.,154.,min(p.x,1280.-p.x));
	if(p.y<112.) p.y+=39.*trim*pow(1.-p.y/112.,1.54);
	vec3 col=texture(TEXTURE,atlas(vec2(clamp(p.x,.5,1279.5),p.y))).rgb;
	if(wing>0. && d> -43.){
		col=shoulder(step(640.,p.x),d,p.y,col);
	} else if(!still && p.y>590. && p.y<663.){
		float anchor=p.x<353. ? 251. : (p.x<637. ? 460. : 797.);
		if(abs(p.x-anchor)<37.) col=banner(p,anchor,590.,col);
	} else if(!still && chapter==0 && p.y>234. && p.y<301. && abs(p.x-1069.)<36.){
		col=banner(p,1069.,233.,col);
	}
	COLOR=vec4(col,1.);
}
