'use strict';

function loadModel(name) {
  const image = new Image();
  image.src = 'assets/'+name+'.webp?v=0.2h';
  return image;
}

const enemySpecies = [
  {art:'raider', name:'哥布林突襲兵', element:2, rank:'步兵', tactics:'第 4 波起，金色箭嘴標記側翼破城兵。到牆前橙圈蓄滿會重擊。蓄力時打掉 15% 最大生命、定身、致盲或推離防線可打斷。'},
  {art:'archer', name:'骷髏弓手', element:0, rank:'射手', tactics:'瞄準後射出一箭。見到金色瞄準線先橫移，可以引佢射向舊位置。'},
  {art:'void-bat', name:'裂縫翼獸', element:3, rank:'飛行近戰', tactics:'沿戰場飛近防線，貼身攻擊工事。趁佢同前排聚埋，用範圍牌型一齊打。'},
  {art:'void-wolf', name:'霜脊魔狼', element:1, rank:'稀有敵人', tactics:'向目標散射三發，第 3 波起每隔 5 波擊倒可揀增幅。拉開距離，從兩發之間穿過。'},
  {art:'siege-ogre', name:'裂縫守衛', element:2, rank:'第 5、15、25、35 波小王', tactics:'以三發扇形彈幕掩護攻城。佢耐打，可以先清走兩翼敵人，留空位避彈。'},
  {art:'overlord', name:'裂縫領主', element:3, rank:'第 10、20 波首領', tactics:'連成七線嘅彈幕覆蓋城牆。橫移避開正前方，再用弱點元素集中攻擊。'},
];
const enemyModels = enemySpecies.map(species => loadModel(species.art));
const towerModel = loadModel('watchtower');
const trapModel = loadModel('rune-snare');
const lootModel = loadModel('loot-relics');
const relicModel = loadModel('reliquary');
const emplacementModel = loadModel('emplacements');

function gearCell(item) {
  item = item.base || item;
  if(item.treasury!==undefined)return item.treasury;
  if (item.relicCell !== undefined) return item.relicCell;
  return item.name===legendaryWeapon.name?13:gearCatalog.findIndex(o=>o.name===item.name);
}

function setGearArt(node,item) {
  const id=item ? gearCell(item) : -1;
  node.classList.toggle('gear-art',id>=0);
  const relic = item?.relicCell !== undefined;
  node.classList.toggle('relic-art',relic);
  node.classList.remove('treasury-art');
  if(item?.treasury!==undefined)return vaultImage(node,item.treasury);
  node.style.backgroundPosition=id>=0 ? (id%4*100/3)+'% '+(Math.floor(id/4)*100/(relic ? 5 : 3))+'%' : '';
}

// Side appendages pivot at the shoulder. Normalised coordinates refer to invaders.webp.
function invaderPose(enemy,size,time,cycle,windup,recoil,attackAge){
  const id=enemy.skin-6;
  const progress=enemy.aimAngle==null?0:clamp(1-enemy.shot/.55,0,1);
  const thrust=attackAge>=0&&attackAge<.27?Math.sin(Math.PI*attackAge/.27):0;
  const casting=progress>0 || !!enemy.prayer;
  const phase=enemy.hp<enemy.maxHp*.5;
  const flap=Math.sin(time*(phase?6.3:4.2)+enemy.phase);
  const stride=Math.sin(cycle*TAU);
  const joint=[.22,.21,.235,.285,.195,.21,.19,.24][id];
  const y=[-.03,-.07,-.10,.1,-.03,-.08,-.12,.02][id];
  const lead=casting?Math.max(progress,.56):windup;
  const reach=lead*.33-(thrust+recoil)*.28;
  const drift=id===6?.13*flap:id===5?.055*flap:.047*stride;
  const tilt=id===1?.65:1;
  ctx.save();ctx.translate(0,-size*.40);
  const segment=(side)=>{
    const x=side*joint*size;
    ctx.save();
    if(side){
      ctx.translate(x,y*size);ctx.rotate(-side*(reach*tilt+drift));ctx.translate(-x,-y*size);
    }
    ctx.beginPath();
    if(side)ctx.rect(x-side*size*.022,-size*.55,side*size*.53,size*1.1);
    else ctx.rect(-joint*size,-size*.55,joint*size*2,size*1.1);
    ctx.clip();
    stampInvader(id,0,0,size);
    ctx.restore();
  };
  if(id===6||id===5){segment(-1);segment(1);segment(0);}
  else {segment(0);segment(-1);segment(1);}
  if(casting||thrust){
    const el=1<<enemy.element;
    const glow=size*(.12+lead*.23+.08*thrust);
    const sides=id===1||id===2?[1]:[-1,1];
    for(const sign of sides){
      const x=sign*size*(id===7?.25:.34);
      const h=id===1||id===2?-.28:id===6?-.19:.21;
      magicVolume.mist(el,x,size*(h-reach*.28),glow,time);
    }
  }
  ctx.restore();
}

