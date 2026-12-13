// Generate 15-frame material fronts and oblique impact crowns at 30 Hz.
// g++ -O3 -ffast-math -fopenmp tools/crest.cpp -l:libwebp.so.7 -o /tmp/crest && OMP_NUM_THREADS=2 /tmp/crest
#define main old_volume_main
#include "volumes.cpp"
#undef main
extern "C" size_t WebPEncodeRGBA(const unsigned char*,int,int,int,float,unsigned char**);
extern "C" void WebPFree(void*);
constexpr int D=192,cols=5,rows=3;
unsigned char rgba[cols*rows*D*D*4];
void corona(int m,int frame){
 float t=(frame+.5f)/15.f,age=t*pi,life=1-ramp(.54,1,t);
 float R=.105+.70*(1-powf(1-t,4)),arc=sin(age);
 for(int j=0;j<D;j++)for(int i=0;i<D;i++){
  float x=(i+.5f)*2/D-1,v=(j+.5f)*2/D-1,trans=1;
  V color={};
  for(int k=0;k<47 && trans>.014;k++){
   float d=1.19f-.046*k,y=d*.71f+(v-.085f)*.70f,z=d*.70f-(v-.085f)*.71f;
   if(z<-.09 || z>1.0)continue;
   float r=hypotf(x,y);
   if(r>.97 || r>R+.22f)continue;
   float a=atan2f(y,x),turn=a-(m&8?age*.88f:0);
   float h=turb(5*x-2*t,5*y,5*z-4*t)-.5f;
   float detail=noise(28*x+4*h,28*y-7*t,14*z-5*t)-.5f;
   float p=sin(7*turn+4*z)+.63f*sin(13*turn-3*t)+.35f*sin(23*a);
   float delta=R-r+.055f*h+.022f*p;
   float q=delta/(.045f+.14f*t);
   float den=0,l=.5,base=.35,opacity=.23;
   V dark=tint[m],bright=hot[m];
   if(m==1||m==3||m==7||m==11){
    // Outward-moving torus with sheared tongues, rolling cap and cold soot.
    float front=q-1.24f*z+.25f*detail;
    float crown=1-abs(front)-z/(.08f+arc*(.25f+.07f*p))+.78f*h;
    float roll=1-hypotf(delta-.24f,.92f*z-.33f*arc)*3.3f+1.32f*h;
    float hotGas=max(crown,roll-.19f);
    float heat=sat(.66f-.6f*t+.28f*detail+.26f*h+hotGas*.77f);
    if(m==7)heat*=sat(2.5f*h+.74f);
    if(m==11)heat*=.7f+.28f*sin(6*turn-7*z);
    den=max(hotGas,roll*.82f)*2;
    l=heat;dark=dark*sat(heat*2.5f)+V{.093,.068,.074}*(1-heat);
    if(m==1||m==7)bright={1,.68,.12};
   }else if(m==2||m==6||m==10||m==14){
    // Breaking sheet curls over its lip and sheds droplets.
    float height=(.1f+arc*(.37f+.14f*p))*(.85f+.65f*h);
    float u=z/max(.03f,height);
    float sheet=q-.88f*sin(pi*u)+.76f*u*u;
    float froth=h+.42f*detail+.26f*p;
    den=(1-abs(sheet)*1.53f)*ramp(1.25f+froth,.84f,u)+.37f*detail;
    l=sat(.49f+.35f*u-.25f*sheet+.33f*detail);
    if(m==10||m==14)den+=.47f*sin(turn*5-15*z-t*6)*ramp(.38,0,abs(delta));
    if(m==6)l*=.64f;
   }else if(m==4||m==5||m==13){
    // Independently rising basalt plates with fractured emissive seams.
    float seg=turn*4.46f,wall=abs(seg-round(seg))*2;
    float track=noise(3*round(seg),3,9);
    float top=(.09f+.54f*arc*track)*(.9f+.18f*h);
    float edge=max(max(wall,abs(q-.98f-z*1.8f)*.68f),z/top);
    den=2.5f*(1.05f-edge+.13f*h);
    l= .19f+track*.36f+.17f*detail+.4f*ramp(.78f,1,z/top);
    if(m!=4){
     float melt=ramp(.72f,.99f,edge);
     l=.13f+.83f*melt;dark={.23,.10,.09};
    }
   }else{
    // Vortex strands at three distinct altitudes.
    float filament=sin(3*turn-12*z+q*1.1f+1.2f*h);
    den=1.4f-abs(q-1-z*2)*.69f-abs(filament)*1.34f-1.48f*z+.32f*detail;
    l=sat(.24f+den*.51f+.35f*h+z);
    if(m==12)l*=.68;
    if(m==15)dark=tint[1<<int((turn+9)*2)%4];
   }
   float alpha=sat(den*opacity)*ramp(-.09,0,z)*ramp(.96,.84,r)*ramp(1,.82,z);
   if(alpha<=0)continue;
   V surface=dark*(base+.65f*l)+bright*(1.2f*l*l)+V{1,1,1}*(.76f*powf(l,10));
   color=color+surface*(alpha*trans);trans*=1-alpha;
  }
  int b=((frame/cols*D+j)*D*cols+frame%cols*D+i)*4;
  auto ch=[&](float c){return (unsigned char)(255*sat(c/max(.001f,1-trans)));};
  rgba[b]=ch(color.x);rgba[b+1]=ch(color.y);rgba[b+2]=ch(color.z);
  rgba[b+3]=255*sat((1-trans)*life*ramp(.98,.8,abs(v)));
 }
}
int main(){
 mt19937 rng(601);for(float &x:lattice)x=uniform_real_distribution<float>(0,1)(rng);
 for(int m=1;m<=15;m++){
  #pragma omp parallel for
  for(int k=0;k<15;k++)corona(m,k);
  unsigned char* p=nullptr;
  size_t n=WebPEncodeRGBA(rgba,D*cols,D*rows,D*cols*4,92,&p);
  char path[60];sprintf(path,"assets/crest-%d.webp",m);
  FILE* out=fopen(path,"wb");
  if(!n||!out||fwrite(p,1,n,out)!=n)return 1;
  fclose(out);WebPFree(p);
 }
}
