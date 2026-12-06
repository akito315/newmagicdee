'use strict';

const burstAtlas = new Image();
burstAtlas.src = 'assets/element-bursts.webp';

// Tile order follows the four rows of the illustrated material atlas.
const spellMaterials = {
  1:{name:'火',tile:0,ink:'#ff8641',motion:'plume'},
  2:{name:'水',tile:1,ink:'#8cdeff',motion:'wave'},
  4:{name:'土',tile:2,ink:'#dfba83',motion:'spires'},
  8:{name:'風',tile:3,ink:'#a9fada',motion:'vortex'},
  3:{name:'蒸汽',tile:4,ink:'#ffe2ca',motion:'cloud',blind:1.2},
  5:{name:'熔岩',tile:5,ink:'#ff7834',motion:'fissure',scorch:3},
  9:{name:'烈焰旋風',tile:6,ink:'#ff9b36',motion:'vortex',push:28,scorch:1},
  6:{name:'泥流',tile:7,ink:'#cf9d69',motion:'wave',slow:2.4},
  10:{name:'水龍捲',tile:8,ink:'#8fcbff',motion:'waterspout',pull:44,delay:1.2},
  12:{name:'沙塵',tile:9,ink:'#ebc18d',motion:'gust',blind:.8,slow:1.4},
  7:{name:'火山',tile:10,ink:'#ffa372',motion:'eruption',scorch:2,delay:1.6},
  11:{name:'蒸汽風暴',tile:11,ink:'#d9f4ff',motion:'burst',root:.95,blind:.65},
  13:{name:'熔岩風暴',tile:12,ink:'#ffad66',motion:'meteor',push:48,delay:1.4},
  14:{name:'大地洪流',tile:13,ink:'#8ef1da',motion:'whirlpool',pull:52,slow:1.8},
  15:{name:'四象共鳴',tile:14,ink:'#e9b3ff',motion:'rift',pull:32,root:1.2,delay:1.8},
};

const materialArt = new Image();
materialArt.src='assets/spell-materials.webp';
const materialFrames = new Image();
materialFrames.src='assets/material-strikes.webp';

function cardElementMask(cards) {
  return cards.reduce((mask,card)=>mask | (1<<card.element),0);
}

function applyFusion(mask,enemy,center,burnDamage,weights) {
  if (!(mask & (mask-1)) || enemy.hp<=0) return;
  const m=spellMaterials[mask], now=game.time;
  if (m.blind) enemy.fusionBlindUntil=Math.max(enemy.fusionBlindUntil || 0,now+m.blind);
  if (m.slow) enemy.mineSlowUntil=Math.max(enemy.mineSlowUntil || 0,now+m.slow);
  if (m.root) enemy.rootUntil=Math.max(enemy.rootUntil || 0,now+m.root);
  if (m.delay) { enemy.shot=Math.max(enemy.shot,m.delay); enemy.aimAngle=null; }
  if (m.push) enemy.y=Math.max(24,enemy.y-m.push);
  if (m.pull) {
    const step=Math.min(1,m.pull/(distance(center,enemy)||1));
    enemy.x=clamp(enemy.x+(center.x-enemy.x)*step,LEFT,RIGHT);
    enemy.y=clamp(enemy.y+(center.y-enemy.y)*step,24,WALL_TOP-9);
  }
  if (m.scorch) {
    const old=enemy.fusionBurn;
    enemy.fusionBurn={next:old?.next ?? now+1,end:Math.max(old?.end || 0,now+m.scorch),source:m.name,damage:burnDamage,affinity:1+maskAffinity(mask,enemy.element,weights)};
  }
}

