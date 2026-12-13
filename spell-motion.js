'use strict';
// Ground positions are logical map coordinates. Heights project towards the
// rift. Never derive targets, hits, or game RNG from the renderer.
const spellMotion=(()=>{
  const sat=x=>Math.max(0,Math.min(1,x));
  function rise(x){x=sat(x);return x*x*(3-2*x)}
  const tau=Math.PI*2;
  const noise=(s,i)=>{const n=Math.sin(s*71.49+i*31.725)*43758.5453;return n-Math.floor(n)};
  const ramp=(g,colors)=>{for(let j=0;j<colors.length;j++)g.addColorStop(j/(colors.length-1),colors[j]);return g};
  function face(c,points,paint){
    c.beginPath();c.moveTo(points[0][0],points[0][1]);
    for(let i=1;i<points.length;i++)c.lineTo(points[i][0],points[i][1]);
    c.closePath();c.fillStyle=paint;c.fill();
  }
  // Tapered strips with a continuously moving cross section. The smaller
  // strands ride the same bend as the leading mass.
  function strip(c,points,widths,paint){
    const l=[],r=[];
    for(let j=0;j<points.length;j++){
      const [x,y]=points[j],a=points[j-1]||points[j],b=points[j+1]||points[j];
      const u=b[0]-a[0],v=b[1]-a[1],k=widths[j]/(Math.sqrt(u*u+v*v)||1);
      l.push([x-v*k,y+u*k]);r.push([x+v*k,y-u*k]);
    }
    face(c,l.concat(r.reverse()),paint);
  }
  function flare(c,x,y,w,h,color){
    c.save();c.translate(x,y);c.scale(w,h);
    face(c,[[-1,0],[-.08,-.08],[0,-1],[.08,-.08],[1,0],[.08,.08],[0,1],[-.08,.08]],color);
    c.restore();
  }
  // The apex is the point of collision. The rest of the crystal extends
  // back along its falling axis. The backs are visible through the ice.
  // Reuse projected ice facets across the storm. Only the transform and
  // orientation vary, so a storm does not rebuild hundreds of faces per tick.
  const iceCache=new Map();
  function shard(c,x,y,len,rad,angle,spin){
    if(len<.35||rad<.1)return;
    const key=((Math.round(spin*32/tau)%32)+32)%32;
    let sheet=iceCache.get(key);
    if(!sheet){
      sheet=document.createElement('canvas');sheet.width=48;sheet.height=144;
      drawShard(sheet.getContext('2d'),24,140,132,19,0,key*tau/32);
      iceCache.set(key,sheet);
    }
    c.save();c.translate(x,y);c.rotate(angle);
    c.drawImage(sheet,-24*rad/19,-140*len/132,48*rad/19,144*len/132);c.restore();
  }
  function drawShard(c,x,y,len,rad,angle,spin){
    c.save();c.translate(x,y);c.rotate(angle);
    const ring=[];
    for(let i=0;i<5;i++){
      const a=spin+tau*i/5;
      ring.push([rad*Math.cos(a),-len*.72+rad*.84*Math.sin(a),Math.sin(a)]);
    }
    const top=[-rad*.14,-len],front=[0,0];
    const base=ramp(c.createLinearGradient(0,0,0,-len),['#ffffff','#96ecff','#2676de','#b4ffff']);
    for(const side of [false,true])for(let i=0;i<5;i++){
      const p=ring[i],q=ring[(i+1)%5];
      if((p[2]+q[2]>0)!==side)continue;
      const k=(q[0]+p[0])/rad;
      face(c,[front,p,q],!side?'#2350b885':k<-.47?'#c1faffed':k>.34?'#295edaaf':base);
      face(c,[top,p,q],k<0?'#defdffb8':'#6bbcecb5');
    }
    face(c,[[0,0],[-rad*.82,-len*.69],[-rad*.5,-len*.75]],'#eaffffb8');
    c.restore();
  }
  // Persistent frost veins. Branches grow from the impact, then thaw in
  // place while the next shower is already travelling.
  function rime(c,x,y,r,phase,seed,low){
    c.save();c.translate(x,y);c.scale(r,r*.57);c.rotate(seed);
    c.globalAlpha*=(1-rise((phase-.17)/.83))*.78;
    const n=low?4:7;
    for(let i=0;i<n;i++){
      const u=rise((phase-.03*noise(seed,i))/.33);
      const a=(.48+.52*noise(seed,i+6))*u;
      c.rotate(tau/n);
      face(c,[[0,-.036],[a*.45,-.02],[a*.96,-.08],[a*.52,.016],[0,.046]],'#8ad7ffab');
      if(!low&&u>.35)face(c,[[a*.24,0],[a*.53,a*.19],[a*.35,0],[a*.46,-a*.14]],'#c6f8ffd4');
    }
    c.restore();
  }
  function snowfall(c,f,t,w,h,low,quiet,kit){
    const {light,mist,stamp}=kit;
    const seed=f.turn||0;
    const turn=quiet?.46:t,age=turn*1.12,build=rise(turn/.37);
    // The storm front travels continuously, with no restarting full-screen eye.
    c.save();c.globalAlpha*=.32*build;
    const layers=low?2:3;
    for(let i=0;i<layers;i++){
      const k=i/layers+turn*.13+seed;
      const x=LEFT+w*(1.25-1.52*(k-Math.floor(k)));
      stamp('frost',x,24+h*(.28+.42*i/(layers-1)),w*.84,h*1.15,turn+.14*i,.85,-.09);
    }
    c.restore();
    const count=quiet?10:low?12:32;
    c.save();c.globalCompositeOperation='lighter';
    for(let i=0;i<(low?24:84);i++){
      const s=noise(seed,i+48),a=noise(seed,i)-turn*(.22+s*.36);
      const b=noise(seed,i+320)+turn*(.3+.4*s);
      const x=LEFT+w*(a-Math.floor(a)),y=24+h*(b-Math.floor(b));
      const r=.6+1.26*s;
      face(c,[[x-1,y],[x+3*r,y-2*r],[x,y+r]],i%3?'#a5d8ff7a':'#effffff3');
    }
    c.restore();
    for(let i=0;i<count;i++){
      const clock=age+noise(seed,i+23)*.96;
      const lap=Math.floor(clock),u=clock-lap;
      const salt=seed+i*2.12+lap*71;
      const x=LEFT+w*((i%4+.05+.9*noise(salt,1))/4);
      const y=24+h*((Math.floor(i/4)+.08+.84*noise(salt,2))/Math.ceil(count/4));
      const r=26+24*noise(salt,3),lean=.32+.27*noise(salt,4);
      const spin=6*noise(salt,5),hit=(u-.41)/.59;
      if(lap===0&&clock>age+.41&&!quiet)continue;
      if(hit<0){
        const k=u/.41,fall=1-k*k,z=fall*(230+2*r),ax=x+z*Math.sin(lean),ay=y-z*Math.cos(lean);
        c.save();c.globalAlpha*=rise(k*3);
        light(2,x,y,r*(.4+k),.44*k);
        c.translate(ax,ay);c.rotate(lean);
        const ice=ramp(c.createLinearGradient(0,0,0,-r*4),['#dcffffe6','#4da2ff91','#4a7fff00']);
        face(c,[[0,0],[-r*.22,-r*4],[r*.2,-r*4]],ice);
        c.restore();
        c.save();c.globalAlpha*=rise(k*3);
        shard(c,ax,ay,r*1.57,r*.194,lean,spin+u*6);
        light(2,ax,ay,r*.72,.79);
        c.restore();
      }else{
        const burst=1-(1-hit)**4,life=1-rise((hit-.15)/.73);
        rime(c,x,y,r*1.54,hit,spin,low);
        if(life<.015)continue;
        c.save();c.globalAlpha*=life;
        light(2,x,y,r*(.6+burst),.88);
        if(hit<.27)flare(c,x,y,r*1.27*(1-hit/.27),r*.65,'#edffff');
        mist(2,x,y,r*2.15*burst,hit*.42,burst*r*.16);
        for(let j=0;j<(low?3:6);j++){
          const a=spin+tau*j/6,d=r*(.32+.59*noise(salt,10+j))*burst;
          const z=r*(.44+.5*noise(salt,j+18))*4*hit*(1-hit);
          const px=x+Math.cos(a)*d,py=y+Math.sin(a)*d*.5-.8*z;
          if(j<3)shard(c,px,py,r*.46*life,r*.083*life,a+hit*4,spin);
          else flare(c,px,py,1.6,3,'#e1ffff');
        }
        c.restore();
      }
    }
  }
  // A branching rupture has a permanent route for its whole lifetime.
  // The hot front outruns the lifting slabs and the dust follows their fall.
  function vein(c,x,y,r,a,k,seed,hot,low){
    if(k<=0)return;
    const co=Math.cos(a),si=Math.sin(a),n=low?6:11;
    const p=[[x,y]],widths=[r*.022];
    for(let j=1;j<=n;j++){
      const u=Math.min(j/n,k),bend=(noise(seed,j)-.5)*r*.16*sat((u-(j-1)/n)*n);
      const X=x+r*u*co-si*bend,Y=y+(r*u*si+co*bend)*.62;
      p.push([X,Y]);widths.push(r*(.023+.016*noise(seed,j+12))*(1-u*.74));
      if(j/n>=k)break;
    }
    const last=p.at(-1);
    widths[widths.length-1]=0;
    strip(c,p,widths,'#130f18df');
    const color=ramp(c.createLinearGradient(x,y,...last),hot?
      ['#751423','#ff5216','#fff69a']:['#9b6326','#ffbd4d','#fffccd']);
    strip(c,p,widths.map(w=>w*.42),color);
    if(!low&&p.length>5){
      const start=p[4];
      vein(c,start[0],start[1],r*.37,a+(.51+noise(seed,18))*(seed%2>1?1:-1),rise((k-.37)*1.6),seed+.62,hot,true);
    }
  }
  function fault(c,f,t,w,h,low,quiet,kit){
    const {stamp,light,mist,bloom}=kit,seed=f.turn||0;
    const count=low?6:9;
    const centers=[];
    for(let j=0;j<count;j++){
      const i=(j*5)%count,s=seed+11.6*i,n=count/3;
      const x=LEFT+w*((i%n)+.22+.56*noise(s,1))/n;
      const y=24+h*(Math.floor(i/n)+.18+.64*noise(s,2))/3;
      const u=sat((t-.14*(1-(y-24)/h)-.12*noise(s,4))/.74);
      if(u<=0||u>=1)continue;
      const r=68+53*noise(s,6),k=rise(u/.32),fade=1-rise((u-.63)/.37);
      centers.push({x,y,r,k,u,s,fade});
      c.save();c.globalAlpha*=fade;
      stamp('quake',x,y,r*3.8*k,r*2.71*k,t*.55,.43,s);
      for(let l=0;l<(low?3:5);l++){
        const a=s+tau*l/5;
        vein(c,x,y,r*1.6,a,k,s+3*l,false,low);
      }
      light(4,x,y,r*1.7*k,.87*fade);
      c.restore();
    }
    centers.sort((a,b)=>a.y-b.y);
    for(const {x,y,r,k,u,s,fade} of centers){
      c.save();c.globalAlpha*=fade;
      const beam=rise(u/.16)*(1-rise((u-.21)/.34));
      if(!quiet&&beam>0){
        const top=y-r*(.48+beam*1.47);
        const g=ramp(c.createLinearGradient(0,y+.21*r,0,top),['#ffbb4500','#ffeea8ba','#ffbb4998','#ffc24500']);
        c.save();c.globalCompositeOperation='lighter';
        for(let i=-1;i<=1;i++){
          const xx=x+i*r*.28,side=r*(.016+.22*beam**4)*(i?.3:1);
          face(c,[[xx-side,y+.21*r],[xx-side*.16,top],[xx+side*.18,top],[xx+side,y+.21*r]],g);
        }
        c.restore();
      }
      const swell=Math.sin(Math.PI*rise((u-.065)/.72));
      bloom(4,x,y,r*2.6,u*.79,.92,s%2>1?-1:1);
      for(let j=0;j<(low?3:5);j++){
        const a=s+j*2.4,d=r*(.15+.43*noise(s,9+j))*k;
        const z=r*swell*(.21+.67*noise(s,j+30));
        const px=x+Math.cos(a)*d,py=y+Math.sin(a)*d*.56;
        if(z>0)outcrop(c,px,py,z,r*(.093+.15*noise(s,j+22))*k,a,0);
        if(!quiet&&j<3)mist(4,px,py,r*(.54+.78*u)*k,t+.11*j,z*.35);
      }
      if(!quiet){
        for(let j=0;j<(low?5:16);j++){
          const t1=sat((u-.075*noise(s,j))/.86),a=s+j*2.39996;
          const d=r*(.4+noise(s,j+53))*t1,z=r*(.1+noise(s,35+j))*4*t1*(1-t1);
          const px=x+d*Math.cos(a),py=y+.54*d*Math.sin(a)-z*.8;
          if(j%4===3)flare(c,px,py,2,4,'#ffe598');
          else face(c,[[px-2,py+1],[px,py-3],[px+3,py+1]],j%2?'#452d23':'#efb76b');
        }
        if(u>.39)for(let j=-1;j<=1;j++)mist(4,x+r*j*rise((u-.39)*2.1),y+5,r*(u-.39)*3,t+.07*j);
      }
      c.restore();
    }
  }
  // Fractured, leaning rock. The cap is offset, each side has a broken
  // highlight and a shadow face, narrowing into the surrounding debris.
  function outcrop(c,x,y,z,r,s,heat){
    if(r<.5||z<.3)return;
    const lean=Math.cos(s)*z*.52,foot=[],cap=[];
    const left=x+lean-r,top=y-z*.9;
    for(let j=0;j<6;j++){
      const a=s+j*tau/6,b=.61+.48*noise(s,j+5),u=Math.cos(a),v=Math.sin(a);
      foot.push([x+r*1.24*u,y+r*.67*v]);
      cap.push([x+lean+r*u*b,top+r*b*(.51*v-.68*u)+z*.23*noise(s,j+9)]);
    }
    const side=ramp(c.createLinearGradient(left,top,left,y),heat?
      ['#ffed97','#ad3313','#3a1520','#ff7f23']:['#ffe595','#a06f46','#483446','#201c26']);
    for(let i=0;i<6;i++){
      const j=(i+1)%6,a=foot[i],b=foot[j],p=cap[i],q=cap[j];
      if(a[0]<b[0])continue;
      face(c,[a,b,q,p],side);
      face(c,[b,q,p],i%2?'#1a0b1bc2':'#3515238a');
      face(c,[a,p,[p[0]-.14*r,p[1]]],heat?'#ff9e36e8':'#ffc6718a');
    }
    face(c,cap,ramp(c.createLinearGradient(left,top,x+lean+r,top+r),['#ffffca','#ca924f','#462b31']));
    face(c,[cap[1],cap[2],cap[3],cap[5]],'#462c278f');
  }

  // Project a tapered strand from moving points (ground x,y and world z).
  // Every strand retains its own seed as the material travels into a hit.
  function strand(c,n,width,paint,fn){
    const points=[],widths=[];
    for(let i=0;i<=n;i++){
      const u=i/n,[x,y,z,weight=1]=fn(u);
      points.push([x,y-.8*z]);widths.push(width*weight*Math.sin(Math.PI*u));
    }
    strip(c,points,widths,paint);
  }
  function material(c,m,x,y,r,time,angle,seed,low,kit){
    if(r<1||time<0||time>=1||matchReducedMotion.matches)return;
    const {light,mist}=kit;
    const t=time,k=rise(t/.39),decay=1-rise((t-.56)/.44),co=Math.cos(angle),si=Math.sin(angle);
    const wave=Math.sin(t*Math.PI),dx=co*r,dy=si*r,turn=seed+t*6;
    const tint=spellMaterials[m].ink;
    const count=low?3:7;
    c.save();c.globalAlpha*=decay;
    function wisp(a,len,base,tip,lift,bend,width){
      const paint=ramp(c.createLinearGradient(x,y,x+dx*len,y+dy*len-lift*r),[base+'00',base+'c4',tip,tip+'00']);
      strand(c,low?6:11,r*width,paint,u=>{
        const w=r*(bend*Math.sin(u*3.7)+.11*Math.cos(9*u+turn+a))*u;
        return [x+dx*u*len-si*w,y+dy*u*len+co*w,r*(lift*u+.11*Math.sin(6*u+turn))];
      });
    }
    function spin(water,inward,rock){
      const n=low?2:4,sgn=water?-1:1;
      const high=rock?.62:water?1.74:1.48;
      for(let j=0;j<n;j++){
        const h=high*r*(.25+.75*k),ang=sgn*turn*1.72+j*tau/n;
        const paint=ramp(c.createLinearGradient(x,y,x,y-h),[tint+'30',j%2?tint:water?'#bbfaff':'#fff085',tint+'00']);
        strand(c,low?10:21,r*(rock?.16:.095),paint,u=>{
          const a=ang+sgn*u*(rock?3.6:6.8);
          const rad=r*(inward?(1.24-.98*u):.21+.73*u*u)*(.81+.16*Math.cos(5*u+turn));
          return [x+rad*Math.cos(a),y+.49*rad*Math.sin(a),h*u,.75+.36*Math.sin(11*u+ang)];
        });
        const a=ang+sgn*3,px=x+Math.cos(a)*r*.52,py=y+Math.sin(a)*r*.31;
        if(rock)outcrop(c,px,py,h*.62,r*.15,ang,false);
        else mist(water?2:1,px,py,r*.86,t*.73+j*.18,h*(.17+.16*j));
      }
    }
    switch(m){
      case 1:{ // pinched hot root, rising tips, then cooling embers
        for(let j=-1;j<=1;j++){
          const b=turn+2.3*j,h=r*(.52+k)*(.89-.19*Math.abs(j));
          const g=ramp(c.createLinearGradient(x,y,x,y-h),['#ffe59e60','#fff3a5','#ff6918d9','#f31b0000']);
          strand(c,9,r*(j?.13:.21),g,u=>[x+r*u*(j*.52+.18*Math.sin(b+6*u))+dx*u*.34,
            y+dy*u*.34,h*u*(1.3+.2*Math.cos(b)),1.38-u]);
        }
        for(let j=0;j<count;j++){
          const a=seed+2.4*j,px=x+r*Math.sin(a+2*t)*(.37+t),py=y-r*t*(.86+noise(seed,j)*1.35);
          flare(c,px,py,1.2,2.4,'#ffe598');
        }
        break;
      }
      case 2:{ // liquid sheet curling back along two broken lips
        for(const side of [-1,1]){
          wisp(side,.84,'#1483ff','#ddffff',.61,side*.84,.21);
          for(let i=0;i<(low?2:5);i++){
            const d=side*(.28+.19*i)*r*k,l=.48+.33*noise(seed,i+1);
            const px=x+dx*l*k-si*d,py=y+dy*l*k+co*d-r*wave*l;
            const b=1.2+r*.053;
            c.fillStyle=i%2?'#d8ffff':'#72d4ff';
            c.beginPath();c.ellipse(px,py,b*.58,b,angle+side*.77,0,tau);c.fill();
          }
        }
        break;
      }
      case 3: // steam rises at different rates around a hollow, luminous core
        for(let i=0;i<count;i++){
          const a=seed+2.4*i,dx=Math.sin(a+.89*t)*r*(.19+.62*t);
          const z=r*(.15+1.7*t)*(.65+noise(seed,i)*.61);
          mist(3,x+dx,y+.28*r*Math.cos(a),r*(.61+.86*t),t*.7+i*.18,z);
        }
        light(3,x,y-r*.39,r*1.35,.43*wave);
        break;
      case 4:
      case 5: // molten seams remain low, rock slabs rise out of them
        for(let i=0;i<(low?2:4);i++){
          const a=seed+2.4*i,s=m===5?.94:.53;
          vein(c,x,y,r*1.21,a,k,seed+i,m===5,true);
          const X=x+r*Math.cos(a)*s*k,Y=y+r*Math.sin(a)*s*k*.58;
          if(m===5)mist(5,X,Y,r*.81,t*.5+i*.12);
          outcrop(c,X,Y,r*wave*(m===5?.35:1.31)*(.6+.58*noise(seed,i)),r*.29,a,m===5);
        }
        break;
      case 6: // a mud ridge moves out while the tail settles
        for(let i=-2;i<=2;i++){
          const v=(1-0.13*Math.abs(i))*k,offset=r*i*.37;
          const X=x+dx*v-si*offset,Y=y+dy*v+co*offset;
          mist(6,X,Y,r*(1.2-.19*Math.abs(i)),t*.72+i*.09,r*.2*wave);
          if(i%2)outcrop(c,X,Y,r*wave*.4,r*.22,seed+i,false);
        }
        wisp(1,1.2,'#593730','#f1cf89',.1,.34,.29);
        break;
      case 7: // hot vent, incandescent ejecta in ballistic flight
        light(1,x,y-r*.38,r*1.55,wave);
        for(let j=0;j<count;j++){
          const a=seed+2.4*j,v=sat((t-.08*noise(seed,j))*1.23);
          const X=x+r*Math.cos(a)*1.08*v,Y=y+r*.56*Math.sin(a)*v;
          const z=r*(.7+1.18*noise(seed,j+4))*4*v*(1-v);
          const d=r*(.09+.12*noise(seed,j));
          if(v<1)shardOfLava(c,X,Y,z,d,a+5*t);
          else mist(4,X,Y,d*5,t);
        }
        break;
      case 8:
        for(let j=-1;j<=1;j++)wisp(j,1.32,'#3bbaa4','#eaffed',.33+.32*j,j*.91,.073);
        break;
      case 9:spin(false,false,false);break;
      case 10:spin(true,false,false);break;
      case 11:{ // opposing pressure fronts, followed by a branching discharge
        for(let i=0;i<2;i++){
          const a=seed+i*Math.PI;
          mist(3,x+Math.cos(a)*r*(1-2*k),y+Math.sin(a)*r*.5,r*1.8,t+i*.3,r*.57*wave);
        }
        const phase=rise((t-.11)/.21)*(1-rise((t-.38)/.25));
        if(phase>0){
          for(let j=0;j<(low?2:4);j++){
            const a=seed+j*1.57;
            strand(c,10,r*.046*phase,'#e3fdff',v=>[x+r*(Math.cos(a)*v+.16*Math.sin(v*42+turn)*v),
              y+r*Math.sin(a)*v*.66,r*(v+.18*Math.cos(v*58+turn))]);
          }
        }
        break;
      }
      case 12:
        for(let j=0;j<(low?2:4);j++){
          const a=seed+j*.52;
          wisp(a,1.4,'#925021','#ffe3aa',.15+.18*j,.61*Math.cos(a),.09);
          mist(12,x+dx*(t*1.4-.36)-si*r*Math.sin(a),y+dy*t+co*r*Math.sin(a),r,t+j*.15,r*.19*j);
        }
        break;
      case 13:
        for(let j=0;j<(low?2:4);j++){
          const a=seed+j*2.4,v=sat((t-j*.073)/.42),fall=r*2*(1-v*v);
          const X=x+r*Math.cos(a)*.74,Y=y+r*Math.sin(a)*.46;
          if(v<1){
            mist(1,X+.62*fall,Y,.84*r,t+.16*j,fall*1.21);
            shardOfLava(c,X+.54*fall,Y,fall,r*.24,a+t*4);
          }else vein(c,X,Y,r*.88,2.39,k,seed+j,true,true);
        }
        break;
      case 14:spin(true,true,true);break;
      case 15:
        for(let j=0;j<4;j++){
          const el=1<<j,a=seed+j*1.57,rad=r*(1-rise(t/.49)+rise((t-.49)/.48));
          const d=spellMaterials[el].ink;
          strand(c,13,r*.078,d+'ce',v=>{
            const b=a+v*2+4*t,l=rad*v;
            return [x+Math.cos(b)*l,y+Math.sin(b)*l*.55,r*(1-v)*.67];
          });
          mist(el,x+rad*Math.cos(a+2+4*t),y+rad*.51*Math.sin(a+2+4*t),r*.63,t,r*.22);
        }
        light(15,x,y-r*.38,r*1.53,Math.pow(wave,9));
        break;
    }
    c.restore();
  }
  function shardOfLava(c,x,y,z,r,a){
    const center=y-.8*z;
    const p=Array.from({length:6},(_,i)=>[x+r*Math.cos(a+i*tau/6),center+r*Math.sin(a+i*tau/6)]);
    face(c,p,ramp(c.createLinearGradient(x-r,center,x+r,center+r),['#fff6ae','#ff621c','#642124']));
    face(c,[p[1],p[3],p[4],p[5]],'#46151fc4');
  }
  function fraction(type,t){
    return .025+.975*rise(t/(type==='straight'?.39:.255));
  }
  // Bind the contact to the particular front that crossed this unit.
  // Damage still fires at the combat tick, even for a distant instant ray.
  function bind(q,g,e){
    if(q.dir!=null)return;
    const sweep=g.spell===spells.four,radial=g.spell.shape==='area';
    const o=radial?g.point:g.origin;
    const dx=e.x-o.x,dy=e.y-o.y;
    const a=g.angle,d=dx*Math.cos(a)+dy*Math.sin(a);
    q.dir=sweep?(dx>=0?0:Math.PI):Math.atan2(dy,dx);
    q.seed=g.fxSeed??e.phase??0;
    if(g.spell===spells.straight)q.dir=a+Math.atan(65*tau/g.reach*Math.cos(tau*d/g.reach));
    if(g.spell===spells.triple){
      const side=dy*Math.cos(a)-dx*Math.sin(a);
      q.dir=a+clamp(Math.round(Math.atan2(side,d)/.32),-1,1)*.32;
    }
    if(g.spell===spells.single||g.spell===spells.pair)q.dir=a;
    if(!g.mapOnly&&['snake','line','rays'].includes(g.spell.shape)){
      const type=g.spell===spells.straight?'straight':g.spell===spells.triple?'triple':g.spell===spells.pair?'pair':'single';
      const f=type==='triple'?Math.hypot(dx,dy):d;
      // Inverse of the easing used to draw the travelling crest.
      const u=.5-Math.sin(Math.asin(1-2*sat((f/g.reach-.025)/.975))/3);
      q.travel=Math.max(0,handLifetimes[type]*(type==='straight'?.39:.255)*u-(q.start-(g.start??q.start)));
    }
  }
  function grip(c,m,x,y,angle,age,cue){
    if(age<0||age>.29||matchReducedMotion.matches)return;
    const u=rise(age/cue),fade=1-rise((age-cue)/.19);
    const d=(.36+.64*u)*fade;
    c.save();c.globalAlpha*=fade;
    const co=Math.sin(angle),si=Math.cos(angle);
    for(let j=0;j<3;j++){
      const a=j*tau/3+u*2.7;
      const len=(1-u)*18;
      const X=x+Math.cos(a)*len,Y=y+.65*Math.sin(a)*len;
      magicVolume.mist(m,X,Y,11+8*d,j*.16+age);
    }
    const b=rise((age-cue)/.09);
    magicVolume.light(m,x,y,32*d,d);
    flare(c,x+co*7*b,y+si*7*b,10*d,6*d,'#fffbe5');
    c.restore();
  }
  // A brief conduit on the actual line at t=0, then a moving packet and
  // a retracting root. Later bounces have their own start time.
  function link(c,m,a,b,u,r,seed){
    const dx=b.x-a.x,dy=b.y-a.y,len=Math.hypot(dx,dy)||1;
    const nx=-dy/len,ny=dx/len;
    const end=rise(u/.39),start=rise((u-.27)/.72);
    const tint=spellMaterials[m].ink;
    const gradient=ramp(c.createLinearGradient(a.x,a.y,b.x,b.y),[tint+'22',tint+'da','#f8ffff',tint]);
    const motion=matchReducedMotion.matches?0:1;
    const phase=motion?start:0;
    for(const s of [-1,1]){
      strand(c,14,r*(s===1?.92:.51),gradient,v=>{
        const k=phase+(1-phase)*v;
        const n=motion*s*r*Math.sin(k*Math.PI)*Math.sin(seed+k*17-u*11);
        return [a.x+k*dx+nx*n,a.y+k*dy+ny*n,n*.45,.4+1.14*Math.exp(-48*(end-k)**2)];
      });
    }
    if(motion){
      const x=a.x+dx*end,y=a.y+dy*end;
      magicVolume.light(m,x,y,16+r*4,.85);
      magicVolume.mist(m,x,y,20+r*3,u*.36);
    }
  }
  return {snowfall,fault,material,shard,fraction,bind,grip,link};
})();