function drawEnemyBody(enemy,time) {
  if(enemy.skin>=14 || isWinged(enemy.skin))return frontierBody(enemy,time);
  const phase = enemy.phase || 0;
  const stride = enemy.stride ?? phase;
  const attackAge = time-(enemy.attackedAt ?? -10);
  const preparing = enemy.aimAngle != null ||
    (enemy.siegeTime != null && enemy.siegeTime>time && enemy.siegeTime-time<.3);
  const gateLead = enemy.siegingGate && enemy.siegeTime != null ? enemy.siegeTime-time : Infinity;
  const windup = gateLead > 0 && gateLead < .48 ? 1-gateLead/.48 : 0;
  const contactAge = time-(enemy.gateImpactAt ?? -10);
  const recoil = contactAge >= 0 && contactAge < .32 ? (1-contactAge/.32)**2 : 0;
  const hovering = (enemy.skin===2 || enemy.skin===12) && !(enemy.rootUntil>time);
  const cycle = hovering ? time*2+phase : stride;
  let frame = Math.floor(cycle*4)%4;
  if (preparing || windup>0) frame=4;
  if (attackAge<.3) frame=5;
  if (enemy.flash>.045 && !windup && !recoil) frame=6;
  const reduced=matchReducedMotion.matches;
  const thrust=attackAge>=0 && attackAge<.3 ? Math.sin(Math.PI*attackAge/.3) : 0;
  const lift=hovering ? 2.5*Math.sin(cycle*Math.PI*2) : 0;
  const radius=enemy.radius;
  ctx.save();
  ctx.translate(enemy.x,enemy.y);
  ctx.scale(modelScale*enemyZoom(enemy),modelScale*enemyZoom(enemy));
  ellipse(0,radius*.7,radius*(hovering ? .78 : 1.05),radius*.36,'#09071198');
  ctx.translate(0,radius*.7);
  if (!reduced) {
    const reach = enemy.boss ? .85 : .65;
    ctx.translate(0,lift+radius*(thrust*.13-windup*.38+recoil*reach));
    ctx.rotate((enemy.phase%2<1 ? 1 : -1)*(.15*windup-.11*recoil));
    const compress=preparing ? .045 : -thrust*.04;
    ctx.scale(1+compress,1-compress);
    if(enemy.flash>.045) ctx.rotate((enemy.flash/.13)*-.07);
  }
  const size=radius*4.15;
  const model=enemyModels[enemy.skin ?? 0];
  if(enemy.skin>=6){
    const stride=hovering?0:Math.sin(cycle*6);
    if(reduced)stampInvader(enemy.skin-6,0,-size*.40,size*.86);
    else {
      ctx.translate(0,stride*1.8);
      if(preparing || windup || thrust || recoil || enemy.prayer || [10,11,12,13].includes(enemy.skin))
        invaderPose(enemy,size*.90,time,cycle,windup,recoil,attackAge);
      else stampInvader(enemy.skin-6,0,-size*.4,size*.90,stride*.04);
    }
  }else if (model.naturalWidth) atlasStamp(model,frame,0,-size*.47,size);
  else atlasStamp(creatureArt,enemy.skin ?? 0,0,-radius, radius*3.5);
  ctx.restore();
}

function drawWatchtower(tower,time) {
  const age=time-(tower.firedAt ?? -5);
  let frame=0;
  if (tower.aiming && tower.next-time<.35) frame=tower.next-time<.16 ? 2 : 1;
  if (age<.28) frame=age<.1 ? 3 : 4;
  if (time-(tower.hitAt ?? -5)<.2) frame=5;
  atlasStamp(towerModel,frame,tower.x,tower.y-12,58);
}

function rememberFall(kind,unit) {
  const falls=game.siege.falls;
  if(falls.length>=28) falls.shift();
  falls.push({kind,unit:{...unit},start:game.time});
}

function drawFalls(time) {
  for(const fall of game.siege.falls) {
    const t=clamp((time-fall.start)/.6,0,1);
    const u=fall.unit;
    ctx.save();
    ctx.globalAlpha=1-Math.pow(t,2);
    if(fall.kind==='enemy') {
      const frame=t<.18 ? 6 : 7;
      if(u.skin>=14 || isWinged(u.skin))frontierBody(u,time,t);
      else if(u.skin>=6)stampInvader(u.skin-6,u.x,u.y-u.radius,u.radius*3.5*modelScale*enemyZoom(u),t*.9);
      else atlasStamp(enemyModels[u.skin ?? 0],frame,u.x,u.y-u.radius*1.25*modelScale+t*3,u.radius*4.15*modelScale*enemyZoom(u),t*.06);
    } else if(fall.kind==='trap') {
      atlasStamp(trapModel,t<.32?6:7,u.x,u.y,45+t*24);
    } else if(fall.kind==='tower') {
      atlasStamp(towerModel,t<.38?6:7,u.x,u.y-11+t*4,58);
    } else if(t>.48 && emplacementModel.naturalWidth) {
      atlasStamp(emplacementModel,fall.kind==='cannon' ? 1 : 3,u.x,u.y-6,54);
    } else {
      ctx.translate(u.x,u.y+5);
      ctx.rotate(t*(u.bearing>0?1:-1)*.82);
      ctx.scale(1,1-.6*t);
      drawTurret({...u,x:0,y:-5},fall.kind==='cannon',time);
    }
    ctx.restore();
  }
}