// Continuous shear keeps the crest intact as it rolls over its grounded base.
function materialStamp(tile,x,y,w,h,turn=0,shear=0,phase=0,frame=null) {
  const animated=materialFrames.naturalWidth>0;
  const sheet=animated ? materialFrames : materialArt;
  if(!sheet.naturalWidth) return;
  const cell=sheet.naturalWidth/(animated ? 10 : 4);
  const col=animated ? (frame===null ? 6 : 4+Math.min(5,Math.floor(clamp(frame,0,1)*6))) : tile%4;
  const row=animated ? tile : Math.floor(tile/4);
  ctx.save();
  ctx.imageSmoothingEnabled=true;
  ctx.translate(x,y);ctx.rotate(turn);
  ctx.transform(1,0,Math.sin(phase)*shear/Math.max(1,h),1,0,0);
  ctx.drawImage(sheet,col*cell,row*cell,cell,cell,-w*.5,-h*.5,w,h);
  ctx.restore();
}

function drawMagicStamp(element, phase, x, y, diameter, rotation) {
  atlasStamp(burstAtlas,element*4+phase,x,y,diameter,rotation);
}

// Each brush is drawn in local material space; t runs from contact to dissipation.
function spellCurve(x,y,cx,cy,ex,ey,color,width){
  ctx.beginPath();ctx.moveTo(x,y);ctx.quadraticCurveTo(cx,cy,ex,ey);
  ctx.strokeStyle=color;ctx.lineWidth=width;ctx.stroke();
}
function spellBlade(x,y,dx,dy,bend,width,ink){
  const len=Math.hypot(dx,dy)||1,nx=-dy/len,ny=dx/len;
  const mx=x+dx*.52+nx*bend,my=y+dy*.52+ny*bend;
  ctx.beginPath();ctx.moveTo(x,y);
  ctx.quadraticCurveTo(mx+nx*width,my+ny*width,x+dx,y+dy);
  ctx.quadraticCurveTo(mx-nx*width,my-ny*width,x,y);
  ctx.fillStyle=ink;ctx.fill();
  spellCurve(x,y,mx,my,x+dx,y+dy,'#fff3d6',.024);
}
function basalt(x,y,w,h,lean,ink){
  polygon([[x-w,y],[x-w*.48+lean,y-h*.85],[x+lean,y-h],[x+w*.66+lean,y-h*.76],[x+w,y]],ink);
  polygon([[x-w,y],[x+lean,y-h],[x+w*.14,y]],'#443545');
  spellCurve(x+w*.14,y,x+lean,y-h*.7,x+lean,y-h,'#ffe5a4',.032);
}
function spellBrush(mask,t){
  const ink=spellMaterials[mask].ink, swell=Math.sin(Math.PI*t), lift=.22+.78*swell;
  const spin=t*TAU;
  switch(mask){
    case 1: // Forked flame, with an incandescent foot and a curling tip.
      for(let i=-1;i<=1;i++)spellBlade(i*.21,.12,i*.31+.18*Math.sin(spin+i),-(1.12-Math.abs(i)*.39)*lift,.18*Math.sin(spin+i),.27,ink);
      break;
    case 2: // Two membranes implode, then shed a crown of droplets.
      for(let i=0;i<2;i++){
        const r=(.65-i*.17)*(1-.72*t);
        ctx.beginPath();ctx.ellipse(0,-.26,r,r*(.73+.23*swell),0,0,TAU);
        ctx.fillStyle='#71c9f62a';ctx.fill();ctx.strokeStyle=i?'#e5ffff':ink;ctx.lineWidth=.045;ctx.stroke();
      }
      for(let i=0;i<5;i++){const a=i*Math.PI/4;ellipse(Math.cos(a)*t,-Math.sin(a)*swell*.83,.045,.08,ink);}
      break;
    case 4:
      for(let i=-1;i<=1;i++)basalt(i*.36,.12+Math.abs(i)*.08,.25,(.48+.54*(1-Math.abs(i)))*lift,i*.16,ink);
      break;
    case 8:
      for(let i=0;i<3;i++)spellBlade(-.85+t*.48,-.32+i*.24,1.37,-.45+.22*t,.41-i*.11,.12-i*.019,ink);
      break;
    case 3: // Steam valve opens in alternating jets.
      for(let i=0;i<6;i++){
        const k=(t+i*.16)%1,s=i%2?1:-1;
        ctx.beginPath();ctx.arc(s*k*.43,-k*.98,.08+k*.29,-2.9,1.6);
        ctx.strokeStyle=i%2?ink:'#f6f1e5';ctx.lineWidth=.065*(1-k)+.02;ctx.stroke();
      }break;
    case 5:
      for(let i=-1;i<2;i++){
        const x=i*.33;basalt(x,.05,.23,.28+lift*.28,i*.12,'#644553');
        spellBlade(x-.08,0,.18,-.42*lift,i*.11,.07,'#ff9c38');
      }break;
    case 9:
      for(let i=0;i<4;i++){
        const a=spin+i*1.57;
        spellBlade(.52*Math.cos(a),.18*Math.sin(a),-.78*Math.cos(a+.7),-.8*lift,.4*Math.sin(a),.19,ink);
      }break;
    case 6:
      for(let i=0;i<4;i++){const k=(t+i*.21)%1;
        spellBlade(-.9+1.4*k,.1+i*.07,.67,-.18,-.35*swell,.21,'#94704f');
        ellipse(-.55+1.4*k,-.25*swell,.11,.075,ink);
      }break;
    case 10:
      for(let i=0;i<6;i++){
        const y=i*.15,r=.16+i*.072;
        ctx.beginPath();ctx.ellipse(.14*Math.sin(spin-y),-y,r,.12,0,spin+y,spin+y+4.9);
        ctx.strokeStyle=i%2?ink:'#e0ffff';ctx.lineWidth=.068;ctx.stroke();
      }break;
    case 12:
      for(let i=0;i<7;i++){
        const k=(t+i*.37)%1;spellCurve(-1+k,-.1*i,.16,-.4-i*.06,.7+k*.3,-.13*i,ink,.028+.03*(i%2));
        ctx.fillStyle='#ffda95';ctx.fillRect(k*1.8-.9,-i*.11,.07,.045);
      }break;
    case 7:
      basalt(0,.1,.59,.59,0,'#786051');
      for(let i=-2;i<=2;i++){const k=(t+Math.abs(i)*.09)%1;
        spellBlade(i*.04,-.39,i*.34*k,-1.45*Math.sin(k*Math.PI)+.22*k,i*.05,.10,ink);}
      break;
    case 11:
      for(let i=-1;i<2;i++){
        const x=i*.42;ellipse(x,-.74,.33,.17,'#8491aa');
        const j=.15*Math.sin(Math.floor(t*12)+i);
        ctx.beginPath();ctx.moveTo(x,-.65);ctx.lineTo(x-.14+j,-.34);ctx.lineTo(x+.09,-.38);ctx.lineTo(x-.11-j,.06);
        ctx.strokeStyle=ink;ctx.lineWidth=.048;ctx.stroke();
      }break;
    case 13:
      for(let i=0;i<3;i++){const k=(t+i*.29)%1,x=i*.34-.5+.33*k,y=-1.12+1.12*k*k;
        spellBlade(x-.34,y-.72,.34,.72,.07,.12,ink);basalt(x,y,.13,.17,.05,'#883f32');}
      break;
    case 14:
      for(let i=0;i<3;i++){const k=(t+i*.30)%1;
        spellBlade(-.9+k,.15,.94,-.25,-.55,.28,ink);
        basalt(-.62+1.25*k,-.24*swell,.10,.18,-.08,'#957353');}
      break;
    case 15:
      ctx.rotate(.25*Math.sin(spin));
      for(let i=0;i<4;i++){ctx.rotate(Math.PI/2);spellBlade(.12,0,.57*lift,-.4,.22,.17,['#ffc18a','#a8e8ff','#dfbd83','#a8f8d4'][i]);}
      basalt(0,.22,.16,.70,0,'#eabaff');break;
  }
}
const spellCelCount=15;
const spellCels=new Image(),weatherCels=new Image();
spellCels.src='assets/spell-cels-15.webp';
weatherCels.src='assets/weather-cels-15.webp';
const handLifetimes={single:.64,pair:.74,triple:.81,straight:.84,flush:.88,house:.90,four:.87,royal:.94};
function celIndex(progress){
  return clamp(Math.floor(progress*spellCelCount),0,spellCelCount-1);
}
function drawCel(sheet,row,frame,x,y,width,height){
  const cell=sheet.naturalWidth/spellCelCount;
  if(!cell)return;
  ctx.drawImage(sheet,frame*cell,row*cell,cell,cell,x,y,width,height);
}

