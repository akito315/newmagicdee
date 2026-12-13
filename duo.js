'use strict';

// Appended to the original list so checkpointed offers retain their numeric IDs.
const duoRewards=[
  {name:'萬絲交響曲',legendaryOnly:true,icon:44,
    available:()=>game.siege.role===1&&!game.siege.symphony,
    describe:()=>'四具普通傀儡同時合擊，爆破後額外奏響四象共鳴，再造成一次 100% 範圍傷害。',
    apply:()=>{game.siege.symphony=true;}},
  {name:'無限魔雷陣',legendaryOnly:true,icon:45,
    available:()=>game.siege.role===2&&!game.siege.rebirth,
    describe:()=>'每枚地雷最後一爆有 35% 機率原地重生。新雷從未蓄力開始，每枚限一次。',
    apply:()=>{game.siege.rebirth=true;}}
];

const fusionRadius=300;
const fusionDelay=.18;
const fusionCooldown=()=>trained('encore')?1.5:2;
const fusionRange=()=>trained('link-span')?225:200;
const fusionChance=()=>trained('duet')?.35:.30;
const protecting=()=>game.siege.protectUntil>game.time;
const overdriven=u=>u.overdriveUntil>game.time;
const puppetReach=u=>puppetAttackRange+(overdriven(u)?100:0);
const puppetTempo=u=>1+(protecting()?.4:0)+(overdriven(u)?.5:0);

function adjustTempo(u){
  const tempo=puppetTempo(u);
  if((u.tempo||1)===tempo)return;
  // Keep progress towards the next shot when a buff starts or ends.
  if(u.next>game.time)u.next=game.time+(u.next-game.time)*(u.tempo||1)/tempo;
  u.tempo=tempo;
}

function defendWall(s){
  if(!(s.protectReady>game.time)){
    let count=0;
    for(const e of game.enemies){
      if(e.hp<=0||e.part||Math.abs(WALL_TOP-e.y)>150)continue;
      if(++count===5){
        s.protectUntil=game.time+5;
        s.protectReady=game.time+15;
        soundscape.play('chime');
        break;
      }
    }
  }
  for(const u of s.units)adjustTempo(u);
}

// Local density is only computed for the fire puppet, once per decision.
function puppetTarget(u,range,assigned){
  const candidates=game.enemies.filter(e=>e.hp>0&&distance(u,e)<=range);
  let best=null,bestScore=-Infinity;
  for(const e of candidates){
    const gap=distance(e,u);
    const urgent=e.breachStart!=null||e.fuse!=null||e.siegeTime!=null&&e.y>=WALL_TOP-100;
    let score=(urgent?50:0)+e.y/200-gap/range;
    if(isOrdinaryPuppet(u)){
      switch(u.element){
        case 0:{
          let cluster=0;
          for(const other of candidates)if(other!==e&&(e.x-other.x)**2+(e.y-other.y)**2<=85**2&&++cluster===8)break;
          score+=cluster*1.2;
          break;
        }
        case 1: score+=(e.speed||0)/15+(e.breacher||e.skin===10||e.dashAt>game.time?7:0);break;
        case 2: score+=Math.min(10,e.hp/ordinaryHealth())+(urgent||e.skin===9?6:0);break;
        case 3: score+=(e.shooter?6:0)+(airborne(e)?8:0);break;
      }
    }
    if(assigned.has(e))score-=e.hp<=ordinaryHealth()*.4?18:3;
    if(score>bestScore){best=e;bestScore=score;}
  }
  if(best)assigned.add(best);
  return best;
}

function guardSplash(e,power,mask,weights){
  if(!protecting())return;
  relicBurst(e,mask,108);
  for(const q of nearbyEnemies(e,72)){
    if(q===e)continue;
    markImpact(q,mask);
    strike(q,power*.25*(1+maskAffinity(mask,q,weights)),spellMaterials[mask].ink,0,'緊急護城');
  }
}

