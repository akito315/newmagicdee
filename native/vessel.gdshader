shader_type canvas_item;
render_mode unshaded;

// The clear crystal is inset beneath a separate carved bezel.
// The clock is supplied by the simulation, so it stops on pause.
uniform bool mana;
uniform float level;
uniform float clock;

float rim(float d, float w, float aa) {
	return 1.0 - smoothstep(w-aa, w+aa, abs(d));
}

void fragment(){
	vec2 p=UV*2.0-1.0;
	float r=length(p);
	float aa=max(.003,fwidth(r)*.62);
	float phase=clock*(mana ? -1.57 : 1.83)+(mana ? 1.12 : .0);
	vec3 glow=mana ? vec3(.22,.71,1.) : vec3(1.,.29,.14);
	vec3 core=mana ? vec3(.018,.245,.64) : vec3(.63,.021,.097);
	vec3 depth=mana ? vec3(.012,.035,.126) : vec3(.156,.005,.033);
	float full=smoothstep(.0,.036,level);
	float glass_z=sqrt(max(0.,1.-dot(p,p)));
	vec2 uv=p*(1.+.12*(1.-glass_z));
	float line=mix(.89,-.69,level);
	float curl=.07*sin(4.9*uv.x+phase)+.03*cos(7.3*uv.x-phase*1.4);
	float front=uv.y-line-curl+.055*uv.x*uv.x;
	float rear=uv.y-line+.072+.073*sin(4.*uv.x-phase*.94);
	float surface=smoothstep(-aa,aa,front)*full;
	float wake=smoothstep(-aa,aa,rear)*full;
	vec3 col=vec3(.068,.061,.081)*(.65+glass_z*.8)+depth*.14;
	col=mix(col,core*.85+glow*.34,wake);
	float swirl=sin(9.*uv.x+sin(7.*uv.y+phase)+phase*.83)*cos(5.*uv.y-phase);
	float light_pool=smoothstep(-.25,.85,p.y)*glass_z;
	vec3 dye=mix(depth,core,clamp(glass_z*.90+.18*swirl,0.,1.));
	dye+=glow*(.22*exp(-abs(front)*6.)+.34*light_pool);
	dye+=glow*.22*pow(abs(swirl),4.)*light_pool;
	col=mix(col,dye,surface);
	col+=glow*full*(.56*rim(front,.013,aa)+.22*rim(rear,.01,aa)*(1.-surface));
	col*=1.-.66*smoothstep(.69,.954,r);
	// Arch-shaped highlights reflected in the outer glass and lower meniscus.
	float ref=dot(p,vec2(-.51,-.86));
	col+=vec3(.76,.68,.54)*smoothstep(.56,.87,ref)*(1.-smoothstep(.81,.91,r))*.42;
	col+=vec3(1.,.94,.86)*(.76*rim(r-.813,.015,aa)*smoothstep(.62,.80,ref)+.27*rim(r-.86,.008,aa)*smoothstep(.58,.86,p.x-.23*p.y));
	col+=glow*.36*rim(r-.87,.013,aa)*smoothstep(.30,.84,p.y);
	col+=vec3(.40,.37,.35)*exp(-340.*dot(p+vec2(.515,.52),p+vec2(.515,.52)));
	col=mix(col,vec3(.11,.072,.047),smoothstep(.905,.96,r));
	COLOR=vec4(col,1.-smoothstep(.968,.998,r));
}
