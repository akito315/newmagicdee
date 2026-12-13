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
  markImpact(enemy,mask);
  const m=spellMaterials[mask], now=game.time, control=controlScale(enemy)*(enemy.boss?.35:1);
  if (m.blind) enemy.fusionBlindUntil=Math.max(enemy.fusionBlindUntil || 0,now+m.blind*control);
  if (m.slow && !airborne(enemy)) enemy.mineSlowUntil=Math.max(enemy.mineSlowUntil || 0,now+m.slow*control);
  if (m.root) enemy.rootUntil=Math.max(enemy.rootUntil || 0,now+m.root*control);
  if (m.delay) { enemy.shot=Math.max(enemy.shot,m.delay*controlScale(enemy)); enemy.aimAngle=null; }
  if (m.push) enemy.y=Math.max(24,enemy.y-m.push*control);
  if (m.pull) {
    const step=Math.min(1,m.pull*control/(distance(center,enemy)||1));
    enemy.x=clamp(enemy.x+(center.x-enemy.x)*step,LEFT,RIGHT);
    enemy.y=clamp(enemy.y+(center.y-enemy.y)*step,24,WALL_TOP-9);
  }
  if (m.scorch) {
    const old=enemy.fusionBurn;
    enemy.fusionBurn={mask,next:old?.next ?? now+1,end:Math.max(old?.end || 0,now+m.scorch),source:m.name,damage:burnDamage,affinity:1+maskAffinity(mask,enemy,weights)};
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
  ctx.drawImage(cleanSheet(sheet,animated?10:4,animated?16:4,true),col*cell,row*cell,cell,cell,-w*.5,-h*.5,w,h);
  ctx.restore();
}

function drawMagicStamp(element, phase, x, y, diameter, rotation) {
  atlasStamp(burstAtlas,element*4+phase,x,y,diameter,rotation);
}

const handLifetimes={single:.64,pair:.74,triple:.81,straight:.84,flush:.88,house:.90,four:.87,royal:.94};
function queueBattleSpell(origin,point,type,element,mask,echo=false,blastRadius=0) {
  const events=game.siege.spellShows;
  const event={turn:Math.random()*TAU,scatter:Array.from({length:4+Math.floor(Math.random()*4)},()=>[Math.random()*TAU,.25+Math.random()*.55]),ox:origin.x,oy:origin.y,x:point.x,y:point.y,type,element,mask,echo,blastRadius,start:game.time};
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
      // Fusion damage is applied at cast time. Show the link to the target
      // immediately, then follow it with each contributor's material.
      ctx.save();ctx.globalAlpha*=1-t;
      ctx.strokeStyle=spellMaterials[f.mask].ink;ctx.lineWidth=2;
      ctx.beginPath();ctx.moveTo(f.ox,f.oy);ctx.lineTo(f.x,f.y);ctx.stroke();ctx.restore();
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
  magicVolume.spell(f,age);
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
    for(let i=-3;i<=3;i++)magicVolume.mist(8,fx.x+i*fx.width/3,fx.y-depth,fx.width*.62,time+i*.14+1);
    for(let i=0;i<3;i++){
      const y=fx.y-depth+i*6;
      const wave=ctx.createLinearGradient(fx.x-fx.width,0,fx.x+fx.width,0);
      wave.addColorStop(0,'#80edd600');wave.addColorStop(.25,'#a6f1d9');wave.addColorStop(.75,'#a6f1d9');wave.addColorStop(1,'#80edd600');
      ctx.strokeStyle=wave;ctx.lineWidth=4-i;ctx.beginPath();ctx.moveTo(fx.x-fx.width,y+6);
      ctx.bezierCurveTo(fx.x-95,y-12,fx.x+85,y-12,fx.x+fx.width,y+6);ctx.stroke();
    }
  } else {
    for(let j=1;j<fx.points.length;j++){
      if(t<(j-1)*.10)ctx.globalAlpha=.24;else ctx.globalAlpha=Math.min(1,(1-t)*2);
      const a=fx.points[j-1],b=fx.points[j],dx=b.x-a.x,dy=b.y-a.y,len=Math.hypot(dx,dy)||1;
      magicVolume.mist(11,b.x,b.y,56,time+j*.14);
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