function paintHandSpell(f,age,reduced){
  const duration=handLifetimes[f.type];
  if(age<0 || age>=duration)return;
  const frame=reduced ? 6 : celIndex(age/duration);
  const t=(frame+.5)/spellCelCount;
  age=t*duration;
  const elapsed=t;
  const mask=f.mask || 1<<f.element, ink=spellMaterials[mask].ink;
  const g=f.geometry, angle=g?.angle ?? Math.atan2(f.y-f.oy,f.x-f.ox);
  const linear=g && spells[f.type].shape!=='area';
  const r=g && !linear ? g.size : f.blastRadius || (f.echo ? 26 : 50);
  const beat=Math.max(0,1-(age%.14)/.14)*(age<.14*spells[f.type].pulses ? 1 : 0);
  ctx.save();ctx.globalAlpha*=Math.min(1,(1-elapsed)*4)*(f.echo?.65:1);
  ctx.translate(linear?f.ox:f.x,linear?f.oy:f.y);
  ctx.rotate(linear?angle:0);
  const unit=(x,y,size,phase,rotation=0)=>{
    ctx.save();ctx.translate(x,y);ctx.rotate(rotation-(linear?angle:0));
    const spread=size*(1.42+.48*Math.sin(Math.PI*clamp(phase,0,1)));
    if(spellCels.naturalWidth){
      drawCel(spellCels,spellMaterials[mask].tile,frame,-spread*.5,-spread*.70,spread,spread);
    }else{
      ctx.scale(size,size);spellBrush(mask,clamp(phase,.01,.99));
    }
    ctx.restore();
  };
  const reach=linear?g.reach:r*1.65;
  const start=linear?0:-reach*.5;
  const width=linear?(spells[f.type].shape==='cone'?Math.sin(g.size)*reach:g.size):r*.55;
  const extent=(f.type==='triple'||f.type==='house') && linear?Math.cos(g.size)*reach:reach;
  ctx.lineCap='round';ctx.lineJoin='round';
  switch(f.type){
    case 'single':
      spellBlade(start,0,reach,0,-width*.18,width*(.55+.4*beat),ink);
      unit(start+reach*(.12+.88*Math.min(1,t*3)),0,Math.min(37,width*1.35),t);break;
    case 'pair':
      for(const sign of [-1,1]){
        const x=sign*r*(.8-.72*Math.sin(Math.PI*Math.min(1,t*1.8)/2));
        spellCurve(sign*r,0,sign*r*.62,-sign*r*.55,x,0,ink,2+2*beat);
        unit(x,sign*r*.12*Math.sin(t*TAU),r*.55,t,sign*(.32-t*.46));
      }break;
    case 'triple':
      for(let i=-1;i<=1;i++){
        const k=clamp((age-(i+1)*.085)/.36,0,1),x=start+extent*(.4+.6*k),y=i*width*k;
        spellBlade(start,0,extent,y,-i*width*.15,4+4*beat,ink);
        unit(x,y,Math.max(18,width*.34),k*.96,i*.27);
      }break;
    case 'straight':
      for(let i=0;i<5;i++){
        const k=clamp((age-i*.055)/.42,0,1),x=start+reach*(i+.5)/5;
        const y=Math.sin(i*1.5+t*6)*width*.34;
        spellCurve(x-reach*.1,0,x,y*2,x+reach*.1,0,ink,2+beat*3);
        if(k>0)unit(x,y,Math.min(42,width*.85),k*.96);
      }break;
    case 'flush':
      for(let i=0;i<5;i++){
        const a=i*TAU/5+t*.42,k=r*(.18+.66*Math.min(1,t*2.5));
        ctx.save();ctx.rotate(a);spellBlade(0,0,k,0,-k*.42,k*.22,ink);ctx.restore();
        unit(k*Math.cos(a),k*Math.sin(a),r*.28,t,a);
      }break;
    case 'house':
      for(const sign of [-1,1])spellBlade(start,0,extent,sign*width,-sign*width*.29,5+beat*5,ink);
      for(let i=0;i<3;i++){const k=clamp((age-i*.12)/.32,0,1);
        unit(start+extent*(i+1)/3,-(1-k)*width*.27,Math.max(20,width*(.24+i*.085)),k*.98);}
      break;
    case 'four':
      for(let i=0;i<4;i++){
        const a=i*Math.PI/2+.32,d=r*(.82-.66*Math.sin(Math.min(1,t*2.6)*Math.PI/2)+.37*t*t);
        ctx.save();ctx.rotate(a);spellBlade(d,0,r-d,0,-r*.06,r*.09,ink);ctx.restore();
        unit(Math.cos(a)*d,Math.sin(a)*d,r*.43,t,a);
      }break;
    case 'royal':
      for(let i=0;i<8;i++){
        const a=i*TAU/8-.5*Math.PI,k=clamp(age*4-i*.14,0,1);
        ctx.beginPath();ctx.arc(0,0,r*.91,a,a+k*TAU/8);
        ctx.strokeStyle=ink;ctx.lineWidth=2+3*beat;ctx.stroke();
        if(k>0)unit(r*.80*Math.cos(a),r*.80*Math.sin(a),r*.21,k*.78,a);
      }
      if(age>.32)unit(0,0,r*(.30+.61*Math.sin(Math.PI*(age-.32)/.58)),t);break;
  }
  ctx.restore();
}

