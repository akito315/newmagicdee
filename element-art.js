'use strict';
// Direction zero looks down the screen. Diagonals are painted separately;
// mirroring the three right views produces the three left views.
const flightArt=['front','se','side','ne','back'].map(name=>loadModel('flight-'+name));
const enemyZoom=e=>e.boss?1.2:e.captain?1.1:1;
const easeOutFall=x=>1-(1-clamp(x,0,1))**3;
const artRows=[[0,356,684,1086],[0,348,693,1086],[0,354,702,1086],
 [0,340,680,1086],null,[0,350,689,1086],null,[0,345,685,1086]];
const sprites=new WeakMap();
// Build a clean, downsampled texture once. Irregular row gutters are excluded.
function tile(sheet,index){
  if(!sheet?.naturalWidth)return;
  const image=sprites.get(sheet)||[];
  if(image[index])return image[index];
  const y=Math.floor(index/4),x=index%4;
  const limits=artRows[[...frontierSheets,...flightArt].indexOf(sheet)]||[0,362,724,1086];
  const S=document.createElement('canvas');S.width=S.height=256;
  const c=S.getContext('2d',{willReadFrequently:true});
  const sw=sheet.naturalWidth/4,sy=sheet.naturalHeight/1086;
  const diagonal=sheet===flightArt[1]||sheet===flightArt[3];
  const gap=diagonal?(sheet===flightArt[3]?52:38):4;
  c.drawImage(sheet,x*sw+gap,limits[y]*sy+gap,sw-gap*2,(limits[y+1]-limits[y])*sy-gap*2,0,0,256,256);
  try{
    const pixels=c.getImageData(0,0,256,256),data=pixels.data;
    for(let p=3;p<data.length;p+=4){
      const u=(p>>2)%256,v=p>>10,edge=Math.min(u,v,255-u,255-v);
      const lo=Math.min(data[p-1],data[p-2],data[p-3]);
      const a=diagonal?data[p]*clamp((220-lo)/49,0,1):data[p];
      data[p]=Math.max(0,a-24)*1.105*Math.min(1,edge*.25);
    }
    c.putImageData(pixels,0,0);
  }catch{/* Cross-origin file preview retains the original transparency. */}
  image[index]=S;sprites.set(sheet,image);return S;
}
function frontierStamp(id,x,y,size){
  const spr=tile(frontierSheets[id>=26?1:0],(id-14)%12);
  if(spr)ctx.drawImage(spr,x-size/2,y-size/2,size,size);
}
// Wing roots, stroke amplitude, phase lag, banking, touchdown compression and
// recovery cadence are independent of ground navigation and damage volumes.
const wingRig=[
 [.22,.43,.7,.81,.13,4], [.24,.31,.33,.48,.10,2], [.16,.52,.61,.71,.085,6],
 [.32,.13,1.4,.12,.38,1], [.27,.32,.5,.45,.15,2], [.26,.18,.9,.69,.16,1],
 [.22,.55,.29,.9,.21,6], [.24,.30,.41,.59,.12,4], [.29,.19,1.2,.57,.21,2],
 [.28,.26,.77,.47,.13,7], [.32,.12,1.1,.13,.24,1]
];
function flightPose(e,t){
  const f=e.fallState,i=wingIds.indexOf(e.skin),rig=wingRig[i];
  const age=f?t-f.start:0,remain=f?f.end-t:0;
  const rise=f&&e.hp>0?clamp(1-remain/Math.min(.32,(f.end-f.start)*.32),0,1):0;
  const fall=f?clamp(age/(f.contact-f.start),0,1):0;
  const h=f?Math.min(1,1-fall**2+rise**2):1;
  const hit=f && age>=0 && t>=f.contact?t-f.contact:-1;
  const impact=hit>=0&&hit<.19?Math.sin(hit/.19*Math.PI)*Math.exp(-hit*6):0;
  return {i,rig,h,rise,fall,impact,hit,down:hit>=0 && rise<.38};
}
function stampFlight(e,s,t,pose){
  const {i,rig,rise,fall,impact,down}=pose;
  const quiet=matchReducedMotion.matches,dir=e.direction??0;
  const art=tile(down?frontierSheets[2]:flightArt[Math.abs(dir)],i) || tile(flightArt[0],i);
  if(!art)return;
  const phase=t*TAU*rig[5]+e.phase;
  const bank=quiet?0:Math.sin(fall*Math.PI)*rig[3]*(e.fallState?.side||1)*(1-rise);
  ctx.save();
  if(dir<0)ctx.scale(-1,1);
  ctx.rotate(bank);
  if(down){
    const breath=quiet?0:.017*Math.sin(t*6+e.phase);
    const bounce=quiet?0:impact*rig[4];
    ctx.translate(0,s*.14);
    ctx.scale(1+bounce,1-bounce+breath);
    ctx.drawImage(art,-s*.5,-s*.83,s,s);
  }else{
    const root=rig[0],pivot=s*(.5-root),z=quiet?0:Math.sin(phase)*.014*s;
    ctx.translate(0,z);
    // Each wing turns on its own joint. Shoulder art remains behind the chest.
    for(const side of [-1,1]){
      const a=quiet?0:rig[1]*(Math.sin(phase+side*rig[2])*.65+fall*(1-rise)*side*.96);
      const stretch=.97-.18*(1-Math.cos(a*2));
      ctx.save();ctx.translate(side*pivot,-s*.44);
      ctx.rotate(side*a);ctx.scale(stretch,1);
      ctx.drawImage(art,side===1?256*(1-root):0,0,256*root,256,side===1?0:-s*root,-s*.34,s*root,s);
      ctx.restore();
    }
    ctx.drawImage(art,(root-.033)*256,0,(1.066-2*root)*256,256,-pivot-s*.033,-s*.78,2*pivot+s*.066,s);
  }
  ctx.restore();
}
function frontierBody(e,time,death=0){
  const t=Math.floor(time*30)/30,r=e.radius*modelScale*enemyZoom(e),wing=isWinged(e.skin)&&!e.part;
  const q=matchReducedMotion.matches,pose=wing?flightPose(e,t):null;
  const altitude=wing?pose.h*(.86+(q?0:.08*Math.cos(t*7+e.phase)))*r:0;
  const stride=e.stride||e.phase;
  const age=t-(e.attackedAt??-10);
  const lunge=q?0:age>=0&&age<.32?Math.sin(Math.PI*age/.32):0;
  const lead=e.telegraph?clamp(1-(e.telegraph.at-t)/.52,0,1):clamp(1-((e.siegeTime??Infinity)-t)/.42,0,1);
  const size=r*(wing?3.63:3.18);
  ctx.save();ctx.translate(e.x,e.y);
  ellipse(0,r*.58,r*(1.08-altitude/r*.35),r*.36,'#060715a3');
  ctx.translate(0,r*.61-(1-death)*altitude+(lunge*.30-(q?0:lead*.19))*r);
  if(e.flash>.05)magicVolume.light(1<<e.element,0,-r,size*.62,.52);
  if(death)ctx.rotate((e.phase>3?1:-1)*death*.71);
  if(e.part){
    const key=e.part==='pod'?10:e.part==='hive'?9:e.part==='root'?10:11;
    if(e.part==='hive'){
      magicVolume.light(1,0,-10,32,.72);
      ellipse(0,-9,r*.70,r,'#7e301f');ellipse(0,-9,r*.51,r*.78,'#ffad4a');
      for(let i=-2;i<=2;i++)ellipse(0,-8+i*r*.30,r*(.72-.11*Math.abs(i)),1.6,'#602820');
    }else{
      magicVolume.crystal(1<<e.element,0,-r*.5,0,r*.85,r*1.44,t*2,key);
      magicVolume.light(1<<e.element,0,-r*.48,r*1.5,.63);
    }
  }else if(wing)stampFlight(e,size,t,pose);
  else{
    const gait=q?0:Math.sin(stride*5.8);
    ctx.rotate((e.skin===17 && lead?.49:0)+gait*.046+lunge*.11);
    frontierStamp(e.skin,0,-size*.44+Math.abs(gait)*2,size);
    if(e.skin===14 && e.siegingGate){
      for(let k=0;k<10;k++)ellipse(r*Math.cos(t*9+k*.628),r*.26*Math.sin(t*9+k*.628),2.4,2,'#f2c78d');
    }
  }
  ctx.restore();
}
function drawShock(e,time){
  const f=e.fallState;if(!f||!f.electric)return;
  const t=Math.floor(time*30)/30,p=flightPose(e,t),r=e.radius*modelScale;
  const y=e.y-r*(p.down?1.36:2.8);
  ctx.save();ctx.globalCompositeOperation='screen';
  const alpha=clamp((f.end-time)*6,0,1);
  ctx.globalAlpha=alpha;
  if(!p.down && !matchReducedMotion.matches){
    for(let i=-1;i<=1;i+=2)electricArc(e.x,y+r,e.x+r*i*1.57,y+r*.31,i+Math.floor(t*15),1.25);
  }else{
    for(let i=0;i<3;i++){
      const a=(matchReducedMotion.matches?0:t*6)+TAU*i/3;
      const x=e.x+Math.cos(a)*r*.73,h=y+Math.sin(a)*r*.24;
      magicVolume.light(11,x,h,10,.8);ellipse(x,h,2.7,2.1,'#ffe290');
    }
  }
  if(p.hit>=0 && p.hit<.31 && !matchReducedMotion.matches){
    const u=p.hit/.31;
    ctx.globalAlpha*=1-u;
    for(let i=0;i<8;i++){
      const a=i*TAU/8+e.phase;
      magicVolume.mist(game.wave>=50?8:4,e.x+Math.cos(a)*r*(1+u),e.y+Math.sin(a)*r*.38,17+u*r,t);
    }
  }
  ctx.restore();
}
function electricArc(ax,ay,bx,by,seed,width){
  const d=Math.hypot(bx-ax,by-ay)||1;
  ctx.beginPath();ctx.moveTo(ax,ay);
  for(let i=1;i<=8;i++){
    const k=i/8,off=Math.sin(i*73.91+seed*12.13)*Math.sin(k*Math.PI)*Math.min(12,d*.27);
    ctx.lineTo(ax+(bx-ax)*k+(by-ay)/d*off,ay+(by-ay)*k-(bx-ax)/d*off);
  }
  for(const [s,col] of [[5,'#5138eb55'],[2,'#9186ff'],[.9,'#efffff']]){
    ctx.strokeStyle=col;ctx.lineWidth=width*s;ctx.stroke();
  }
}


