'use strict';

const chapters=['黑岩前線','潮痕裂谷','熔灰荒原','虛空王座','迴音晶窟','日蝕樹冠'];
const invaders=loadModel('invaders');
const incantations=loadModel('incantations');
const invasion=[
  ['岩甲先鋒',2,'第 3 波起 · 前衛','正面減傷 55%。用土牌破甲，或從側面命中。'],
  ['潮汐投手',1,'第 6 波起 · 投擲','橙圈鎖定舊位置，水球錯時落地。見圈先橫移。'],
  ['裂縫祭司',3,'第 9 波起 · 支援','綠環蓄滿會為附近同伴加盾。蓄力時定身或打掉 12% 生命即可中斷。'],
  ['焚城甲蟲',0,'第 21 波起 · 自爆','接近正中城門或防禦工事後蓄力 1.8 秒。擊倒、擊退或定身阻止爆破。'],
  ['灰燼刀螳',0,'第 21 波起 · 突襲','沿兩翼交叉突進。見赤色預警可提前用控制牌攔截。'],
  ['深海歌妖',1,'第 21 波起 · 遠攻','向舊位置錯時三連射。等第一發鎖定後向同一側移動。'],
  ['風暴鴉后',3,'第 30 波首領','兩輪扇形風刃交錯。半血後第二輪加闊，留意翼尖蓄光。'],
  ['裂界巨神',2,'第 40 波首領','岩拳同時標出落石區及扇形彈道。半血後追加第二排落石。']
];
for(const [name,element,rank,tactics] of invasion) {
  enemySpecies.push({name,element,rank,tactics,art:'invaders'});
  enemyModels.push(invaders);
}
function stampInvader(id,x,y,size,lean=0){
  if(!invaders.naturalWidth)return;
  const w=invaders.width/4,h=invaders.height/2;
  ctx.save();ctx.translate(x,y);ctx.rotate(lean);
  ctx.drawImage(cleanSheet(invaders,4,2),(id%4)*w+5,Math.floor(id/4)*h+5,w-10,h-10,-size/2,-size/2,size,size);
  ctx.restore();
}
function campaignSkin(base,elite,ranged) {
  const w=game.wave+1,i=game.spawned;
  if(base===5 && w>=30)return w===30?12:13;
  if(elite)return base;
  if(w>=21){
    if(i%24===18)return 9;
    return [10,11,6,8,7,1,2,0][(i+game.wave)%8];
  }
  if(ranged)return base;
  if(w>=9 && i%13===8)return 8;
  if(w>=6 && i%9===3)return 7;
  if(w>=3 && i%8===2)return 6;
  return base;
}
function spawnBatch(){
  if(game.wave>=40)return frontierBatch();
  const opening=game.wave>=20 && game.spawned===0;
  if(opening){
    const gap=random(.39,.61);
    const lanes=[random(.055,.11),random(.23,gap-.15),random(gap+.15,.77),random(.89,.945)];
    shuffle(lanes);
    for(const lane of lanes)spawnEnemy(LEFT+(RIGHT-LEFT)*lane);
  }else if(game.wave>=10 && game.wave<20 && game.spawned%6===0 && !isRangedWave()){
    spawnEnemy(game.spawned%12===0?LEFT+65:RIGHT-65);
  }else spawnEnemy();
  // Trim quiet tails, never compress a dense push, boss entrance or telegraph.
  const clearLane=game.wave>=20 && game.enemies.length<=4 && !game.bullets.length &&
    !game.mortars.length && !game.volley.length && waves[game.wave].kind!=='boss' &&
    game.enemies.every(e=>e.y<WALL_TOP-160 && !e.prayer && !e.fuse);
  game.nextSpawn=game.time+(game.wave===0 && game.spawned<3?2.4:waves[game.wave].delay*(clearLane ? .8 : 1));
}
function enemyPower(e,cast){
  if(e.skin!==6 || e.broken)return 1;
  if(cast.weights[2]){e.broken=true;return 1;}
  return Math.abs(cast.origin.x-e.x)>Math.abs(cast.origin.y-e.y)?1:.45;
}
function siegeBehavior(e,blind,barrier,dt) {
  const t=game.time;
  if(e.skin===8){
    if(e.prayer && (blind || e.rootUntil>t || e.prayer.hp-e.hp>=e.maxHp*.12)){
      e.prayer=null;e.nextPrayer=t+4;soundscape.play('shard');
    }
    if(!blind && !(e.rootUntil>t) && !e.prayer && (e.nextPrayer??0)<=t){
      soundscape.creature(e,'charge');e.prayer={end:t+1.6,hp:e.hp};
    }
    if(e.prayer && t>=e.prayer.end){
      soundscape.play('block');
      for(const ally of game.enemies)if(ally!==e && ally.hp>0 && distance(ally,e)<145){
        ally.shield=Math.max(ally.shield||0,Math.round(ally.maxHp*.16));
      }
      e.prayer=null;e.nextPrayer=t+5;
    }
  }
  if(e.skin===10 && !(e.rootUntil>t) && !blind){
    if(!e.dashAt)e.dashAt=t+2;
    if(t>=e.dashAt && t<e.dashAt+.48){
      e.y=Math.min(barrier,e.y+90*dt);
      e.x=clamp(e.x+Math.sign(W/2-e.x)*dt*85,LEFT+14,RIGHT-14);
    }
  }
  if(e.skin!==9)return false;
  if(blind || e.rootUntil>t || (!contactFort(e) && (e.y<barrier-12 || !inGateMouth(e.x)))){
    e.fuse=null;return true;
  }
  if(e.fuse==null){e.fuse=t+1.8;soundscape.play('warning');soundscape.creature(e,'charge');}
  if(t>=e.fuse){
    const fort=nearestFort(e,85);
    if(fort)damageFort(fort,12);
    else gateHit(9,e);
    queueBattleSpell(e,e,'pair',0,1,false,83);
    soundscape.creature(e,'death');e.hp=0;rememberFall('enemy',e);
  }
  return true;
}
function drawEnemyIntent(e,t){
  if(e.phaseShift!=null && t-e.phaseShift<.65){
    const a=(t-e.phaseShift)/.65;
    magicVolume.eruption(1<<e.element,e.x,e.y,90,a,e.phase,9,true);
  }
  if(e.shield>0)ellipse(e.x,e.y-e.radius,e.radius*1.6,e.radius*1.85,'#8ffff338');
  if(e.skin===6 && !e.broken)ellipse(e.x,e.y+5,14,3,'#ebcd94');
  if(e.shot<(e.boss ? .72 : .55) && e.aimAngle!=null) {
    const size=e.boss?45:19;
    magicVolume.mist(1<<e.element,e.x,e.y-size*.39,size*1.37,t);
  }
  const statuses=[e.ember,e.chillUntil>t||e.mineSlowUntil>t,e.crackUntil>t,e.fusionBlindUntil>t,e.rootUntil>t];
  let pos=e.x-8;
  statuses.forEach((on,i)=>{
    if(!on)return;
    ellipse(pos,e.y+8,3.4,3.4,['#ff8355','#6acfff','#ffda7c','#d390ff','#a7ffcf'][i]);pos+=8;
  });
}
function drawHazards(e,t){
  if(e.prayer)warningRing(e,145,1-(e.prayer.end-t)/1.6,'#8bf7dd');
  if(e.fuse)warningRing(e,83,1-(e.fuse-t)/1.8);
  if(e.dashAt>t && e.dashAt-t<.7)warningRing(e,30,1-(e.dashAt-t)/.7);
}
function warningRing(p,r,u,color='#ff9941'){
  ctx.save();ctx.strokeStyle=color;ctx.lineWidth=2.5;
  ellipse(p.x,p.y,r,r,color+'1e');
  ctx.beginPath();ctx.arc(p.x,p.y,r,-Math.PI/2,-Math.PI/2+TAU*clamp(u,0,1));ctx.stroke();
  ctx.restore();
}
const bossFan=[-.36,-.24,-.12,0,.12,.24,.36],archerFan=[-.17,0,.17];
// Lock the displayed lanes for the whole wind-up, including a phase change mid-cast.
const splitFan=[-.51,-.38,-.25,-.12,.12,.25,.38,.51];
function bossPattern(e){return e.hp<e.maxHp*.5?splitFan:bossFan;}
function planVolley(e,angle){
  if(e.skin===7 || e.skin===13){
    const n=e.skin===7?2:e.hp<e.maxHp*.5?4:3;
    for(let i=0;i<n;i++)game.mortars.push({
      source:e,origin:{x:e.x,y:e.y},start:game.time,delay:.26*i,
      x:clamp(game.player.x+(i%2?-1:1)*Math.ceil(i/2)*85,LEFT,RIGHT),
      y:game.player.y,damage:e.boss?16:9,r:e.boss?39:32,element:e.element
    });
    if(e.skin===7)return [];
  }
  if(e.skin===11 || e.skin===12 || (game.wave>=30 && !e.pack && e.skin===1)){
    const count=e.skin===11?2:1;
    for(let i=1;i<=count;i++)game.volley.push({e,angle,due:game.time+i*.29});
  }
  if(e.boss)return e.lockedFan||bossPattern(e);
  if(e.captain || e.rare || (game.wave>=4 && !e.pack && e.skin===1))return archerFan;
  return [0];
}
function updateVolleys(){
  for(const v of game.volley){
    if(v.due>game.time || v.e.hp<=0 || blinded(v.e) || stunned(v.e))continue;
    attack(v.e,v.angle,v.e.boss ? (v.e.hp<v.e.maxHp*.5?[-.39,-.26,-.13,.13,.26,.39]:[-.22,-.08,.08,.22]):[0]);
  }
  game.volley=game.volley.filter(v=>v.due>game.time && v.e.hp>0);
  game.mortars=game.mortars.filter(b=>{
    if(game.time<b.start+b.delay+1.08)return true;
    soundscape.play('land',b.element);
    soundscape.play(b.element===1?'splash':'collapse');
    queueBattleSpell(b,b,'pair',b.element,1<<b.element,false,b.r).hostileShot=true;
    const fort=nearestFort(b,b.r);
    if(fort){
      shotEnd(fort,b.element,b.x-b.origin.x,b.y-b.origin.y,84);
      registerContact(fort,1<<b.element,false,null,true);damageFort(fort,b.damage);
    }else for(const actor of [game.player,...game.siege.clones])if(distance(b,actor)<b.r+12){
      shotEnd(actor,b.element,b.x-b.origin.x,b.y-b.origin.y,84);
      if(hurtActor(actor,b.damage,b.source))registerContact(actor,1<<b.element,false,null,true);
    }
    return false;
  });
}
function drawMortars(t){
  for(const b of game.mortars){
    const u=clamp((t-b.start-b.delay)/1.08,0,1);
    warningRing(b,b.r,u);
    if(!u)continue;
    const x=b.origin.x+(b.x-b.origin.x)*u,y=b.origin.y+(b.y-b.origin.y)*u-125*Math.sin(u*Math.PI);
    magicVolume.mist(1<<b.element,x,y,48,t);
    if(b.element===2)magicVolume.crystal(4,x,y,0,9,13,t*5,7);
  }
}
function enterChapter(){
  wallAim=null;
  game.transition={elapsed:0,chapter:game.wave/10};
  byId('skip-chapter').hidden=false;
  clearPointer();clearThumbAim();padAim=null;game.siege.placing=false;
  byId('action-rail').inert=byId('cards').inert=true;
  soundscape.quiet(true);
}
function advanceChapter(dt){
  const cut=game.transition;
  cut.elapsed+=dt;
  if(cut.elapsed>.78 && !cut.channelled && !cut.skip){
    cut.channelled=true;soundscape.play('charge',[0,1,0,3,2,1][cut.chapter]);
    soundscape.creature({skin:[0,8,12,13,25,37][cut.chapter],boss:true},'charge');
  }
  if(cut.elapsed>=2.55 && !cut.revealed){
    cut.revealed=true;
    swapScene(cut.chapter);
    soundscape.play('rift');
  }
  if(cut.elapsed>=4.8 || cut.skip){
    if(!cut.revealed)swapScene(cut.chapter);
    byId('skip-chapter').hidden=true;
    game.transition=null;
    byId('action-rail').inert=byId('cards').inert=false;
    game.nextSpawn=game.time;
    checkpoint.write();
    soundscape.quiet(false);
    showNotice(chapters[cut.chapter]+' · '+['','側翼裂口','多線夾攻','交錯彈陣','循晶脈截斷折射','看落影攔截滑翔隊'][cut.chapter],2);
  }
}
function drawChapter(){
  const {elapsed:t,chapter:i}=game.transition;
  const strength=Math.sin(Math.PI*t/4.8),quiet=matchReducedMotion.matches;
  ctx.save();
  ctx.fillStyle='rgba(10,4,24,'+strength*.78+')';ctx.fillRect(viewLeft,0,viewSpan,H);
  ctx.translate(W/2,260);
  if(!quiet){
    // The tide lifts horizontal strata, ash splits the land, the throne pulls in a spiral.
    // Clip the source and destination so rotating shards cannot lift masonry.
    const ground=Math.floor(WALL_TOP-62),sourceH=Math.floor(terrain.height*ground/H);
    ctx.save();ctx.beginPath();ctx.rect(-viewSpan/2,-260,viewSpan,ground);ctx.clip();
    const inward=Math.sin(Math.PI*clamp((t-.5)/3.85,0,1));
    for(let n=0;n<22;n++){
      const q=(n+.5)/22,delta=q-.5;
      ctx.save();ctx.globalAlpha=strength*.73;
      if(i===1 || i===5){
        const wave=Math.sin(6*q-t*3);
        ctx.translate(inward*wave*94,(ground*q-260)*(1-inward*.74));
        ctx.rotate(inward*.14*wave);
        ctx.drawImage(terrain,0,n*sourceH/22,terrain.width,sourceH/22,-viewSpan/2,-ground/44,viewSpan,ground/22+2);
      }else if(i===2 || i===4){
        const sign=n%2?1:-1;
        ctx.translate(delta*viewSpan*(1-inward*.76),inward*(118*sign+38*Math.sin(n*8+t)));
        ctx.rotate(inward*sign*.57);
        ctx.drawImage(terrain,n*terrain.width/22,0,terrain.width/22,sourceH,-viewSpan/44,-260,viewSpan/22+2,ground);
      }else{
        const theta=n*TAU/22,zoom=1-inward*(.35+.46*(n%3)/2);
        ctx.rotate(inward*(n%2?1:-1)*.83);
        ctx.scale(zoom,zoom);
        ctx.beginPath();ctx.moveTo(0,0);ctx.arc(0,0,viewSpan,theta,theta+TAU/22+.002);ctx.closePath();ctx.clip();
        ctx.drawImage(terrain,0,0,terrain.width,sourceH,-viewSpan/2,-260,viewSpan,ground);
      }
      ctx.restore();
    }
    ctx.restore();
  }
  const pulse=quiet?1:Math.min(1,t/.9)*(1+.17*Math.sin(Math.min(1,t/2.55)*Math.PI));
  ctx.globalAlpha=Math.min(1,(4.8-t)*2,t*2);
  if(i>=4)frontierStamp(i===4?25:37,0,0,240*pulse);
  else stampInvader([0,2,6,7][i],0,0,220*pulse,quiet?0:-.08*Math.sin(t*3));
  if(!quiet)magicVolume.eruption([0,10,7,15,4,10][i],0,0,254,clamp((t-.95)/3.3,0,1),i,9,true);
  ctx.textAlign='center';ctx.fillStyle='#ffe0a0';ctx.font='bold 35px serif';
  if(t>2.45)ctx.fillText(chapters[i],0,170);
  ctx.restore();
}
function stampEffect(tile,x,y,size,rotation=0){
  if(!incantations.naturalWidth)return;
  const w=incantations.width/4,h=incantations.height/4;
  ctx.save();ctx.translate(x,y);ctx.rotate(rotation);
  ctx.drawImage(cleanSheet(incantations,4,4,true),(tile%4)*w+6,Math.floor(tile/4)*h+6,w-12,h-12,-size/2,-size/2,size,size);
  ctx.restore();
}

function drawGroundLight(t){
  ctx.save();
  ctx.globalCompositeOperation='screen';
  // The right inner torch is on the fixed centre strip of the map.
  const extra=terrainLayout?.extra || 0;
  const y=WALL_TOP-27;
  for(const x of [107-extra,362-extra,896,1173+extra]){
    const r=54+4*Math.cos(t*7+x);
    const gradient=ctx.createRadialGradient(x,y,0,x,y,r);
    gradient.addColorStop(0,'#ffad5355');gradient.addColorStop(1,'#fa894400');
    ellipse(x,y,r,r,gradient);
  }
  ctx.restore();
}