function startDuet(team,center,target,power,mask){
  const s=game.siege, origin={x:target.x,y:target.y};
  const base=power*(.4+.12*team.length)*(trained('chord')?1.15:1);
  const label='傀儡合擊・'+spellMaterials[mask].name;
  const event=queueBattleSpell(center,origin,'triple',team[0].element,mask,false,54);
  event.contributors=team.map(u=>({x:u.x,y:u.y-10,element:u.element,aspect:u.aspect}));
  markImpact(target,mask);
  strike(target,base*1.5*(1+maskAffinity(mask,target)),spellMaterials[mask].ink,.35,label);
  // A fixed contact point survives the first victim's death or displacement.
  const waves=s.duetWaves??=[];
  waves.push({...origin,mask,base,label,at:game.time+fusionDelay});
  if(team.length===4&&s.symphony)waves.push({...origin,mask:15,base,label:'萬絲交響曲',at:game.time+fusionDelay+.40,encore:true});
}

function burstDuets(s){
  if(!s.duetWaves?.length)return;
  s.duetWaves=s.duetWaves.filter(w=>{
    if(game.time<w.at)return true;
    soundscape.play(w.encore?'harp':'release',2);
    // Keep secondary damage out of the combo counter and never invoke another duet.
    for(const e of nearbyEnemies(w,fusionRadius)){
      const damage=w.base*(1+maskAffinity(w.mask,e));
      markImpact(e,w.mask);
      strike(e,damage,spellMaterials[w.mask].ink,0,w.label);
      if(e.hp>0)applyFusion(w.mask,e,w);
    }
    addDuoFx('chorus',w,{mask:w.mask,encore:w.encore});
    return false;
  });
}

// Rival. Raw charge capacity is unchanged. A phase refill can temporarily exceed it.
const rivalGuard=Object.freeze({
  maxPercent:35,perSecond:14,perBlast:4,decayDelay:14,phaseSeconds:3,phaseCooldown:45
});
const phaseActive=()=>game.siege.role===2&&game.siege.phaseEnd>game.time;
const feedbackCap=(player=game.player)=>player.maxHp*rivalGuard.maxPercent/100;
const trapRates=[1.5,1.35,1.2,1.05];

function restoreRivalGuard(state){
  const s=state.siege;
  if(s.role!==2)return;
  if(s.shield>0)s.shield=Math.min(s.shield,feedbackCap(state.player));
  // 0.6c saved only timestamps. Count each as up to one full grant until it expires.
  if(s.feedbackPulses)s.feedbackPulses=s.feedbackPulses.map(pulse=>
    typeof pulse==='number'?{at:pulse,amount:4}:pulse);
  // Recover the original activation time. Reloading must not restart the phase.
  if(s.phaseEnd>state.time&&Number.isFinite(s.phaseReady)){
    const started=s.phaseReady-rivalGuard.phaseCooldown;
    s.phaseEnd=Math.min(s.phaseEnd,started+rivalGuard.phaseSeconds);
  }
}