function lineArt(a,b,ink,width=2){
  ctx.strokeStyle=ink;ctx.lineWidth=width;ctx.beginPath();ctx.moveTo(a.x,a.y);ctx.lineTo(b.x,b.y);ctx.stroke();
}
function drawFrontierGround(t){
  ctx.save();
  const state=game.frontier;
  if(state && game.wave<50){
    for(const c of state.columns){
      ellipse(c.x,c.y+3,28,10,'#0c1220b5');
      for(const s of [-1,1,0])magicVolume.crystal(2,c.x+s*13,c.y,0,13,s?33:65,1+s,s*9);
      magicVolume.light(2,c.x,c.y-37,38,.52);
    }
    for(const c of state.shells.slice(-6))if(t<c.until){
      ctx.globalAlpha=.38;frontierStamp(14,c.x,c.y,28);ctx.globalAlpha=1;
    }
  }else if(state){
    if(state.slide && t-state.slide.start<3){
      const p=state.slide;
      lineArt(p,{x:p.x+145,y:p.y+110},'#7ae9f660',21);
    }
    for(let i=0;i<7;i++){
      const k=(i*.17+t*.16)%1;
      ellipse(LEFT+(RIGHT-LEFT)*k,133+i*34+Math.sin(i+t)*9,6,1.5,'#ffde8585');
    }
  }
  const w=game.rampart??game.ruins;
  if(w && (game.rampart||t-w.start<.36)){
    const active=!!game.rampart;
    const art=tile(flightArt[0],11);
    for(let i=-3;i<=3;i++){
      const x=w.x+i*56.5,u=clamp((t-w.start-Math.abs(i)*.031)/.23,0,1);
      const amt=matchReducedMotion.matches?+active:active?easeOutFall(u):1-u;
      if(!amt)continue;
      ctx.save();ctx.translate(x,w.y);ellipse(0,0,34,8,'#090712ab');
      if(art)ctx.drawImage(art,-33,-55*amt,66,61*amt);
      if(amt<1 || t-w.hit<.22)magicVolume.mist(4,x,w.y,44,t);
      if(w.hp<30 && i%2===0)lineArt({x:-4,y:-30*amt},{x:6,y:-7},'#140f12',3);
      ctx.restore();
    }
    if(active){
      ctx.fillStyle='#18151f';ctx.fillRect(w.x-55,w.y-53,110,5);
      ctx.fillStyle='#f2bb69';ctx.fillRect(w.x-55,w.y-53,110*clamp(w.hp/48,0,1),5);
    }
  }
  if(wallAim){
    const p=wallAim,y=clamp(p.y,WALL_TOP/2,WALL_TOP-8),valid=legalRampart(p);
    ctx.fillStyle='#70fbd20e';ctx.fillRect(LEFT,WALL_TOP/2,RIGHT-LEFT,WALL_TOP/2);
    ctx.setLineDash([9,6]);lineArt({x:LEFT,y:WALL_TOP/2},{x:RIGHT,y:WALL_TOP/2},'#a8ffdfaa');ctx.setLineDash([]);
    ctx.strokeStyle=valid?'#91ffda':'#ff9986';ctx.fillStyle=valid?'#67ffb74e':'#ff656639';
    ctx.fillRect(p.x-200,y-8,400,16);ctx.strokeRect(p.x-200,y-8,400,16);
    for(const e of game.enemies)if(!airborne(e) && Math.abs(e.x-p.x)<=200 && e.y<y)ellipse(e.x,e.y+9,10,2,'#91ffda');
  }
  ctx.restore();
}
function drawFrontierWarnings(t){
  ctx.save();
  drawBeamTraces(t);
  for(const ray of game.rays||[]){
    const {joints,r,mask,x}=ray,age=t-ray.start,k=clamp(age/.43,0,1);
    ctx.save();ctx.globalAlpha*=(1-k)*(matchReducedMotion.matches?.5:1);
    ctx.globalCompositeOperation='screen';
    const ink=spellMaterials[mask].ink;
    for(let i=1;i<joints.length;i++){
      const a=joints[i-1],b=joints[i];
      const width=i===joints.length-1?r:8;
      for(const [size,col] of [[2,ink+'47'],[.83,ink+'ac'],[.28,'#fff6d8']])
        lineArt(a,b,col,Math.max(1,width*size*(1-k*.8)));
      magicVolume.light(mask,a.x,a.y,24+width,.76);
      if(!matchReducedMotion.matches){
        for(let j=0;j<6;j++){
          const u=(j/6+k*.66)%1;
          const dx=width*.6*Math.sin(j*4+age*5);
          ellipse(a.x+(b.x-a.x)*u+dx,a.y+(b.y-a.y)*u,1.9,3,'#fff4ce');
        }
      }
    }
    crown(mask,x,WALL_TOP,96,age,.82);
    ctx.restore();
  }
  for(const e of game.enemies){
    if(e.skin<14)continue;
    if(e.part){
      if(e.part==='hive'||e.part==='root'){
        lineArt(e.owner,e,e.part==='hive'?'#ecc380':'#b28d56',e.part==='hive'?2:6);
        if(e.part==='root' || e.arrived)warningRing(e,30,(t-e.start)/(e.until-e.start));
        if(e.part==='root'){
          const u=clamp((t-e.start)/2.2,0,1);
          magicVolume.light(1,e.owner.x+(e.x-e.owner.x)*u,e.owner.y+(e.y-e.owner.y)*u,22,.89);
        }
      }
      if(e.part==='pod'){
        const u=clamp((t-e.start)/(e.until-e.start),0,1);
        if(u<.16)warningRing(e,24,u/.16);
        ctx.beginPath();ctx.moveTo(e.x,e.y);
        for(let j=1;j<=16;j++){
          const p=podPoint(e,u+(1-u)*j/16);
          ctx.lineTo(p.x,p.y);
        }
        ctx.strokeStyle='#ffb756aa';ctx.lineWidth=2;ctx.stroke();
      }else if(e.to)lineArt(e,e.to,'#ffcb8569');
      continue;
    }
    if(e.switchAt>t)ellipse(e.lane,e.y+45,18,6,'#edcd7599');
    const a=e.telegraph;if(!a)continue;
    const u=clamp((t-a.start)/(a.at-a.start),0,1);
    const ray=(c,x,half,source=e)=>{
      if(c){lineArt(source,c,'#92faffaf',2);lineArt(c,{x,y:WALL_TOP},'#cbffffc9',2);}
      const top={x,y:WALL_TOP},bottom={x,y:WALL_BOTTOM};
      lineArt(top,bottom,'#ff812237',2*half);
      for(const side of [-1,1])lineArt({x:x+side*half,y:WALL_TOP},{x:x+side*half,y:WALL_BOTTOM},'#ffb456d9');
      lineArt(top,{x,y:WALL_TOP+u*(WALL_BOTTOM-WALL_TOP)},'#ffcd85',2);
    };
    if(a.gills){
      for(const g of a.gills)if(!g.done && g.charge<e.maxHp*.06){
        magicVolume.light(2,g.x,g.y,37,.89);
        warningRing(g,24,g.charge/(e.maxHp*.06),'#72f4f9');ray(g.column,g.target,48,g);
      }
    }else if(a.column)ray(a.column,a.x,32);
    else if(e.skin===24){
      ctx.beginPath();
      for(let j=0;j<=24;j++){
        const p=bellPoint(a,a.at+j*1.12/24);ctx.lineTo(p.x,p.y);
      }
      ctx.lineWidth=71;ctx.strokeStyle='#fd832d33';ctx.stroke();
      ctx.lineWidth=2;ctx.strokeStyle='#ffc274';ctx.stroke();
      const p=bellPoint(a,t);
      const joint={x:e.x-a.sign*e.radius,y:e.y-e.radius};
      magicVolume.light(4,joint.x,joint.y,31,.7);
      for(const k of [-1,0,1])lineArt({x:joint.x+k*16,y:joint.y},p,'#ffebbbbe',1.5);
      ellipse(p.x,p.y,35,12,'#ff9b4369');
      const bell=tile(flightArt[1],11);
      if(bell)ctx.drawImage(bell,p.x-27,p.y-36,54,54);
    }else if(e.skin===32){
      for(let i=a.step||0;i<a.columns.length;i++)
        warningRing({x:a.columns[i],y:a.y-44+i*33},32,clamp((t-a.start)/(a.at+.22*i-a.start),0,1));
    }else if(a.columns){
      for(const x of a.columns.slice(a.step||0))ray(null,x,e.skin===17?15:20);
    }else if(e.skin===30)lineArt(e,a,'#dc9a48',3+u*3);
    else if(e.skin===21||a.bite)warningRing(e,70,u);
    else if(e.skin===23||e.skin===31||e.skin===29){
      lineArt(a.shell??e,a,'#ffb1589c');
      warningRing(a,e.skin===31?47:40,u);
    }else if(e.skin===37){
      if(!a.pod)lineArt(e,{x:a.x,y:WALL_TOP},'#f99758b0',6);
      else for(let i=-1;i<=1;i++)warningRing({x:clamp(a.x+i*123,LEFT,RIGHT),y:WALL_BOTTOM},25,u);
    }else if(e.skin===36){
      for(const side of [-1,1])lineArt(e,{x:a.x+side*110,y:WALL_TOP},side===1||a.half?'#ffc958c9':'#ecd29439',3);
    }else magicVolume.light(1<<e.element,e.x,e.y,36,.56+u*.3);
  }
  ctx.restore();
}
function drawBeamTraces(t){
  for(const l of game.beamTraces||[]){
    const k=clamp((t-l.at)/.36,0,1);
    if(k>=1)continue;
    const m=l.mask,r=l.jump?2.1:3.7;
    ctx.save();ctx.globalCompositeOperation='screen';ctx.globalAlpha*=1-k*k;
    spellMotion.link(ctx,m,l.a,l.b,k,r,l.at);
    magicVolume.light(m,l.a.x,l.a.y,32*(1-k),.8);
    magicVolume.light(m,l.b.x,l.b.y,19+25*k,.84);
    ctx.restore();
  }
}

