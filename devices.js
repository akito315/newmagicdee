'use strict';

const deviceDesigns = [
  ['fireSeal','焰芯火漆',n=>'火印牌命中落點附近一敵，灼燒 '+(2+n)+' 秒。'],
  ['waterSeal','潮汐水印',n=>'打出水印牌回復 '+(2+n)+' HP。'],
  ['earthSeal','鎮石印',n=>'土印牌令落點附近一敵定身 '+((5+n)/5)+' 秒。'],
  ['windSeal','逆風羽印',n=>'風印牌將落點附近一敵向裂縫推退 '+(22+5*n)+' 距離。'],
  ['twin','雙星引線',n=>'打 Pair 向落點附近最多兩敵各追擊 '+(6+2*n)+' 傷害。'],
  ['rings','三環消矢',n=>'三條或骷髏震碎角色周圍 '+(74+10*n)+' 距離內的敵彈。'],
  ['ruler','蛇紋鐵尺',n=>'蛇或同花順沿瞄準直線令敵人緩速 45%，持續 '+((6+n)/5)+' 秒。'],
  ['bellows','棄火風箱',n=>'餘牌棄掉至少兩張火牌，向落點附近一敵射出 '+(9+3*n)+' 傷害火炭。'],
  ['wheel','城巡飛輪',n=>'走滿 180 距離儲一輪，下次出牌向近身敵人發射，傷害 '+(14+3*n)+'。'],
  ['toolkit','戰地工箱',n=>'打骷髏、四條或同花順，修城門 2 點，並替最殘的塔修 '+(4+2*n)+' 耐久。'],
  ['bounty','賞金沙漏',n=>'取得後每擊倒 100 敵，自動獲得 '+(1+n)+' 枚本局金幣。'],
  ['prism','透支稜鏡',n=>'五張牌命中區附近有敵人時支付 2 HP，向最多兩敵各打 '+(10+3*n)+' 傷害。HP 不足時略過。'],
];

const deviceEvolutions = [
  {id:'meteor', name:'熔爐流星', parts:['棄火風箱','聚能'], effect:'火炭命中後在 64 距離內造成一半傷害。'},
  {id:'orbit', name:'巡天星環', parts:['城巡飛輪','遊擊步法'], effect:'飛輪射程由 220 增至 300，可同時射向三敵。'},
  {id:'glacier', name:'冰河刻度', parts:['蛇紋鐵尺','冰之書'], effect:'蛇紋鐵尺另外定身 0.8 秒。'},
  {id:'bastion', name:'雙星要塞', parts:['戰地工箱','城防工事'], effect:'Pair 亦能觸發工箱維修。'},
];

const deviceRewards = deviceDesigns.map(([id,name,describe],index)=>({
  name, icon:20+index,
  describe:n=>index<4 ? '每手最低點'+['火','水','土','風'][index]+'牌加印。'+describe(n) : describe(n),
  available:()=>!game.devices.levels[id],
  apply:n=>{
    game.devices.levels[id]=n;
    if(index<4) renderHand();
  },
}));

function sealFor(card) {
  const index=card.element;
  if (!game.devices.levels[deviceDesigns[index][0]]) return false;
  return game.hand.find(c=>c.element===index)?.id===card.id;
}

function recipeHint(name) {
  const recipe=deviceEvolutions.find(r=>r.parts.includes(name));
  if(!recipe || game.devices.evolved.has(recipe.id)) return '';
  const other=recipe.parts.find(part=>part!==name);
  return game.augments.some(a=>a.name===other) ? '即時進化 · '+recipe.name+'：'+recipe.effect :
    '配搭「'+other+'」可進化為'+recipe.name;
}

function evolveDevices() {
  const active=new Set(game.augments.map(a=>a.name));
  const unlocked=deviceEvolutions.filter(r=>!game.devices.evolved.has(r.id) && r.parts.every(p=>active.has(p)));
  for(const recipe of unlocked) game.devices.evolved.add(recipe.id);
  return unlocked;
}

