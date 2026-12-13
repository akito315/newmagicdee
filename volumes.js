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
    const swell=1-(1-t)**4,opacity=Math.min(1,(1-t)*2.3);
    const rotation=calm?0:t*TAU;
    const R=r*(calm?.87:swell);
    ctx.save();ctx.globalAlpha*=opacity;
    light(m,x,y,r*1.24,.72);
    if(r>32){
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
      const size=r*scale*(.9+.19*Math.cos(a*3));
      layers.push({depth:dy+z*.8,paint:()=>{
        if(shape){
          const h=size*(m===4?1.8:.96)*Math.min(1,swell*3);
          crystal(mask,x+dx,y+dy,z,size*.34,h,b,dx*.22);
        }else mist(mask,x+dx,y+dy,size*1.88,t+u,z);
      }});
    }
    layers.push({depth:0,paint:()=>mist(m,x,y,R*2.28,t)});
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
  function detail(m,x,y,r,phase,rotation=0,opacity=1){
    if(r<1||!materialArt.naturalWidth)return;
    const tile=m===10?1:spellMaterials[m].tile,cell=materialArt.naturalWidth/4;
    ctx.save();ctx.translate(x,y);ctx.rotate(rotation);
    ctx.globalAlpha*=clamp(opacity,0,1);
    const size=r*(1.05+.37*Math.sin(Math.PI*clamp(phase,0,1)));
    ctx.drawImage(materialArt,(tile%4)*cell,Math.floor(tile/4)*cell,cell,cell,-size/2,-size/2,size,size);
    ctx.restore();
  }
  function aerial(m,x,y,r,t,a,seed){
    const u=t%1;
    switch(m){
      case 1:mist(m,x,y,r*1.9,u,r*.4);break;
      case 2:stamp('tide',x,y,r*2.7,r*1.25,t,.96,a+Math.PI*.5);break;
      case 3:for(let j=0;j<3;j++)mist(3,x+Math.sin(seed+j)*r*.49,y,r*(1.3+j*.43),t+.2*j,r*(j*.39+u));break;
      case 4:case 5:case 7:
        stamp('quake',x,y,r*2.9,r*1.9,t,m===4?.63:.98,a);
        for(let j=-1;j<=1;j++){
          basalt(x+r*.57*j,y+Math.cos(seed+j)*r*.27,r*(1-.39*Math.abs(j)),r*.39,seed+j,ink(m));
        }
        if(m!==4)mist(1,x,y,r*1.8,t,r*(m===7?1.07:.39));break;
      case 6:case 14:
        stamp('tide',x,y,r*3,r*1.7,t,m===6?.35:.87,a+1.57);
        for(let j=0;j<3;j++){
          const phase=seed+2.1*j+u*TAU;
          basalt(x+Math.cos(phase)*r*.84,y+Math.sin(phase)*r*.49,r*.27,r*.21,phase,ink(m));
        }break;
      case 8:case 9:case 10:
        stamp('gale',x,y-r*.49,r*2.3,r*2.8,t,m===9?.34:.92,.18*Math.sin(seed));
        if(m===9||m===10)for(let i=0;i<4;i++){
          const k=u+i*.25;
          mist(m===9?1:2,x+r*Math.sin(k*TAU)*.63,y+.2*r*Math.cos(k*TAU),r*1.3,k,r*i*.44);
        }break;
      case 11:stamp('frost',x,y,r*3.1,r*1.7,t,.9,a);break;
      case 12:stamp('sand',x,y-r*.36,r*2.5,r*2.5,t,.97,.4*Math.cos(seed));break;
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
    const end=calm?1:Math.min(1,.07+t*(curved?2.9:4.7));
    const c=Math.cos(dir),s=Math.sin(dir);
    const path=k=>{
      const v=curved?65*Math.sin(k*TAU):0;
      return [o.x+c*k*d-s*v,o.y+s*k*d+c*v];
    };
    const [x,y]=path(end),[u,v]=path(end-.005),angle=Math.atan2(y-v,x-u);
    const surge=1+.17*Math.sin(t*Math.PI*6);
    const size=w*(kind==='triple'?2.27:kind==='single'?1.72:1.19)*surge;
    const profile=kind==='pair'?1:kind==='straight'?.84:.71;
    beam(m,path,w*profile,(end-.085)/5,age,dir,curved?32:1);
    filament(m,path,w,end,age,seed,curved,echo||calm?1:kind==='pair'?4:2);
    // The broad wall rolls along the leading edge. The serpent leaves
    // alternating coils, with one leading crest instead of parallel bands.
    if(kind==='pair'){
      for(let i=-2;i<=2;i++){
        const z=(.74+.23*Math.cos(age*13+i))*w;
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
    if(!echo&&!calm){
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
    light(m,x,y,size*2.22,.78);
    aerial(m,x,y,size,age,angle,seed);
    detail(m,x,y,size*2.03,t,angle+Math.PI*.5,.88);
    if(kind==='single'||kind==='triple'){
      const el=axes.indexOf(m);
      if(el>=0)drawMagicStamp(el,1,x,y,size*2.58,angle+2.58);
      else mist(m,x,y,size*1.75,age,size*.54);
    }
  }
  function spell(f,elapsed){
    const g=f.geometry,m=f.mask||1<<f.element;
    const duration=handLifetimes[f.type]||.7;
    if(elapsed<0||elapsed>=duration)return;
    const age=tick(elapsed)/30,t=age/duration,calm=matchReducedMotion.matches;
    const count=f.scatter?.length||6,seed=f.turn||0;
    ctx.save();ctx.globalAlpha*=(f.echo?.53:.95)*Math.min(1,(1-t)*2.3);
    if(!g||g.spell.shape==='area'){
      const r=g?.size||f.blastRadius||38, royal=f.type==='royal';
      const radius=r*(calm?1:1-(1-t)**5);
      eruption(m,f.x,f.y,r,t,seed,count,royal);
      if(g){
        const n=royal?9:5;
        for(let i=0;i<n;i++){
          const a=i*TAU/n+seed+(royal?t*1.06:0),k=f.scatter?.[i%count]?.[1]??.5;
          const x=f.x+Math.cos(a)*radius*.71,y=f.y+Math.sin(a)*radius*.71;
          if(royal)crystal(m,x,y,r*.25*(1-t),radius*.066,radius*(.38+k*.34),a,radius*.15*Math.cos(a));
          mist(m,x,y,radius*(.38+k*.65),age+.17*i);
        }
        detail(m,f.x,f.y,radius*1.44,t,t*.23,.93);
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
          const R=d*(.58+.46*k),r=d*w*(.18+.31*k);
          const x=o.x+R*Math.cos(b),y=o.y+R*Math.sin(b);
          mist(m,x,y,r*1.93,age+i*.147);
          detail(m,x,y,r*1.32,t,b+Math.PI*.5,.88);
          if(i%2===1)aerial(m,x,y,r*.48,age,b,seed+i);
        }
        for(let j=0;j<2;j++)for(let i=0;i<11;i++){
          const angle=a+w*(i/5-1),r=d*(.21+.51*((t*1.6+j*.53)%1));
          mist(m,o.x+r*Math.cos(angle),o.y+r*Math.sin(angle),r*.31,age+i*.03);
        }
        detail(m,o.x+Math.cos(a)*d*.39,o.y+Math.sin(a)*d*.39,d*.52,t,a+1.57);
        ctx.restore();
      }else if(g.spell===spells.four){
        if(elapsed<.14)mist(m,o.x,o.y-300*elapsed/.14,53,age);
        pathBands(g).forEach((b,i)=>{
          const u=(elapsed-.14*(i+1))/.31;
          if(u<0||u>=1)return;
          ctx.save();ctx.globalAlpha*=Math.min(1,(1-u)*2);
          const y=o.y-b.x-24,end=calm?1:1-(1-u)**5;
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
            mist(axes[j%4],x,y,58,u+j*.08,8*Math.sin(u*Math.PI));
          }
          detail(m,o.x,y,90,u,0,.88);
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
  const tempests={};
  for(const kind of ['fire','sand','gale','frost','quake','tide']){
    const im=tempests[kind]=new Image();
    im.decoding='async';im.fetchPriority='low';im.src='assets/tempest-'+kind+'.webp';
  }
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
    const age=tick(time-f.start)/30,w=RIGHT-LEFT,h=WALL_TOP-24;
    const calm=matchReducedMotion.matches;
    const m={frost:2,sand:12,fire:1,tide:2,gale:8,quake:4}[f.kind];
    const a=calm?.31:age,seed=f.turn||0;
    const pulse=Math.exp(-6*(a%1)),enter=Math.exp(-5*a);
    const fade=clamp((f.end-time)*4,0,1);
    const fraction=n=>n-Math.floor(n);
    const rnd=(i,n=0)=>fraction(Math.sin(21.73*i+33.31*seed+74.71*n)*25732.214);
    const count=calm?9:game?.siege.fields.length>2?22:42;
    const cx=LEFT+w*.5,cy=24+h*.5;
    ctx.save();ctx.beginPath();ctx.rect(LEFT,24,w,h);ctx.clip();
    ctx.globalAlpha*=fade*(calm?.48:Math.max(.5,1-.15*((game?.siege.fields.length||1)-1)));
    const tint=ctx.createLinearGradient(0,24,0,WALL_TOP);
    tint.addColorStop(0,ink(m)+'48');tint.addColorStop(.53,ink(m)+Math.round(16+60*enter+22*pulse).toString(16));tint.addColorStop(1,ink(m)+'33');
    ctx.fillStyle=tint;ctx.fillRect(LEFT,24,w,h);
    if(enter>.15)light(m,cx,cy,w*.48,.24*enter);
    switch(f.kind){
      case 'tide':{
        // A field-wide undertow on the first frame accompanies the instant push.
        const crest=WALL_TOP-h*(a*1.28-.045);
        stamp('tide',cx,crest,w*1.24,h*.85,a,.98);
        stamp('tide',cx+36,crest+108,w*1.33,h*.57,a+.43,.58);
        for(let i=0;i<count;i++){
          const x=LEFT+rnd(i)*w,y=24+rnd(i,1)*h;
          const trail=52+118*rnd(i,3),q=Math.sin(i*31);
          ctx.save();ctx.globalAlpha*=.55;
          stamp('tide',x+q*17, y-95*Math.min(1,a*4),trail,trail*.6,a+i*.11,.9-a,-q*.12);
          const s=fraction(a*1.5+rnd(i,4));
          ellipse(x,crest-56-s*70+q*52,1.7*(1-s),4*(1-s),'#f1ffff');ctx.restore();
        }
        break;
      }
      case 'frost':{
        const x=cx+.07*w*Math.cos(a*1.22),y=cy+28*Math.sin(a);
        stamp('frost',x,y,w*1.09,h*1.42,a,.52);
        detail(11,x,y,h*.76,a%1,-a*.67,.62);
        for(let i=0;i<count;i++){
          const angle=rnd(i)*TAU+a*1.9,rad=rnd(i,1)*.5;
          const u=x+w*rad*Math.cos(angle),v=y+h*rad*Math.sin(angle);
          const k=fraction(a*1.26+rnd(i,2)),height=(1-k)*128;
          ctx.save();ctx.globalAlpha*=.69;
          if(i%3===0)crystal(2,u,v,height,4.8,18+10*pulse,angle,-9);
          else ellipse(u-height*.39,v-height,1.4,2.3,'#e4ffff');
          ctx.restore();
        }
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
          const r=h*(.65+rnd(i)*.53);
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
        const v=a%1;
        for(let i=0;i<4;i++){
          const x=LEFT+w*((i+.5)/4+.045*Math.sin(a*4+i*2));
          const y=WALL_TOP-h*(.07+.88*v)+85*Math.sin(i*8.45+a);
          stamp('gale',x,y,w*(.24+.18*rnd(i,2)),h*(.53+.43*rnd(i,2)),a+.19*i,.85,.14*Math.sin(i*2));
        }
        for(let i=0;i<count;i++){
          const x=LEFT+w*rnd(i,3),y=24+h*fraction(rnd(i)-a*1.48),size=rnd(i,4)*75+28;
          ctx.save();ctx.translate(x,y);ctx.rotate(-Math.PI*.5+.18*Math.sin(a*6+i));
          const grad=ctx.createLinearGradient(0,0,size,0);grad.addColorStop(0,'#85faca00');grad.addColorStop(1,'#c8fff5b0');
          ctx.fillStyle=grad;ctx.beginPath();ctx.moveTo(0,0);ctx.quadraticCurveTo(size*.6,8,size,1);
          ctx.quadraticCurveTo(size*.6,4,0,0);ctx.fill();ctx.restore();
        }
        for(const p of f.shards||[]){
          const k=(age-p.start)/.27;
          if(k>=0&&k<1)for(let i=-1;i<=1;i++)ellipse(p.x+i*k*23,p.y-k*(31+18*i),2*(1-k),5*(1-k),'#b7fff3');
        }
        break;
      }
      case 'quake':{
        for(let i=0;i<8;i++){
          const x=LEFT+((i%4)+.5)*w*.25+54*(rnd(i,5)-.5),y=24+(i<4?.25:.75)*h+62*(rnd(i,7)-.5);
          stamp('quake',x,y,w*(.42+.16*rnd(i,2)),h*.88,a,.63,1.7*Math.sin(i*7.9));
          if(i%3!==0)detail(4,x,y,102+113*rnd(i,6),a,(rnd(i,3)-.5)*1.9,.72);
        }
        for(let i=0;i<count;i++){
          const x=LEFT+w*rnd(i),y=24+h*rnd(i,2);
          const u=clamp((a-.18*rnd(i,6))*1.5,0,1);
          const r=8+rnd(i,4)*26;
          basalt(x,y,r*.88*Math.sin(u*Math.PI),r,i,'#ffdb88');
          if(i%4===0)mist(4,x,y,r*3.6,u);
        }
        break;
      }
    }
    ctx.restore();
  }
  return {spell,weather,mist,light,crystal,eruption,images,flows,tick,tempests};
})();
