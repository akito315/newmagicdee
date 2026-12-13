'use strict';

// Append reward IDs to preserve old suspended three-choice offers.
const vaultArt=loadModel('treasury');
const newDevices=[
 ['relay','借位法陣','牌型',n=>'一對標記首名敵人的位置。下手三條從印記散射，射程 +'+(25*n)+'。'],
 ['loom','風眼織機','攔截',n=>'相連兩手主元素不同，在兩個瞄準點之間織風線，3 秒內擋 '+(1+n)+' 發普通敵彈。'],
 ['masks','晝夜雙面','牌型',n=>'單張或一對後接五張牌，向目標附近射出火、水兩彈，各造成 '+(10+5*n)+'% 波次威力。'],
 ['ouro','銜尾金環','控場',n=>'蛇結束時，在尾端 110 範圍拉回敵人 '+(30+n*10)+' 距離。全場天候除外。'],
 ['ash','不死鳥卵','守護',n=>'每章首次致命傷時浴火重生，保留 '+(10+5*n)+' HP，清除身邊 120 距離內的普通敵彈。'],
 ['glass','凝時沙漏','攔截',n=>'出同花時凍結場上普通敵彈 '+((5+n)/10)+' 秒。冷卻 6 秒。'],
 ['wing','踏風輪','移動',n=>'走滿 220 距離後，下一手牌沿走過的路徑發出震波，擊退附近敵人 '+(35+n*8)+'。'],
 ['codex','群星手札','牌型',n=>'連出三種不同牌型，向最靠城的三敵各降一星，造成 '+(16+n*5)+'% 波次威力後重新累積。'],
 ['pillar','熔心界碑','守城',n=>'出四條時在城前留下熔碑，4 秒內首名踏入的敵人引爆 100 範圍熔岩，造成 '+(28+n*8)+'% 波次威力。'],
 ['harp','月弦回音','回復',n=>'連續施放四種不同主元素，回復 1 MP 及 '+(3+n*2)+' HP，隨後重奏。'],
 ['thorn','荊棘王冠','控場',n=>'受傷時在自己前方 144 範圍生出荊棘，定身 '+((6+n*2)/10)+' 秒。冷卻 5 秒。'],
 ['bridge','雙塔金橋','守城',n=>'打出骷髏時在城牆前架金橋，4 秒內阻截 '+(2+n)+' 發普通敵彈。']
];
const treasuryRewards=newDevices.map(([id,name,family,describe],i)=>({
  name,family,describe,icon:32+i,available:()=>!game.devices.levels[id],
  apply:n=>{game.devices.levels[id]=n;}
}));
const treasuryGear=[
 ['bell','引路鈴杖','優先標出射程內蓄力敵人。3 秒內出牌覆蓋標記，打斷普通敵人起手。',{damage:7,interval:1.7,element:null}],
 ['pearl','回潮螺杖','水彈命中時回流一顆珍珠，每 4 顆回復 1 MP。',{damage:9,element:1}],
 ['vine','紅棘枝杖','普攻將地面敵人纏住 0.8 秒，若已被定身則追加一次荊刺。',{damage:11,element:2}],
 ['fork','雷鳴音叉','優先射程內的飛行怪。每第三擊放電，擊落飛行目標並傳至附近兩敵。',{damage:14,interval:1.9,element:null}],
 ['padded','蓄棉短襖','每波擋下首發普通敵彈。',{guard:1}],
 ['boots','霜羽靴','移速 +8%。急轉身時踏出冰痕，凍住城前最近一敵 1 秒。冷卻 4 秒。',{stride:.08}],
 ['cloak','蛻影披風','移動中擦身避彈，留下可引開瞄準、擋一發普通敵彈的殘影，持續 2 秒。冷卻 5 秒。',{guard:1}],
 ['plate','緋晶胸甲','減傷 2。每失去 20 HP 儲一枚紅晶，下手牌消耗紅晶，在落點擊退一圈敵人。',{guard:2}],
 ['compass','北辰羅盤','向正北左右 12° 內施放單張、一對或三條，射程延長 95。',{}],
 ['beetle','銀甲蟲戒','每第 5 手釋出甲蟲，修復最低耐久的塔 8 點。無受損塔則補城門 1 點。',{}],
 ['dice','雙焰骰','出一對時擲兩骰。每顆偶數骰點燃一敵，兩骰同點另回復 1 MP。',{}],
 ['watch','逆潮懷錶','滿 MP 時把每 3 點溢出的自然回魔化為一面護盾，抵擋一發普通敵彈。最多一面。',{}]
].map(([passive,name,effect,stats],i)=>({passive,name,effect,...stats,treasury:i+12,
  rarity:['普通','精良','稀有','史詩'][i%4],slot:['weapon','armor','charm'][Math.floor(i/4)]}));
