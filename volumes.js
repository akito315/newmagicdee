'use strict';
// Oblique camera. X and Y retain combat coordinates at ground level.
// Height projects up the frame. Larger camera-space depth occludes smaller.
const magicVolume=(()=>{
  const images=Array.from({length:16},(_,m)=>{
    if(!m)return null;
    const im=new Image();im.src='assets/volume-'+m+'.webp';return im;
  });
  const flows=images.map((_,m)=>{
    if(!m)return null;
    const im=new Image();im.src='assets/flow-'+m+'.webp';return im;
  });
  const tick=t=>Math.floor((t+1e-6)*30);
  const ink=m=>spellMaterials[m].ink;
  const axes=[1,2,4,8];
  const blooms=images.map((_,m)=>{
    if(!m)return null;
    const im=new Image();im.decoding='async';im.src='assets/bloom-'+m+'.webp?v=0.5f';return im;
  });
  function ease(x){x=clamp(x,0,1);return x*x*(3-2*x);}
  const tempests={};
  for(const kind of ['fire','sand','gale','frost','quake','tide']){
    const im=tempests[kind]=new Image();
    im.decoding='async';im.fetchPriority='low';im.src='assets/tempest-'+kind+'.webp';
  }

  // Four persistent funnels. Plan a fixed-step track once per cast so reloading,
  // pausing and frame skipping preserve the same paths and never reroll a hand.
  const galeCache=new WeakMap();
  function galeTracks(field){
    if(galeCache.has(field))return galeCache.get(field);
    let state=(field.turn*4294967296)>>>0;
    const roll=()=>((state=(Math.imul(state,1664525)+1013904223)>>>0)/4294967296);
    let best=null,score=-1;
    // Try a few reflected paths. Prefer ones covering all 40 sectors before fade.
    for(let attempt=0;attempt<10 && score<40;attempt++){
      const bodies=Array.from({length:4},(_,i)=>{
        const dx=i&1?-1:1,dy=i<2?1:-1;
        const angle=.42+roll()*.63,speed=(1.21+roll()*.27)/30;
        return {x:dx>0?.09:1.91,y:dy>0?.1:.9,
          vx:dx*speed*Math.cos(angle),vy:dy*speed*Math.sin(angle),speed,tilt:0};
      });
      const frames=[],visited=new Set();
      function rebound(b,nx,ny){
        const incoming=b.vx*nx+b.vy*ny;
        if(incoming>=0)return;
        const slope=Math.atan2(b.vy*nx-b.vx*ny,-incoming);
        const shift=(.18+roll()*.42)*(slope>.85?-1:slope<-.85?1:roll()<.5?-1:1);
        const angle=slope+shift;
        const along=b.speed*Math.sin(angle),away=b.speed*Math.cos(angle);
        b.vx=nx*away-ny*along;b.vy=ny*away+nx*along;
      }
      for(let step=0;step<=120;step++){
        frames.push(bodies.map(b=>({x:b.x/2,y:b.y,tilt:b.tilt})));
        for(const [i,b] of bodies.entries()){
          if(step<114){
            // Count the core, not just the centre pixel of the funnel.
            for(const x of [b.x-.05,b.x+.05])for(const y of [b.y-.06,b.y+.06])
              visited.add(Math.floor(x*4)+8*Math.floor(y*5));
          }
          b.x+=b.vx;b.y+=b.vy;
          if(b.x<.065 || b.x>1.935)rebound(b,b.x<1?1:-1,0);
          if(b.y<.085 || b.y>.915)rebound(b,0,b.y<.5?1:-1);
          b.x=clamp(b.x,.065,1.935);b.y=clamp(b.y,.085,.915);
          for(let j=0;j<i;j++){
            const other=bodies[j],dx=b.x-other.x,dy=b.y-other.y,d=Math.hypot(dx,dy);
            if(d<.18 && d>0 && dx*(b.vx-other.vx)+dy*(b.vy-other.vy)<0){
              rebound(b,dx/d,dy/d);rebound(other,-dx/d,-dy/d);
            }
          }
          b.tilt+=.32*(b.vx*4.8-b.tilt);
        }
      }
      if(visited.size>score){best=frames;score=visited.size;}
    }
    galeCache.set(field,best);
    return best;
  }

  function painter(ctx){
  function ellipse(x,y,rx,ry,color){
    ctx.beginPath();ctx.ellipse(x,y,rx,ry,0,0,TAU);ctx.fillStyle=color;ctx.fill();
  }
  function polygon(points,fill){
    ctx.beginPath();ctx.moveTo(...points[0]);
    for(let i=1;i<points.length;i++)ctx.lineTo(...points[i]);
    ctx.closePath();ctx.fillStyle=fill;ctx.fill();
  }
  // A non-looping volume with an anchored foot and a moving combustion front.
  function bloom(m,x,y,d,age,opacity=1,side=1){
    if(age<0||age>=.8||d<=0||opacity<=0||!m)return;
    const im=blooms[m],calm=matchReducedMotion.matches;
    if(!im?.naturalWidth){mist(m,x,y,d*Math.sin(Math.PI*age/.8),age);return;}
    const frame=calm?10:Math.min(23,tick(age)),s=im.naturalWidth/6;
    ctx.save();ctx.translate(x,y);ctx.scale(side,1);
    ctx.globalAlpha*=opacity*(calm?.5*Math.sin(Math.PI*age/.8):1);
    ctx.drawImage(im,(frame%6)*s,Math.floor(frame/6)*s,s,s,-d*.5,-d*.64,d,d);
    ctx.restore();
  }
  function mist(m,x,y,d,t,z=0){
    const im=images[m];if(!im?.naturalWidth || d<=0)return;
    const i=matchReducedMotion.matches?8:((tick(t)%30)+30)%30;
    ctx.drawImage(im,(i%6)*176,Math.floor(i/6)*176,176,176,x-d*.5,y-d*.59-z*.8,d,d);
  }
  // Reuse the optical falloff instead of rasterising a new radial gradient
  // for every projectile and each impact in the same frame.
  const halos=new Map();
  function light(m,x,y,r,gain){
    if(r<=0||gain<=0)return;
    const color=ink(m);
    if(!halos.has(color)){
      const c=document.createElement('canvas');c.width=c.height=192;
      const p=c.getContext('2d'),g=p.createRadialGradient(96,96,0,96,96,96);
      g.addColorStop(0,color+'b7');g.addColorStop(.38,color+'60');g.addColorStop(1,color+'00');
      p.fillStyle=g;p.fillRect(0,0,192,192);halos.set(color,c);
    }
    ctx.save();ctx.globalAlpha*=gain;ctx.globalCompositeOperation='lighter';
    ctx.drawImage(halos.get(color),x-r,y-r*.85,r*2,r*1.7);ctx.restore();
  }
  // Project a lit, twisting five-sided crystal. Sort its faces in view space.
  function crystal(m,x,y,z,w,h,t,lean=0){
    const project=(X,Y,Z)=>[x+X,y+Y-Z*.8,Y+.8*Z];
    const tip=project(lean,0,z+h),foot=project(-lean*.25,0,z-h*.23);
    const corners=Array.from({length:5},(_,i)=>{
      const a=t+i*TAU/5;return project(w*Math.cos(a),w*.86*Math.sin(a),z);
    });
    const faces=[];
    corners.forEach((b,i)=>{
      const c=corners[(i+1)%5],a=t+(i+.5)*TAU/5;
      for(const q of [tip,foot])faces.push({b,c,q,depth:b[2]+c[2]+q[2],l:(q===tip?.56:.23)-.41*Math.cos(a+.5)});
    });
    faces.sort((a,b)=>a.depth-b.depth);
    for(const {b,c,q,l} of faces){
      const shade=ctx.createLinearGradient(b[0],b[1],q[0],q[1]);
      shade.addColorStop(0,l>.65?ink(m):'#231932');
      shade.addColorStop(1,l>.78?'#fffbea':l>.27?ink(m):'#503d50');
      ctx.fillStyle=shade;ctx.beginPath();ctx.moveTo(b[0],b[1]);ctx.lineTo(c[0],c[1]);ctx.lineTo(q[0],q[1]);ctx.fill();
    }
  }
  function eruption(m,x,y,r,t,seed=0,density=6,crown=false){
    if(t<0||t>=1||r<=0)return;
    const calm=matchReducedMotion.matches;
    const swell=ease(t/.52),opacity=Math.min(1,(1-t)*2.3);
    const rotation=calm?0:t*TAU;
    const R=r*(calm?.87:swell);
    ctx.save();ctx.globalAlpha*=opacity;
    light(m,x,y,r*(.19+1.05*swell),.72*(1-.6*t));
    if(r>32&&!(m&(m-1))){
      mist(m,x,y,R*1.95,t*.71);
    }
    const count=calm?1:r<31?2:density+(crown?5:0);
    const layers=[];
    for(let i=0;i<count;i++){
      const u=(i+.5)/count,a=seed+i*2.39996;
      let b=a,rad=.61*swell,alt=Math.sin(Math.PI*t),shape=0,scale=.21;
      switch(m){
        case 1:alt*=1.4*u;rad*=u;break;
        case 2:b+=.45*rotation;rad=.76*swell;alt*=.3;break;
        case 3:rad*=u;alt*=1.35*u;scale=.51;break;
        case 4:shape=1;alt=0;scale=.34*(1.56-u);break;
        case 5:shape=i%2;rad*=u;alt*=.58;break;
        case 6:alt*=.18;rad*=u+.4;shape=i%3===0;break;
        case 7:alt*=1.54-u;shape=1;rad*=t;break;
        case 8:b+=rotation;alt*=u;scale=.36;break;
        case 9:b+=rotation*1.28;alt*=1.3*u;rad*=u;break;
        case 10:b-=rotation;alt*=1.6*(1-u);rad*=1.2-u;scale=.49;break;
        case 11:b+=rotation*.39;shape=i%2;alt*=.72;break;
        case 12:b+=rotation*.48;alt*=.3;scale=.46;break;
        case 13:alt=(1-t)**2*2;shape=1;b+=t;break;
        case 14:b-=rotation;rad*=1-t;shape=i%2;alt*=.43;break;
        case 15:b+=rotation;shape=1;alt*=.62;break;
      }
      const dx=Math.cos(b)*rad*r,dy=Math.sin(b)*rad*r,z=calm?0:r*.54*alt;
      const mask=m===15?axes[i%4]:m;
      const size=r*scale*(.9+.19*Math.cos(a*3))*ease((t-u*.092)/.28);
      layers.push({depth:dy+z*.8,paint:()=>{
        if(shape){
          const h=size*(m===4?1.8:.96)*Math.min(1,swell*3);
          crystal(mask,x+dx,y+dy,z,size*.34,h,b,dx*.22);
        }else mist(mask,x+dx,y+dy,size*1.88,t+u,z);
      }});
    }
    layers.push({depth:0,paint:()=>{
      ctx.save();ctx.globalAlpha*=(m&(m-1)) ? .47 : .92;
      mist(m,x,y,R*1.86,t);ctx.restore();
      bloom(m,x,y,r*(.32+1.90*swell),t*.8,.94);
    }});
    layers.sort((a,b)=>a.depth-b.depth);
    for(const layer of layers)layer.paint();
    ctx.restore();
  }
  function beam(m,path,w,t,age,angle,n){
    const end=Math.min(1,.085+t*5);
    const tex=flows[m],cell=matchReducedMotion.matches?8:tick(age)%30;
    const steps=n===32?32:1;
    const startX=cell%5*384,startY=Math.floor(cell/5)*80;
    for(let i=0;i<steps;i++){
      const k=i/steps,v=Math.min(end,(i+1)/steps);
      if(k>=v)break;
      const [x,y]=path(k),[ex,ey]=path(v),length=Math.hypot(ex-x,ey-y);
      ctx.save();ctx.translate(x,y);ctx.rotate(Math.atan2(ey-y,ex-x));

      const seam=steps===1?0:Math.min(w*.12,3);
      if(tex.naturalWidth)ctx.drawImage(tex,startX+384*k,startY,384*(v-k),80,-seam,-w,length+2*seam,2*w);
      ctx.restore();
    }
    const [x,y]=path(end);light(m,x,y,w*1.6,.85);
    mist(m,x,y,w*2.8,age);
  }
  // A transient material detail sits within each volumetric front. Its size,
  // position and orientation are driven by the projected gameplay geometry.
  function detail(m,x,y,r,phase,rotation=0,opacity=1,frost=false){
    if(r<1||!materialArt.naturalWidth)return;
    // The historic atlas has lightning and frost at 8 and 11. A spout
    // takes its lip from water and the storm takes its fork from lightning.
    const tile=frost?11:m===10?1:m===11?8:spellMaterials[m].tile,cell=materialArt.naturalWidth/4;
    ctx.save();ctx.translate(x,y);ctx.rotate(rotation);
    ctx.globalAlpha*=clamp(opacity,0,1);
    if(m===12)ctx.scale(1.3,.58);
    if(m===10)ctx.scale(.93,.56);
    if(m===3)ctx.scale(1.18,.92);
    if(m===9)ctx.scale(.79,1.16);
    const size=r*(1.05+.37*Math.sin(Math.PI*clamp(phase,0,1)));
    ctx.drawImage(cleanSheet(materialArt,4,4,true),(tile%4)*cell,Math.floor(tile/4)*cell,cell,cell,-size/2,-size/2,size,size);
    ctx.restore();
  }
  function aerial(m,x,y,r,t,a,seed){
    const u=t%1;
    switch(m){
      case 1:mist(m,x,y,r*1.9,u,r*.4);break;
      case 2:stamp('tide',x,y,r*2.7,r*1.25,t,.96,a+Math.PI*.5);break;
      case 3:for(let j=0;j<3;j++)mist(3,x+Math.sin(seed+j)*r*.49,y,r*(1.3+j*.43),t+.2*j,r*(j*.39+u));break;
      case 5:
        for(let j=0;j<5;j++){
          const b=seed+1.2566*j;
          mist(1,x+r*.9*Math.cos(b),y+r*.44*Math.sin(b),r*.7,t+j*.083);
        }
        break;
      case 4:case 7:
        stamp('quake',x,y,r*2.9,r*1.9,t,m===4?.63:.98,a);
        for(let j=-1;j<=1;j++){
          basalt(x+r*.57*j,y+Math.cos(seed+j)*r*.27,r*(1-.39*Math.abs(j)),r*.39,seed+j,ink(m));
        }
        if(m!==4)mist(1,x,y,r*1.8,t,r*(m===7?1.07:.39));break;
      case 6:
        for(let i=-2;i<=2;i++){
          const z=r*(.36+.29*Math.sin(u*7+i));
          basalt(x+i*.43*r,y+r*.14*Math.sin(i),z,r*(.36-.055*Math.abs(i)),i+u,ink(m));
        }break;
      case 14:
        stamp('tide',x,y,r*3,r*1.7,t,.68,a+1.57);
        for(let j=0;j<3;j++){
          const phase=seed+2.1*j+u*TAU;
          basalt(x+Math.cos(phase)*r*.84,y+Math.sin(phase)*r*.49,r*.27,r*.21,phase,ink(m));
        }break;
      case 8:stamp('gale',x,y-r*.49,r*2.3,r*2.8,t,.92,.18*Math.sin(seed));break;
      case 9:
        for(let i=0;i<5;i++){
          const k=TAU*(u*1.63-i*.12)+seed;
          mist(1,x+Math.sin(k)*r*(.9-.12*i),y+.23*r*Math.cos(k),r*(1.44-i*.12),t+i*.1,r*i*.44);
        }break;
      case 10:
        for(let i=0;i<6;i++){
          const k=seed-TAU*u+i*1.12;
          const h=(i+.65)*.32,spread=.16+.26*h*h;
          mist(2,x+r*spread*Math.sin(k),y+r*.32*spread*Math.cos(k),r*(.66+h*.41),t+i*.13,r*h);
        }
        stamp('tide',x,y-r*1.46,r*2.54,r*.78,t,.83,.05*Math.sin(t*9));break;
      case 11:
        for(let i=-1;i<=1;i++)mist(3,x+r*i*.66,y,r*1.69,t+i*.19,r*(1.23-.28*Math.abs(i)));
        break;
      case 12:
        stamp('sand',x,y-r*.22,r*3.62,r*1.63,t,.86,.08*Math.sin(seed));
        break;
      case 13:stamp('fire',x+r*.22,y-r*.68,r*1.75,r*2.67,t,.99,.3);break;
      case 15:
        for(let j=0;j<4;j++){
          const b=seed+u*TAU+j*Math.PI*.5;
          crystal(axes[j],x+Math.cos(b)*r*.81,y+Math.sin(b)*r*.47,r*.27,r*.18,r*.78,b,-r*.56*Math.cos(b));
        }break;
    }
  }
  // Sample a continuous path in world units. The luminous core is narrow,
  // with a moving shell of embers, spray, dust or orbiting stone at the sides.
  function filament(m,path,w,end,age,seed,curved,strands){
    const steps=curved?32:14;
    for(let j=0;j<strands;j++){
      const left=[],right=[];
      for(let i=0;i<=steps;i++){
        const k=end*i/steps,[x,y]=path(k),[u,v]=path(k+.001);
        const d=Math.hypot(u-x,v-y)||1,nx=(y-v)/d,ny=(u-x)/d;
        const a=k*9+age*11+seed+j*TAU/strands;
        const radius=w*(.31+.51*k);
        const s=radius*Math.sin(a),z=radius*.38*(1+Math.cos(a));
        const r=w*(.025+.086*Math.sin(k*Math.PI))*(.88+.38*Math.sin(3*a));
        left.push([x+nx*(s+r),y+ny*(s+r)-z]);
        right.push([x+nx*(s-r),y+ny*(s-r)-z]);
      }
      const g=ctx.createLinearGradient(...path(0),...path(end));
      g.addColorStop(0,ink(m)+'00');g.addColorStop(.42,ink(m)+'7a');g.addColorStop(1,'#fff8dfec');
      polygon([...left,...right.reverse()],g);
    }
  }
  function front(m,g,dir,w,age,t,seed,kind,echo){
    const calm=matchReducedMotion.matches;
    const o=g.origin,d=g.reach,curved=kind==='straight';
    const end=calm?1:.025+.975*ease(t/(curved?.39:.255));
    const gather=calm?1:ease(age/.19);
    const dissipate=1-ease((t-.54)/.46);
    const c=Math.cos(dir),s=Math.sin(dir);
    const path=k=>{
      const v=curved?65*Math.sin(k*TAU):0;
      return [o.x+c*k*d-s*v,o.y+s*k*d+c*v];
    };
    const [x,y]=path(end),[u,v]=path(end-.005),angle=Math.atan2(y-v,x-u);
    const surge=(.88+.12*Math.sin(t*Math.PI*4))*(.4+.6*dissipate);
    const size=w*(.18+.82*gather)*(kind==='triple'?2.27:kind==='single'?1.72:1.19)*surge;
    const profile=kind==='pair'?1:kind==='straight'?.84:.71;
    // The full path hits immediately. Let a bright narrow core connect the
    // caster and every contact on frame one, with the heavy crest following.
    if(end<1){
      ctx.save();ctx.globalAlpha*=1-ease(end);
      beam(m,path,w*profile*.24,1,age,dir,curved?32:1);
      ctx.restore();
    }
    const width=w*(.19+.81*gather)*(.48+.52*dissipate);
    beam(m,path,width*profile,(end-.085)/5,age,dir,curved?32:1);
    filament(m,path,width,end,age,seed,curved,echo||calm?1:kind==='pair'?4:2);
    // The broad wall rolls along the leading edge. The serpent leaves
    // alternating coils, with one leading crest instead of parallel bands.
    if(kind==='pair'){
      for(let i=-2;i<=2;i++){
        const z=(.74+.23*Math.cos(age*13+i))*width;
        const dx=x-s*i*w*.4-c*Math.abs(i)*.18*w,dy=y+c*i*w*.4-s*Math.abs(i)*.18*w;
        mist(m,dx,dy,z*2.05,age+i*.123,z*.31);
        if(m&4)basalt(dx,dy,z*.51,z*.26,seed+i,ink(m));
      }
    }
    if(curved)for(let i=0;i<6;i++){
      const k=end-.063*(i+1);
      if(k>0){
        const [x,y]=path(k);mist(m,x,y,w*(2.08-.19*i),age+.07*i,w*.22);
      }
    }
    if(!echo&&!calm&&!lightBuffer){
      const count=kind==='single'?8:kind==='triple'?6:14;
      for(let j=0;j<count;j++){
        const k=(.37*j+age*.9)%1,b=j*2.4+seed;
        const [X,Y]=path(end*k);
        const off=w*Math.sin(b)*(.74+.13*Math.cos(2*b));
        const px=X-s*off,py=Y+c*off-w*.82*Math.sin(k*Math.PI);
        if((m&4) && j%3===0)basalt(px,py,w*.26,w*.09,b,ink(m));
        else ellipse(px,py,1.5,2,ink(m));
      }
    }
    if(!echo&&!calm){
      const shift=age;
      crown(m,x,y,size*2.35,shift,.78);
      if(m===1){
        const hot=ctx.createRadialGradient(x,y,0,x,y,size*.7);
        hot.addColorStop(0,'#ffffed');hot.addColorStop(.26,'#ffe65c');hot.addColorStop(.58,'#ff551d88');hot.addColorStop(1,'#f3310000');
        ellipse(x,y,size*.7,size*.7,hot);
        afterglow(m,x,y,size*1.2,age,seed,true);
      }
    }
    light(m,x,y,size*2.22,.78);
    aerial(m,x,y,size,age,angle,seed);
    detail(m,x,y,size*2.03,t,angle+Math.PI*.5,.88);
    if(m&(m-1))bloom(m,x,y,size*2.56,t*.8,.85);
    if(kind==='single'||kind==='triple'){
      const el=axes.indexOf(m);
      if(el>=0)drawMagicStamp(el,1,x,y,size*2.58,angle+2.58);
      else mist(m,x,y,size*1.75,age,size*.54);
    }
  }
  // Four overlapping fronts share the cast's random seed. Contacts are
  // drawn separately on the real victims, including both flanks.
  function royalFronts(f,m,age){
    const quiet=matchReducedMotion.matches,seed=f.turn||0;
    const w=RIGHT-LEFT,h=MAP_FX_EDGE-24;
    if(f.echo || quiet){
      light(m,f.ox,f.oy-18,105,.55);
      if(quiet&&!f.echo)stamp(m===1?'fire':m===4?'quake':'gale',LEFT+w*.5,24+h*.5,w,h,.32,.52);
      return;
    }
    for(let wave=0;wave<4;wave++){
      const a=age-.14*wave;
      if(a<0 || a>=.52)continue;
      const t=a/.52,energy=Math.sin(Math.PI*t);
      ctx.save();ctx.globalAlpha*=Math.min(1,(1-t)*2.4);
      for(let j=0;j<3;j++){
        const phase=seed+wave*2.4+j*8.9;
        const x=LEFT+w*((j+.5+.24*Math.sin(phase))/3);
        const y=24+h*(.17+.207*((wave+j*3)%4)+.058*Math.cos(phase));
        crown(m,x,y,192,Math.max(0,a-.1),.79,j%2?1:-1);
        if(m===1){
          const fall=ease(t/.36),z=1-fall;
          stamp('fire',x+67*z,y-145*z,163,215,a+.08*j,.75,.41);
          mist(1,x+67*z,y-145*z,75,a);
          if(t>.32)eruption(1,x,y,81,(t-.32)/.68,phase,4);
        }else if(m===4){
          stamp('quake',x,y,415*ease(t*2.3),167*ease(t*3),a,.98,.18*Math.sin(phase));
          for(let k=-2;k<=2;k++){
            const rise=Math.max(0,energy-.126*Math.abs(k));
            if(rise)basalt(x+k*44,y+11*Math.sin(k+phase),rise*(57+14*Math.cos(phase+k)),rise*17,phase+k,ink(m));
          }
        }else{
          const cx=x+(t-.5)*231,cy=y+48*Math.cos(t*3+phase);
          stamp('gale',cx,cy,239,273,a+.11*j,.85,-.78);
          for(let k=-1;k<=1;k++){
            const r=82+k*16;
            ctx.save();ctx.translate(cx,cy);ctx.rotate(-.67);ctx.scale(1,.56);
            const blade=ctx.createLinearGradient(-r,0,r,0);
            blade.addColorStop(0,'#bdffea00');blade.addColorStop(.67,'#d5ffeca3');blade.addColorStop(1,'#ffffff');
            ctx.fillStyle=blade;ctx.beginPath();ctx.moveTo(-r,0);
            ctx.quadraticCurveTo(0,-r,r,0);ctx.quadraticCurveTo(0,-r+19*energy,-r,0);ctx.fill();ctx.restore();
          }
        }
      }
      ctx.restore();
    }
  }
  function spell(f,elapsed){
    const g=f.geometry,m=f.mask||1<<f.element;
    const duration=handLifetimes[f.type]||.7;
    if(elapsed<0||elapsed>=duration)return;
    const age=tick(elapsed)/30,t=age/duration,calm=matchReducedMotion.matches;
    const busy=game.siege.spellShows.length>=4;
    const count=busy?Math.min(4,f.scatter?.length||6):f.scatter?.length||6,seed=f.turn||0;
    ctx.save();ctx.globalAlpha*=(f.echo?.53:.95)*Math.min(1,(1-t)*2.3);
    if(g?.spell.shape==='global')royalFronts(f,m,age);
    else if(!g||g.spell.shape==='area'){
      const r=g?.size||f.blastRadius||38, royal=f.type==='royal';
      const radius=r*(calm?1:ease(t/.48));
      eruption(m,f.x,f.y,r,t,seed,count,royal);
      if(g){
        crown(m,f.x,f.y,.29*r+radius*2.04,age,.92);
        afterglow(m,f.x,f.y,r,age,seed,busy||f.echo);
      }
      if(g){
        const n=royal?9:5;
        for(let i=0;i<n;i++){
          const a=i*TAU/n+seed+(royal?t*1.06:0),k=f.scatter?.[i%count]?.[1]??.5;
          const x=f.x+Math.cos(a)*radius*.71,y=f.y+Math.sin(a)*radius*.71;
          if(royal)crystal(m,x,y,r*.25*(1-t),radius*.066,radius*(.38+k*.34),a,radius*.15*Math.cos(a));
          mist(m,x,y,radius*(.38+k*.65),age+.17*i);
        }
        detail(m,f.x,f.y,radius*1.44,t,t*.23,(m&(m-1))?.76:.93);
        aerial(m,f.x,f.y,radius*(royal?.51:.39),age,0,seed);
      }
    }else{
      const {origin:o,angle:a,reach:d,size:w}=g;
      if(g.spell===spells.house){
        // Instant fan with a broken crest and receding pressure ripples.
        ctx.save();ctx.beginPath();ctx.moveTo(o.x,o.y);ctx.arc(o.x,o.y,d,a-w,a+w);ctx.closePath();ctx.clip();
        const glow=ctx.createRadialGradient(o.x,o.y,0,o.x,o.y,d);
        glow.addColorStop(0,'#fff8da99');glow.addColorStop(.72,ink(m)+'4e');glow.addColorStop(1,ink(m)+'09');
        ctx.fillStyle=glow;ctx.fill();
        ctx.globalAlpha*=.61;
        for(let i=0;i<=count+3;i++){
          const k=f.scatter[i%count][1],b=a+w*(2*i/(count+3)-1);
          const R=d*(.58+.46*k),r=d*w*(.18+.31*k)*(.28+.72*ease((age-.04*k)/.24));
          const x=o.x+R*Math.cos(b),y=o.y+R*Math.sin(b);
          mist(m,x,y,r*1.65,age+i*.147);
          bloom(m,x,y,d*w*.75,age-k*.063,.82);
          detail(m,x,y,r*1.32,t,b+Math.PI*.5,.88);
          if(i%2===1)aerial(m,x,y,r*.48,age,b,seed+i);
        }
        for(let j=0;j<(busy?1:2);j++)for(let i=0;i<11;i++){
          const angle=a+w*(i/5-1),r=d*(.21+.51*((t*1.6+j*.53)%1));
          mist(m,o.x+r*Math.cos(angle),o.y+r*Math.sin(angle),r*.31*Math.sin(Math.PI*((t*1.6+j*.53)%1)),age+i*.03);
        }
        detail(m,o.x+Math.cos(a)*d*.39,o.y+Math.sin(a)*d*.39,d*.52*ease(t*4),t,a+1.57);
        ctx.restore();
        fanLip(m,o,a,w,d,age,seed,busy||f.echo);
      }else if(g.spell===spells.four){
        if(g.sweepTimes?g.sweepTimes[0]==null:elapsed<.14)mist(m,o.x,o.y-300*Math.min(1,elapsed/.14),53,age);
        pathBands(g).forEach((b,i)=>{
          const onset=g.sweepTimes?g.sweepTimes[i]:.14*(i+1);
          if(onset==null)return;
          const u=(elapsed-onset)/.31;
          if(u<0||u>=1)return;
          ctx.save();ctx.globalAlpha*=Math.min(1,(1-u)*2);
          if(!busy && !f.echo)for(let k=-1;k<=1;k++)
            crown(m,o.x+k*b.width*.66,o.y-b.x-24,Math.min(148,b.width*.86),u*.45,.78);
          const y=o.y-b.x-24,end=calm?1:1-(1-u)**5;
          if(u<.4){
            ctx.save();ctx.globalAlpha*=.65*(1-u/.4);
            beam(m,k=>[o.x+b.width*(k*2-1),y],16,1,age,0,1);
            ctx.restore();
          }
          for(const sign of [-1,1]){
            const x=o.x+sign*b.width*end;
            beam(m,k=>[o.x+sign*b.width*k,y],24,(end-.085)/5,age,0,1);
            light(m,x,y,55,.78);aerial(m,x,y,26,age,0,seed);
            detail(m,x,y,76,t,sign*1.57);
          }
          for(let j=0;j<8;j++){
            const k=j*.125+.055;
            if(Math.abs(2*k-1)>end)continue;
            const x=o.x+b.width*(k*2-1);
            mist(m,x,y,58*ease(u*5),u+j*.08,8*Math.sin(u*Math.PI));
          }
          detail(m,o.x,y,90*ease(u*4),u,0,.88);
          ctx.restore();
        });
      }else for(const b of (g.spell===spells.straight?[{angle:0}]:pathBands(g))){
        front(m,g,a+b.angle,w,age,t,seed,f.type,f.echo);
      }
    }
    ctx.restore();
  }
  // Each atlas is a 30-frame cycle sampled in game time. Alpha falls away
  // from the silhouette so troops and orange tells remain legible.
  function stamp(kind,x,y,w,h,age,alpha=1,turn=0){
    const im=tempests[kind];
    if(!im.naturalWidth||alpha<=0)return;
    const id=matchReducedMotion.matches?7:((tick(age)%30)+30)%30;
    const sx=im.naturalWidth/5,sy=im.naturalHeight/6;
    ctx.save();ctx.translate(x,y);if(turn)ctx.rotate(turn);
    ctx.globalAlpha*=Math.min(alpha,1);
    ctx.drawImage(im,id%5*sx,Math.floor(id/5)*sy,sx,sy,-w*.5,-h*.5,w,h);ctx.restore();
  }
  // Curved rock facets in the scene's oblique projection.
  function basalt(x,y,z,r,a,glow){
    const top=y-.8*z;
    ellipse(x,y,r*1.2,r*.48,'#120c13a1');
    const side=[];
    for(let i=0;i<7;i++){
      const u=a+i*TAU/7,v=r*(.9+.12*Math.cos(i*21+a));
      side.push([x+v*Math.cos(u),top+v*.51*Math.sin(u)-v*.17*Math.cos(u)]);
    }
    for(let i=0;i<7;i++){
      const b=side[i],e=side[(i+1)%7];
      if(e[0]>=b[0])continue;
      polygon([b,e,[e[0]-r*.13,y+e[1]-top],[b[0]-r*.13,y+b[1]-top]],i%2?'#241b1a':'#442921');
    }
    const g=ctx.createLinearGradient(x-r,top-r*.4,x+r,top+r*.4);
    g.addColorStop(0,glow);g.addColorStop(.35,'#826347');g.addColorStop(1,'#352a29');
    polygon(side,g);polygon([side[1],side[2],side[3],side[5]],'#211d2c4d');
  }
  function weather(f,time){
    const age=tick(time-f.start)/30,w=RIGHT-LEFT,h=MAP_FX_EDGE-24;
    const calm=matchReducedMotion.matches;
    const m={frost:2,sand:12,fire:1,gale:8,quake:4}[f.kind];
    const a=calm?.31:age,seed=f.turn||0;
    const pulse=.5+.5*Math.cos(TAU*a),enter=Math.exp(-5*a);
    const fade=clamp((f.end-time)*4,0,1);
    const fraction=n=>n-Math.floor(n);
    const rnd=(i,n=0)=>fraction(Math.sin(21.73*i+33.31*seed+74.71*n)*25732.214);
    const grow=calm?1:ease(a/(f.kind==='quake'?.23:.43));
    const count=calm?9:lightBuffer?16:game.siege.spellShows.length>=3||game.siege.fields.length>2?22:42;
    const cx=LEFT+w*.5,cy=24+h*.5;
    // Let weather spill past the side edges without cutting hard vertical seams.
    ctx.save();
    ctx.globalAlpha*=fade*(calm?.48:Math.max(.5,1-.15*((game?.siege.fields.length||1)-1)));
    light(m,cx,cy,w*.61,.19*grow+.28*enter);
    ctx.globalAlpha*=.16+.84*grow;
    switch(f.kind){
      case 'frost':{
        const spin=a*1.22,front=calm?1:ease(a/.83);
        const x=cx+.07*w*Math.cos(spin),y=cy+28*Math.sin(a);
        // A continuous eye. Slower outer snow settles as the core dissipates.
        const width=.23+.77*front;
        ctx.save();ctx.translate(x,y);ctx.scale(width,.42+.58*front);
        ctx.translate(-x,-y);
        stamp('frost',x,y,w*1.09,h*1.42,a,.52);
        if(!calm)for(let j=0;j<3;j++){
          const drift=spin*.86+j*TAU/3;
          const r=h*(.19+.08*pulse);
          mist(2,x+Math.cos(drift)*w*.29,y+Math.sin(drift)*h*.28,r*1.68,a+.26*j,24*pulse);
        }
        detail(11,x,y,h*.76,a%1,-a*.67,.62,true);
        for(let i=0;i<count;i++){
          const angle=rnd(i)*TAU+a*1.9,rad=rnd(i,1)*.5;
          const u=x+w*rad*Math.cos(angle),v=y+h*rad*Math.sin(angle);
          const k=fraction(a*1.26+rnd(i,2)),height=(1-k)*128;
          ctx.save();ctx.globalAlpha*=.69*Math.sin(Math.PI*k);
          if(i%3===0)crystal(2,u,v,height,4.8,18+10*pulse,angle,-9);
          else ellipse(u-height*.39,v-height,1.4,2.3,'#e4ffff');
          ctx.restore();
        }
        ctx.restore();
        for(let i=0;i<7;i++){
          const x=LEFT+w*rnd(i,8),y=24+h*rnd(i,9);
          mist(2,x,y,52+104*pulse,a+i*.19);
        }
        break;
      }
      case 'fire':{
        const level=a/6;
        for(let i=0;i<(calm?4:10);i++){
          const t=fraction(a+rnd(i,9)),cycle=Math.floor(a+rnd(i,9));
          const x=LEFT+w*(i+.18+.64*rnd(i,cycle))/10,y=24+h*(.16+.8*rnd(i+3,cycle+7));
          const r=(43+42*level)*(.7+.65*rnd(i,2)),fall=1-Math.min(1,t/.74);
          const u=x+fall*111,v=y-fall*246;
          light(1,x,y,r*1.7,.15+.52*(1-fall));
          if(t<.74)stamp('fire',u+r*.3,v-r*.72,r*1.7,r*2.52,t,.99,.43);
          else{
            const k=(t-.74)/.26;
            stamp('quake',x,y,r*2.3,r*1.38,k,1-k);
            bloom(1,x,y,r*2.16,k*.8,.95);
            mist(1,x,y,r*(1.46+1.14*k),k);
          }
        }
        for(let i=0;i<count;i++){
          const v=fraction(a*.63+rnd(i));
          ellipse(LEFT+w*rnd(i,3)+10*Math.sin(a*4+i),WALL_TOP-h*v,1.1,2.7,'#ffbd69');
        }
        break;
      }
      case 'sand':{
        for(let i=0;i<5;i++){
          const k=fraction(a*.21+i*.2+seed);
          const x=LEFT+(1.3*k-.15)*w,y=cy+h*.24*Math.sin(4*i+seed);
          detail(12,x-110,y+23,h*.79,a%1,.47,.58);
          const r=h*(.65+rnd(i)*.53)*(.23+.77*ease(grow*.77+.23*rnd(i)));
          stamp('sand',x,y,r*.91,r,a+i*.27,.83,.22);
          mist(12,x-54,y+r*.27,r*.6,a+i*.42);
        }
        for(let i=0;i<count;i++){
          const x=LEFT+w*fraction(a*.93+rnd(i)),y=24+h*rnd(i,1)+Math.sin(5*a+i)*12;
          ellipse(x,y,2+13*rnd(i,3),.85,'#f5cb7d99');
        }
        break;
      }
      case 'gale':{
        const tracks=calm?null:galeTracks(f),frame=clamp(tick(a),0,120);
        for(let i=0;i<4;i++){
          const loc=calm?{x:(i+.5)/4,y:.5+.16*(i%2?1:-1),tilt:0}:tracks[frame][i];
          const x=LEFT+w*loc.x,y=24+h*loc.y;
          const size=1+.07*Math.sin(4.5*a+i*3);
          // Reuse only the looping swirl texture. Each column has one birth and one fade.
          const width=w*(.245+.055*rnd(i,2))*size;
          const height=h*(.56+.12*rnd(i,3))*size;
          const swirl=a+.19*i;
          ctx.save();ctx.globalCompositeOperation='screen';
          for(let j=4;j>=1 && !calm;j--){
            const tail=tracks[Math.max(0,frame-2*j)][i];
            const r=width*(.24-.031*j);
            const haze=ctx.createRadialGradient(0,0,0,0,0,r);
            haze.addColorStop(0,'#85ffd924');haze.addColorStop(1,'#69e7ff00');
            ctx.save();ctx.translate(LEFT+w*tail.x,24+h*tail.y+height*.19);
            ctx.scale(1,.55);ctx.fillStyle=haze;ctx.fillRect(-r,-r,2*r,2*r);ctx.restore();
          }
          ctx.restore();
          stamp('gale',x,y,width,height,swirl,.88,loc.tilt);
          for(let j=0;j<count/4;j++){
            const k=i*16+j,z=fraction(rnd(k,4)+a*.85),angle=swirl*8+z*4+rnd(k,5)*TAU;
            const r=width*(.115+.29*z*z);
            ctx.save();ctx.translate(x,y);ctx.rotate(loc.tilt);
            ctx.globalAlpha*=Math.sin(Math.PI*z)*.76;
            ctx.strokeStyle=j%2?'#9ffff1':'#efffff';ctx.lineWidth=1.35;
            ctx.beginPath();ctx.ellipse(0,(.41-z*.8)*height,r,r*.3,0,angle,angle+.3+z*.52);
            ctx.stroke();ctx.restore();
          }
        }
        for(const p of f.shards||[]){
          const k=(time-p.start)/.27;
          if(k>=0&&k<1)for(let i=-1;i<=1;i++)ellipse(p.x+i*k*23,p.y-k*(31+18*i),2*(1-k),5*(1-k),'#b7fff3');
        }
        break;
      }
      case 'quake':{
        for(let i=0;i<8;i++){
          const x=LEFT+((i%4)+.5)*w*.25+54*(rnd(i,5)-.5),y=24+(i<4?.25:.75)*h+62*(rnd(i,7)-.5);
          const wave=calm?1:ease((a-.026*(i%4))/.34);
          if(!wave)continue;
          stamp('quake',x,y,w*(.42+.16*rnd(i,2))*wave,h*.88*wave,a,.63,1.7*Math.sin(i*7.9));
          if(i%3!==0)detail(4,x,y,(102+113*rnd(i,6))*wave,a,(rnd(i,3)-.5)*1.9,.72);
        }
        for(let i=0;i<count;i++){
          const x=LEFT+w*rnd(i),y=24+h*rnd(i,2);
          const u=clamp((a-.18*rnd(i,6))*1.5,0,1);
          if(!u)continue;
          const r=8+rnd(i,4)*26;
          basalt(x,y,r*.88*Math.sin(u*Math.PI),r*ease(u*3),i,'#ffdb88');
          if(i%4===0)mist(4,x,y,r*3.6,u);
        }
        break;
      }
    }
    ctx.restore();
  }
  return {bloom,spell,weather,mist,light,crystal,eruption,aerial};
  }

  // Draw atmospheric layers only at their native motion cadence. The
  // foreground, collisions and telegraphs stay at full canvas resolution.
  const scene=document.getElementById('world').getContext('2d');
  const layer=document.createElement('canvas'),air=layer.getContext('2d');
  const sky=painter(air);
  let previous=null,frame=-1,calm=false,overlap=0;
  function weather(f,time){
    const w=RIGHT-LEFT+210,h=MAP_FX_EDGE,at=LEFT-105;
    const rate=Math.min(game.siege.spellShows.length>=3?.44:.84,canvas.width/viewSpan);
    const width=Math.round(w*rate),height=Math.round(h*rate);
    const index=tick(time-f.start);
    if(width!==layer.width||height!==layer.height){
      layer.width=width;layer.height=height;previous=null;
    }
    if(previous!==f||frame!==index||calm!==matchReducedMotion.matches||overlap!==game.siege.fields.length){
      previous=f;frame=index;calm=matchReducedMotion.matches;overlap=game.siege.fields.length;
      air.setTransform(width/w,0,0,height/h,-at*width/w,0);
      air.clearRect(at,0,w,h);
      sky.weather(f,time);
      // A feathered edge replaces the rectangular clip at the battlements.
      air.save();air.globalCompositeOperation='destination-in';
      const edge=air.createLinearGradient(0,0,0,h);
      edge.addColorStop(0,'#0000');edge.addColorStop(.09,'#000');
      edge.addColorStop(.83,'#000');edge.addColorStop(1,'#0000');
      air.fillStyle=edge;air.fillRect(at,0,w,h);
      const sides=air.createLinearGradient(at,0,at+w,0);
      sides.addColorStop(0,'#0000');sides.addColorStop(.11,'#000');
      sides.addColorStop(.89,'#000');sides.addColorStop(1,'#0000');
      air.fillStyle=sides;air.fillRect(at,0,w,h);air.restore();
    }
    scene.drawImage(layer,at,0,w,h);
  }
  return {...painter(scene),weather,blooms,images,flows,tick,tempests,galeTracks};
})();
