shader_type canvas_item;
render_mode unshaded;

// Each aperture lives on the rear lip of the chapter floor. Values in game units.
uniform vec2 span;
uniform float depth;
uniform float flank;
uniform int chapter;
uniform float clock;
uniform float arrival;
uniform vec4 aura : source_color;
uniform vec4 core : source_color;

float hash(float n){return fract(sin(mod(n,1753.)*37.255)*24312.112);}
float uneven(float n){
	float i=floor(n);
	return mix(hash(i),hash(i+1.),fract(n))-.5;
}
float stroke(float d,float w){
	return 1.-smoothstep(w-.42,w+.48,abs(d));
}
float glimmer(float d,float w){return exp(-abs(d)/w);}

void fragment(){
	vec2 p=UV*span;
	float s=p.x-span.x*.5;
	float x=s/(span.x*.5-22.);
	float ax=abs(x);
	float y=p.y-depth-12.-flank*x*x;
	if(ax>=1. || abs(y)>=depth+9.){discard;}
	float sway=clock*.85;
	float power=.88+.09*sin(sway*2.)+arrival*.28;
	float edge=smoothstep(.0,chapter<3 ? .19 : .083,1.-ax);
	float taper=max(0.,1.-x*x);
	float jag=uneven(.057*s)*5.+uneven(.158*s)*2.5+uneven(.64*s);
	float wind=sin(s*.064+sway)+sin(s*.026-sway*.76);
	float split=0.;
	float rim=0.;
	float fleck=0.;
	float thickness=7.;
	float wave=wind;
	float shadow=0.;
	float detail=0.;
	float crystal=0.;
	float gleam=0.;
	// Broken basalt, staggered shards and violet secondary veins.
	if(chapter==0){
		wave+=jag+uneven(s*.019)*8.;
		thickness+=2.7*uneven(s*.033)+5.*pow(.5+.5*cos(s*.036),2.);
		// Pieces of the road lift at irregular angles above the cut.
		float tile=(s+y*.47)/27.;
		float key=floor(tile);
		float tip=hash(key+.18);
		vec2 chip=vec2(fract(tile)-.5,y+14.+(4.+2.*sin(clock*2.+key))*tip);
		float shard=abs(chip.x)*23.+abs(chip.y)-2.-tip*6.;
		shadow=smoothstep(-.9,.9,-shard);
		detail=shadow*step(chip.x,0.)*.35;
		gleam=stroke(shard,.38)*smoothstep(-.18,.21,chip.x);
		float spike=uneven((s-y*.67)*.039);
		split=stroke(y-wave+abs(spike)*22.+3.+jag*1.35, .6)*.65;
		rim=glimmer(y-wave-9.-jag*1.6,1.3)*.62;
	// A tidal sink with offset, rotating elliptical ripples.
	}else if(chapter==1){
		wave+=2.7*sin(.031*s+2.*sway);
		thickness=4.+12.*pow(taper,2.);
		wave*=.55;
		float tide=length(vec2(x,(y+wind+.34*jag)/20.));
		float theta=atan(y+.001,s*.053);
		float swirl=16.*tide+theta*2.+3.2*sway+sin(theta*2.-sway);
		detail=pow(.5+.5*cos(swirl),2.)*.8*(1.-smoothstep(.75,1.1,tide));
		shadow=(1.-smoothstep(.2,.47,tide))*.9;
		gleam=stroke(14.*tide-7.+1.8*sin(theta*2.+sway*3.),.56);
		rim=pow(max(0.,cos(swirl)),9.)*.78*(1.-smoothstep(.5,1.7,tide));
		split=stroke((tide-1.12)*14.+sin(4.*theta-sway),.50)*.72;
	// Offset shelves of lava with glowing branching seams.
	}else if(chapter==2){
		wave+=floor(uneven(s*.011)*5.)*2.+jag*.86;
		thickness=4.+2.*cos(x*18.)+10.*pow(.5+.5*cos(x*10.+.17),3.);
		float n=floor((s+y*.69)/20.);
		float spark=hash(n)-.5;
		float ash=mod(s+y*.69,20.)-10.;
		float trail=y+13.+spark*15.+3.*sin(3.*clock+n);
		gleam=glimmer(ash,1.15)*glimmer(trail,6.)*1.32;
		float magma=uneven(s*.033+y*.047+clock*.35);
		detail=glimmer(y+wave-5.-magma*9.,3.)*.8;
		float v=y-wave;
		float shard=abs(uneven((s+.9*v+jag)/27.))*28.;
		split=stroke(v-6.-shard-jag,.83)*(1.-smoothstep(8.,21.,v));
		rim=glimmer(v+11.+uneven(.016*s)*10.+jag,1.15)*.84;
	// A royal seal in perspective, rotating script and paired crowns.
	}else if(chapter==3){
		wave=sin(x*5.+sway)*.7;
		thickness=11.;
		float h=y+flank*x*x-.65*flank;
		float radial=length(vec2(x,h/27.));
		float a=atan(h+.001,x*27.)+sway*.27;
		float runes=abs(fract(a*32./TAU)-.5);
		float ring=stroke((radial-.965)*27.,.6)+stroke((radial-.78)*27.,.5);
		split=(ring+step(.34,runes)*stroke((radial-.875)*27.,1.67)*.82)*.69;
		float crown=abs(fract(s/42.+.5)-.5);
		float glyph=abs(sin(a*12.))*4.+abs(radial-.872)*21.;
		gleam=stroke(glyph-1.58,.43);
		float axis=abs(mod(s+21.,42.)-21.);
		float keystone=axis*2.+abs(y+12.+14.*pow(taper,3.));
		shadow=(1.-smoothstep(5.,6.,keystone))*.91;
		gleam+=stroke(keystone-5.,.64)+stroke(keystone,.86);
		detail=glimmer(axis,1.3)*glimmer(y+17.,9.);
		rim=stroke(y+8.+(1.-2.*crown)*(10.+16.*pow(taper,5.)),.72)*(.55+.25*cos(s*.04));
	// Prismatic teeth rising out of the crystal cavern floor.
	}else if(chapter==4){
		wave+=jag*.35;
		thickness=8.;
		float cell=(s-.31*y+1.3*wind+uneven(s/24.)*4.)/16.;
		float axis=fract(cell)-.5;
		float h=(8.+hash(floor(cell))*36.)*(1.-abs(axis)*1.95);
		float shard=smoothstep(-1.,1.,h+y)*smoothstep(0.,5.,-y);
		crystal=shard;
		shadow=shard*step(axis,.0)*.8;
		detail=shard*(.1+.31*step(.0,axis)+.44*step(.17,axis));
		gleam=shard*stroke(axis*15.,.46);
		split=shard*(.08+.32*step(0.,axis))+.59*stroke(y+h,.6)*step(y,-3.);
		rim=glimmer(y-wave-10.+jag,1.5)*.7;
	// Solar corona entwined with roots. The sun above remains untouched.
	}else{
		wave+=sin(.028*s+sway)*3.;
		thickness=7.;
		float roots=sin(s*.047+sin(.016*s)+sway*.6)*9.;
		rim=.68*glimmer(y-5.-roots,1.32)+.55*glimmer(y+4.+roots,1.);
		float rad=length(vec2(s,y+13.));
		shadow=1.-smoothstep(20.,22.,rad);
		detail=glimmer(rad-24.,5.)*(1.+.22*wind);
		gleam=stroke(rad-22.,.71)*1.15;
		float vine=glimmer(y+10.+5.*sin(.035*s+wind*.4)-7.*ax,1.36);
		detail+=vine*(1.-shadow)*.88;
		float rays=.7+.28*sin(atan(y+13.01,s)*19.+sway);
		split=(stroke(rad-23.,1.)+glimmer(rad-24.,5.)*rays)*step(y,.0);
	}
	float micro=uneven(s*.65+.45*wind)+.58*uneven(s*.137+.041*y);
	float f=y-wave-micro*(chapter==3 ? .16 : .86);
	float aperture=thickness*power*sqrt(taper);
	float cut=abs(f)-aperture;
	float filament=abs(f)-aperture-(2.3*wind+sin(s*.11-sway*2.5));
	float lip=glimmer(cut,2.2)+.56*stroke(filament,.63);
	float halo=glimmer(cut,8.2);
	float ink=1.-smoothstep(-.5,.9,cut);
	float glints=pow(max(0.,sin(s*.04+2.*sway+wave*.1)),8.);
	float stream=glimmer(f+wave*.4,1.15)*(.34+.28*wind);
	// Wisps follow the inner lip, contrasting with the dark gap underneath.
	float flow=uneven(.071*s-sway+.12*y)+uneven(.33*s+clock*.52+.25*y);
	float cloud=glimmer(cut+2.*flow,7.)*max(0.,.3+flow);
	float veins=stroke(cut+flow*3.+micro,.47)*(.42+.52*wind);
	float stars=pow(max(0.,sin(.63*s+sin(y*.73))*cos(y*1.23+wind)),19.);
	float void_dust=stars*smoothstep(0.,6.,-cut);
	// Cinders, drops, motes or crystal chips, with a deterministic phase.
	float n=floor(s/15.);
	float age=fract(.55*clock+hash(n+13.));
	vec2 q=vec2(mod(s,15.)-2.-hash(n)*10.,f+age*(13.+depth*.55));
	fleck=glimmer(abs(q.x)+abs(q.y)*.64,.86)*(1.-age)*2.55;
	float light=power*(.51*halo+.52*lip+rim+split+stream*.27+fleck+cloud*.72+void_dust);
	float line=power*(.62*stroke(cut,.61)+.45*stroke(filament,.42)+.52*split+.58*rim+fleck+max(0.,veins)+.55*cloud+void_dust);
	vec3 color=mix(vec3(.022,.009,.05),aura.rgb,.036+stream*.17);
	color+=aura.rgb*light*(.86+.42*glints)+core.rgb*line*(.65+.45*glints);
	float alpha=max(ink,clamp(light*.94+line,0.,1.));
	vec3 face=mix(vec3(.043,.028,.070),aura.rgb,.08);
	color=mix(color,face,shadow);
	color+=detail*aura.rgb+gleam*core.rgb;
	alpha=max(max(shadow,crystal),max(alpha,min(1.,gleam+detail)));
	float bounds=(1.-smoothstep(depth*.74,depth+9.,abs(y)))*edge;
	COLOR=vec4(color,alpha*bounds);
}