gearCatalog.push(...treasuryGear);

function vaultImage(node,i){
  node.classList.add('treasury-art');
  node.style.backgroundPosition=(i%6)*20+'% '+Math.floor(i/6)*100/3+'%';
}
function rewardFamily(o){
  if(o.family)return o.family;
  if(['戰塔','炮塔','城防工事','城門補給站','戰地工箱'].includes(o.name))return '守城';
  if(['魔力泉源','護身藥囊','潮汐水印'].includes(o.name))return '回復';
  if(['聚能','法術連擊','透支稜鏡','棄火風箱'].includes(o.name))return '爆發';
  if(['三環消矢','蛇紋鐵尺','鎮石印','逆風羽印'].includes(o.name))return '控場';
  if(o.icon>=20&&o.icon<24)return '元素'+o.icon;
  return o.name;
}
// Existing shuffle breaks ties. Keep the recipe priority and rarity roll intact.
function nextChoice(options,eligible,partner,picks){
  if(partner>=0)return partner;
  const families=picks.map(p=>rewardFamily(rewards[p.id]));
  const recent=game.devices.recent||[];
  let best=-1,score=Infinity;
  options.forEach((o,i)=>{
    if(!eligible(o))return;
    const cost=(families.includes(rewardFamily(o))?4:0)+(recent.includes(o.name)?2:0)+
      (game.augments.some(a=>a.name===o.name)?.55:0);
    if(cost<score){score=cost;best=i;}
  });
  return best;
}
function equipmentChoice(pool,slot){
  const history=game.devices.gearHistory??={};
  const recent=history[slot]??=[];
  const fresh=pool.filter(o=>!recent.includes(o.name)&&o.name!==game.siege[slot]?.name);
  const choices=fresh.length?fresh:pool.filter(o=>o.name!==recent.at(-1));
  const bag=choices.length?choices:pool;
  const item=bag[Math.floor(runRandom()*bag.length)];
  recent.push(item.name);
  if(recent.length>5)recent.shift();
  return item;
}
function charging(e){
  return e.hp>0 && !e.part && (e.telegraph||e.aimAngle!=null||e.prayer||e.breachStart!=null||e.fuse!=null);
}
function relicEnemy(actor,gear,normal){
  const key=gear.weapon?.passive;
  if(key!=='bell'&&key!=='fork')return normal;
  return nearest(actor,game.enemies.filter(e=>key==='bell'?charging(e):airborne(e)),autoRange)||normal;
}
function weaponTrick(weapon,actor,e,power,source){
  const d=actor===game.player?game.devices:actor,t=game.time;
  switch(weapon.passive){
    case 'bell':
      if(charging(e)){e.bellUntil=t+3;soundscape.play('chime');}
      break;
    case 'pearl':
      d.pearls=((d.pearls||0)+1)%4;
      if(!d.pearls){actor.mana=Math.min(actor.mana+1,actor.maxMana);addSparks(actor.x,actor.y,'#75efff',7);}
      break;
    case 'vine':
      if(e.rootUntil>t)bolt(actor,e,weapon.damage*power,2,2,source);
      else holdRoot(e,.8);
      break;
    case 'fork':
      d.forkCount=((d.forkCount||0)+1)%3;
      if(!d.forkCount){
        const points=[actor,e,...nearbyEnemies(e,165,4).filter(q=>q!==e).slice(0,2)];
        for(const q of points.slice(1)){downEnemy(q,1.5*(q.boss?.35:1));bolt(actor,q,weapon.damage*power,3,null,source);}
        game.techEffect={kind:'arc',start:t,points:points.map(({x,y})=>({x,y}))};
      }break;
  }
}
function holdRoot(e,seconds){
  e.rootUntil=Math.max(e.rootUntil||0,game.time+seconds*controlScale(e)*(e.boss?.35:1));
}
function repel(e,amt){
  e.y=Math.max(24,e.y-amt*controlScale(e)*(e.boss?.35:1));
}
function relicBurst(point,m,r){
  const bursts=game.devices.bursts??=[];
  if(bursts.length>=16)bursts.shift();
  bursts.push({x:point.x,y:point.y,m,r,start:game.time});
}
function mendRelic(){
  const s=game.siege;
  const forts=s.role===3?s.towers.concat(s.units):s.towers;
  const fort=forts.filter(t=>t.hp>0&&t.hp<t.maxHp).sort((a,b)=>a.hp/a.maxHp-b.hp/b.maxHp)[0];
  if(fort){fort.hp=Math.min(fort.maxHp,fort.hp+8);relicBurst(fort,8,64);}
  else {game.gate=Math.min(100,game.gate+1);relicBurst({x:W/2,y:WALL_TOP},4,86);}
}
function relicMove(travelled,dx){
  const d=game.devices,p=game.player,t=game.time;
  if(d.levels.wing && travelled){
    const path=d.trail??=[];
    const q={x:p.x,y:WALL_TOP-28};
    if(!path.length||distance(path.at(-1),q)>15){
      path.push(q);if(path.length>16)path.shift();
    }
    d.miles=Math.min(220,(d.miles||0)+travelled);
  }
  if(game.siege.armor?.passive==='boots'&&Math.abs(dx)>.01){
    if(d.stepDir===-Math.sign(dx) && !(d.iceReady>t)){
      const e=nearest(p,game.enemies,210);
      if(e){d.iceReady=t+4;holdRoot(e,1);relicBurst(e,2,88);}
    }
    d.stepDir=Math.sign(dx);
  }
}
function relicHurt(taken){
  const d=game.devices,lv=d.levels,p=game.player,t=game.time;
  if(game.siege.armor?.passive==='plate'&&!d.crystal)d.blood=(d.blood||0)+taken;
  if(d.blood>=20){d.crystal=true;d.blood=0;relicBurst(p,1,77);}
  if(lv.thorn&&!(d.thornReady>t)){
    d.thornReady=t+5;
    const zone={x:p.x,y:WALL_TOP-45};
    for(const e of nearbyEnemies(zone,144))holdRoot(e,(6+lv.thorn*2)/10);
    relicBurst(zone,12,240);
  }
  const chapter=Math.floor(game.wave/10);
  if(lv.ash&&!p.hp&&d.reborn!==chapter){
    d.reborn=chapter;p.hp=Math.min(p.maxHp,10+5*lv.ash);
    for(const b of game.bullets)if(!b.source?.boss&&distance(b,p)<=120)b.spent=true;
    relicBurst(p,1,215);soundscape.play('summon');
  }
}
function checkDodge(b,x,y){
  const p=game.player,d=game.devices;
  if(game.siege.armor?.passive!=='cloak'||!p.moving||d.shadeReady>game.time||b.source?.boss)return;
  if(y<p.y&&b.y>=p.y&&Math.abs(b.x-p.x)<46){
    d.shade={x:p.x-Math.sign(p.x-b.x)*28,y:p.y-18,hp:1,end:game.time+2};
    d.shadeReady=game.time+5;
  }
}
function absorbShot(b){
  if(b.source?.boss)return false;
  const d=game.devices;
  if(game.siege.armor?.passive==='padded'&&d.savedWave!==game.wave)d.savedWave=game.wave;
  else if(game.siege.charm?.passive==='watch'&&d.guard)d.guard=false;
  else return false;
  soundscape.play('block');relicBurst(game.player,2,84);return true;
}
function overflowMana(dt){
  const d=game.devices,p=game.player;
  if(game.siege.charm?.passive!=='watch'||d.guard)return;
  d.overflow=(d.overflow||0)+dt*(p.moving?1:2)*(1+game.manaRegen+(game.siege.charm.regen||0));
  if(d.overflow>=.92*3){d.overflow=0;d.guard=true;relicBurst(p,2,75);}
}