function queueBattleSpell(origin,point,type,element,mask,echo=false,blastRadius=0) {
  const events=game.siege.spellShows;
  const event={ox:origin.x,oy:origin.y,x:point.x,y:point.y,type,element,mask,echo,blastRadius,start:game.time};
  if(events.length>=16){
    const accent=events.findIndex(event=>event.echo);
    if (echo && accent<0) return event;
    events.splice(accent<0 ? 0 : accent,1);
  }
  events.push(event);
  return event;
}

function drawBattleSpell(f,time) {
  if(f.target){f.x=f.target.x;f.y=f.target.y;}
  let age=time-f.start;
  if (f.contributors) {
    const t=clamp(age/.18,0,1);
    if (t<1) {
      ctx.save();ctx.globalCompositeOperation='screen';
      for(const u of f.contributors) {
        const x=u.x+(f.ox-u.x)*t, y=u.y+(f.oy-u.y)*t-10*Math.sin(t*Math.PI);
        ctx.strokeStyle=spellMaterials[u.aspect].ink; ctx.lineWidth=2;
        ctx.beginPath();ctx.moveTo(u.x,u.y);ctx.quadraticCurveTo(x,y-5,x,y);ctx.stroke();
        materialStamp(spellMaterials[u.aspect].tile,x,y,16,17,t);
      }
      ctx.restore();
      return;
    }
    age-=.18;
  }
  paintHandSpell(f,age,matchReducedMotion.matches);
}