function checkPhase(){
  const s=game.siege,p=game.player;
  if(s.role!==2||p.hp<=0||p.hp>=p.maxHp*.25||s.phaseReady>game.time)return;
  s.phaseEnd=game.time+rivalGuard.phaseSeconds;
  s.phaseReady=game.time+rivalGuard.phaseCooldown;
  s.deployCharges=6;
  s.cloneReady=s.skillStartedAt=0;
  soundscape.play('phase');
  addDuoFx('phase',p);
}
function feedback(){
  const s=game.siege,t=game.time;
  s.lastFeedback=t;
  // Count actual gains in a rolling second, even when a hit spends shield in between.
  const pulses=(s.feedbackPulses||[]).filter(pulse=>t-pulse.at<1-1e-8);
  s.feedbackPulses=pulses;
  const used=pulses.reduce((total,pulse)=>total+pulse.amount,0);
  const current=s.shield||0;
  const amount=Math.min(rivalGuard.perBlast,rivalGuard.perSecond-used,feedbackCap()-current);
  if(amount<=0)return;
  pulses.push({at:t,amount});
  s.shield=current+amount;
}
function useFeedback(damage){
  const s=game.siege;
  if(s.role!==2||!s.shield)return damage;
  const used=Math.min(damage,s.shield);
  s.shield-=used;
  s.shieldHit=game.time;
  soundscape.play('block');
  return damage-used;
}
function tickDuo(dt){
  const s=game.siege;
  if(s.duoFx?.length)s.duoFx=s.duoFx.filter(f=>game.time-f.start<.82);
  if(s.role===1){
    burstDuets(s);
    defendWall(s);
  }
  if(s.role===2){
    checkPhase();
    if(s.shield>0){
      const decay=clamp(game.time-s.lastFeedback-rivalGuard.decayDelay,0,dt);
      s.shield=Math.max(0,Math.min(s.shield,feedbackCap())-4*decay);
    }
  }
}

// Reserve the entire chain before another trigger can claim one of its links.
// Subsequent detonations use each mine's own enchantment, radius and blast count.
function linkMines(first){
  const s=game.siege,seen=new Set([first]);
  let from=first;
  for(let i=1;i<trapRates.length;i++){
    let next=null,gap=180;
    for(const trap of s.units){
      if(seen.has(trap)||trap.flight||trap.link||game.time<trap.rearmAt||!mineCharged(trap))continue;
      const d=distance(from,trap);
      if(d<=gap){next=trap;gap=d;}
    }
    if(!next)break;
    seen.add(next);
    next.link={x:from.x,y:from.y,index:i,at:game.time+.14*i};
    from=next;
  }
}
function finishMine(trap){
  const s=game.siege;
  rememberFall('trap',trap);
  s.units=s.units.filter(q=>q!==trap);
  if(!s.rebirth||trap.rebuilt||runRandom()>=.35)return;
  const {x,y,element,aspect}=trap;
  s.units.push({x,y,element,aspect,boost:1,size:46,blastBonus:0,blastsUsed:0,
    placed:game.time,landedAt:game.time,rebuilt:true});
  s.landings.push({x,y,start:game.time});
  addDuoFx('birth',trap);
  soundscape.play('summon');
}
function mineBlocks(trap){
  return !!trap.spellMask&&!trap.flight&&!(game.time<trap.rearmAt)&&
    (trap.intercepts||0)<2&&mineCharged(trap);
}
function interceptAt(point,trap){
  trap.intercepts=(trap.intercepts||0)+1;
  addDuoFx('parry',point,{dx:trap.x-point.x,dy:trap.y-point.y});
  soundscape.play('block');
}
function addDuoFx(kind,p,options={}){
  const effects=game.siege.duoFx??=[];
  if(effects.length>=24)effects.shift();
  effects.push({kind,x:p.x,y:p.y,start:game.time,...options});
}