function drawLoot(drop,time) {
  const x=drop.x,y=drop.y;
  const size=(drop.gear ? 32 : 16)*Math.min(1.25,modelScale);
  const lift=Math.sin(Math.min(1,drop.age/.35)*Math.PI)*8+2*Math.sin(time*5+x*.01);
  const id=drop.gear ? gearCell(drop.gear) : drop.reward || !drop.gold ? 15 : 14;
  if (drop.flight) {
    // A breathing halo and small glints identify loot against hostile projectiles.
    ctx.save();
    const glow=ctx.createRadialGradient(x,y-8,0,x,y-8,size);
    glow.addColorStop(0,'#fff3c46b');
    glow.addColorStop(.5,'#80e8c12f');
    glow.addColorStop(1,'#80e8c100');
    ellipse(x,y-8,size,size,glow);
    for (let i=0;i<3;i++) {
      const a=time*3+i*TAU/3;
      const gx=x+Math.cos(a)*size*.68, gy=y-8+Math.sin(a)*size*.46;
      polygon([[gx,gy-3],[gx+1.4,gy],[gx,gy+3],[gx-1.4,gy]],'#fff3cf');
    }
    ctx.restore();
  } else ellipse(x,y+4,size*.34,3,'#13121ba0');
  if(drop.gear){
    ctx.strokeStyle=gearColors[drop.gear.rarity];
    ctx.beginPath();ctx.ellipse(x,y+3,12,4,0,0,Math.PI*2);ctx.stroke();
  }
  if(drop.gear?.treasury!==undefined){
    if(vaultArt.naturalWidth)ctx.drawImage(vaultArt,id%6*256,Math.floor(id/6)*256,256,256,x-size/2,y-7-lift-size/2,size,size);
    return;
  }
  atlasStamp(drop.gear?.relicCell !== undefined ? relicModel : lootModel,Math.max(0,id),x,y-7-lift,size,.065*Math.sin(time*4+x));
}

function drawHostileShot(b,time) {
  ctx.save();
  ctx.translate(b.x,b.y);
  ctx.rotate(Math.atan2(b.vy,b.vx));
  if(incantations.naturalWidth){
    const el=b.element??0;
    magicVolume.mist(1<<el,-b.r*1.95,0,b.r*7.3,time);
    if(el===2)magicVolume.crystal(4,-7,0,0,4,5,time*8,-7);
    else if(el===3)for(const side of [-1,1])polygon([[0,0],[-14,side*8],[-8,side*2]],'#b3ffdd');
    else if(el===1)ellipse(-9,0,8,2.8,'#83e1ff');
    ellipse(0,0,b.r+1,b.r+1,'#421625');ellipse(0,0,b.r,b.r,'#ff944e');
    ellipse(0,0,b.r*.65,b.r*.65,'#fff6cb');ctx.restore();return;
  }
  // A dark outline keeps the warm tracer visible over bright friendly spells.
  ctx.lineCap='round';
  ctx.beginPath();
  ctx.moveTo(-23,0);ctx.lineTo(0,0);
  ctx.strokeStyle='#46182e';ctx.lineWidth=b.r+4;ctx.stroke();
  ctx.strokeStyle='#ff9852';ctx.lineWidth=3;ctx.stroke();
  if (b.skin===1) {
    ctx.strokeStyle='#fff0bc';ctx.lineWidth=2;
    ctx.beginPath();ctx.moveTo(-16,0);ctx.lineTo(0,0);ctx.stroke();
    polygon([[2,0],[-6,-4],[-4,0],[-6,4]],'#fff3cd');
    polygon([[-16,-3],[-10,0],[-16,3],[-13,0]],'#bf685b');
  } else {
    const element=b.skin===4 ? 2 : b.skin===3 ? 1 : 0;
    drawMagicStamp(element,1,-7,0,b.r*5,0);
    if(b.skin===5) {
      ctx.strokeStyle='#dc8aff';ctx.lineWidth=1.4;ctx.beginPath();
      ctx.ellipse(-2,0,7,4,time*5,0,Math.PI*2);ctx.stroke();
    }
  }
  ellipse(0,0,b.r+2,b.r+2,'#ff6a3940');
  ellipse(0,0,b.r,b.r,'#ff915c');
  ellipse(0,0,b.r*.55,b.r*.55,'#fff4c7');
  ctx.restore();
}