function treasureCast(cast,type,cards){
  const d=game.devices,lv=d.levels,t=game.time,p=game.player;
  const {point,element,origin,angle,reach}=cast;
  const aim={x:point.x,y:point.y};
  const scale=ordinaryHealth()*game.power/100;
  const contact=()=>game.enemies.filter(e=>e.hp>0 && !e.part && spellOverlaps(cast,e));
  for(const e of game.enemies){
    if(!(e.bellUntil>t)||!spellOverlaps(cast,e)||e.captain||e.boss)continue;
    e.bellUntil=0;e.aimAngle=null;e.shot=Math.max(e.shot,1.5*controlScale(e));
    e.lockedFan=null;e.telegraph=null;e.nextArt=t+1.4*controlScale(e);
    if(e.prayer){e.prayer=null;e.nextPrayer=t+5;}
    if(e.breachStart!=null)interruptBreach(e);
    e.fuse=null;relicBurst(e,4,80);
  }
  if(lv.relay){
    d.portal=null;
    if(type==='pair'){
      const lead=contact().sort((a,b)=>distance(origin,a)-distance(origin,b))[0];
      if(lead)d.portal={x:lead.x,y:lead.y};
    }
  }
  if(lv.loom && d.previous && d.previous.element!==element && distance(d.previous,aim)>24){
    d.thread={a:d.previous,b:aim,end:t+3,charges:1+lv.loom};
  }
  if(lv.masks&&cards.length===5&&d.previous?.count<=2){
    const near=nearbyEnemies(aim,170,2);
    for(let i=0;i<2;i++){
      const e=near[i]||near[0];
      if(e?.hp>0){relicBurst(e,1<<i,75);strike(e,scale*(10+5*lv.masks)*(1+affinityFor(i,e)),elements[i].light,0,'晝夜雙面');}
    }
  }
  if(lv.ouro&&type==='straight'&&!fieldType(type,cards)){
    d.ring={x:origin.x+reach*Math.cos(angle),y:origin.y+reach*Math.sin(angle),at:t+.34};
  }
  if(lv.glass&&type==='flush'&&!(d.freezeReady>t)){
    d.freezeReady=t+6;
    for(const b of game.bullets)if(!b.source?.boss)b.freezeUntil=t+(5+lv.glass)/10;
    soundscape.play('shard');
  }
  if(lv.wing&&d.miles>=220){
    for(const e of game.enemies)if(d.trail.some(q=>distance(q,e)<92))repel(e,35+lv.wing*8);
    for(const q of d.trail.filter((_,i)=>i%3===0))relicBurst(q,8,89);
    d.miles=0;d.trail=[];
  }
  if(lv.codex){
    d.types??=[];
    if(d.types.includes(type))d.types=[];
    d.types.push(type);
    if(d.types.length===3){
      d.types=[];
      for(const e of game.enemies.filter(e=>e.hp>0).sort((a,b)=>b.y-a.y).slice(0,3)){
        relicBurst(e,15,96);strike(e,scale*(16+lv.codex*5),'#f7ccff',0,'群星手札');
      }
    }
  }
  if(lv.pillar&&type==='four')d.beacon={x:p.x,y:WALL_TOP-65,end:t+4};
  if(lv.harp){
    d.song??=[];
    if(d.song.includes(element))d.song=[];
    d.song.push(element);
    if(d.song.length===4){
      d.song=[];p.hp=Math.min(p.maxHp,p.hp+3+lv.harp*2);
      p.mana=Math.min(p.maxMana,p.mana+1);relicBurst(p,8,116);soundscape.play('harp');
    }
  }
  if(lv.bridge&&type==='house'){
    d.bridge={a:{x:Math.max(LEFT,p.x-177),y:WALL_TOP-29},b:{x:Math.min(RIGHT,p.x+177),y:WALL_TOP-29},end:t+4,charges:2+lv.bridge};
  }
  if(d.crystal&&game.siege.armor?.passive==='plate'){
    d.crystal=false;
    for(const e of nearbyEnemies(aim,132))repel(e,72);
    relicBurst(aim,1,180);
  }
  const charm=game.siege.charm?.passive;
  if(charm==='beetle'){
    d.beetle=((d.beetle||0)+1)%5;
    if(!d.beetle)mendRelic();
  }
  if(charm==='dice'&&type==='pair'){
    const rolls=[0,1].map(()=>Math.floor(runRandom()*6)+1);
    const victims=nearbyEnemies(aim,170,2);
    for(const r of rolls)if(r%2===0&&victims.length){
      const e=victims.shift();baseEffect(e,0,game.power);relicBurst(e,1,65);
    }
    if(rolls[0]===rolls[1])p.mana=Math.min(p.maxMana,p.mana+1);
    showNotice('雙焰骰　'+rolls.join(' · '),.86);
  }
  d.previous={...aim,element,count:cards.length};
}
function tickRelics(){
  const d=game.devices,t=game.time;
  if(d.bursts)d.bursts=d.bursts.filter(f=>t-f.start<.51);
  if(d.ring&&t>=d.ring.at){
    const p=d.ring;d.ring=null;
    for(const e of nearbyEnemies(p,110)){
      const amt=Math.min(1,(30+10*d.levels.ouro)*controlScale(e)*(e.boss?.35:1)/(distance(p,e)||1));
      e.x=clamp(e.x+(p.x-e.x)*amt,LEFT+e.radius,RIGHT-e.radius);
      e.y=clamp(e.y+(p.y-e.y)*amt,24,WALL_TOP-9);
    }
    relicBurst(p,8,174);
  }
  if(d.beacon?.end>t&&nearest(d.beacon,game.enemies,45)){
    const p=d.beacon;d.beacon=null;relicBurst(p,5,215);
    for(const e of nearbyEnemies(p,100)){
      markImpact(e,5);
      strike(e,ordinaryHealth()*game.power*(.28+.08*d.levels.pillar)*(1+maskAffinity(5,e)),'#ff9f54',0,'熔心界碑');
    }
  }
}
function paintRelics(t){
  const d=game.devices,p=game.player,calm=matchReducedMotion.matches;
  ctx.save();
  for(const f of d.bursts||[])crown(f.m,f.x,f.y,f.r,t-f.start);
  for(const s of [d.thread,d.bridge]){
    if(!s||s.end<=t||!s.charges)continue;
    const mask=s===d.thread?8:4;
    ctx.save();ctx.globalAlpha=Math.min(1,(s.end-t)*4);
    lineArt(s.a,s.b,'#100f27a6',6);
    lineArt(s.a,s.b,spellMaterials[mask].ink,2);
    for(const v of [s.a,s.b])magicVolume.crystal(mask,v.x,v.y,0,7,14,calm?0:t,3);
    const u=calm?.5:t*1.3%1;
    magicVolume.light(mask,s.a.x+(s.b.x-s.a.x)*u,s.a.y+(s.b.y-s.a.y)*u,24,.86);
    ctx.restore();
  }
  if(d.shade?.hp>0&&d.shade.end>t){
    ctx.save();ctx.globalAlpha=.52;
    drawMage({...p,x:d.shade.x,y:d.shade.y,moving:false},t);ctx.restore();
  }
  if(d.beacon?.end>t)magicVolume.crystal(5,d.beacon.x,d.beacon.y,0,14,26,t,6);
  if(d.portal){
    const q=d.portal;
    magicVolume.light(15,q.x,q.y,39,.67);
    for(let i=0;i<3;i++){
      const ang=(calm?0:t*1.7)+i*TAU/3;
      ctx.strokeStyle='#dfc1ff';ctx.lineWidth=2;ctx.beginPath();
      ctx.ellipse(q.x,q.y,23,13,0,ang,ang+1.67);ctx.stroke();
    }
  }
  for(const e of game.enemies)if(e.bellUntil>t){
    const y=e.y-e.radius*2.2;
    magicVolume.light(4,e.x,y,24,.8);
    polygon([[e.x-7,y-7],[e.x,y],[e.x+7,y-7]],'#ffe897');
  }
  if(d.guard&&game.siege.charm?.passive==='watch'||d.crystal&&game.siege.armor?.passive==='plate'){
    const mask=d.guard&&game.siege.charm?.passive==='watch'?2:1;
    magicVolume.crystal(mask,p.x+19,p.y-21,0,6,10,calm?0:t,3);
  }
  ctx.restore();
}
