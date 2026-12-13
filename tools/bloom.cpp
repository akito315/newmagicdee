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
   // A second, finer flow breaks up sheets without changing the low-frequency
   // motion. Shape, surface and temperature are independent fields.
   float grain=noise(23*x+4*n,23*y+3*w,19*z-8*t)-.5f;
   float air=sin(spin+.4f)+.6f*sin(3*spin+2*z);
   float up=max(0.f,z), arc=sin(pi*t),broad=.06f+.72f*raise;
   switch(m){
    case 1:{ // Fire: fuel-rich base, thin luminous reaction zone, sooty plume.
      float plume=.46f*n+.19f*w+.046f*grain;
      float X=x+up*(.12f*sin(6*z-spin)+.06f*air)+plume*.46f;
      float Y=y+.22f*w;
      float radius=hypotf(X,Y);
      float jet=radius/(.08f+.38f*raise);
      float flame=1-jet-up/(.1f+rise)+plume*1.42f+.17f*sin(4*a+spin-7*z);
      float lick=1-abs(jet-.65f)*3-up/(rise+.03f)+plume*1.43f+.31f*sin(tw);
      float fuel=max(flame,lick*.66f)-.29f*cool;
      if(fuel>0){
        den=fuel*3.6f;l=.24f+.94f*fuel+.34f*sat(1-jet)*life-.21f*up+.09f*grain;
        base={1,.059,.004};highlight={1,.84,.125};
      }else{
        float soot=1-hypotf(X-.14f*up*air,Y)*1.68f-abs(z-(.23f+1.1f*t))*1.66f+plume*1.6f;
        den=soot*ramp(.13f,.5f,t);absorb=.095f;
        base={.19,.128,.17};highlight={.97,.44,.20};
        l=.15f+.34f*w+.34f*sat(1-up)*life;
      }
      break;}
    case 2:{ // Splash with a perforated rim and receding film.
      float crest=.58f*arc*(1+.42f*sin(7*a+spin)+n);
      float shell=abs(q-spread-.24f*z+.057f*sin(tw))+.82f*max(0.f,z-crest);
      den=max(1-shell/(.041f+.088f*birth),min(1-abs(h)*8,(spread-r)*7));
      l=.24f+.62f*sat(z/max(.06f,crest))+.79f*w+.24f*sin(tw)+.14f*grain;
      absorb=.34f;break;}
    case 3:{ // Steam: billowing mushroom cap, narrow vent.
      float top=.12f+1.02f*t,cap=hypotf((q-.33f*raise)*.73f,z-top);
      float stem=1-q*4.8f-abs(z-top*.44f)*1.33f;
      den=max(stem,1-cap/(.08f+.28f*raise))+1.3f*n+.72f*w+.18f*grain;
      absorb=.17f;l=.27f+.41f*(z-top)+.82f*n+.83f*w+.25f*grain+.32f*sat((z-top)*7);
      base={.57,.54,.68};highlight={1,.96,.92};break;}
    case 4:{ // Fault ridge of faceted ochre spires.
      float sector=round(a*4/pi),dir=sector*pi/4;
      float along=x*cos(dir)+y*sin(dir),cross=abs(y*cos(dir)-x*sin(dir));
      float tip=(.66f+.31f*cos(4*dir)+.14f*sin(dir))*raise*life;
      float cut=max(abs(along-.38f*raise-.11f*up),cross*1.12f);
      den=max(1-cut*5-up/(tip+.04f)+.18f*w,min(1-abs(h)*12,(spread-r)*6));
      absorb=.62f;l=.20f+.53f*z+.27f*w+.14f*grain+.27f*(cross>cut*.6f)+.23f*cos(dir+2);
      break;}
    case 5:{ // A fractured pool of lava, slow crust with white hot seams.
      float pool=r/broad,crust=sin(10*x+7*n)+cos(12*y-2*n)+.7f*sin(8*a+2*z+spin);
      float fissure=1-ramp(.02f,.24f,abs(crust)+.07f*grain);
      float dome=(.09f+.48f*(1-pool*pool))*arc+.21f*n+.09f*w;
      den=min((dome-z)*11,(1-pool)*6+1.2f*n);absorb=.73f;
      base={.24,.07,.054};highlight={1,.48,.065};
      l=.16f+.85f*fissure+.42f*sat((pool-.43f)*2)+.24f*w+.13f*grain;
      if(l>.45f)base=tint[5];break;}
    case 6:{ // Slow mud lobes break asymmetrically, then slide down.
      float ridge=.26f+.28f*raise+.11f*sin(a*3+spin*.6f);
      float top=arc*(.16f+.25f*cos(4*a+1)+.34f*sat(1-4*abs(q-ridge)))+.09f*n;
      den=min((top-z)*9,(broad-r+.19f*n)*7)+.29f*w;
      float stratum=sin(30*z+4*a+5*n-spin);
      l=.25f+.47f*up+.19f*stratum+.46f*w+.48f*sat((z-top+.07f)*16)+.24f*grain;
      absorb=.48f;break;}
    case 7:{ // Volcano: dark caldera, fountain and radiating ejecta.
      float rim=.32f*raise,cone=.46f*raise-1.06f*abs(q-rim)+.17f*w;
      float jet=1-r/(.064f+.19f*up)-up/(rise+.04f)+1.24f*n+.46f*w;
      float eject=1-abs(q-.61f*up)*10-abs(sin(5*a+.8f*n))*1.9f+.55f*w;
      float molten=max(jet+.37f*raise,min(eject,(rise-z)*4));
      den=max(molten,(cone-z)*6);
      l=molten>0?.45f+.44f*molten+.48f*w:.31f+.61f*w+.63f*sat(1-abs(r-rim)*11);
      if(molten<0)base={.32,.12,.09};
      absorb=.53f;break;}
    case 8:{ // Wind scythes.
      float turn=2*a+spin*2-5*z+1.3f*n;
      float ribbon=abs(r-.67f*raise+.08f*n+.092f*sin(turn));
      den=min(1-ribbon*12+.78f*sin(turn),(.68f*rise-z)*6);
      l=.51f+.34f*sin(turn)+.73f*w;break;}
    case 9:{ // Updraft. Three separated streamers fork above a spiral flame.
      float turn=3*a+spin*2-7*z+1.76f*n+.55f*w;
      float radius=(.075f+.41f*raise)*(1-.48f*up)+.087f*sin(turn);
      float sheet=1-abs(q-radius)*7+.75f*sin(turn)-.9f*up+1.68f*n+.79f*w;
      den=min(max(sheet,1-r*3.25f-1.4f*z+1.5f*n),(rise-z+.26f*n)*6);
      l=.18f+.16f*sin(turn)+.35f*(1-up)+.53f*w+.20f*den+.26f*grain;
      base={1,.052,.012};break;}
    case 10:{ // Waterspout with a narrow root and foaming lip.
      float H=.04f+1.02f*raise*(1-.54f*cool),dz=z/H;
      float X=x-.15f*up*sin(spin+2*z),rim=hypotf(X,y)+.085f*n;
      float radius=.08f+.12f*dz+.46f*dz*dz*dz;
      float streak=sin(3*a-17*dz-2*spin+4*n);
      float shell=1-abs(rim-radius)*9+.41f*streak+.5f*w;
      float lip=1-hypotf((rim-.6f*raise)*.69f,z-H-.08f*sin(5*a-spin))*9+1.7f*n;
      den=max(min(shell,(1-dz)*12),lip);
      l=.37f+.22f*streak+.21f*dz+.51f*w+.28f*grain+.42f*sat(lip);
      absorb=.32f;break;}
    case 11:{ // Squall with a forked electrical core and an anvil overhead.
      float H=.95f*raise;
      float cap=1-q*1.16f-abs(z-H)*2.93f+1.3f*n+.6f*w;
      float bolt=abs(x+.077f*sin(19*z)+.22f*n+.1f*w);
      float fork=abs(bolt-.36f*max(0.f,H-z*1.4f));
      float spark=min(1-18*min(bolt,fork)-abs(y)*7,(H-z)*8);
      den=max(cap,spark*2);
      base={.15,.24,.52};l=.43f+.85f*w+.75f*n+.25f*grain+sat(.56f+spark);
      if(spark>0)l=1;break;}
    case 12:{ // A rolling sand wall, a broad low front with a granular crest.
      float X=x/(.15f+.84f*raise),Y=y-.67f*spread+.38f*X*X;
      float height=arc*(.31f+.12f*cos(10*x+spin))+.14f*n;
      float ridge=1-hypotf(Y*3.3f,(z-height)*4)+1.36f*n+.78f*w+.37f*grain;
      den=min(max(ridge,1-abs(z)*5-abs(Y)*1.64f+.76f*n),(1-abs(X))*3+1.43f*n+.9f*w);
      den*=ramp(1.1f,.66f,abs(X));absorb=.27f;l=.23f+.82f*z+.54f*n+.57f*w+.27f*grain;break;}
    case 13:{ // Molten debris descends diagonally in a spiral.
      float band=1-abs(q-.52f*raise+.16f*sin(3*a+spin-4*z))*9;
      float rock=cos(5*a+2*spin-3*z)+.43f*cos(24*z+spin*3);
      den=min(band+.48f*rock+.6f*w,(rise*.76f-z)*6);
      den=max(den,1-abs(h)*12-abs(q-.5f)*7);
      l=.19f+.48f*rock+.54f*w+.16f*grain+.24f*(1-up);
      if(l<.4f)base={.27,.06,.04};
      absorb=.44f;break;}
    case 14:{ // Two opposing tidal ridges collapsing over a stone bed.
      float x0=abs(x+.12f*n), wave=.09f+.68f*arc;
      float curve=.61f*raise-.27f*cool-.49f*up*up+.13f*sin(6*y+spin);
      float surge=min(1-abs(x0-curve)*7+.65f*w,(wave-z-.74f*y*y+.19f*n)*6);
      float bed=min((broad-q)*7,1-abs(h)*7+.73f*w);
      den=max(surge,bed);
      if(bed>surge){base=tint[4];highlight=hot[4];}
      l=.28f+.68f*up+.58f*w+.31f*grain+.45f*sat(1-abs(wave-z)*8);
      break;}
    case 15:{ // Four interwoven orbitals around a violet axis.
      float ang=a+spin-z*1.3f,petal=cos(4*ang);
      float path=.32f+.35f*raise*petal;
      float orbit=1-abs(r-.52f*raise-.15f*petal)*11-abs(z-path-.24f)*4;
      float core=1-r*5-up/(rise+.03f)+n;
      den=max(orbit+.38f*w,core*2);
      if(orbit>core){int id=int(floor((ang+pi*.25f)*2/pi))&3;base=tint[1<<id];highlight=hot[1<<id];}
      l=.31f+den*.63f+.26f*w;break;}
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
