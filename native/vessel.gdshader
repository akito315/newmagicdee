shader_type canvas_item;
render_mode unshaded;

uniform bool mana;
uniform float level;
uniform float clock;

float band(float d,float w,float aa){
	return 1.0-smoothstep(w-aa,w+aa,abs(d));
}
void fragment(){
	vec2 p=(UV-.5)*2.0;
	float r=length(p);
	float aa=max(0.003,fwidth(r)*.65);
	float phase=clock*(mana ? -1.55 : 1.93)+(mana ? 1.87 : .0);
	vec3 jewel=mana ? vec3(.06,.33,.81) : vec3(.77,.067,.204);
	vec3 foam=mana ? vec3(.51,.93,1.) : vec3(1.,.60,.55);
	vec3 tint=mana ? vec3(.01,.064,.19) : vec3(.22,.003,.05);
	// A short empty neck keeps both surface curves visible at full capacity.
	// Each liquid has its own phase. Zero is dry even at the wave trough.
	float available=smoothstep(0.,.055,level);
	float y=mix(.682,-.550,level);
	float swell=available*(.071*sin(4.9*p.x+phase)+.026*sin(8.1*p.x-phase*.9));
	float back=p.y-y+(.062+.083*sin(5.7*p.x-phase*1.21))*available;
	float front=p.y-y-swell;
	float near_wave=step(.0001,level)*smoothstep(-aa,aa,front);
	float far_wave=available*smoothstep(-aa,aa,back);
	float depth=clamp(.3-p.y*.46,0.,1.);
	float rim=smoothstep(.39,.81,r);
	vec3 col=vec3(.037,.035,.092)+tint*.28+vec3(.04,.06,.11)*depth;
	col=mix(col,mix(jewel,foam,.38),far_wave);
	vec3 fluid=mix(tint,jewel,.56+depth*.53);
	fluid+=jewel*(.23*exp(-abs(front)*10.)+.26*smoothstep(.27,.78,p.y));
	fluid+=foam*.105*(1.+sin(10.*p.x+4.*p.y+phase))*smoothstep(.34,.76,p.y);
	col=mix(col,fluid,near_wave);
	col+=foam*(.49*band(front,.011,aa)+.29*band(back,.009,aa)*(1.-near_wave))*available;
	col*=1.-rim*.51;
	// Glass, internal reflection and polished violet steel bezel.
	col+=foam*(.36*band(r-.715,.009,aa)*smoothstep(.0,.57,p.y)+.14*rim);
	col+=vec3(.32,.34,.39)*smoothstep(.26,.71,-p.y-.34*p.x)*(1.-smoothstep(.67,.79,r));
	col+=vec3(.81,.83,.8)*band(r-.662,.022,aa)*smoothstep(.53,.68,dot(p,vec2(-.58,-.82)));
	col+=vec3(.27,.26,.23)*band(r-.704,.012,aa)*smoothstep(.51,.71,dot(p,vec2(.90,-.44)));
	col+=vec3(.58,.59,.55)*exp(-420.*dot(p+vec2(.51,.31),p+vec2(.51,.31)));
	vec3 black=vec3(.063,.041,.062);
	float light=dot(p,vec2(-.47,-.88));
	float gleam=pow(abs(light),8.);
	vec3 gold=vec3(.50,.39,.73)+vec3(.55,.60,.62)*(gleam+.30*light);
	vec3 frame=black+gold*(.17+.34*smoothstep(.81,.89,r));
	frame=mix(frame,gold*1.22,band(r-.808,.012,aa));
	frame=mix(frame,gold*1.09,band(r-.893,.017,aa));
	frame=mix(frame,black,band(r-.847,.009,aa));
	frame=mix(frame,black, smoothstep(.904,.928,r));
	col=mix(col,frame,smoothstep(.76-aa,.76+aa,r));
	COLOR=vec4(col,1.-smoothstep(.93,1.,r));
}
