// Build from repository root: g++ -O3 -ffast-math -fopenmp tools/tempests.cpp -l:libwebp.so.7 -o /tmp/storm && OMP_NUM_THREADS=2 /tmp/storm
// Oblique raymarch, procedural erosion, self-shadowing and depth-dependent color.
#define main volume_main
#include "volumes.cpp"
#undef main
#include <vector>
extern "C" size_t WebPEncodeRGBA(const unsigned char*,int,int,int,float,unsigned char**);
extern "C" void WebPFree(void*);
struct Scene{const char* name;int w,h;};
Scene scenes[]={{"tide",672,212},{"sand",288,276},{"fire",192,288},{"frost",384,228},{"gale",264,288},{"quake",356,248}};
V blend(V a,V b,float k){return a*(1-k)+b*k;}
float ridge(float f){return 1-abs(2*f-1);}
void tile(int mode,int frame,unsigned char *out){
 auto [name,w,h]=scenes[mode];
 float phase=frame*2*pi/30.f,cs=cos(phase),sn=sin(phase);
 for(int j=0;j<h;j++)for(int i=0;i<w;i++){
  float x=(2.f*i+1)/w-1,y=(2.f*j+1)/h-1;
  float trans=1,side=ramp(1,.84,abs(x))*ramp(1,.8,abs(y));
  V col{};
  if(mode==0){
   // Wave surface. Trace the crest in three octaves, then accumulate
   // whitewater, deep troughs and separate strands of entrained foam.
   float q=turb(8*x+cs,sn,2)-.5f;
   float u=16*x+q,v=y+.42f*q+.072f*sin(12*x+phase);
   float a=turb(u,4*v+cs,1.2f*sn)-.5f;
   float curl=turb(u+2*a,4*v+sn,cs)-.5f;
   float n=turb(4*u+a*4,11*v+5*curl+sn,cs);
   float face=v+.34f*a+.22f*curl;
   float z=expf(-9*(face+.18f)*(face+.18f));
   float foam=ramp(.19,.0,abs(face+.32f)+.28f*(n-.57f)+a*.17f);
   float edge=ramp(.85,.99,ridge(turb(2*u+2*curl,6*v+5*a+sn,cs)));
   float caustic=ramp(.93,.995,ridge(n));
   V sea=blend({.012,.085,.16},{.008,.72,.77},sat(z*.7f+curl+a));
   sea=sea+V{.28,.7,.71}*(edge*.65f+caustic*.27f);
   float spray=ramp(.58,.79,n)*ramp(.05,-.45,face);
   float veil=ramp(-.56,-.24,face)*ramp(.92,.04,face);
   float opacity=sat(veil+foam+spray*1.7f+edge*.27f);
   trans=1-opacity;col=blend(sea,{.89,1,1},sat(foam+spray+.26f*edge))*opacity;
  }else if(mode==5){
   // Split basalt pavement, displaced faces and incandescent seams.
   float n=turb(8*x,6*y,3),u=x*4+.45f*n,v=y*3+.38f*n;
   float a=9,b=9,r=0;
   for(int U=int(floor(u))-1;U<=floor(u)+1;U++)for(int Vv=int(floor(v))-1;Vv<=floor(v)+1;Vv++){
    float dx=u-U-noise(U,Vv,3),dy=v-Vv-noise(U,Vv,8);
    float d=sqrt(dx*dx+dy*dy);
    if(d<a){b=a;a=d;r=noise(U,Vv,1);}else if(d<b)b=d;
   }
   float f=turb(u*8,v*8,5),crack=b-a;
   float glow=expf(-crack*26)*(.38f+.62f*abs(sn+r-.5f));
   float l=sat(.11f+r*.27f+(f-.5f)*.54f+(n-.5f)*.37f);
   float op=ramp(1,.46,sqrt(x*x+y*y)+.24f*(n-.5f));
   col=(V{1,.85,.66}*(l*ramp(.02,.12,crack))+V{1,.45,.08}*glow*2.2f+V{1,1,.6}*powf(glow,3))*op;
   trans=1-op;
  }else{
   float d2=x*x+y*y;
   if((mode==3&&d2>.99f)||(mode==2&&abs(x)>.91f))continue;
   for(int k=0;k<38&&trans>.012f;k++){
    float d=1-k/18.f,z=d*.52f-y*.85f,lateral=d*.85f+y*.52f;
    float r=sqrt(x*x+lateral*lateral),a=atan2(lateral,x);
    float alpha=0;V color{};
    if(mode==1||mode==4){
     float height=(z+.94f)*.54f;
     if(height<0||height>1)continue;
     float target=.088f+.62f*height*height;
     if(abs(target-r)>.36f)continue;
     float b=a+z*5+phase;
     float n=turb(6*r*cos(b),6*r*sin(b),z*5+sn)-.5f;
     float slope=sin(3*b+4*n+7*z);
     float band=abs(r-target+.29f*n+.083f*slope);
     float body=ramp(.24,.03,band);
     float curled=powf(sat(.5f+.5f*sin(5*b+21*z+7*n)),5);
     float l=sat(.47f+n*1.44f-.33f*x+.24f*slope);
     if(mode==1){
      color=blend({.19,.076,.054},{1,.73,.34},l)+V{.56,.48,.28}*curled*.5f;
      alpha=(body*(.14f+n*.12f)+curled*.07f)*ramp(.35,.18,band);
     }else{
      color=blend({.05,.3,.39},{.43,1,.78},l)+V{.71,1,.79}*curled;
      alpha=body*(.022f+curled*.45f)*ramp(.19,.03,band);
     }
     alpha*=ramp(1,.85,height)*ramp(0,.12,height);
    }else if(mode==2){
     // Flaming mass with dark crust, hot fissures and a sheared plume.
     float Y=y-.42f,dist=sqrt(x*x+d*d+Y*Y*2.25f);
     float w=.42f-.12f*Y;
     if(abs(d)>w+.15f||abs(x)>w+.18f)continue;
     float n=turb(5*x+cs,4*d+sn,3*Y+sn);
     float m=turb(x*12+n*4+cs,d*12+n*4,Y*8+2*sn);
     float core=ramp(.405,.335,dist+.17f*(m-.5f));
     float fire=sat((w-sqrt(x*x+d*d)+.87f*(n-.48f)+.43f*(m-.49f)+.28f*Y)*2);
     float heat=fire*fire;
     float vein=powf(ridge(m),10);
     color=blend({.74,.05,.008},{1.45,1.14,.51},heat)+V{.55,.16,0}*fire;
     color=blend(color,V{.13,.06,.04}*(.3f+m)+V{1.35,.34,.02}*(vein+.16f),core);
     alpha=sat(.38f*heat+.89f*core)*ramp(.82,.49,y)*ramp(-1,-.65,y);
    }else{
     if(d2>.98f||abs(d)>.65f)continue;
     float R=sqrt(d2),b=atan2(y,x)+2.6f*R-phase;
     float n=turb(6*R*cos(b),6*R*sin(b),4*d+sn)-.5f;
     float curl=sin(4*b+9*n+4*d+9*R);
     float l=sat(.37f+n*1.1f+.32f*curl);
     alpha=ramp(1,.69,R)*ramp(.02,.38,R)*ramp(.61,.08,abs(d))*(.05f+powf(l,4)*.67f);
     color=blend({.03,.10,.24},{.54,.89,1.1},l)+V{.81,.98,1}*powf(l,6);
    }
    col=col+color*(alpha*trans);trans*=1-alpha;
   }
  }
  int offset=((frame/5*h+j)*5*w+frame%5*w+i)*4;
  auto ch=[&](float a){return (unsigned char)(255*sat(a/max(.001f,1-trans)));};
  out[offset]=ch(col.x);out[offset+1]=ch(col.y);out[offset+2]=ch(col.z);
  out[offset+3]=255*sat((1-trans)*side);
 }
}
int main(){
 mt19937 rng(7294);
 for(auto& f:lattice)f=uniform_real_distribution<float>(0,1)(rng);
 for(int n=0;n<6;n++){
  auto [name,w,h]=scenes[n];vector<unsigned char> out(w*h*30*4);
  #pragma omp parallel for
  for(int k=0;k<30;k++)tile(n,k,out.data());
  unsigned char* buf=nullptr;
  auto bytes=WebPEncodeRGBA(out.data(),w*5,h*6,w*5*4,88,&buf);
  if(!bytes)return 1;
  char path[128];sprintf(path,"assets/tempest-%s.webp",name);
  FILE* f=fopen(path,"wb");fwrite(buf,bytes,1,f);fclose(f);WebPFree(buf);
 }
}