function drawWeatherFront(field,time){
  const age=time-field.start,w=RIGHT-LEFT,h=WALL_TOP-24;
  ctx.save();ctx.beginPath();ctx.rect(LEFT,24,w,h);ctx.clip();
  ctx.translate(LEFT,24);
  ctx.globalAlpha*=Math.max(0,Math.min(.73,(field.end-time)*2));
  const calm=matchReducedMotion.matches;
  const weatherLife=field.end-field.start;
  const looped=field.kind==='frost' || field.kind==='sand' || field.kind==='gale' || field.kind==='fire';
  const cycle=looped ? age%1 : age/weatherLife;
  const frame=calm ? 6 : celIndex(cycle);
  const flow=frame/spellCelCount;
  const n=calm ? 4 : 12;
  for(let i=0;i<n;i++){
    const seed=(i*.618+.12)%1,x=w*((i*.377+.11)%1),y=h*((i*.713+.13)%1);
    const k=(flow+seed)%1;
    ctx.save();
    switch(field.kind){
      case 'frost':
      case 'sand': {
        const sand=field.kind==='sand';
        const offsetFrame=(frame+i*3)%spellCelCount;
        const phase=(flow+seed)%1;
        const sx=sand ? w*phase : x+19*Math.sin(phase*TAU);
        const sy=sand ? y+10*Math.sin(phase*TAU) : h*phase;
        const size=sand ? 210 : 125;
        ctx.globalAlpha*=Math.min(1,phase*9,(1-phase)*9);
        drawCel(weatherCels,sand?1:0,offsetFrame,sx-size*.5,sy-size*.26,size,size*.55);
        break;
      }
      case 'fire':
        if(k<.72){const fall=k/.72;
          spellBlade(x+55*(1-fall),y-114*(1-fall),-18,36,-2,5,'#ff9b53');
        }else{ctx.translate(x,y);ctx.scale(32,39);spellBrush(1,(k-.72)/.28);}break;
      case 'tide': {
        const crest=h*(1-flow)+9*Math.sin(i*.7+flow*TAU);
        spellBlade(w*i/n,crest,w/n*1.2,-5,-25,16,'#54bbdfa0');
        break;
      }
      case 'gale': {
        const sy=h*(1-k);
        spellBlade(x-25,sy+30,48,-80,40*Math.sin(seed*7),5,'#a5ebd5');break;
      }
      case 'quake':
        ctx.translate(x,y);ctx.rotate(seed*TAU);
        for(let j=0;j<4;j++)spellBlade(j*15,j%2*9,18,(j%2?-9:9),0,3+2*Math.sin(flow*Math.PI),'#ceb483');
        basalt(5,0,8,19*Math.sin(flow*Math.PI),3,'#c4a183');break;
    }
    ctx.restore();
  }
  ctx.restore();
}