// Keep gameplay events independent of the budget for contact sparks and spell sprites.
const filament=['#ff5328','#57dbff','#ffbb4c','#52ffba'];
function threadInk(u){
  return isOrdinaryPuppet(u)?filament[u.element]:spellMaterials[u.aspect].ink;
}
function paintPuppetCore(u,time,dx,dy,size){
  const calm=matchReducedMotion.matches,hot=overdriven(u);
  const color=threadInk(u),k=calm?1:.8+.2*Math.sin(8*time+u.element);
  const x=dx*size*.08,y=size*(-.5+dy*.055);
  ctx.save();ctx.globalCompositeOperation='screen';
  const aura=ctx.createRadialGradient(x,y,1,x,y,size*.36);
  aura.addColorStop(0,'#fff');aura.addColorStop(.22,color);aura.addColorStop(1,color+'00');
  ctx.globalAlpha*=k;
  ellipse(x,y,size*.36,size*.36,aura);
  polygon([[x,y-6],[x+3,y],[x,y+6],[x-3,y]],'#fffbed',color);
  ctx.lineWidth=1.4;ctx.strokeStyle=color;
  for(const sign of [-1,1]){
    ctx.beginPath();ctx.moveTo(x+sign*3,y);
    ctx.lineTo(x+sign*8,y+4);ctx.lineTo(x+sign*12,y-3);ctx.stroke();
    if(hot){
      const a=(calm?0:time*4)+(sign>0?0:Math.PI);
      ctx.beginPath();ctx.ellipse(0,-size*.48,size*.39,9,.22,a,a+2.3);ctx.stroke();
    }
  }
  ctx.restore();
}
function paintMineSignal(u,time){
  if(u.link){
    const v=clamp(1-(u.link.at-time)/.14,0,1);
    if(v>0){
      const x=u.link.x+(u.x-u.link.x)*v,y=u.link.y+(u.y-u.link.y)*v;
      ctx.save();ctx.globalCompositeOperation='screen';
      ctx.beginPath();ctx.moveTo(u.link.x,u.link.y);
      ctx.quadraticCurveTo((x+u.link.x)/2,(y+u.link.y)/2-18,x,y);
      ctx.strokeStyle='#ad64ec';ctx.lineWidth=4;ctx.stroke();
      ctx.strokeStyle='#ffedbd';ctx.lineWidth=1.3;ctx.stroke();
      magicVolume.light(15,x,y,23,.9);ctx.restore();
    }
  }
  if(mineBlocks(u)){
    for(let i=u.intercepts||0;i<2;i++){
      const x=u.x+(i?6:-6),y=u.y-24;
      polygon([[x,y-4],[x+3,y],[x,y+4],[x-3,y]],'#f7e3ff','#a045f3');
    }
  }
}
function voidCell(x,y,bend,r,alpha){
  ctx.save();ctx.translate(x,y);ctx.rotate(bend);
  ctx.globalAlpha*=alpha;
  ctx.lineWidth=1.35;
  const sheen=ctx.createLinearGradient(-r,0,r,0);
  sheen.addColorStop(0,'#fff5ff');sheen.addColorStop(.5,'#a769fd');sheen.addColorStop(1,'#76eaff');
  ctx.strokeStyle=sheen;ctx.fillStyle='#8548ed44';
  ctx.beginPath();
  for(let i=0;i<6;i++)ctx.lineTo(Math.cos(i*TAU/6)*r,Math.sin(i*TAU/6)*r);
  ctx.closePath();ctx.fill();ctx.stroke();ctx.restore();
}
function paintRival(time){
  const p=game.player,s=game.siege,phase=phaseActive(),calm=matchReducedMotion.matches;
  if(s.role!==2||(!s.shield&&!phase&&!(time-s.shieldHit<.28)))return;
  ctx.save();ctx.translate(p.x,p.y-16);ctx.globalCompositeOperation='screen';
  const flash=clamp(1-(time-(s.shieldHit??-5))/.28,0,1);
  const drift=calm?0:time*.85;
  if(phase){
    magicVolume.light(15,0,-4,52,.58);
    for(let i=0;i<6;i++){
      const a=i*TAU/6+drift;
      magicVolume.crystal(15,30*Math.sin(a),24+10*Math.cos(a),0,3,8+3*Math.cos(a),a);
    }
    ctx.beginPath();ctx.ellipse(0,23,34,12,0,-Math.PI/2,-Math.PI/2+TAU*clamp((s.phaseEnd-time)/rivalGuard.phaseSeconds,0,1));
    ctx.strokeStyle='#e7bfff';ctx.lineWidth=2;ctx.stroke();
  }
  if(s.shield||flash){
    const gain=(s.shield||0)/feedbackCap();
    const sheen=ctx.createRadialGradient(0,0,15,0,0,37);
    sheen.addColorStop(0,'#8346ff00');sheen.addColorStop(.85,'#9351ff52');sheen.addColorStop(1,'#b6cfff09');
    ellipse(0,0,31,37,sheen);
    for(let i=0;i<10;i++){
      const a=drift+i*TAU/10;
      voidCell(Math.sin(a)*28,Math.cos(a)*33,-a,6+2*flash,.16+.42*gain+.4*flash);
    }
  }
  ctx.restore();
}
function paintDuoFx(time){
  const calm=matchReducedMotion.matches;
  for(const f of game.siege.duoFx||[]){
    const age=time-f.start,m=f.mask||15,t=clamp(age/.77,0,1);
    if(t>=1||age<0)continue;
    ctx.save();ctx.translate(f.x,f.y);ctx.globalCompositeOperation='screen';
    ctx.globalAlpha*=(1-t)**1.2;
    if(f.kind==='chorus'){
      // Burst from a fixed point. A faint broken perimeter marks actual coverage on impact.
      const radius=fusionRadius,swelling=calm?1:1-(1-t)**7;
      const ink=spellMaterials[m].ink;
      const wash=ctx.createRadialGradient(0,0,6,0,0,radius);
      wash.addColorStop(0,ink+'77');wash.addColorStop(.53,ink+'17');
      wash.addColorStop(.92,ink+'08');wash.addColorStop(1,ink+'00');
      ellipse(0,0,radius,radius,wash);
      crown(m,0,0,265,age,.82);
      ctx.strokeStyle=ink;ctx.lineWidth=1.3;ctx.setLineDash([18,12,3,12]);
      ctx.beginPath();ctx.arc(0,0,radius,0,TAU);ctx.stroke();ctx.setLineDash([]);
      const count=calm?6:14;
      for(let i=0;i<count;i++){
        const a=TAU*i/count+f.start;
        const mask=f.encore?1<<(i%4):m;
        const r=radius*swelling*(.93+.07*Math.sin(i*5.8+t*6));
        ctx.strokeStyle=spellMaterials[mask].ink;ctx.lineWidth=3*(1-t);
        ctx.beginPath();ctx.arc(0,0,r,a,a+TAU*.8/count);ctx.stroke();
        const x=Math.cos(a)*r,y=Math.sin(a)*r;
        materialStamp(spellMaterials[mask].tile,x,y,48+22*Math.sin(i*3),67,a+Math.PI/2,2,i+t*5,t);
        if(f.encore)magicVolume.crystal(mask,x,y,0,8,46*(1-t),a+t*2);
      }
    }else if(f.kind==='parry'){
      ctx.rotate(Math.atan2(f.dy,f.dx));magicVolume.light(15,0,0,33,.92);
      voidCell(0,0,0,14+12*t,1);
      for(const sign of [-1,1])voidCell(5,sign*(18+12*t),0,9+6*t,.72);
    }else{
      magicVolume.light(m,0,0,58,.86);
      if(f.kind==='birth')materialStamp(14,0,-8,74,60,t,0,0,t);
      else for(let i=0;i<8;i++){
        const a=i*TAU/8+(calm?0:t*2);
        magicVolume.crystal(m,38*Math.cos(a),13*Math.sin(a),t*55,5,19,a);
      }
    }
    ctx.restore();
  }
}

function duoHud(s){
  const badge=byId('void-shield');
  const hp=s.role===2?Math.ceil(s.shield||0):0;
  badge.hidden=!hp;
  if(hp){
    badge.textContent=hp;
    badge.style.setProperty('--guard-fill',100*s.shield/feedbackCap()+'%');
    badge.setAttribute('aria-label','虛空護盾 '+hp);
  }
  const status=byId('kit-state');
  const remaining=s.role===1?s.protectUntil-game.time:s.role===2?s.phaseEnd-game.time:0;
  status.hidden=!(remaining>0);
  if(remaining>0)status.textContent=(s.role===1?'護城 ':'虛化 ')+Math.ceil(remaining)+'s';
}