function nearbyEnemies(point,range,count) {
  return game.enemies.filter(e=>e.hp>0 && distance(e,point)<=range)
    .sort((a,b)=>distance(a,point)-distance(b,point)).slice(0,count);
}

function fireDeviceShot(origin,target,power,element,name) {
  bolt(origin,target,power,element,element,name);
  queueBattleSpell(origin,target,'single',element,1<<element,true,28);
}

function mendBattlements(level) {
  game.gate=Math.min(100,game.gate+2);
  const s=game.siege;
  const forts=s.role===3 ? s.towers.concat(s.units) : s.towers;
  const damaged=forts.filter(t=>t.hp>0 && t.hp<t.maxHp).sort((a,b)=>a.hp/a.maxHp-b.hp/b.maxHp)[0];
  if(damaged) {
    damaged.hp=Math.min(damaged.maxHp,damaged.hp+4+2*level);
    addSparks(damaged.x,damaged.y-8,'#97efb8',9,'star');
  }
}

function triggerSeals(cast,cards) {
  const levels=game.devices.levels;
  for(const card of cards){
    if(!sealFor(card)) continue;
    const level=levels[deviceDesigns[card.element][0]];
    if(card.element===1){
      game.player.hp=Math.min(game.player.maxHp,game.player.hp+2+level);
      addSparks(game.player.x,game.player.y-16,'#8ee9ff',8,'star');
      continue;
    }
    const e=nearest(cast.point,game.enemies,115);
    if(!e) continue;
    if(card.element===0) {
      const now=game.time, burn=e.fusionBurn;
      e.fusionBurn={next:burn?.next ?? now+1,end:Math.max(burn?.end || 0,now+2+level),source:'焰芯火漆',affinity:1+affinityFor(0,e)};
    } else if(card.element===2) e.rootUntil=Math.max(e.rootUntil || 0,game.time+controlScale(e)*(5+level)/5);
    else e.y=Math.max(24,e.y-controlScale(e)*(22+5*level));
    queueBattleSpell(cast.origin,e,'single',card.element,1<<card.element,true,32);
  }
}

// Ice Book uses the unspent part of the current hand. A shard tracks one
// enemy. If that target falls before impact, pick another living enemy.
const iceBookDamage=8;
function iceBookTarget(){
  const targets=game.enemies.filter(e=>e.hp>0 && !e.part);
  if(targets.length)return targets[Math.floor(runRandom()*targets.length)];
}
function castIceBook(cards){
  if(!game.siege.ice)return;
  let order=0;
  for(const card of game.hand){
    if(card.element!==1 || cards.some(c=>c.id===card.id))continue;
    const target=iceBookTarget();
    if(!target)break;
    const start=game.time+.048*order;
    (game.icicles??=[]).push({target,start,at:start+.24,side:order++%2?1:-1});
  }
}
function tickIceBook(){
  if(!game.icicles?.length)return;
  game.icicles=game.icicles.filter(s=>{
    if(s.target.hp<=0)s.target=iceBookTarget();
    if(!s.target)return false;
    if(game.time<s.at)return true;
    const e=s.target;
    markImpact(e,2);
    e.contact.ice=true;e.contact.dir=Math.atan2(99,-32*s.side);
    strike(e,iceBookDamage*(1+affinityFor(1,e)),elements[1].light,0,'冰之書');
    soundscape.play('shard',1);
    return false;
  });
}
function drawIceBook(time){
  for(const s of game.icicles||[]){
    if(time<s.start || time>=s.at)continue;
    const t=(time-s.start)/(s.at-s.start),p=t*t;
    const x=s.target.x+s.side*32*(1-p),y=s.target.y-12-99*(1-p);
    ctx.save();
    ctx.globalAlpha=Math.min(1,t*5);
    magicVolume.light(2,s.target.x,s.target.y-10,24,.21+.43*p);
    if(!matchReducedMotion.matches){
      magicVolume.mist(2,x+5*s.side,y-14,32,t*.5);
      spellMotion.shard(ctx,x,y,39,6,s.side*.31,t*3);
    }
    ctx.restore();
  }
}