function drawAcademyTechnique(time){
  const fx=game.techEffect;
  if(!fx)return;
  const t=(time-fx.start)/.65;
  if(t<0 || t>=1)return;
  ctx.save();
  ctx.globalCompositeOperation='screen';
  ctx.globalAlpha=Math.min(1,(1-t)*2);
  if(fx.kind==='surge'){
    const depth=fx.depth*(1-(1-t)**2);
    for(let i=0;i<3;i++){
      const y=fx.y-depth+i*6;
      const wave=ctx.createLinearGradient(fx.x-fx.width,0,fx.x+fx.width,0);
      wave.addColorStop(0,'#80edd600');wave.addColorStop(.25,'#a6f1d9');wave.addColorStop(.75,'#a6f1d9');wave.addColorStop(1,'#80edd600');
      ctx.strokeStyle=wave;ctx.lineWidth=4-i;ctx.beginPath();ctx.moveTo(fx.x-fx.width,y+6);
      ctx.bezierCurveTo(fx.x-95,y-12,fx.x+85,y-12,fx.x+fx.width,y+6);ctx.stroke();
    }
  } else {
    for(let j=1;j<fx.points.length;j++){
      if(t<(j-1)*.10)continue;
      const a=fx.points[j-1],b=fx.points[j],dx=b.x-a.x,dy=b.y-a.y,len=Math.hypot(dx,dy)||1;
      ctx.beginPath();ctx.moveTo(a.x,a.y);
      for(let k=1;k<=12;k++){
        const f=k/12,shift=matchReducedMotion.matches?0:Math.sin(f*Math.PI)*Math.sin(k*9+j+Math.floor(t*9))*8*(1-t);
        ctx.lineTo(a.x+dx*f-dy/len*shift,a.y+dy*f+dx/len*shift);
      }
      ctx.strokeStyle='#9161f3';ctx.lineWidth=5;ctx.stroke();ctx.strokeStyle='#fff3ff';ctx.lineWidth=1.5;ctx.stroke();
    }
  }
  ctx.restore();
}
