'use strict';

// All obstacle coordinates use the same transform as pointFromEvent.
// Read layout on a resize, never once per monster per frame.
let ingress=null;
function measureIngress(){
  const hud=byId('hud');
  if(hud.hidden || !canvas.clientWidth){ingress=null;return;}
  const box=canvas.getBoundingClientRect(),wx=x=>viewLeft+(x-box.left)*viewSpan/box.width;
  const wy=y=>(y-box.top)*H/box.height;
  const top=hud.querySelector('.top-controls').getBoundingClientRect();
  const hit=byId('combo').getBoundingClientRect();
  const rail=byId('action-rail').getBoundingClientRect();
  const loot=byId('loot').getBoundingClientRect();
  ingress={left:wx(Math.max(hit.right,top.right)+5),bottom:wy(Math.max(hit.bottom,top.bottom)+8),
    right:wx(rail.left-6),foot:wy(loot.top-5),store:wx(loot.right+5)};
}
function watchIngress(){
  const observer=new ResizeObserver(measureIngress);
  for(const el of [byId('hud'),byId('combo'),byId('action-rail'),byId('loot'),document.querySelector('.top-controls')])observer.observe(el);
}
function entryBounds(e){
  if(!ingress)measureIngress();
  const r=e.radius*modelScale*enemyZoom(e);
  const pad=Math.max(r*(isWinged(e.skin)?2.12:2.08),e.radius+14,e.breacher?e.radius+9:0);
  const sky=airborne(e);
  const lane=sky?null:terrainLane(mapChapter(),e.y,footRadius(e));
  const min=Math.max(LEFT+e.radius,lane?.lo??-Infinity);
  const max=Math.min(RIGHT-e.radius,lane?.hi??Infinity);
  if(!ingress)return {lo:min,hi:max};
  // Let left-flank troops fan back out only after their crest and HP clear HIT.
  const spread=clamp((e.y-ingress.bottom-3.5*r-12)/100,0,1);
  const left=min+Math.max(0,ingress.left+pad-min)*(1-spread);
  const foot=e.y+r*1.25>ingress.foot?ingress.store+pad:min;
  const lo=Math.max(left,foot),hi=Math.min(max,ingress.right-pad);
  return lo<=hi?{lo,hi}:{lo:W/2,hi:W/2};
}
function constrainEntry(e){
  if(!e.entrant||e.part)return;
  const flying=airborne(e);
  e.y=clamp(e.y,flying?24:groundStart(e),enemyFront(e));
  const {lo,hi}=entryBounds(e);
  e.x=clamp(e.x,lo,hi);
  if(!flying)e.x=avoidRidge(e,e.x,lo,hi);
}

// A completed wave sets exactly one modifier. Never observe reward screens,
// post-wave repairs or time spent in a chapter transition.
function performanceLog(){
  if(game.pressure?.wave!==game.wave)game.pressure={
    wave:game.wave,delta:game.wave<10?0:(game.pressure?.delta??0),
    wounds:0,gate:0,lastArrival:null,cleared:null
  };
  return game.pressure;
}
function gateHit(amount,point){
  if(!point || !inGateMouth(point.x) || !(point.y>=WALL_TOP-84 && point.y<=WALL_TOP+8))return false;
  const loss=Math.min(game.gate,Math.max(1,amount-game.siege.wallArmor));
  performanceLog().gate+=loss;
  game.gate-=loss;
  game.gateHitAt=game.time;
  soundscape.play('gate');
  return true;
}
function prepareArrival(first){
  const log=performanceLog();
  log.lastArrival=game.time;
  for(let j=first;j<game.enemies.length;j++){
    const e=game.enemies[j];
    e.entrant=true;
    if(!airborne(e)){
      // Keep the original pack stagger. The outer landing points sit farther
      // down the curved rim than the centre of the platform.
      const flank=Math.abs(e.x-W/2)/((RIGHT-LEFT)*.5);
      const base=groundStart(e);
      e.y=base+Math.max(0,e.y-26)+(mapChapter()>=3 ? 62*flank*flank : 0);
    }
    const {lo,hi}=entryBounds(e);
    // Map the whole flank instead of stacking every outlying spawn at a clamp.
    const mid=W/2;
    e.x=clamp(mid+(e.x-mid)*(e.x<mid?(mid-lo)/(mid-LEFT):(hi-mid)/(RIGHT-mid)),lo,hi);
    constrainEntry(e);
    if(log.delta)e.maxHp=e.hp=Math.max(1,Math.round(e.maxHp*(100+log.delta)/100));
  }
}
function nextPressure(){
  const log=performanceLog();
  const next=game.wave+1;
  if(next<10 || log.lastArrival===null)return 0;
  const injury=log.wounds/game.player.maxHp;
  const finish=(log.cleared??game.time)-log.lastArrival;
  const boss=waves[game.wave].kind!=='normal';
  const danger=game.player.hp<game.player.maxHp*.3 || game.gate<30;
  const hard=danger||injury>=.32||log.gate>=7||finish>(boss?24:14);
  const easy=!log.gate && injury<=.10 && finish<=(boss?12:6) &&
    game.player.hp>=game.player.maxHp*.65 && game.gate>=65;
  const step=hard?-6:easy?4:-Math.sign(log.delta)*Math.min(2,Math.abs(log.delta));
  return clamp(log.delta+step,-18,24);
}
function beginNextWave(delta=nextPressure()){
  game.wave++;
  performanceLog().delta=delta;
}

