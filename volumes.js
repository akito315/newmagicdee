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
  function light(m,x,y,r,gain){
    const color=ink(m),g=ctx.createRadialGradient(x,y,0,x,y,r);
    g.addColorStop(0,color+'b7');g.addColorStop(.38,color+'60');g.addColorStop(1,color+'00');
    ctx.save();ctx.globalAlpha*=gain;ctx.globalCompositeOperation='lighter';
    ellipse(x,y,r,r*.85,g);ctx.restore();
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
      ctx.strokeStyle=ink(m)+'aa';ctx.lineWidth=1.2;ctx.beginPath();ctx.arc(x,y,R,0,TAU);ctx.stroke();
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
    const color=ink(m);
    const end=Math.min(1,.085+t*5);
    const tex=flows[m],cell=matchReducedMotion.matches?8:tick(age)%30;
    const steps=n===32?32:1;
    const startX=cell%5*384,startY=Math.floor(cell/5)*80;
    for(let i=0;i<steps;i++){
      const k=i/steps,v=Math.min(end,(i+1)/steps);
      if(k>=v)break;
      const [x,y]=path(k),[ex,ey]=path(v),length=Math.hypot(ex-x,ey-y);
      ctx.save();ctx.translate(x,y);ctx.rotate(Math.atan2(ey-y,ex-x));
      ctx.fillStyle=color+'22';ctx.fillRect(0,-w,length,2*w);
      const seam=steps===1?0:Math.min(w*.12,3);
      if(tex.naturalWidth)ctx.drawImage(tex,startX+384*k,startY,384*(v-k),80,-seam,-w,length+2*seam,2*w);
      ctx.restore();
    }
    if(m&4)for(let j=0;j<n*end;j+=3){
      const [x,y]=path(j/n);crystal(m,x,y,0,w*.24,w*(.84+.35*Math.sin(j+age*6)),j+age,w*.28);
    }
    const [x,y]=path(end);light(m,x,y,w*1.6,.85);
    mist(m,x,y,w*2.8,age);
  }
  function spell(f,elapsed){
    const g=f.geometry,m=f.mask||1<<f.element;
    const duration=handLifetimes[f.type]||.7;
    if(elapsed<0||elapsed>=duration)return;
    const age=tick(elapsed)/30,t=age/duration;
    const calm=matchReducedMotion.matches;
    const count=f.scatter?.length||6;
    ctx.save();ctx.globalAlpha*=(f.echo?.56:.95)*Math.min(1,(1-t)*3);
    if(!g||g.spell.shape==='area'){
      eruption(m,f.x,f.y,g?.size||f.blastRadius||38,t,f.turn,count,f.type==='royal');
    }else{
      const {origin:o,angle:a,reach:d,size:w}=g;
      if(g.spell===spells.house){
        ctx.save();ctx.beginPath();ctx.moveTo(o.x,o.y);ctx.arc(o.x,o.y,d,a-w,a+w);ctx.closePath();ctx.clip();
        light(m,o.x+Math.cos(a)*d*.54,o.y+Math.sin(a)*d*.54,d*.68,.87);
        ctx.globalAlpha*=.69;
        const rays=6+count;
        for(let i=0;i<=rays;i++){
          const rand=f.scatter[i%count];
          const dir=a+w*(2*i/rays-1)+.04*Math.sin(rand[0]+i);
          const length=d*(.69+.45*rand[1]);
          beam(m,k=>[o.x+k*length*Math.cos(dir),o.y+k*length*Math.sin(dir)],d*w*.14,1,age+rand[1],dir,10);
        }
        eruption(m,o.x+Math.cos(a)*d*.46,o.y+Math.sin(a)*d*.46,d*.38,.4+t*.55,f.turn,count);
        ctx.restore();
      }else if(g.spell===spells.four){
        if(elapsed<.14)mist(m,o.x,o.y-300*elapsed/.14,41,age);
        pathBands(g).forEach((b,i)=>{
          const u=(elapsed-.14*(i+1))/.31;
          if(u<0||u>=1)return;
          ctx.save();ctx.globalAlpha*=Math.min(1,(1-u)*2);
          for(const sign of [-1,1])beam(m,k=>[o.x+sign*b.width*k,o.y-b.x-24],24,calm?1:u,age,0,16);
          ctx.restore();
        });
      }else if(g.spell===spells.straight){
        const bands=pathBands(g);
        beam(m,k=>{
          const j=Math.min(bands.length-1,Math.floor(k*bands.length)),b=bands[j];
          const x=k*d,y=b.y+(x-b.x)*Math.tan(b.angle);
          return [o.x+x*Math.cos(a)-y*Math.sin(a),o.y+x*Math.sin(a)+y*Math.cos(a)];
        },w,calm?1:t,age,a,32);
      }else for(const b of pathBands(g)){
        const dir=a+b.angle;
        beam(m,k=>[o.x+k*d*Math.cos(dir),o.y+k*d*Math.sin(dir)],w,calm?1:t,age,dir,24);
      }
    }
    ctx.restore();
  }
  function weather(f,time){
    const age=tick(time-f.start)/30,w=RIGHT-LEFT,h=WALL_TOP-24;
    const calm=matchReducedMotion.matches;
    const m={frost:2,sand:12,fire:1,tide:2,gale:8,quake:4}[f.kind];
    const count=calm?9:28;
    ctx.save();ctx.beginPath();ctx.rect(LEFT,24,w,h);ctx.clip();
    ctx.globalAlpha*=Math.max(0,Math.min(.84,(f.end-time)*3));
    for(let i=0;i<count;i++){
      const k=(i*.613+f.turn)%1,t=calm?.5:(age+k)%1;
      let x=LEFT+w*((i*.38197+f.turn)%1),y=24+h*((i*.731+f.turn)%1);
      switch(f.kind){
        case 'tide': x=LEFT+i*w/count;y=24+h*(1-age)+24*Math.sin(i*.9);mist(m,x,y,224,age);break;
        case 'gale':mist(m,x,WALL_TOP-t*h,144,age+k,26*t);break;
        case 'sand':mist(m,LEFT+t*w,y,194,age+k,18);break;
        case 'fire':mist(t<.72?13:m,x+65*Math.max(0,.72-t),y,t<.72?48:108,t,Math.max(0,.72-t)*320);break;
        case 'frost':mist(11,x,y,136,t);crystal(2,x,y,140*(1-t),5,27,k,-12);break;
        case 'quake':mist(4,x,y,153,t);crystal(4,x,y,0,20,69*Math.sin(t*Math.PI),k,24*k);break;
      }
    }
    ctx.restore();
  }
  return {spell,weather,mist,light,crystal,eruption,images,flows,tick};
})();
