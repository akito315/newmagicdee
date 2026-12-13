// Build in repository root: g++ -O3 -ffast-math -fopenmp tools/bloom.cpp -l:libwebp.so.7 -o /tmp/bloom && OMP_NUM_THREADS=2 /tmp/bloom
// Transient material volumes. 24 consecutive samples at 30 Hz, no loop.
// The hit is at z=0. A tongue, sheet, column or fracture propagates out
// from there, with turbulent transport in world coordinates.
#define main volume_main
#include "volumes.cpp"
#undef main
extern "C" size_t WebPEncodeRGBA(const unsigned char*,int,int,int,float,unsigned char**);
extern "C" void WebPFree(void*);
constexpr int S=152, cols=6, rows=4;
unsigned char sheet[S*S*cols*rows*4];
float sq(float q){return q*q;}
void bloom(int m,int frame){
 float t=frame/24.f,spin=t*2*pi;
 float raise=ramp(0,.46,t),cool=ramp(.52,1,t),life=1-cool;
 for(int j=0;j<S;j++)for(int i=0;i<S;i++){
  float x=(i+.5f)*2/S-1,v=(j+.5f)*2/S-1;
  float trans=1;V col={};
  for(int k=0;k<55&&trans>.012f;k++){
   float d=1.68f-.051f*k,y=.8f*d+.6f*(v-.28f),z=.6f*d-.8f*(v-.28f);
   if(z<-.23f||z>1.58f)continue;
   float r=hypotf(x,y);
   if(r>.96f)continue;
   float a=atan2f(y,x);
   float n=turb(4*x+sin(z*4-t*4),4*y,3*z-5*t)-.5f;
   float w=turb(8*x,8*y+t,7*z-t*9)-.5f;
   float h=z+.21f*n, q=r+.18f*n,tw=3*a+spin-6*z;
   float l=.5f,den=-1,absorb=.25f;
   V base=tint[m],highlight=hot[m];
   float rise=.05f+1.28f*raise*life, spread=.06f+.78f*ramp(0,.82,t);
   float birth=ramp(-.02,.25,t);
   switch(m){
    case 1:{ // Spreading fuel, bright roots and separately peeling flame tips.
      float b=.12f+.31f*ramp(.05,.54,t);
      float jet=hypotf(x+.13f*sin(6*z-spin)*z+.36f*n,y+.29f*w);
      float tip=rise*(1+.25f*sin(tw)+.26f*n);
      float fuel=1-jet/b-max(0.f,z)/max(.06f,tip)+.9f*n+.45f*w;
      den=fuel*2.2f; l=sat(.18f+fuel*1.26f+.27f*(1-z)-.38f*cool);
      base={1,.048,.006};highlight={1,.87,.24};
      break;}
    case 2:case 6:case 14:{ // Driven water crown, mud tongues or a collapsing whirlpool.
      float edge=spread+.07f*sin(5*a+spin);
      if(m==14)edge*=1.08f-.86f*cool;
      float rim=q-edge, crest=max(.04f,(m==6?.23f:.61f)*sin(pi*t))*(1+.4f*sin(7*a+2*spin)+n);
      float shell=abs(rim-.26f*z+.08f*sin(tw))+.8f*max(0.f,z-crest);
      den=max(1-shell/(.045f+.088f*birth),min(1-abs(h)*8,(edge-r)*7));
      l=.42f+.6f*sat(z/max(.06f,crest))+.74f*w+.22f*sin(tw);
      if(m==6){l*=.72f;absorb=.54f;}
      if(m==14&&sin(tw)>.68f){base=tint[4];highlight=hot[4];}
      break;}
    case 3:case 11:{ // Steam rolls upward. The storm winds it into split channels.
      float curl=sin(tw+2*spin);
      float cloud=1-q/(.16f+.55f*raise)-abs(z-.67f*t)/(.12f+.47f*raise)+1.4f*n+.67f*w;
      den=cloud;absorb=.16f;l=.41f+z*.38f+1.14f*n;
      if(m==11){den+=.26f*curl;l+=1.3f*sat(1-14*abs(x+.35f*n+.13f*curl));}
      break;}
    case 4:case 5:case 7:case 13:{
      float seam=abs(sin(5*a+2*n+r*3)),side=abs(q-spread*.73f);
      float ridge=.09f+.64f*ramp(.02f,.46f,t-.13f*r)*(1-ramp(.57,1,t));
      float rock=1-max(side*6,abs(z)*1.1f/ridge)-.23f*seam;
      den=max(rock,min(1-abs(h)*12,(spread-r)*6));absorb=.55f;
      l=.21f+.53f*z+.4f*w+sat(1-6*seam);
      if(m==5){den=max(den,1-q*1.7f-abs(h)*5);l+=sat(1-8*abs(n+.08f));}
      if(m==7){float plume=1-q*4-z/max(.1f,rise)+1.63f*n;den=max(den,plume);l+=sat(3*plume);}
      if(m==13){float band=abs(r-.28f-.4f*z+.13f*sin(tw));
        den=max(den,min(1-band*8+.52f*sin(tw+spin),(rise-z)*4));l+=.5f*sin(tw+spin);}
      break;}
    case 8:case 9:case 10:case 12:{
      float collar=m==8?.58f:m==10?.27f:.35f;
      float cone=collar*(.14f+.78f*raise)+z*(m==10?.38f:.21f);
      float turn=2*a+spin*(m==10?-2:2)-8*z+2.4f*n;
      float ribbon=abs(r-cone+.13f*n+.07f*sin(turn));
      den=1-ribbon*(m==12?4:9)+.68f*sin(turn)+n;
      den=min(den,(rise-z+.22f*n)*5);
      l=.56f+.31f*sin(turn)+.75f*w;
      if(m==9)l+=.3f*(1-z);
      if(m==12){absorb=.14f;l*=.8f;}
      break;}
    case 15:{
      float angle=a+spin-z*2,orbit=sin(angle*2);
      float line=abs(r-.52f*raise+.14f*orbit+.12f*n);
      den=max(1-line*12-abs(h-.46f*raise-.25f*cos(4*angle))*4,1-r*4-z/max(.04f,rise)+n);
      int id=int(floor(angle*2/pi))&3;
      base=tint[1<<id];highlight=hot[1<<id];l=.42f+den*.7f;
      break;}
   }
   float edge=ramp(.97,.74,r)*ramp(-.21,-.035,z)*ramp(1.53,1.23,z);
   float reach=ramp(-.03,.24,t-.17f*r-.13f*max(0.f,z));
   float alpha=sat(den*absorb)*edge*reach*life;
   if(alpha<=0)continue;
   l=sat(l);
   V pigment=base*(.32f+.57f*l)+highlight*(l*l*.84f)+V{1,1,1}*(.59f*powf(l,8));
   col=col+pigment*(alpha*trans);trans*=1-alpha;
  }
  int index=4*((frame/cols*S+j)*cols*S+frame%cols*S+i);
  auto ch=[&](float x){return (unsigned char)(255*sat(x/max(.001f,1-trans)));};
  sheet[index]=ch(col.x);sheet[index+1]=ch(col.y);sheet[index+2]=ch(col.z);
  sheet[index+3]=255*(1-trans)*ramp(.98,.79,abs(v))*ramp(.98,.84,abs(x));
 }
}
int main(){
 mt19937 rng(42);for(float &f:lattice)f=uniform_real_distribution<float>(0,1)(rng);
 for(int m=1;m<=15;m++){
  #pragma omp parallel for
  for(int k=0;k<24;k++)bloom(m,k);
  unsigned char* webp=nullptr;
  size_t len=WebPEncodeRGBA(sheet,S*cols,S*rows,S*cols*4,90,&webp);
  char path[80];sprintf(path,"assets/bloom-%d.webp",m);
  FILE* f=fopen(path,"wb");
  if(!len||!f||fwrite(webp,1,len,f)!=len)return 1;
  fclose(f);WebPFree(webp);
 }
}