// The ground wave is a single non-looping material simulation. The later
// plume continues growing from the same contact while the lip loses energy.
const impactCrowns=Array.from({length:16},(_,i)=>i?loadModel('crest-'+i):null);
function crown(m,x,y,d,age,alpha=1,side=1){
  const im=impactCrowns[m];
  if(!im?.naturalWidth||age<0||age>=.5||d<=0)return;
  const quiet=matchReducedMotion.matches;
  const k=quiet?5:Math.floor((age+1e-6)*30);
  ctx.save();ctx.globalAlpha*=alpha*(quiet?.42*(1-age*2):1);
  ctx.translate(x,y);ctx.scale(side,1);
  ctx.drawImage(im,k%5*192,Math.floor(k/5)*192,192,192,-d*.5,-d*.54,d,d);
  ctx.restore();
}
function afterglow(m,x,y,r,age,phase,light=false){
  if(age<0||age>=.8 || matchReducedMotion.matches)return;
  const a=age/.8,life=1-a;
  ctx.save();ctx.translate(x,y);ctx.globalAlpha*=life**.69;
  const ink=spellMaterials[m].ink;
  const spin=!!(m&8),heavy=!!(m&4),water=!!(m&2),hot=!!(m&1);
  if(hot && !light){
    // Ground fissures dim first at the perimeter; soot never hides a warning.
    ctx.save();ctx.scale(1,.6);ctx.globalAlpha*=Math.min(1,age*6);
    for(let i=0;i<5;i++){
      const d=r*(.6+Math.sin(i*28+phase)*.24)*easeOutFall(a*2.6);
      ctx.rotate(1.257+Math.sin(i+phase)*.4);
      const p={x:d*.44,y:d*.12},q={x:d,y:-d*.08};
      lineArt({x:0,y:0},p,'#31161daa',4);
      lineArt(p,q,'#35182498',3);
      lineArt(p,q,'#ff692f8f',1.15);
    }
    ctx.restore();
  }
  const count=light?5:heavy?14:19;
  for(let i=0;i<count;i++){
    const seed=phase+i*2.39996,bias=.5+.5*Math.sin(seed*27);
    const t=clamp((a-bias*.15)/(1-bias*.15),0,1);
    const theta=seed+(spin?t*(3.2+1.4*bias):0);
    const R=(.22+bias*.72)*r*easeOutFall(t*1.85);
    const h=(heavy?.52:water?.83:.71)*r*(1.4-bias)*4*t*(1-t)+(hot?t*r*.52:0);
    const X=R*Math.cos(theta),Y=R*Math.sin(theta)*.68-h;
    const sz=(.021+.032*bias)*r*life;
    if(heavy && i%2===0)magicVolume.crystal(m,X,Y,0,sz,sz*2,seed+t*8,sz*Math.cos(seed+t*8));
    else if(spin){
      ctx.lineWidth=sz;ctx.strokeStyle=ink+'bc';ctx.beginPath();ctx.ellipse(0,-h,R,R*.61,0,theta-.32,theta);ctx.stroke();
    }else{
      ctx.save();ctx.translate(X,Y);ctx.rotate(Math.atan2(Y,X));
      ellipse(0,0,sz*1.75,sz*.67,ink);
      ellipse(sz*.6,0,sz*.62,sz*.36,'#fff9df');
      ctx.restore();
    }
  }
  ctx.restore();
}
function fanLip(m,o,angle,spread,r,age,seed,busy){
  if(age>=.74)return;
  const quiet=matchReducedMotion.matches,n=busy?22:44;
  const u=quiet?.28:age/.74,ink=spellMaterials[m].ink;
  const fade=quiet?.43:Math.min(1,(1-u)*1.7);
  ctx.save();ctx.translate(o.x,o.y);ctx.rotate(angle);ctx.globalAlpha*=fade;
  const g=ctx.createRadialGradient(0,0,.66*r,0,0,1.05*r);
  g.addColorStop(0,ink+'00');g.addColorStop(.53,ink+'41');
  g.addColorStop(.79,ink+'ae');g.addColorStop(.86,'#fffadaee');g.addColorStop(1,ink+'00');
  const front=[],foam=[],back=[];
  for(let i=0;i<=n;i++){
    const v=i/n,a=spread*(2*v-1),edge=Math.sin(v*Math.PI)**.48;
    const q=Math.sin(seed+v*23-u*7)*.041+Math.sin(v*57+seed+8*u)*.024;
    const k=r*(1+edge*q*(.34+u)),h=r*edge*(.056+.24*u+q);
    const x=Math.cos(a),y=Math.sin(a);
    front.push([x*k,y*k]);foam.push([x*(k-h*.22),y*(k-h*.22)]);
    back.push([x*(k-h),y*(k-h)]);
  }
  function paint(l,r,color){
    ctx.beginPath();ctx.moveTo(...l[0]);
    for(const p of l)ctx.lineTo(...p);
    for(let i=r.length-1;i>=0;i--)ctx.lineTo(...r[i]);
    ctx.closePath();ctx.fillStyle=color;ctx.fill();
  }
  paint(front,back,g);paint(front,foam,ink+'51');
  if(!quiet){
    const N=busy?6:11;
    for(let i=0;i<N;i++){
      const s=seed+i*2.4,a=spread*(2*(i+.5+.38*Math.sin(s))/N-1);
      const R=r*(.937+.04*Math.cos(s)+.022*Math.sin(5*u+s));
      const x=Math.cos(a)*R,y=Math.sin(a)*R;
      const d=r*spread*(.22+.093*Math.sin(s*3))*(.53+.82*Math.sin(u*Math.PI));
      ctx.save();ctx.translate(x,y);ctx.rotate(a);
      ctx.scale(.65,1.9);ctx.globalAlpha*=.56;
      if(m===7||m===13)magicVolume.mist(1,0,0,d,u*.8+.17*i);
      else magicVolume.mist(m,0,0,d,u*.8+.17*i);
      ctx.restore();
      if(i%3===1)magicVolume.crest(m,x,y,d*.47,u,a,s,true);
      if(!busy)afterglow(m,x,y,d*.69,age,s,true);
    }
  }
  ctx.restore();
}
