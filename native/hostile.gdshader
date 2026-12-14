shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform float focus;
uniform bool quiet;
varying vec4 kind;
void vertex(){kind=COLOR;}

float soft(float distance_to_shape){
	return 1.-smoothstep(-.105,.105,distance_to_shape);
}
float ring(float d,float r,float w){
	return 1.-smoothstep(.0,w,abs(d-r));
}

// One small quad per projectile, in collision radii. Local +X is flight direction.
// The opaque head stays at (0,0). The translucent parts trail behind it.
void fragment(){
	vec2 p=UV*vec2(15.,7.)-vec2(11.5,3.5);
	float x=p.x;
	float y=p.y;
	float t=quiet ? 0. : clock*13.+kind.b*6.283185;
	float a=-x;
	float u=clamp(a/8.,0.,1.);
	float sine=sin(1.9*x+t);
	float pulse=sin(.76*x+t*.57);
	float d=length(p);
	float glow=exp2(-.69*d*d);
	float fill=soft(d-.97);
	float core=soft(d-.44);
	float rim=ring(d,.94,.26);
	float mist=0.;
	float fine=0.;
	float edge=0.;
	vec3 base;
	vec3 light;
	float fade=smoothstep(-.28,.54,a)*(1.-smoothstep(3.,8.8,a));
	if(kind.r<.16){
		// Tongues of fire shear off a bright spearhead.
		base=vec3(1.,.18,.013); light=vec3(1.,.75,.18);
		float fall=1.-u;
		float tongues=abs(y-.46*pulse-.36*u*sine);
		float flame=abs(y+.46*sine+.49*u*pulse);
		mist=fade*(soft(tongues-(.88+.3*sine)*fall)+soft(flame-.48*fall)*.7);
		fine=fade*soft(tongues-.32*fall);
		fill=max(fill,soft(abs(y)*1.08+abs(x)*.6-.99));
		core=max(core,soft(abs(y)*1.3+abs(x)*.32-.49));
		edge=ring(abs(y-.68*pulse),1.+.32*sine,.17)*fade;
	}else if(kind.r<.5){
		// A glassy water bead with a folded ribbon and spray.
		base=vec3(.025,.37,.97); light=vec3(.24,.97,1.);
		float cut=abs(y-.67*pulse);
		mist=fade*(soft(cut-.76*(1.-u))*.86+soft(abs(y+.76*pulse)-.27)*.52);
		fine=fade*(ring(cut,.46*(1.-u),.19)+.63*ring(y,-.8*pulse,.21));
		edge=ring(length(p*vec2(.66,1.)),1.32,.225);
		core=soft(length(p-vec2(.23,-.26))-.44)+rim*.66;
	}else if(kind.r<.84){
		// Hard facets and a train of tumbling stone splinters.
		base=vec3(.8,.29,.055); light=vec3(1.,.84,.38);
		float crystal=abs(x)*.65+abs(y)*.90;
		fill=soft(crystal-1.16);
		rim=ring(crystal,1.12,.22);
		core=fill*(.29+.51*step(y,-.11*x)+.3*ring(y,.05*x,.19));
		float shard=abs(fract((a+t*.07)*.39)-.5)*2.8+abs(y+.96*pulse);
		mist=fade*(.3*soft(abs(y)-1.13)+soft(shard-.81));
		fine=fade*soft(shard-.47);
		edge=fade*ring(abs(y),1.2+.42*sine,.18);
	}else{
		// Twin crescents fold into a twisting slipstream.
		base=vec3(.014,.65,.48); light=vec3(.62,1.,.83);
		float blade=x+.59*y*y;
		edge=ring(blade,.64,.41)*(1.-smoothstep(1.1,2.4,abs(y)));
		float curl=abs(abs(y)-.98-.41*pulse);
		mist=fade*(.6*soft(curl-.4)+.24*soft(abs(y)-1.1));
		fine=ring(curl,.08,.15)*fade+edge*.96;
		core+=ring(blade,.1,.25)*(1.-smoothstep(.4,1.65,abs(y)));
	}
	float trail=kind.g;
	if(!quiet && focus>.0){
		for(int j=1;j<=3;j++){
			float echo=exp2(-1.65*dot(vec2((x+float(j)*2.88)*.84,y),vec2((x+float(j)*2.88)*.84,y)));
			fine+=echo*focus*(1.1-.17*float(j));
		}
	}
	float amount=clamp(1.25-x*.2,0.,1.)*smoothstep(-11.*trail-1.,-11.*trail+1.,x);
	float smoke=clamp(.47*mist+.74*fine+.75*edge,0.,.94)*amount;
	vec3 color=mix(base,light,clamp(.31*mist+fine+.41*edge,0.,1.));
	color=mix(color,vec3(1.,.48,.14),rim*.92);
	color=mix(color,vec3(1.,.998,.9),min(1.,core));
	float halo=ring(d,1.23,.24)*.74;
	color=mix(color,vec3(.21,.035,.095),halo*(1.-fill));
	float alpha=max(max(.55*glow,smoke),max(fill,halo));
	COLOR=vec4(color,alpha);
}