// Only a committed player hand pays these costs. Echoes and summoned attacks bypass this hook.
function triggerHandDevices(cast,type,cards) {
  const d=game.devices, lv=d.levels, p=game.player;
  if(lv.spring && p.mana===p.maxMana && cards.length>=3){
    const bullet=game.bullets.filter(b=>distance(p,b)<=94).sort((a,b)=>distance(p,a)-distance(p,b))[0];
    if(bullet){game.bullets.splice(game.bullets.indexOf(bullet),1);addSparks(bullet.x,bullet.y,'#90e1ff',7,'star');}
  }
  if(lv.lens && distance(p,cast.point)>=300){
    const e=nearest(cast.point,game.enemies,90);
    if(e){e.shot=Math.max(e.shot,controlScale(e));e.aimAngle=null;addSparks(e.x,e.y,'#c4a1ef',6,'star');}
  }
  castIceBook(cards);
  triggerSeals(cast,cards);
  if(lv.twin && type==='pair'){
    for(const e of nearbyEnemies(cast.point,125,2)) fireDeviceShot(cast.point,e,6+2*lv.twin,1,'雙星引線');
  }
  if(lv.rings && (type==='triple'||type==='house')){
    const radius=74+10*lv.rings;
    game.bullets=game.bullets.filter(b=>{
      if(distance(p,b)>radius+b.r) return true;
      addSparks(b.x,b.y,'#eace87',4,'shard');return false;
    });
    queueBattleSpell(p,p,'pair',2,4,true,radius);
  }
  if(lv.ruler && (type==='straight'||type==='royal')){
    const line={...cast,spell:spells.straight,size:38};
    for(const e of game.enemies) if(e.hp>0 && spellOverlaps(line,e)){
      if(!airborne(e))e.mineSlowUntil=Math.max(e.mineSlowUntil || 0,game.time+(6+lv.ruler)/5);
      if(d.evolved.has('glacier')) e.rootUntil=Math.max(e.rootUntil || 0,game.time+.8*controlScale(e));
      addSparks(e.x,e.y,d.evolved.has('glacier')?'#b1f2ff':'#d6b27d',4,'shard');
    }
  }
  if(lv.bellows && game.hand.filter(c=>c.element===0 && !cards.some(used=>used.id===c.id)).length>=2){
    const e=nearest(cast.point,game.enemies,125);
    if(e){
      const power=9+3*lv.bellows;
      fireDeviceShot(p,e,power,0,'棄火風箱');
      if(d.evolved.has('meteor')){
        queueBattleSpell(e,e,'pair',0,5,true,64);
        for(const other of game.enemies) if(other!==e && other.hp>0 && distance(e,other)<=64) strike(other,power*.5*(1+maskAffinity(5,other)),'#ffc690',0,'熔爐流星');
      }
    }
  }
  if(lv.wheel && d.travel>=180){
    const orbit=d.evolved.has('orbit');
    const targets=nearbyEnemies(p,orbit?300:220,orbit?3:1);
    if(targets.length) d.travel=0;
    for(const e of targets) fireDeviceShot(p,e,14+3*lv.wheel,3,orbit?'巡天星環':'城巡飛輪');
  }
  if(lv.toolkit && (['house','four','royal'].includes(type) || type==='pair' && d.evolved.has('bastion'))) mendBattlements(lv.toolkit);
  if(lv.prism && cards.length===5 && p.hp>2){
    const targets=nearbyEnemies(cast.point,125,2);
    if(targets.length) p.hp-=2;
    for(const e of targets) fireDeviceShot(p,e,10+3*lv.prism,0,'透支稜鏡');
  }
}