// First intersection along a swept shot. A tower closer to the END of this
// frame must not steal a hit already taken by a clone earlier on the segment.
function segmentEntry(x,y,dx,dy,p,r){
  const ax=p.x-x,ay=p.y-y,c=ax*ax+ay*ay-r*r;
  if(c<=0)return 0;
  const d=dx*dx+dy*dy,b=ax*dx+ay*dy;
  if(!d||b<=0||b*b<d*c)return Infinity;
  return (b-Math.sqrt(Math.max(0,b*b-d*c)))/d;
}
function lineEntry(b,dx,dy,a,z){
  const px=z.x-a.x,py=z.y-a.y,D=dx*py-dy*px;
  if(!D)return Infinity;
  const x=a.x-b.x,y=a.y-b.y,t=(x*py-y*px)/D,u=(x*dy-y*dx)/D;
  return t>=0&&u>=0&&u<=1?t:Infinity;
}
function shotEnd(p,element,vx=0,vy=1,size=49,melee=false){
  const ends=game.shotEnds??=[];
  if(ends.length>=48)ends.shift();
  ends.push({x:p.x,y:p.y,m:1<<(element??0),angle:Math.atan2(vy,vx),size,melee,at:game.time});
}
function moveHostileShot(b,dt){
  if(b.spent)return;
  const s=game.siege,p=game.player,dx=b.vx*dt,dy=b.vy*dt;
  let limit=1,hit=null,kind=null;
  function consider(q,label,t){
    if(t<0 || t>limit || (hit && t===limit))return;
    hit=q;kind=label;limit=t;
  }
  function circle(unit,label,r){
    if(unit.hp>0)consider(unit,label,segmentEntry(b.x,b.y,dx,dy,unit,r+b.r));
  }
  if(s.fence>0){
    const y=WALL_TOP-47,w=11+b.r;
    const t=Math.abs(b.y-y)<=w?0:dy?(y-b.y-Math.sign(dy)*w)/dy:Infinity;
    if(t>=0&&t<=1)consider({kind:'fence',x:b.x+dx*t,y,hp:s.fence},'fort',t);
  }
  for(const tower of s.towers)circle(tower,'fort',11);
  if(s.role===3)for(const unit of s.units)circle(unit,'fort',11);
  for(const clone of s.clones)circle(clone,'echo',12);
  if(!b.source?.boss){
    if(s.role===2)for(const trap of s.units){
      if(mineBlocks(trap))consider(trap,'parry',segmentEntry(b.x,b.y,dx,dy,trap,blastRadius(trap)+b.r));
    }
    const v=game.devices;
    if(v.thread?.end>game.time&&v.thread.charges>0)
      consider(v.thread,'thread',lineEntry(b,dx,dy,v.thread.a,v.thread.b));
    if(v.shade?.end>game.time)circle(v.shade,'shade',18);
    if(v.bridge?.end>game.time&&v.bridge.charges>0)consider(v.bridge,'bridge',lineEntry(b,dx,dy,v.bridge.a,v.bridge.b));
  }
  circle(p,'hero',12);
  const x=b.x,y=b.y;
  b.x+=dx*limit;b.y+=dy*limit;
  if(!hit){
    checkDodge(b,x,y);
    return;
  }
  b.spent=true;
  shotEnd(b,b.element,b.vx,b.vy);
  if(kind==='fort'){registerContact(hit,1<<b.element,false,null,true);damageFort(hit,b.damage);}
  else if(kind==='parry')interceptAt(b,hit);
  else if(kind==='thread'||kind==='bridge'){hit.charges--;soundscape.play('block');}
  else if(kind==='shade'){hit.hp--;soundscape.play('block');}
  else if(kind==='echo'){if(hurtActor(hit,b.damage,b.source))registerContact(hit,1<<b.element,false,null,true);}
  else if(!absorbShot(b)){
    if(!phaseActive()&&p.invulnerable<=0)registerContact(p,1<<b.element,false,null,true);
    damagePlayer(b.damage,b.source);
  }
}
function drawShotEnds(time){
  for(const fx of game.shotEnds||[]){
    const age=time-fx.at,u=clamp(age/.42,0,1),m=fx.m;
    if(u>=1||age<0)continue;
    const {x,y,size,angle}=fx;
    ctx.save();ctx.globalCompositeOperation='screen';ctx.globalAlpha*=(1-u)**1.2;
    magicVolume.light(m,x,y,size*(.36+.43*u),.76);
    if(!matchReducedMotion.matches){
      ctx.save();ctx.translate(x,y);ctx.rotate(angle);
      ellipse(-size*.18*(1-u),0,size*.33*(1-u),size*.065*(1-u),spellMaterials[m].ink);
      ctx.restore();
      crown(m,x,y,size*1.36,age+.045,.95);
      afterglow(m,x,y,size*.59,age*1.6,x+y,true);
    }
    ctx.restore();
  }
}
