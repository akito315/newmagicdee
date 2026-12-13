// Offline optical-depth integration along an oblique view ray.
// g++ -O3 -ffast-math -fopenmp tools/volumes.cpp -o /tmp/vol && OMP_NUM_THREADS=2 /tmp/vol
#include <cmath>
#include <algorithm>
#include <cstdio>
#include <random>
using namespace std;
constexpr int N=176;
constexpr float pi=3.14159265f;
struct V{
 float x,y,z;
 V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
 V operator*(float k)const{return {x*k,y*k,z*k};}
};
float lattice[64*64*64];
float sat(float x){return clamp(x,0.f,1.f);}
float herm(float x){return x*x*(3-2*x);}
float ramp(float a,float b,float x){return herm(sat((x-a)/(b-a)));}
float mix(float a,float b,float t){return a+(b-a)*t;}
float noise(float x,float y,float z){
 x+=128;y+=128;z+=128;
 int i=int(x)+int(y)*64+int(z)*4096;
 float a=herm(x-int(x)),b=herm(y-int(y)),c=herm(z-int(z));
 auto g=[&](int n){return lattice[(i+n)&262143];};
 auto plane=[&](int n){return mix(mix(g(n),g(n+1),a),mix(g(n+64),g(n+65),a),b);};
 return mix(plane(0),plane(4096),c);
}
float turb(float x,float y,float z){
 float a=noise(x,y,z);
 return a*.59f+.25f*noise(2*x+a,2*y,2*z)+.11f*noise(4*x,4*y-a,4*z)+.05f*noise(9*x,9*y,9*z+a);
}
V tint[]={{},{1,.18,.018},{.02,.36,1},{.64,.63,.78},{.59,.32,.15},{1,.09,.008},{.46,.24,.095},{1,.17,.03},{.03,.93,.58},{1,.24,.012},{.03,.42,1},{.42,.7,1},{.92,.51,.15},{1,.12,.05},{.09,.7,.57},{.62,.21,1}};
V hot[]={{},{1,.92,.23},{.57,1,1},{1,.81,.57},{1,.82,.43},{1,.7,.1},{.98,.74,.37},{1,.88,.26},{.87,1,.97},{1,.93,.21},{.48,1,1},{1,.95,1},{1,.86,.41},{1,.67,.19},{.49,1,.94},{1,.76,1}};
unsigned char pixels[30*N*N*4];
void render(int m,int frame){
 float t=frame/30.f,s=t*2*pi;
 float co=cos(s),si=sin(s);
 for(int j=0;j<N;j++)for(int i=0;i<N;i++){
  float x=(i+.5f)*2/N-1,v=(j+.5f)*2/N-1;
  float trans=1;
  V col={};
  for(int k=0;k<44 && trans>.012f;k++){
   float d=1.1f-k*.051f,y=.77f*d+.638f*v,z=.638f*d-.77f*v+.25f;
   float r=sqrt(x*x+y*y);
   if(z<-.22f || z>1.35f || r>.98f)continue;
   float X=x*co-y*si,Y=y*co+x*si;
   float a=atan2(y,x);
   float n=turb(5*x+co,5*y+si,4*z+sin(s+z*3))-.5f;
   float q=r+.38f*n,b=z+.35f*n;
   float field=0,light=.35f+n,opacity=.28f;
   float swirl=sin(3*a+s*2-8*z+3*n);
   auto ring=[&](float R,float h,float w){return 1-(abs(q-R)+abs(b-h)*.95f)/w;};
   switch(m){
   case 1: field=1-q*1.72f-z*.65f+1.35f*n+.15f*swirl;light=field*1.4f;break;
   case 2: field=ring(.49f+.17f*co,.18f+.12f*swirl,.195f);light=1-field+.22f*si;break;
   case 3: field=1-q*1.45f-abs(z-.39f)*1.52f+1.9f*n;light=z+.9f*n;opacity=.14f;break;
   case 4: field=1-abs(z-.08f)*8-q*1.2f+1.4f*n;light=abs(n)*3;break;
   case 5: field=1-q*1.24f-abs(z)*3.6f+.55f*n;light=1-abs(n+.06f)*8;opacity=.59f;break;
   case 6: field=ring(.48f,.13f+.17f*swirl,.27f)+n;light=.35f+.42f*swirl;break;
   case 7: field=max(ring(.53f,.09f,.26f),1-q*3.2f-z*.5f+1.36f*n);light=z+field;break;
   case 8: field=ring(.56f+.14f*swirl,.31f+.27f*sin(2*a+s),.139f);light=field+.1f;break;
   case 9: field=1-abs(q-.12f-.36f*z)*4-.56f*z+.46f*swirl+1.4f*n;light=.4f+field*.63f;break;
   case 10: field=1-abs(q-.16f-.52f*z)*6-.65f*z+.48f*swirl;light=1-field+.3f*swirl;break;
   case 11: field=1-q*1.26f-abs(z-.51f)*2.2f+1.35f*n;light=.3f+1.2f*n+max(0.f,1-abs(X+.24f*n)*22);break;
   case 12: field=1-abs(q-.56f)*2.3f-z*1.8f+n+.32f*swirl;light=.3f+n+.28f*swirl;opacity=.16f;break;
   case 13: field=ring(.49f+.24f*sin(a*4+s),.26f+.22f*swirl,.26f)+.5f*n;light=field+.16f;break;
   case 14: field=ring(.56f-.37f*z,.28f+.2f*swirl,.24f);light=.65f+swirl*.4f;break;
   case 15: field=max(ring(.57f,.32f+.24f*sin(4*a+s),.105f),1-q*4-abs(b-.49f));light=field+.2f;break;
   }
   if(field<=0)continue;
   float alpha=sat(field*opacity)*ramp(-.22f,0,z)*ramp(1.32f,.79f,z)*ramp(.95f,.67f,r);
   V base=tint[m];
   if(m==15)base=tint[1<<int((a+pi+s)*2/pi)%4];
   float l=sat(light);
   V color=base*(.35f+.52f*l)+hot[m]*(l*l*.78f)+V{1,1,1}*powf(l,6)*.53f;
   col=col+color*(alpha*trans);trans*=1-alpha;
  }
  int offset=((frame/6*N+j)*6*N+(frame%6*N+i))*4;
  float opacity=(1-trans)*ramp(1,.78f,abs(v));
  auto channel=[&](float u){return (unsigned char)(255*sat(u/max(.0001f,1-trans)));};
  pixels[offset]=channel(col.x);pixels[offset+1]=channel(col.y);pixels[offset+2]=channel(col.z);pixels[offset+3]=int(255*opacity);
 }
}
// Longitudinal flow volume, no repeated tiles along the cast.
void flow(int m,int f){
 const int W=384,H=80;
 float s=f*2*pi/30,co=cos(s),si=sin(s);
 for(int i=0;i<W;i++){
  float x=i/float(W),u=10*x;
  float width=.58f+.22f*sin(u-s)+.08f*co;
  for(int j=0;j<H;j++){
   float v=j*2.f/H-1,trans=1;
   V sum={};
   for(int k=0;k<24;k++){
    float y=v*.8f+(k-12)*.05f,z=(k-12)*.067f-v*.6f;
    float r=sqrt(y*y+z*z);
    if(r>.99)continue;
    float twist=sin(atan2(y,z)*2+u*2-s*2);
    float n=turb(u*1.7f+co,3*y-si,3*z+sin(u-s))-.5f;
    float ridge=abs(n+.08f);
    float intensity=1-1.4f*r+1.45f*n;
    float light=intensity;
    switch(m){
     case 1:intensity+=n+z*.33f;break;
     case 2:intensity=1-abs(r-.43f-.55f*n)*3.5f+.31f*twist;break;
     case 3:intensity+=.72f*n;light=.48f+z*.4f+n;break;
     case 4:intensity=1-r*1.24f-ridge;light=1-ridge*8;break;
     case 5:intensity=1-1.3f*r-.7f*n;light=1.3f-ridge*7;break;
     case 6:intensity-=.26f*twist;light=.6f+.75f*n;break;
     case 7:intensity+=sin(3*u-s)*.29f;light=.2f+1.85f*ridge;break;
     case 8:intensity=1-abs(r-width-n)*5+.43f*twist;light=intensity;break;
     case 9:intensity+=twist*.5f;light=intensity+.09f;break;
     case 10:intensity=1-abs(r-.47f-.27f*twist)*4+n;light=.7f*intensity;break;
     case 11:light=.47f+max(0.f,1-12*abs(y+n+sin(u-s)*.29f));break;
     case 12:intensity+=.65f*n;light=.35f+1.45f*ridge;break;
     case 13:intensity+=twist*.4f;light=1-abs(twist+n)*1.5f;break;
     case 14:intensity+=twist*.43f;light=.4f+1.2f*ridge;break;
     case 15:intensity=1-abs(r-.5f-.18f*twist)*4+.5f*n;light=intensity;break;
    }
    if(intensity<=0)continue;
    float l=sat(light),alpha=ramp(.99f,.67f,r)*sat(intensity*.28f);
    V base=m==15?tint[1<<(int(8+x*8+co+y)&3)]:tint[m];
    V color=base*(.28f+.54f*l)+hot[m]*(l*l*.71f)+V{1,1,1}*powf(l,7)*.46f;
    sum=sum+color*(trans*alpha);trans*=1-alpha;
   }
   int offset=((f/5*H+j)*5*W+f%5*W+i)*4;
   auto ch=[&](float a){return (unsigned char)(255*sat(a/max(.001f,1-trans)));};
   pixels[offset]=ch(sum.x);pixels[offset+1]=ch(sum.y);pixels[offset+2]=ch(sum.z);
   pixels[offset+3]=255*(1-trans)*ramp(0,.038,x)*ramp(1,.93,x);
  }
 }
}
int main(int argc,char**){
 mt19937 rng(42);
 for(auto& f:lattice)f=uniform_real_distribution<float>(0,1)(rng);
 for(int m=1;m<=15;m++){
  #pragma omp parallel for
  for(int k=0;k<30;k++)if(argc>1)flow(m,k);else render(m,k);
  char name[80];sprintf(name,argc>1?"/tmp/flow-%02d.rgba":"/tmp/cloud-%02d.rgba",m);
  FILE* file=fopen(name,"wb");fwrite(pixels,1,argc>1?384*80*30*4:sizeof pixels,file);fclose(file);
 }
 return 0;
}
