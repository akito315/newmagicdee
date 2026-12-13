'use strict';

const roster = [
  ['主角', '元素法師 · 普通操作', '手動選擇開分身的時機，讓幻影與你同步出牌。'],
  ['女主角', '傀儡召喚師 · 簡易操作', '傀儡自動巡守及救城。普通傀儡可互相合擊；倍化召來的進階傀儡獨立攻敵。'],
  ['宿敵', '陷阱法師 · 高手向', '充能佈陣，場上不限數量。技 Lv 2／3 每枚可爆兩／三次。以元素牌掃過陷阱，製成灼燒、緩速、定身、擊退或混合地雷。蓄滿或注入元素後，爆風可消除敵彈。'],
  ['跟班', '魔導器工匠 · 炮台指揮', '可直接用魔導器出牌。先在城牆前緣架塔，再向敵人出牌，可指揮塔芯照射，最多再折射十一敵。'],
];

function rolePortrait(index) {
  const portrait=document.createElement('i'), emblem=document.createElement('b');
  portrait.className='role-portrait';
  portrait.setAttribute('aria-hidden','true');
  emblem.className='roster-skill signature-art';
  emblem.dataset.role=index;
  portrait.append(emblem);
  return portrait;
}

const rosterActions=['分身同步施法','傀儡自動迎敵','佈雷連環引爆','架塔連鎖照射'];
let academyReturnRole=0;
async function chooseCharacter() {
  setMode('roster');
  try { await vaultAction(); } catch { /* The starting hero can play without a vault. */ }
  if (mode==='roster') renderRoster(0);
}

function renderRoster(focusRole) {
  showPanel('選擇角色', '', '');
  const actions=byId('actions');
  actions.className='roster';
  let picked=-1;
  actions.replaceChildren(...roster.map(([name, role, detail], i) => {
    const available=roleAvailable(i),button=document.createElement('button');
    button.className='hero-card hero-'+i+(available ? '' : ' sealed');
    const portrait=rolePortrait(i);
    const image=document.createElement('img');
    image.src='assets/hero-'+i+'.webp?v=0.2e';image.alt='';image.draggable=false;
    portrait.prepend(image);
    const label=document.createElement('strong'),hint=document.createElement('span');
    label.textContent=name;hint.textContent=rosterActions[i];
    if(!available){
      const price=document.createElement('small'),coin=document.createElement('b');
      price.className='roster-price';coin.className='gold-icon';
      price.append(coin,String(roleCost));portrait.append(price);
    }
    const classLine=document.createElement('small');classLine.textContent=role;
    button.append(portrait,label,classLine,hint);
    button.setAttribute('aria-label',name+' · '+(available ? hint.textContent : '未解鎖，前往天賦，'+roleCost+' 金'));
    button.setAttribute('aria-description',detail);
    button.onclick=async()=>{
      if(!roleAvailable(i)){
        academyReturnRole=i;
        return showAcademy(i);
      }
      if(picked!==i){
        picked=i;
        for(const [index,card] of [...actions.children].entries()){
          card.setAttribute('aria-pressed',index===i);
          card.querySelector('span').textContent=index===i?'確認出戰':rosterActions[index];
        }
        stat('subheading',name+' · '+rosterActions[i]);
        return;
      }
      try { await vaultAction(); } catch {}
      if(mode!=='roster')return;
      if(!roleAvailable(i))return renderRoster(i);
      actions.className='';
      startGame(i);
    };
    return button;
  }));
  actions.children[focusRole]?.focus();
}

const weapons = [
  {name:'燼晶杖', rarity:'精良', icon:'焰', effect:'火彈濺射半徑 68 · 火系牌傷害 +15%', element:0, splash:68},
  {name:'雙弦風弩', rarity:'稀有', icon:'羽', effect:'分射兩敵 · 攻速 +20%', element:3},
  {name:'星紋重錘', rarity:'稀有', icon:'鎚', effect:'重擊單體 · 作用範圍 +15%', element:null},
];

const legendaryWeapon = {name:'AK-47', rarity:'傳說', icon:'銃', effect:'連續三發無屬性攻擊 · 選牌時仍會射擊', element:null, burst:true};
const slotLabels = {weapon:'武器', armor:'防具', charm:'飾品'};
const gearColors = {普通:'#e9dfce', 精良:'#8aebae', 稀有:'#82c8ff', 史詩:'#dfacff', 傳說:'#ffd16b'};
const gearCatalog = [
  ...weapons.map(item => ({...item, slot:'weapon'})),
  {slot:'weapon',name:'見習短杖',rarity:'普通',icon:'杖',element:null,damage:5,effect:'每次自動發射一枚無屬性魔彈，基礎傷害 5'},
  {slot:'weapon',name:'霜晶權杖',rarity:'史詩',icon:'霜',element:1,damage:9,effect:'水彈基礎傷害 9，命中定身 0.6 秒'},
  {slot:'armor',name:'守衛皮甲',rarity:'普通',icon:'甲',guard:1,effect:'每次受擊減少 1 點傷害'},
  {slot:'armor',name:'遊俠輕靴',rarity:'精良',icon:'靴',stride:.16,effect:'牆頂移動速度 +16%'},
  {slot:'armor',name:'守夜鎖甲',rarity:'稀有',icon:'鎧',guard:3,effect:'每次受擊減少 3 點傷害'},
  {slot:'armor',name:'幻影斗篷',rarity:'史詩',icon:'影',guard:2,grace:.45,effect:'受擊傷害 −2，受擊後無敵延長 0.45 秒'},
  {slot:'charm',name:'銅星指環',rarity:'普通',icon:'環',reach:24,effect:'手牌施法射程 +24，受最大射程限制'},
  {slot:'charm',name:'潮汐吊墜',rarity:'精良',icon:'潮',regen:.20,effect:'MP 自然回復速度 +20%'},
  {slot:'charm',name:'擴散稜鏡',rarity:'稀有',icon:'晶',area:.22,effect:'手牌法術作用範圍 +22%'},
  {slot:'charm',name:'星潮之印',rarity:'史詩',icon:'印',regen:.30,area:.12,effect:'MP 回復速度 +30%，法術作用範圍 +12%'},
  ...[
    {slot:'weapon',name:'夜紋匕首',rarity:'普通',element:null,damage:4,interval:1.35,effect:'每 1.35 秒發動 4 點單體攻擊'},
    {slot:'weapon',name:'巡城短弓',rarity:'普通',element:null,damage:7,interval:2.2,effect:'每 2.2 秒射出 7 點單體箭矢'},
    {slot:'weapon',name:'珊瑚潮杖',rarity:'精良',element:1,damage:5,interval:1.8,effect:'每 1.8 秒發射水彈，定身 0.6 秒'},
    {slot:'weapon',name:'玄岩戰錘',rarity:'精良',element:2,damage:12,push:12,effect:'土系重擊 12 點，擊退 12 距離'},
    {slot:'weapon',name:'餘燼香爐',rarity:'稀有',element:0,damage:8,splash:90,effect:'火擊濺射半徑 90，火系牌傷害 +15%'},
    {slot:'weapon',name:'風葉長弓',rarity:'稀有',element:3,damage:8,interval:1.65,effect:'每 1.65 秒發射風箭並分射，普攻加速 20%'},
    {slot:'weapon',name:'冰棘三叉戟',rarity:'史詩',element:1,damage:10,root:1,pierce:true,effect:'水擊 10 點，定身 1 秒，穿透至後方一名敵人'},
    {slot:'weapon',name:'隕星權杖',rarity:'史詩',element:2,damage:18,push:22,interval:3,effect:'每 3 秒造成 18 點土傷，擊退 22 距離'},
    {slot:'armor',name:'哨兵護脛',rarity:'普通',stride:.08,effect:'牆上移速 +8%'},
    {slot:'armor',name:'灰巷斗篷',rarity:'普通',grace:.12,effect:'受擊無敵延長 0.12 秒'},
    {slot:'armor',name:'鐵趾戰靴',rarity:'精良',guard:1,stride:.1,effect:'受傷 −1，移速 +10%'},
    {slot:'armor',name:'常春藤肩甲',rarity:'精良',pickupHeal:4,effect:'吸收裝備時回復 4 HP'},
    {slot:'armor',name:'荊棘盾',rarity:'稀有',guard:2,thorns:8,effect:'受傷 −2，受擊時對附近敵人造成 8 點反擊'},
    {slot:'armor',name:'霜絨披肩',rarity:'稀有',grace:.34,stride:.12,effect:'受擊無敵延長 0.34 秒，移速 +12%'},
    {slot:'armor',name:'翠脊胸甲',rarity:'史詩',guard:3,pickupHeal:7,effect:'受傷 −3，吸收裝備時回復 7 HP'},
    {slot:'armor',name:'金翼盔',rarity:'史詩',stride:.23,grace:.28,effect:'移速 +23%，受擊無敵延長 0.28 秒'},
    {slot:'charm',name:'琥珀單鏡',rarity:'普通',reach:15,area:.04,effect:'施法距離 +15，範圍 +4%'},
    {slot:'charm',name:'流沙時計',rarity:'普通',haste:.10,effect:'額外出牌回復速度 +10%'},
    {slot:'charm',name:'汐音貝墜',rarity:'精良',regen:.14,reach:18,effect:'回魔速度 +14%，施法距離 +18'},
    {slot:'charm',name:'弦月羅盤',rarity:'精良',reach:35,linger:1,effect:'施法距離 +35，HIT 衰減延後 1 秒'},
    {slot:'charm',name:'虹晶星儀',rarity:'稀有',area:.16,regen:.12,effect:'範圍 +16%，回魔速度 +12%'},
    {slot:'charm',name:'銀羽胸針',rarity:'稀有',haste:.25,linger:1.5,effect:'額外出牌回復速度 +25%，HIT 衰減延後 1.5 秒'},
    {slot:'charm',name:'月石天盤',rarity:'史詩',reach:55,area:.18,effect:'施法距離 +55，範圍 +18%'},
    {slot:'charm',name:'風暴聖杯',rarity:'史詩',regen:.24,haste:.28,effect:'回魔速度 +24%，額外出牌回復速度 +28%'},
  ].map((item, relicCell) => ({...item, relicCell})),
];
legendaryWeapon.slot = 'weapon';

// Index of the one main arrival carrying equipment in each wave after the tutorial.
function equipmentCarriers() {
  // Keep ordinary gear comparisons within the original full-run budget.
  const optional=waves.map((_,i)=>i).filter(i=>i<40 && (i+1)%5===3);
  shuffle(optional);
  const bonus=new Set(optional.slice(0,Math.floor(runRandom()*4)));
  return waves.map((wave, index) => {
    const number = index + 1;
    if (number === 1) return -1;
    if (wave.kind !== 'normal') return wave.count - 1;
    if (number % 5 === 3 && (index>=40 || bonus.has(index))) return wave.rareAt;
    if (!bonus.has(index)) return -1;
    return Math.floor(runRandom() * wave.count);
  });
}

function rollEquipment(enemy, defeats) {
  const starterSlot = {1:'weapon',3:'armor',6:'charm'}[defeats];
  const elite = enemy.rare || enemy.captain || enemy.boss;
  if (!starterSlot && !enemy.carriesEquipment) return null;
  const legendaryChance = enemy.boss ? .001 : enemy.captain ? .0001 : enemy.rare ? .0005 : 0;
  if ((!starterSlot || starterSlot === 'weapon') && runRandom() < legendaryChance) return legendaryWeapon;
  const slot = starterSlot || Object.keys(slotLabels)[Math.floor(runRandom()*3)];
  const rank = runRandom();
  const rarity = rank < (elite ? .22 : .04) ? '史詩' : rank < (elite ? .68 : .20) ? '稀有'
    : rank < .86 ? '精良' : '普通';
  const pool = gearCatalog.filter(item => item.slot === slot && item.rarity === rarity);
  return equipmentChoice(pool,slot);
}

const baseDeployCharges = 3;
const chargeCapacity = s => baseDeployCharges*s.summonFactor;

function freshSiege(role) {
  return { role, summonFactor:1, deployCharges:baseDeployCharges, focusEnemy:null, focusUntil:0, units:[], unitsPlaced:0, clones:[], fadingClones:[], tier:0, cloneReady:0, skillStartedAt:0, skillCooldownScale:1, placing:false, cursor:null, landings:[], chains:[], shots:[], falls:[], spellShows:[], fields:[],
    nextAuto:3, attackSpeed:1, ice:false, towers:[], fence:0, chippedFence:new Set(), wallArmor:0, weapon:null,
    nextWeapon:0, gearCarriers:equipmentCarriers(), gearQueue:[], armor:null, charm:null, lootName:"", lootUntil:0 };
}

function nearest(origin, candidates, maxDistance = Infinity) {
  let target = null;
  for (const item of candidates) {
    const gap = distance(origin, item);
    if (item.hp > 0 && gap <= maxDistance) { target = item; maxDistance = gap; }
  }
  return target;
}

function autoCast() {
  const spell = spells[handType(chosenCards())];
  if (!spell) return reject('請先砌好合法牌型');
  if (game.player.mana < spell.cost) return reject('MP 不足');
  const enemy = nearest(game.player, game.enemies.filter(e => aiming(spell, e).legal));
  if (enemy) castAt({x:enemy.x, y:enemy.y});
  else reject('射程內未有敵人');
}

function startFixedCooldown(seconds) {
  const s = game.siege;
  s.skillStartedAt = game.time;
  s.cloneReady = game.time + seconds * s.skillCooldownScale;
}

function deployCooldown(){
  return trained('fresh-charge') || trained('quick-rack') ? 2.6 : 3;
}
function refillDeployCharges(s) {
  if (s.role < 2) return;
  while (s.deployCharges < chargeCapacity(s) && game.time >= s.cloneReady) {
    s.deployCharges++;
    s.skillStartedAt = s.cloneReady;
    s.cloneReady = s.deployCharges < chargeCapacity(s) ? s.skillStartedAt + deployCooldown() * s.skillCooldownScale : 0;
  }
}

function towerEdgePoint(x) {
  return {x:clamp(x,LEFT+24,RIGHT-24),y:WALL_TOP+4};
}

function towerHintActive(s) {
  return s.role===3 && !s.placing && s.deployCharges>0 && !game.transition;
}
function onTowerEdge(point) {
  const edge=towerEdgePoint(point.x);
  return point.x===edge.x && Math.abs(point.y-edge.y)<=14;
}

const cloneOutput = .9;
const cloneVulnerability = 1.1;

// Keep feet and silhouettes distinct even on the narrow walkway.
function cloneRoom(point,other){
  return Math.hypot((point.x-other.x)/52,(point.y-other.y)/72);
}
function cloneSite(player,side,rank,occupied){
  const angle=player.facing*Math.PI/4;
  const spread=56+rank*54, back=42+rank*5;
  const ideal={x:player.x+side*Math.cos(angle)*spread-Math.sin(angle)*back,
    y:player.y+side*Math.sin(angle)*spread+Math.cos(angle)*back};
  const wall=walkableWall;
  let best=null,score=Infinity,spare=null,space=-1;
  function consider(x,y){
    const point={x,y};
    if(x<wall.left || x>wall.right || y<wall.top || y>wall.bottom)return;
    let clearance=cloneRoom(point,player);
    for(const c of occupied)clearance=Math.min(clearance,cloneRoom(point,c));
    if(clearance<1){
      if(clearance>space){space=clearance;spare=point;}
      return;
    }
    const cost=(x-ideal.x)**2+(y-ideal.y)**2;
    if(cost<score){best=point;score=cost;}
  }
  consider(ideal.x,ideal.y);
  if(best)return best;
  for(let y=wall.top;y<=wall.bottom+11;y+=12){
    for(let x=wall.left;x<=wall.right+11;x+=12)consider(Math.min(x,wall.right),Math.min(y,wall.bottom));
  }
  return best || spare;
}
function retireClone(c){
  soundscape.play('tail',1);
  game.siege.fadingClones.push({x:c.x,y:c.y,facing:c.facing,walkPhase:c.walkPhase,
    moving:false,invulnerable:0,castAt:-10,fadeAt:game.time});
}

function summonClone(end) {
  const s = game.siege;
  return {
    ...game.player, end, patrolPoint:null, rethinkAt:0, level:game.level, power:game.power, hitMultiplier:multiplier(),
    speed:game.player.speed*(trained('swift-echo') ? 1.15 : 1),
    invulnerable:Math.max(game.player.invulnerable,trained('birth-ward') ? 1.2 : 0),
    attackSpeed:s.attackSpeed+(trained('keen-echo') ? .18 : 0), nextAuto:trained('quick-echo') ? game.time : s.nextAuto, nextWeapon:s.nextWeapon,
    rangeBonus:game.rangeBonus, areaBonus:game.areaBonus, ward:game.ward,
    pickupHeal:game.pickupHeal, waveHeal:game.waveHeal, manaRegen:game.manaRegen,
    manaTimer:game.manaTimer, fatigue:game.fatigue.slice(), ice:s.ice, spellCombo:game.spellCombo,
    castSpeed:game.castSpeed, hitDelay:game.hitDelay, skillTier:s.tier, skillCooldownScale:s.skillCooldownScale,
    extraSkill:structuredClone(game.extraSkill), talents:game.talents.slice(), deviceLevels:{...game.devices.levels}, evolutions:new Set(game.devices.evolved),
    weapon:structuredClone(s.weapon), armor:structuredClone(s.armor), charm:structuredClone(s.charm),
    augments:structuredClone(game.augments)
  };
}

function clonesPerCast(s) {
  return (1+s.tier)*s.summonFactor;
}

function cloneDuration(s) {
  return 3*(5+s.tier)+(game.talents.includes('afterimage')?2:0);
}

function addClones(count) {
  const s=game.siege;
  const end=game.time+cloneDuration(s);
  for(let i=0;i<count;i++){
    const side=i%2 ? 1 : -1;
    const site=cloneSite(game.player,side,Math.floor(i/2),s.clones);
    s.clones.push({...summonClone(end),...site,bornAt:game.time,idlePhase:.75+s.clones.length*1.618});
  }
  addSparks(game.player.x,game.player.y,'#a5f7ff',18,'star');
}

function beginClone() {
  if (mode !== 'playing' || orientationBlocked || thumbAim || game.transition) return;
  const s = game.siege;
  if (s.role===1) return;
  refillDeployCharges(s);
  if (s.role >= 2 ? s.deployCharges === 0 : s.cloneReady > game.time) return reject(kitNames[s.role]+'尚未就緒');
  if (s.role === 0) {
    if (castStillCooling()) return;
    startCastRecovery();
    soundscape.play('field',0);soundscape.hero('skill',3);
    addClones(clonesPerCast(s));
    if(trained('mirror-mana'))game.player.mana=Math.min(game.player.maxMana,game.player.mana+1);
    game.player.castAt=game.time;game.player.poseKind='fixed';
    startFixedCooldown(cloneDuration(s) + Math.max(3, 6-s.tier));
    return;
  }
  s.placing=true;
  s.holdAt=performance.now();
  s.cursor = s.role===3 ? towerEdgePoint(game.player.x) : {x:game.player.x, y:game.player.y - 90};
  if(s.role===3){
    summon(s.cursor);s.placing=false;
  }else s.cursor=mineCursor();
}

const characterWidth = 32;
const twinSpacing = 6.5*characterWidth;

function skillSites(s,point) {
  if(s.role===2){
    const half=s.summonFactor===2?twinSpacing/2:0;
    const spread=s.trident?68:0,edge=half+spread;
    const center=clamp(point.x,LEFT+16+edge,RIGHT-16-edge);
    // All lanes stay separate at the map edges. The first throw has a radial cap.
    return (half?[-half,half]:[0]).flatMap(offset=>(spread?[-spread,0,spread]:[0]).map(dx=>{
      const x=center+offset+dx,p=game.player;
      const y=Math.max(point.y,p.y-Math.sqrt(Math.max(0,400**2-(x-p.x)**2)));
      return {x,y};
    }));
  }
  if (s.summonFactor===1) return [point];
  const half=twinSpacing/2;
  const margin=s.role===3 ? 24 : 16;
  const lo=LEFT+margin+half, hi=RIGHT-margin-half;
  const aim=clamp(point.x,lo,hi);
  const clearance=s.role===3 ? 44 : 36;

  // Ignore the oldest towers that these two new towers will replace.
  const kept=s.units.slice(Math.max(0,s.units.length+2-reserveLimit(s)));
  const blocked=[];
  for(const u of kept) {
    const dy=Math.abs(point.y-u.y);
    if(dy>=clearance) continue;
    const width=Math.sqrt(clearance*clearance-dy*dy);
    for(const shift of [-half,half]) blocked.push([u.x+shift-width,u.x+shift+width]);
  }
  blocked.sort((a,b)=>a[0]-b[0]);
  let left=lo, best=null;
  function consider(right){
    if(left>right) return;
    const x=clamp(aim,left,right);
    if(best===null || Math.abs(x-aim)<Math.abs(best-aim)) best=x;
  }
  for(const [from,to] of blocked){
    if(from>hi)break;
    if(to<=left)continue;
    consider(from);left=Math.max(left,to);
    if(left>hi)break;
  }
  consider(hi);
  return best===null ? [] : [{x:best-half,y:point.y},{x:best+half,y:point.y}];
}

function towerBlocked(s,sites){
  const kept=s.units.slice(Math.max(0,s.units.length+sites.length-reserveLimit(s)));
  return sites.some(p=>kept.some(u=>distance(p,u)<40));
}
function summon(point) {
  const s = game.siege;
  if(game.transition)return;
  if (!s.placing || mode !== 'playing') return;
  if (point.x < LEFT || point.x > RIGHT || point.y < 24 || point.y > WALL_BOTTOM) return reject('請指定戰場位置');
  if (s.role===3) {
    if (!onTowerEdge(point)) return reject('元素箭塔只可架設於城牆前緣');
    point=towerEdgePoint(point.x);
  }
  const sites=skillSites(s,point);
  if(s.role===3 && towerBlocked(s,sites))return reject('前方已有戰塔，請橫移');
  if (!sites.length) return reject('這段位置放不下兩個召喚物');
  if (castStillCooling()) return;
  if (s.role >= 2) {
    refillDeployCharges(s);
    if (s.deployCharges === 0) return;
    if (s.deployCharges === chargeCapacity(s)) startFixedCooldown(deployCooldown());
    s.deployCharges--;
  } else startFixedCooldown(3);
  startCastRecovery();
  game.player.castAt=game.time;game.player.poseKind='fixed';
  faceDirection(game.player,0,-1);
  soundscape.hero('skill',3);
  for(const site of sites) {
    soundscape.play('field',s.role);if(s.role===3)soundscape.play('land');
    deployReserve(site);
    addSparks(site.x,site.y,'#a5f7ff',12,'star');
  }
  s.placing=false;
}

const royalNames=['焚天星雨','暴風雪','地脈崩裂','白虎風暴'];
const fieldStyles = {
  frost:['暴風雪',4,8,3], sand:['沙塵暴',6,8,3], fire:['天火雨',0,6,7],
  gale:['逆風嘯',3,4,6], quake:['裂地震波',2,1,34],
};
function fieldType(type, cards) {
  const element = cards[0]?.element;
  if (type === 'flush') return ['fire', 'frost', 'quake','gale'][element];
  if (type === 'royal' && element === 1) return 'frost';
  if (type === 'straight' && cards.every(c => c.element >= 2)) {
    const earth = cards.filter(c => c.element === 2).length;
    if (game.siege.sand && (earth === 2 || earth === 3)) return 'sand';
  }
  return null;
}
function applyEnemyDamage(enemy, amount, source) {
  if(enemy.crackUntil>game.time)amount*=enemy.fracture;
  if(enemy.shield>0){
    const blocked=Math.min(amount,enemy.shield);
    enemy.shield-=blocked;amount-=blocked;
    soundscape.play('block');
  }
  soundscape.play(amount?'impact':'armor',enemy.element);
  const dealt = Math.min(enemy.hp,amount);
  game.damageTotals.set(source,(game.damageTotals.get(source) || 0)+dealt);
  const phase=enemy.hp>=enemy.maxHp*.5;
  enemy.hp -= amount;
  if(enemy.hp>0 && amount>0)soundscape.creature(enemy,'hurt');
  if(enemy.boss && phase && enemy.hp>0 && enemy.hp<enemy.maxHp*.5){
    enemy.phaseShift=game.time;soundscape.creature(enemy,'phase');soundscape.play('phase');
  }
}

function strike(enemy, amount, color, hit = 1, source = '普通攻擊', mapOnly=false) {
  if (enemy.hp <= 0) return;
  applyEnemyDamage(enemy,amount,source);
  enemy.flash = .12;
  if(enemy.part){if(enemy.hp<=0)defeat(enemy);return;}
  game.hit += hit;
  game.missTimer = 0;
  addSparks(enemy.x,enemy.y,color,4,'ember',mapOnly);
  if (enemy.hp <= 0) defeat(enemy);
}

function maskAffinity(mask,targetElement,weights) {
  if(weights)return spellAffinity(weights,targetElement)-1;
  let sum=0, count=0;
  for(let i=0;i<elements.length;i++) if(mask & (1<<i)) {
    sum+=affinityFor(i,targetElement);
    count++;
  }
  return sum/(count || 1);
}

function bolt(origin, enemy, damage, art, element = null, source = '普通攻擊', mask = 0, weights = null, beam = null) {
  const shot={mask:mask||(element===null?0:1<<element),from:{x:origin.x,y:origin.y},to:{x:enemy.x,y:enemy.y},start:game.time,art};
  soundscape.play('bolt',element??0);
  if(beam){
    beam.links.push({target:enemy,at:game.time});
    (game.beamTraces??=[]).push({a:shot.from,b:shot.to,mask:beam.mask,at:game.time,jump:beam.links.length>1});
  }
  else game.siege.shots.push(shot);
  if(mask || element!==null){
    markImpact(enemy,mask || 1<<element);
    if(enemy.contact.dir==null){
      enemy.contact.dir=Math.atan2(enemy.y-origin.y,enemy.x-origin.x);
      enemy.contact.travel=beam?.09:.22;
    }
  }
  const factor = mask ? 1+maskAffinity(mask,enemy,weights) : element === null ? 1 : 1+affinityFor(element,enemy);
  strike(enemy, damage * factor, elements[element]?.light || '#c9deef',.35,source);
  return shot;
}

const autoRange = 280;
// The same skill tier drives the live beam, commands, inspection and placement.
function towerRange(){
  return (442+16*game.siege.tier)*(game.talents.includes('far-sight') ? 1.12 : 1);
}
function refractionRange(){return 156+(trained('bridge')?20:0);}
function towerSpecs(s){
  return {hp:16+s.tier+(trained('rivets')?4:0), armor:s.tier, radius:[0,38,46,54][s.tier],
    spread:[0,15,20,25][s.tier],power:13+4*s.tier+(trained('bore')?2:0)};
}
function fitTower(tower,s){
  const spec=towerSpecs(s);
  // Keep existing damage, including fractions, when the chassis improves.
  tower.hp+=spec.hp-tower.maxHp;
  tower.maxHp=spec.hp;
  if(s.tier>=1 && tower.shieldPct==null)tower.shieldPct=60+Math.floor(runRandom()*21);
}
function upgradeTowers(s){
  if(s.role===3)for(const tower of s.units)fitTower(tower,s);
}
function towerBurst(tower,target,element,mask,weights,power){
  const {radius,spread}=towerSpecs(game.siege);
  if(!radius)return;
  tower.burst={x:target.x,y:target.y,start:game.time,radius,ink:spellMaterials[mask||1<<element].ink};
  // Only the focused beam scatters light. No charge, chaining, status or HIT from scatter.
  const nearby=game.enemies.filter(e=>e!==target && e.hp>0 && distance(target,e)<=radius+e.radius);
  nearby.sort((a,b)=>distance(target,a)-distance(target,b));
  for(const e of nearby.slice(0,3)){
    const factor=mask?1+maskAffinity(mask,e,weights):1+affinityFor(element,e);
    markImpact(e,mask||1<<element);
    strike(e,power*spread/100*factor,tower.burst.ink,0,kitNames[3]);
  }
}
const towerShotInterval = 1.45;
function towerInterval(s){return [towerShotInterval,1.35,1.25,1.15][s.tier]-(trained("gears")?.13:0);}
function towerJumpTime(){return trained('relay') ? .075 : .10;}

function advanceTowerChains(s) {
  for(const chain of s.chains){
    if(chain.tower && (!s.units.includes(chain.tower) || chain.tower.hp<=0 || game.time>=chain.tower.commandUntil)){
      chain.percent=0;continue;
    }
    while(chain.percent>=50 && chain.due<=game.time){
      const next=nearest(chain.last,game.enemies.filter(e=>!chain.struck.has(e)),refractionRange());
      if(!next){chain.percent=0;break;}
      const strength=chain.percent/100;
      const damage=(chain.power*strength+(chain.percent<=70 && trained('endcap') ? 4 : 0))*
        (next.shooter && trained('overcoil') ? 1.12 : 1)*((next.boss || next.captain) && trained('breaker') ? 1.12 : 1);
      const shot=bolt(chain.last,next,damage,chain.element,chain.element,'箭塔',chain.mask,chain.weights,chain.beam);
      shot.flight=towerJumpTime();
      shot.scale=Math.sqrt(strength);
      if(chain.mask){
        applyFusion(chain.mask,next,chain.focus || next,undefined,chain.weights);
        queueBattleSpell(chain.last,next,'single',chain.element,chain.mask,true,22*shot.scale).target=next;
      }
      chain.struck.add(next);
      chain.last=next;
      chain.percent-=10;
      chain.due+=towerJumpTime();
    }
  }
  s.chains=s.chains.filter(chain=>chain.percent>=50);
}


function weaponImpact(weapon, origin, target, damage, element, maxRange, source, mask=0, weights=null) {
  if (weapon?.splash) {
    for (const other of game.enemies) {
      if (other === target || other.hp <= 0 || distance(target,other) >= weapon.splash) continue;
      if(mask||element!=null)registerContact(other,mask||1<<element);
      strike(other,damage*(1+(mask ? maskAffinity(mask,other,weights) : affinityFor(element,other))),elements[element]?.light || "#c9deef",1,source);
    }
  }
  if (!weapon?.pierce) return;
  const length=distance(origin,target);
  if (!length) return;
  const dx=(target.x-origin.x)/length, dy=(target.y-origin.y)/length;
  let next=null, nearestDepth=Infinity;
  for (const other of game.enemies) {
    if (other===target || other.hp<=0 || distance(origin,other)>maxRange) continue;
    const x=other.x-target.x, y=other.y-target.y;
    const depth=x*dx+y*dy;
    if (depth<=0 || depth>=nearestDepth || Math.abs(x*dy-y*dx)>other.radius+4) continue;
    next=other;
    nearestDepth=depth;
  }
  if (next) {
    bolt(target,next,damage,element,element,source,mask,weights);
    if(element!=null){
      const burst=queueBattleSpell(origin,next,'single',element,mask,true);
      burst.geometry={spell:spells.single,origin:{x:origin.x,y:origin.y},reach:distance(origin,next),size:12,angle:Math.atan2(dy,dx)};
    }
  }
}

function weaponFire(weapon, origin, enemy, power=game.power*multiplier(), source=weapon.name) {
  if(weapon.passive)weaponTrick(weapon,origin,enemy,power,source);
  bolt(origin, enemy, (weapon.damage ?? (weapon.element === null ? 10 : 6))*power, weapon.element ?? 2, weapon.element,source);
  if (weapon.element === 1) enemy.rootUntil = Math.max(enemy.rootUntil || 0,game.time+controlScale(enemy)*(weapon.root ?? .6));
  if (weapon.push) enemy.y=Math.max(24,enemy.y-weapon.push*controlScale(enemy));
  if (weapon.burst) {
    for(let i=0;i<2;i++) { const next=nearest(origin,game.enemies,autoRange); if(next) bolt(origin,next,4*power,7,null,source); }
  } else if (weapon.element === 3) {
    const other = nearest(enemy,game.enemies.filter(e => e !== enemy && distance(origin,e)<=autoRange),240);
    if (other) bolt(origin,other,5*power,3,3,source);
  }
  weaponImpact(weapon,origin,enemy,weapon.pierce ? weapon.damage*.65*power : 3*power,weapon.element,autoRange,source);
}

// One defensive pulse per successful hand. Echoes and recurring damage
// are not new hands. In-flight components must not pay out kills or loot.
const rangedArts=new Set([16,17,19,20,22,23,24,25,29,30,31,32,33,36,37]);
function dispelBarrage(){
  const t=game.time;
  const shards=game.bullets.slice(0,48).map(b=>({x:b.x,y:b.y,start:t}));
  game.bullets.length=game.mortars.length=game.volley.length=0;
  if(game.rays)game.rays.length=0;
  // Shots, rays and delayed boss strikes have separate render lifetimes.
  // Remove only hostile ranged entries. A friendly spell can share the same
  // material, position and start time as a hostile one.
  const s=game.siege;
  s.spellShows=s.spellShows.filter(f=>!f.hostileShot);
  if(game.shotEnds)game.shotEnds=game.shotEnds.filter(f=>f.melee);
  if(s.contacts)s.contacts=s.contacts.filter(f=>{
    if(!f.hostileShot)return true;
    if(f.target.contact===f)delete f.target.contact;
    return false;
  });
  for(const e of game.enemies){
    if(e.hp<=0)continue;
    if(e.part){
      // Moving or planted ranged payloads have their own HP and timers.
      if(['ball','coal','pod','hive','root'].includes(e.part)){
        e.hp=0;
        if(shards.length<48)shards.push({x:e.x,y:e.y,start:t});
      }
      continue;
    }
    if(e.shooter && (e.aimAngle!=null || e.lockedFan || e.shot<=(e.boss?.72:.55))){
      e.aimAngle=null;e.lockedFan=null;
      e.shot=e.boss?1.2:game.wave<3?2.5:1.6;
    }
    if(e.telegraph && rangedArts.has(e.skin) && !e.telegraph.bite){
      e.telegraph=null;e.nextArt=t+3.4;
    }
  }
  game.enemies=game.enemies.filter(e=>e.hp>0 || !e.part);
  return shards;
}
function pulseField(field) {
  const [,art,,power] = fieldStyles[field.kind];
  soundscape.play('element'+({frost:2,sand:12,fire:1,gale:8,quake:4})[field.kind]);
  if (field.kind === 'gale'){
    if(game.bullets.length)field.shards=game.bullets.slice(0,48).map(({x,y})=>({x,y,start:game.time}));
    game.bullets.length=0;
  }
  for (const enemy of game.enemies) {
    if (enemy.hp <= 0) continue;
    if (field.kind === 'quake') { enemy.shot = Math.max(enemy.shot,1.5*controlScale(enemy)); enemy.siegeTime = game.time+2*controlScale(enemy); }
    const contactMask={frost:2,sand:12,fire:1,gale:8,quake:4}[field.kind];
    registerContact(enemy,contactMask,false,field.kind);
    enemy.contact.seed=field.turn*TAU+enemy.x*.028;
    const ramp = field.kind === 'fire' ? 1 + .2*(game.time-field.start) : 1;
    const hp=enemy.hp;
    strike(enemy, power*ramp*field.power*spellAffinity(field.weights,enemy), elements[art]?.light || '#d1dffe',field.hit,fieldStyles[field.kind][0],true);
    for(const gill of enemy.telegraph?.gills||[])if(!gill.done)gill.charge+=hp-enemy.hp;
  }
}
function prepareEchoes(type,cards,weights) {
  return game.siege.clones.filter(c=>c.hp>0 && c.end>game.time).map(clone=>{
    const rates=cardRates(weights,clone.fatigue,clone.weapon);
    clone.fatigue=nextFatigue(clone.fatigue,weights);
    return {clone,rates,weather:fieldType(type,cards)};
  });
}

function launchMagic(cast, type, cards, echoes=prepareEchoes(type,cards,cast.weights)) {
  const kind = fieldType(type,cards);
  const s = game.siege;
  if(type==='four'){cast.next=game.time+.14;cast.sweepTimes=[];}
  chargeFields(cast,kind);
  const global=type==='royal';
  const directTool = s.role===3 && (global || !nearest(cast.point,s.units,30));
  if (!kind && (s.role!==3 || directTool)) {
    const event=queueBattleSpell(cast.origin,cast.point,type,cast.element,cast.elementMask);
    cast.fxSeed=event.turn;
    event.geometry=cast;
  }
  if (s.role===1 || (s.role===2 && type!=='four') || (s.role===3 && s.units.length)) reserveCast(cast,type,cards,kind || (global && s.role!==3));
  const weatherPower=new Map();
  if (kind) weatherPower.set(kind,game.power*cast.damageRate*multiplier());
  else if (directTool || s.role===1 && cast.relayed) game.casts.push({...cast,damageRate:cast.damageRate*.65});
  else if (global || s.role===0 || s.role===2) game.casts.push(cast);

  if(global && !kind){
    soundscape.play('drum',2);
    showNotice(royalNames[cast.element]+' · 全場四段');
  }
  if(echoes.length) cast.fusedTargets=new Set();
  for (const {clone,rates,weather} of echoes) {
    if(clone.hp<=0 || game.time>=clone.end || !s.clones.includes(clone)) continue;
    clone.castAt=game.time;clone.poseKind='card';clone.castMask=cast.elementMask;clone.castMapOnly=cast.mapOnly;
    if(weather) {
      const power=clone.power*clone.hitMultiplier*rates.damageRate*cloneOutput;
      weatherPower.set(weather,(weatherPower.get(weather) || 0)+power);
      addSparks(clone.x,clone.y,'#b9faff',12,'star');
      continue;
    }
    const aim=aiming(cast.spell,cast.point,clone);
    const target=nearest(clone,game.enemies,aim.reach);
    const span=Math.min(aim.reach,distance(clone,cast.point));
    const point=target ? {x:target.x,y:target.y} : {x:clone.x+span*Math.cos(aim.angle),y:clone.y+span*Math.sin(aim.angle)};
    if(type==='four')faceDirection(clone,0,-1);
    else faceDirection(clone,point.x-clone.x,point.y-clone.y);
    const show=queueBattleSpell(clone,point,type,cast.element,cast.elementMask,true);
    show.geometry={...aim,sweepTimes:cast.sweepTimes,angle:Math.atan2(point.y-clone.y,point.x-clone.x)};
    game.casts.push({...cast,...aim,...rates,fxSeed:show.turn,origin:{x:clone.x,y:clone.y},point,angle:Math.atan2(point.y-clone.y,point.x-clone.x),
      echo:true,echoPower:clone.power,echoMultiplier:clone.hitMultiplier});
  }
  // Add each caster's damage while applying a weather status only once.
  for(const [weather,power] of weatherPower) {
    s.fields=s.fields.filter(f=>f.kind!==weather);
    const field={kind:weather,turn:runRandom(),weights:cast.weights,start:game.time,end:game.time+fieldStyles[weather][2],
      next:game.time+1,power:rankedPower(cast,power),hit:cast.hitRate};
    if(weather==='gale')field.shards=cast.dispelled||[];
    s.fields.push(field);
    soundscape.play('field',cast.element,weather);
    soundscape.play('drum',2);
    pulseField(field);
    showNotice(fieldStyles[weather][0]);
  }
}
function addTower(kind) {
  const towers = game.siege.towers;
  const i = towers.length;
  const x = [390,890,490,790,565,715][i % 6];
  towers.push({kind,x,hp:kind==='cannon'?24:18,maxHp:kind==='cannon'?24:18,y:WALL_TOP+6+Math.floor(i/6)*10,next:game.time});
}
function nearestFort(enemy, reach) {
  const s = game.siege;
  const targets = s.role === 3 ? s.towers.concat(s.units) : s.towers.slice();
  if (s.fence > 0 && !airborne(enemy)) targets.push({kind:'fence',hp:s.fence,x:enemy.x,y:WALL_TOP-47});
  return nearest(enemy,targets,reach);
}

function damageFort(fort, power) {
  soundscape.play('armor');
  const s = game.siege;
  if (fort.kind === 'fence') {
    s.fence = Math.max(0,s.fence-Math.max(1,Math.ceil(power*.65)));
    s.fenceHitAt = game.time;
    s.fenceHitX = fort.x;
    const count=Math.ceil((RIGHT-LEFT)/96);
    s.chippedFence.add(clamp(Math.floor((fort.x-LEFT)*count/(RIGHT-LEFT)),0,count-1));
    if (!s.fence) {s.fenceFellAt=game.time;soundscape.play('collapse');}
  } else {
    if(s.role===3 && s.units.includes(fort)){
      const raw=trained('bracing') ? Math.max(1,power-1) : power;
      const damage=raw*(100-towerSpecs(s).armor)/100*(100-(fort.shieldPct||0))/100;
      fort.hp=Math.round((fort.hp-damage)*1e6)/1e6;
    }else fort.hp-=power;
    fort.hitAt = game.time;
    if (fort.hp <= 0) {
      soundscape.play('collapse');
      rememberFall(fort.kind || 'arrow',fort);
      s.towers = s.towers.filter(t=>t!==fort);
      s.units = s.units.filter(u=>u!==fort);
    }
  }
  addSparks(fort.x,fort.y,'#dfb184',8,'shard');
}

function fireAutoAttacks(actor, stats, enemy) {
  if(!enemy) return;
  const echo=actor!==game.player;
  const power=()=>echo ? actor.power*actor.hitMultiplier*cloneOutput : game.power*multiplier();
  const speed=stats.attackSpeed+(stats.weapon?.element===3 ? .2 : 0);
  if(game.time>=stats.nextAuto) {
    if(!echo)soundscape.hero('attack',1);
    bolt(actor,enemy,4*power(),7,null,echo ? '分身' : '普通攻擊');
    stats.nextAuto=game.time+3.4/speed;
    faceDirection(actor,enemy.x-actor.x,enemy.y-actor.y);
    actor.castAt=game.time;actor.poseKind='auto';
  }
  if(stats.weapon && game.time>=stats.nextWeapon) {
    weaponFire(stats.weapon,actor,enemy,power(),echo ? '分身' : stats.weapon.name);
    stats.nextWeapon=game.time+(stats.weapon.interval ?? (stats.weapon.element===3 ? 1.9 : 2.6))/speed;
    if(echo){actor.castAt=game.time;actor.poseKind='auto';}
  }
}

// Compare reachable firing positions on the wall. Reserve destinations as well
// as occupied ground so simultaneous summons do not all pick the same spot.
function chooseClonePosition(clone, enemy) {
  const wall = walkableWall;
  const columns = Math.max(2, Math.ceil((wall.right - wall.left) / 48));
  let best, bestCost = Infinity;
  for (let col = 0; col <= columns; col++) {
    for (const depth of [.12, .52, .90]) {
      const spot = {x:wall.left + (wall.right-wall.left)*col/columns,
        y:wall.top + (wall.bottom-wall.top)*depth};
      const travel = distance(spot, clone);
      let cost = enemy ? travel*.18 + Math.max(0, distance(spot, enemy)-autoRange*.78)
                       : Math.abs(travel-190)*.5;
      cost += 4*Math.max(0, 125-distance(spot, game.player));
      for (const peer of game.siege.clones) {
        if (peer===clone) continue;
        cost += 2*Math.max(0, 90-distance(spot,peer));
        if (peer.patrolPoint) cost += 4*Math.max(0, 110-distance(spot,peer.patrolPoint));
      }
      cost += runRandom()*12;
      if (cost<bestCost) { bestCost=cost; best=spot; }
    }
  }
  return best;
}

function moveClone(clone, dt) {
  const enemy = nearest(clone,game.enemies);
  if (!clone.patrolPoint || game.time >= clone.rethinkAt) {
    clone.patrolPoint = chooseClonePosition(clone, enemy);
    clone.rethinkAt = game.time + (trained('watchful-echo') ? .85 : 1.1) + runRandom()*.45;
  }
  const dx=clone.patrolPoint.x-clone.x, dy=clone.patrolPoint.y-clone.y;
  const remaining=Math.hypot(dx,dy);
  const step=Math.min(remaining,clone.speed*(1+(clone.armor?.stride || 0))*dt);
  clone.moving=step>.01;
  if (clone.moving) {
    clone.x=clamp(clone.x+dx/remaining*step,walkableWall.left,walkableWall.right);
    clone.y=clamp(clone.y+dy/remaining*step,walkableWall.top,walkableWall.bottom);
    advanceStride(clone,dx/remaining*step,dy/remaining*step);
    if (game.time-(clone.castAt ?? -1)>=.36) faceDirection(clone,dx,dy);
  } else if (enemy && game.time-(clone.castAt ?? -1)>=.36) {
    faceDirection(clone,enemy.x-clone.x,enemy.y-clone.y);
  }
  if (enemy && distance(clone,enemy)<=autoRange+(trained('long-echo') ? 36 : 0)) {
    fireAutoAttacks(clone,clone,enemy);
    if (clone.castAt===game.time) faceDirection(clone,enemy.x-clone.x,enemy.y-clone.y);
  }
}

function tickSiege(dt) {
  const s = game.siege, time = game.time;
  if(s.fields.some(f=>time>=f.end))soundscape.play('tail');
  s.fields = s.fields.filter(f=>time<f.end);
  for (const f of s.fields) {
    if (time>=f.next) { pulseField(f); f.next+=1; }
  }
  if(s.contacts)s.contacts=s.contacts.filter(c=>{
    if(time-c.start<.8)return true;
    if(c.target.contact===c)delete c.target.contact;
    return false;
  });
  s.falls=s.falls.filter(f=>time-f.start<.6);
  s.spellShows = s.spellShows.filter(effect=>time-effect.start<(effect.contributors?1.14:.96));
  s.shots = s.shots.filter(shot=>time-shot.start<.32);
  s.fadingClones=s.fadingClones.filter(c=>time-c.fadeAt<1);
  for(const c of s.clones)if(c.hp<=0 || time>=c.end)retireClone(c);
  s.clones = s.clones.filter(c=>c.hp>0 && time<c.end);
  s.landings = s.landings.filter(impact => time-impact.start < .36);
  refillDeployCharges(s);
  tickReserve(dt);
  if(s.role===2) for(const enemy of game.enemies) {
    const burn=enemy.mineBurn;
    if(!burn) continue;
    while(enemy.hp>0 && burn.next<=game.time && burn.next<=burn.end) {
      strike(enemy,burn.damage,elements[0].light,0,'陷阱');
      burn.next+=1;
    }
    if(burn.next>burn.end) enemy.mineBurn=null;
  }
  fireAutoAttacks(game.player,s,relicEnemy(game.player,s,nearest(game.player,game.enemies,autoRange)));
  for (const c of s.clones) {
    recoverActor(c,c,c,dt);
    moveClone(c,dt);
  }
  for (const t of s.towers) {
    const e = nearest(t,game.enemies,t.kind==='cannon'?260:320);
    t.aiming=!!e;
    if(!e || time<t.next) continue;
    t.firedAt=time;
    const cannon=t.kind==='cannon';
    const origin = cannon ? aimTurret(t,e) : t;
    bolt(origin,e,cannon?10:6,cannon?0:7,null,cannon?'炮塔':'戰塔');
    if(cannon) for(const other of game.enemies) if(other!==e && distance(e,other)<45) strike(other,4,'#ffbc80',1,'炮塔');
    t.next=time+(cannon?4.4:2.6);
  }
}

const salvageCoins = {普通:1,精良:2,稀有:4,史詩:6,傳說:10};

function equipLoot() {
  const s = game.siege;
  const next = game.offerGear ?? s.gearQueue.shift();
  const current = s[next.slot];
  function equip(item) {
    s[item.slot] = item;
    s.lootName = '已裝備 · ' + item.rarity + ' ' + item.name;
    s.lootUntil = game.time + 5;
    refreshHud();
  }
  if (!current) { equip(next); return; }
  game.offerGear=next;setMode('equipment');checkpoint.write();
  showPanel('比較'+slotLabels[next.slot], '選一件保留，另一件按稀有度分解成金幣及 1 符鐵','裝備效果僅在穿戴期間生效');
  const actions = byId('actions');
  actions.className = 'choices';
  actions.replaceChildren(...[current,next].map((item,i)=>{
    const coins=salvageCoins[(i ? current : next).rarity];
    const button = document.createElement('button');
    button.style.setProperty('--rarity',gearColors[item.rarity]);
    button.innerHTML = '<strong>'+gearName(item)+'</strong><small>'+(i?'新拾取':'已裝備')+' · '+item.rarity+'</small><span>'+item.effect+'</span><small>保留此件 · 分解另一件得 '+coins+' 金</small>';
    const icon=document.createElement('i');
    icon.setAttribute('aria-hidden','true');
    setGearArt(icon,item);
    button.prepend(icon);
    button.onclick = () => {
      if(mode!=='equipment' || !button.isConnected) return;
      delete game.offerGear;equip(item); game.gold+=coins; game.shards++; setMode('playing');
    };
    return button;
  }));
  actions.firstElementChild.focus();
}

const creatureArt = new Image();
creatureArt.src='assets/siege-units.webp';
const magicArt = new Image();
magicArt.src='assets/spell-art.webp';

const palisade = new Image();
palisade.src = 'assets/palisade.webp?v=0.2h';

function drawPalisade(s, time) {
  const fall = s.fence > 0 ? 0 : (time - (s.fenceFellAt ?? -2)) / .65;
  if (fall >= 1 || !palisade.naturalWidth) return;
  const count = Math.ceil((RIGHT - LEFT) / 96);
  const width = (RIGHT - LEFT) / count;
  const cellHeight=palisade.naturalHeight/3;
  const height=width*cellHeight/palisade.naturalWidth;
  const age = time - (s.fenceHitAt ?? -2);
  for (let i = 0; i < count; i++) {
    const x = LEFT + width * (i + .5);
    const shake = age < .3 && Math.abs(s.fenceHitX-x) < width ? 3*Math.sin(age*75)*(1-age/.3) : 0;
    ctx.save();
    ctx.translate(x+shake,WALL_TOP-35);
    if (fall > 0) {
      ctx.globalAlpha = 1-fall;
      ctx.rotate((i%2 ? .28 : -.28)*fall);
      if(fall<.4) ctx.scale(1,1-fall);
    }
    const state=fall>=.4 ? 2 : s.chippedFence.has(i) || fall>0 ? 1 : 0;
    ctx.drawImage(cleanSheet(palisade,1,3),0,state*cellHeight,palisade.naturalWidth,cellHeight,-width/2,-height,width+1,height);
    ctx.restore();
  }
}

const turretHeads = new Image();
turretHeads.src = 'assets/turret-heads.webp?v=0.2h';
const muzzleLength = 28;

function aimTurret(unit, enemy) {
  const dx = enemy.x - unit.x;
  const dy = enemy.y - (unit.y - 9);
  const gap = Math.hypot(dx, dy);
  unit.bearing = Math.atan2(dx, -dy);
  unit.firedAt = game.time;
  const reach = Math.min(gap, muzzleLength);
  return {x: unit.x + Math.sin(unit.bearing) * reach,
    y: unit.y - 9 - Math.cos(unit.bearing) * reach};
}

function drawTurret(unit, cannon, time) {
  const x = unit.x, y = unit.y;
  ellipse(x,y+5,24,9,'#121118a8');
  if (!cannon && time<unit.commandUntil) {
    ctx.save();
    ctx.strokeStyle=unit.enchantment ? spellMaterials[unit.enchantment].ink : '#9de8d2';
    ctx.globalAlpha=.7;ctx.lineWidth=2;
    ctx.beginPath();ctx.ellipse(x,y+4,21,8,0,-Math.PI/2,-Math.PI/2+TAU*clamp((unit.commandUntil-time)/3,0,1));ctx.stroke();
    ctx.restore();
  }
  const hitAge=time-(unit.hitAt ?? -5);
  const jolt=hitAge<.18 ? Math.sin(hitAge*70)*2*(1-hitAge/.18) : 0;
  atlasStamp(emplacementModel,cannon ? 0 : 2,x+jolt,y-4,54);
  ctx.save();
  ctx.translate(x,y-9);
  ctx.rotate(unit.bearing || 0);
  const age = time - (unit.firedAt ?? -10);
  const recoil = age < .23 ? Math.sin(Math.PI * age / .23) * 4 : 0;
  const cell = turretHeads.naturalHeight;
  if (cell) ctx.drawImage(cleanSheet(turretHeads,2,1),cannon ? cell : 0,0,cell,cell,-28,-muzzleLength+recoil,56,56);
  if (!cannon) {
    const active=time<unit.commandUntil;
    ctx.globalAlpha=active ? 1 : .48;
    ctx.shadowBlur = active ? 9 : 2;
    ctx.shadowColor = unit.enchantment ? spellMaterials[unit.enchantment].ink : elements[unit.element].light;
    ellipse(0,recoil,3.4,4.5,ctx.shadowColor);
    if (unit.enchantment) materialStamp(spellMaterials[unit.enchantment].tile,0,recoil,17,17,-(unit.bearing||0));
  }
  if (age < .10) {
    ctx.globalAlpha = 1-age/.10;
    polygon([[-4,-25],[0,-40],[4,-25]],cannon ? '#ffe4a3' : elements[unit.element].light);
  }
  ctx.restore();
}

function atlasStamp(image, id, x,y,size, rotation=0) {
  if (!image.naturalWidth) return;
  const cell=image.naturalWidth/4;
  ctx.save();
  ctx.translate(x,y);
  if(rotation) ctx.rotate(rotation);
  ctx.drawImage(cleanSheet(image,4,Math.round(image.naturalHeight/cell),image===magicArt||image===burstAtlas),id%4*cell,Math.floor(id/4)*cell,cell,cell,-size/2,-size/2,size,size);
  ctx.restore();
}

const puppetGait = new Image();
puppetGait.src='assets/puppet-gait.webp';
const puppetAtlas = new Image();
puppetAtlas.src='assets/puppet-directions.webp';

function isOrdinaryPuppet(u) {
  return (u.aspect & (u.aspect-1))===0;
}

function drawPuppetWire(u,time){
  const p=game.player,side=u.x>=p.x?1:-1;
  const grip=conductorGrip(p,time,side);
  const x=p.x+grip.x*modelScale;
  const y=p.y+12+(grip.y-12)*modelScale;
  const castAge=time-(p.castAt ?? -1);
  if(castAge>=0 && castAge<.36){
    ctx.save();ctx.globalAlpha*=1-castAge/.36;ctx.strokeStyle='#ffe1a5';ctx.lineWidth=1;
    ctx.beginPath();ctx.arc(x,y,2+castAge*12,0,TAU);ctx.stroke();ctx.restore();
  }
  const dx=u.x-x,dy=u.y-19-y;
  const slack=5+Math.min(18,Math.abs(dx)*.10);
  ctx.save();
  ctx.beginPath();ctx.moveTo(x,y);
  ctx.bezierCurveTo(x+dx*.28,y+slack+dy*.3,x+dx*.7,y+slack+dy*.72,u.x,u.y-19);
  ctx.strokeStyle='#242238c9';ctx.lineWidth=2.3;ctx.stroke();
  const lit=protecting()||overdriven(u);
  ctx.strokeStyle=lit?threadInk(u):spellMaterials[u.aspect].ink;ctx.globalAlpha=lit?.96:.55;
  if(lit){
    ctx.save();ctx.lineWidth=5;ctx.globalAlpha=.24;ctx.stroke();ctx.restore();
  }
  ctx.lineWidth=lit?1.85:1;ctx.stroke();
  if (!matchReducedMotion.matches) {
    ctx.setLineDash(lit?[10,29]:[7,51]);ctx.lineDashOffset=-time*(lit?132:70);ctx.strokeStyle=lit?'#f7ffff':'#fff6db';ctx.stroke();
  }
  ctx.restore();
}

function drawPuppet(u,time) {
  if (!puppetAtlas.naturalWidth) return;
  const advanced=!isOrdinaryPuppet(u);
  const returning=clamp((time-(u.recalledAt ?? -1))/.22,0,1);
  const facing=u.facing ?? 0;
  const heading=facing*Math.PI/4;
  const dx=Math.sin(heading),dy=-Math.cos(heading);
  const age=time-(u.firedAt ?? -10);
  const kick=age>=0 && age<.30 ? Math.sin(Math.PI*age/.30)*(1-age/.30) : 0;
  const step=u.moving ? Math.sin((u.stride || 0)*Math.PI/2) : 0;
  const flying=advanced && (u.element===1 || u.element===3);
  const lift=flying ? 4+2*Math.sin(time*5+u.element) : Math.abs(step)*.65;
  const material=spellMaterials[u.aspect].ink;
  const pose=(advanced?2:0)+(age>=0 && age<.24 ? 1 : 0);
  const cell=puppetAtlas.naturalHeight/4;
  const column=4*Math.min(facing,8-facing)+u.element;
  const size=(advanced ? 53 : 49)*Math.min(1.23,modelScale);
  ctx.save();
  ctx.translate(u.x,u.y);
  if(returning<1){
    ctx.strokeStyle=material;ctx.lineWidth=1.4;ctx.beginPath();
    ctx.ellipse(0,1,6+returning*14,3+returning*3,0,0,TAU);ctx.stroke();
    ctx.globalAlpha*=returning;
  }
  ellipse(0,3,flying?11:13,4,'#100e1888');
  ctx.save();
  ctx.translate(-dx*kick*4,2-lift-dy*kick*3);
  ctx.rotate(dx*kick*.035);
  ctx.scale(facing>4?-1:1,1);
  const lit=protecting()||overdriven(u);
  if(lit){
    ctx.shadowBlur=7;ctx.shadowColor=threadInk(u);
  }
  if(u.moving && puppetGait.naturalWidth){
    const frame=Math.floor((u.stride || 0)*2)%8, tile=puppetGait.naturalWidth/20;
    ctx.drawImage(cleanSheet(puppetGait,20,32),column*tile,(pose*8+frame)*tile,tile,tile,-size/2,-size,size,size);
  } else ctx.drawImage(cleanSheet(puppetAtlas,20,4),column*cell,pose*cell,cell,cell,-size/2,-size,size,size);
  if(lit){
    ctx.shadowBlur=0;
    paintPuppetCore(u,time,Math.abs(dx),dy,size);
  }
  ctx.restore();
  if(age>=0 && age<.32) {
    ctx.globalAlpha*=1-age/.32;
    ctx.strokeStyle=material;ctx.fillStyle=material;ctx.lineWidth=1.5;
    ctx.translate(dx*19,-22+dy*14-lift);ctx.rotate(heading+age*3);
    for(let i=0;i<4;i++) {
      ctx.rotate(TAU/4);
      const r=4+age*24;
      if(u.element===1) ellipse(r,0,2,3,material);
      else if(u.element===2) ctx.fillRect(r,-2,3,3);
      else if(u.element===0) polygon([[r,-2],[r+6,0],[r,2]],material);
      else {ctx.beginPath();ctx.arc(0,0,r,0,1);ctx.stroke();}
    }
  }
  ctx.restore();
}

function drawClonePhase(c,time,leaving){
  const frame=clamp(Math.floor((time-(leaving?c.fadeAt:c.bornAt))*12),0,11);
  const visible=(leaving ? 11-frame : frame+1)/12;
  const age=(frame+.5)/12;
  const top=c.y-68*modelScale, height=76*modelScale;
  ctx.save();
  ctx.beginPath();
  for(let i=0;i<14;i++){
    const y=top+i*height/14;
    const fragment=clamp(visible*1.6-((i*7)%13)/22,0,1);
    ctx.rect(c.x-48*fragment,y,96*fragment,height/14+.3);
  }
  ctx.clip();ctx.globalAlpha=.68*visible;ctx.filter='hue-rotate(150deg) saturate(1.45)';
  drawMage(c,time);ctx.restore();
  ctx.save();ctx.translate(c.x,c.y);ctx.globalCompositeOperation='screen';
  ctx.strokeStyle='#a2f5ff';ctx.fillStyle='#b6ebff';ctx.globalAlpha=.85*Math.sin(Math.PI*age);
  ctx.lineWidth=1.8;
  for(let i=0;i<2;i++){
    ctx.beginPath();ctx.ellipse(0,1-i*36*age,13+19*age,4+4*age,0,age*6+i,age*6+i+5.4);ctx.stroke();
  }
  for(let i=0;i<14;i++){
    const t=(age+i*.17)%1,a=i*2.4+age*2,r=leaving?12+21*t:28-20*t;
    const x=Math.cos(a)*r,y=-t*64+Math.sin(a)*6;
    ctx.fillRect(x,y,2,3+4*(1-t));
  }
  ctx.restore();
}
// Damage is clocked exclusively by tickReserve and advanceTowerChains.
function illuminateTower(unit,time){
  const beam=unit.beam;
  if(!beam || unit.hp<=0 || time>=unit.commandUntil || time>=unit.next)return;
  const mask=beam.mask,ink=spellMaterials[mask].ink;
  const quiet=matchReducedMotion.matches;
  let from={x:unit.x,y:unit.y-9};
  ctx.save();ctx.globalCompositeOperation='screen';ctx.lineCap='round';
  for(const [i,link] of beam.links.entries()){
    const to=link.target,age=time-link.at;
    const connected=i ? distance(from,to)<=refractionRange() : distance(unit,to)<=towerRange();
    if(connected && to.hp>0 && (i===0 || from.hp>0)){
      const spark=quiet?0:Math.max(0,1-age*4);
      const width=(i?2.4-i*.09:3.1)+spark*1.8;
      ctx.save();ctx.translate(from.x,from.y);
      ctx.rotate(Math.atan2(to.y-from.y,to.x-from.x));
      const span=distance(from,to);
      ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(span,0);
      const fade=Math.min(1,(unit.next-time)*6,(unit.commandUntil-time)*8);
      for(const [scale,alpha,tint] of [[5,.13,ink],[2.4,.43,ink],[1,.92,ink],[.44,.97,'#fffde7']]){
        ctx.lineWidth=width*scale;ctx.strokeStyle=tint;ctx.globalAlpha=alpha*fade;ctx.stroke();
      }
      if(!quiet){
        const d=((age*1.9)%1)*span;
        magicVolume.light(mask,d,0,width*5,.73);
        ellipse(d,0,Math.min(10,span*.07),width*.43,'#fffdec');
      }
      magicVolume.light(mask,span,0,12+spark*26,.82);
      ctx.restore();
    }
    from=to;
  }
  ctx.restore();
}

function drawTowerRanges(){
  const s=game.siege;
  if(s.role!==3 || guideOwner!==fixedSkillButton || game.transition)return;
  const towers=s.units.length?s.units:skillSites(s,towerEdgePoint(game.player.x));
  const range=towerRange();
  ctx.save();
  ctx.beginPath();ctx.rect(LEFT,24,RIGHT-LEFT,WALL_TOP-24);ctx.clip();
  ctx.lineWidth=2.2;
  for(const unit of towers){
    const ink=elements[unit.element]?.light||'#ffe6ad';
    ctx.beginPath();ctx.arc(unit.x,unit.y,range,Math.PI,TAU);
    ctx.save();ctx.globalAlpha=.035;ctx.fillStyle=ink;ctx.fill();ctx.restore();
    ctx.strokeStyle=ink;ctx.globalAlpha=.84;ctx.setLineDash(s.units.length?[]:[9,6]);ctx.stroke();
    ctx.globalAlpha=.45;ctx.setLineDash([3,9]);ctx.beginPath();
    ctx.moveTo(unit.x,unit.y);ctx.lineTo(unit.x,unit.y-range);ctx.stroke();
    ctx.globalAlpha=1;
  }
  ctx.restore();
}
function drawTowerWard(u,time){
  if(!u.shieldPct)return;
  const quiet=matchReducedMotion.matches;
  const hit=quiet?0:Math.max(0,1-(time-(u.hitAt??-1))*3.5);
  const r=26+hit*4;
  ctx.save();ctx.translate(u.x,u.y-17);
  const edge=ctx.createRadialGradient(0,0,5,0,0,r);
  edge.addColorStop(0,'#54efed00');edge.addColorStop(.83,'#4bb7ff1c');
  edge.addColorStop(1,'#88ffec7a');
  ctx.fillStyle=edge;ctx.strokeStyle='#b9fff4';ctx.lineWidth=1.3+hit*1.8;
  ctx.globalAlpha=.6+hit*.4;ctx.beginPath();ctx.arc(0,0,r,0,TAU);ctx.fill();
  for(let j=0;j<6;j++){
    const a=TAU*j/6+(quiet?0:time*.38);
    ctx.beginPath();ctx.arc(0,0,r,a,a+.74);ctx.stroke();
  }
  if(guideOwner===fixedSkillButton){
    ctx.globalAlpha=1;ctx.font='bold 18px sans-serif';ctx.textAlign='center';
    ctx.strokeStyle='#091b26';ctx.lineWidth=5;ctx.fillStyle='#c0fff0';
    const txt=u.shieldPct+'%';ctx.strokeText(txt,0,-31);ctx.fillText(txt,0,-31);
  }
  ctx.restore();
  if(u.burst){
    const f=u.burst,t=(time-f.start)/.32;
    if(t>=0 && t<1){
      ctx.save();ctx.strokeStyle=f.ink;ctx.globalAlpha=(1-t)*.8;ctx.lineWidth=3;
      ctx.beginPath();ctx.arc(f.x,f.y,f.radius*(quiet?1:1-(1-t)**3),0,TAU);ctx.stroke();ctx.restore();
    }
  }
}
function drawSiege(time) {
  const s=game.siege;
  for(const f of s.fields){
    magicVolume.weather(f,time);

  }
  if (s.role===1) for(const unit of s.units) drawPuppetWire(unit,time);
  for (const unit of s.units) {
    if (s.role === 3) {
      if(unit.guardLane && s.focusUntil>time){
        ctx.save();ctx.strokeStyle='#99f5e3a0';ctx.setLineDash([7,6]);ctx.lineWidth=1.8;
        ctx.beginPath();ctx.moveTo(unit.x,unit.y);ctx.lineTo(s.focusPoint.x,s.focusPoint.y);ctx.stroke();
        ctx.fillStyle='#82f0d615';ctx.fillRect(s.focusPoint.x-52,Math.max(24,unit.y-towerRange()),104,towerRange());ctx.restore();
      }
      const toss=unit.toss;
      if(toss && time-unit.placed<.32){
        const t=clamp((time-unit.placed)/.32,0,1);
        const x=toss.x+(unit.x-toss.x)*t,y=toss.y+(unit.y-toss.y)*t;
        ctx.save();ctx.translate(x,y-34*Math.sin(Math.PI*t));ctx.rotate(.35*(1-t));
        atlasStamp(emplacementModel,2,0,0,45+9*t);ctx.restore();
      }else {drawTurret(unit,false,time);drawTowerWard(unit,time);illuminateTower(unit,time);}
    }
    else if (s.role === 1) drawPuppet(unit,time);
    else if (!unit.flight) drawTrap(unit,time);
  }
  for (const impact of s.landings) drawMineLanding(impact,time);
  for (const tower of s.towers) {
    if (tower.kind === 'cannon') drawTurret(tower,true,time);
    else drawWatchtower(tower,time);
  }
  const forts = s.role === 3 ? s.towers.concat(s.units) : s.towers;
  for (const fort of forts) {
    if (fort.hp >= fort.maxHp) continue;
    ctx.fillStyle='#211c25';
    ctx.fillRect(fort.x-14,fort.y+9,28,3);
    ctx.fillStyle=time-fort.hitAt<.18 ? '#fff3d4' : '#e4a967';
    ctx.fillRect(fort.x-14,fort.y+9,28*fort.hp/fort.maxHp,3);
  }
  drawPalisade(s,time);
  for(const c of s.fadingClones)drawClonePhase(c,time,true);
  for(const c of s.clones){
    if(time-c.bornAt<1)drawClonePhase(c,time,false);
    else {
      ctx.save();ctx.globalAlpha=.68;ctx.filter='hue-rotate(150deg) saturate(1.3)';
      drawMage(c,time);ctx.restore();
    }
    atlasStamp(magicArt,5,c.x,c.y+8,28,time*.8);
    const y=c.y+12-67*modelScale, width=28*modelScale;
    ctx.fillStyle='#131724';ctx.fillRect(c.x-width/2-1,y-1,width+2,5);
    ctx.fillStyle=game.time-c.hitAt<.18 ? '#fff3cc' : '#86cfc3';
    ctx.fillRect(c.x-width/2,y,width*c.hp/c.maxHp,3);
    const remaining = clamp((c.end-game.time)/Math.max(.001,c.end-c.bornAt),0,1);
    ctx.fillStyle='#261c13';
    ctx.fillRect(c.x-width/2,y-4,width,2);
    ctx.fillStyle='#f4d78e';
    ctx.fillRect(c.x-width/2,y-4,width*remaining,2);
  }
  for(const shot of s.shots){
    const u=clamp((time-shot.start)/(shot.flight ?? .22),0,1);
    const x=shot.from.x+(shot.to.x-shot.from.x)*u,y=shot.from.y+(shot.to.y-shot.from.y)*u;
    ctx.save();ctx.globalAlpha=Math.min(1,(.32-time+shot.start)*10);
    // Bolts resolve instantly. Anchor the trailing head to its impact with a thin initial beam.
    if(shot.mask){
      spellMotion.link(ctx,shot.mask,shot.from,shot.to,clamp((time-shot.start)/.32,0,1),1.7*(shot.scale??1),shot.start);
    }
    const swell=clamp((u-.7)/.3,0,1);
    if(shot.mask)magicVolume.mist(shot.mask,x,y,(35+17*swell)*(shot.scale??1),time-shot.start);
    else atlasStamp(magicArt,shot.art,x,y,(22+13*swell)*(shot.scale ?? 1));
    ctx.restore();
  }
  if (towerHintActive(s)) {
    const edge=towerEdgePoint(game.player.x),sites=skillSites(s,edge);
    ctx.save();
    ctx.strokeStyle=(!sites.length || towerBlocked(s,sites))?'#ff7771':'#b5f1ce';ctx.globalAlpha=.82;ctx.lineWidth=2;
    for(const site of sites.length?sites:[edge]) {
      ctx.beginPath(); ctx.moveTo(site.x-7,site.y-5); ctx.lineTo(site.x,site.y);
      ctx.lineTo(site.x+7,site.y-5); ctx.stroke();
    }
    ctx.restore();
  }
  if(s.placing && s.cursor && !thumbAim?.cancel){
    let cursor=s.cursor, valid=true;
    if(s.role===3) {
      const edge=towerEdgePoint(cursor.x);
      ctx.fillStyle='#78ebcb29';
      ctx.fillRect(LEFT+24,edge.y-14,RIGHT-LEFT-48,28);
      ctx.strokeStyle='#9cebd3';ctx.lineWidth=2;
      ctx.beginPath();ctx.moveTo(LEFT+24,edge.y);ctx.lineTo(RIGHT-24,edge.y);ctx.stroke();
      valid=onTowerEdge(cursor);
      if(valid) cursor=edge;
    }
    const sites=valid ? skillSites(s,cursor) : [];
    ctx.strokeStyle=sites.length?'#9df5f7':'#ff7771';ctx.lineWidth=2;
    for(const site of sites.length?sites:[cursor]){
      ctx.beginPath();ctx.arc(site.x,site.y,23,0,TAU);ctx.stroke();
      if(!sites.length)continue;
      ctx.save();
      if(s.role===3){
        ctx.globalAlpha=.58;
        drawTurret({...site,element:s.unitsPlaced%4},false,time);
      }else{
        let last=site,next;
        while((next=bouncePoint(last))){
          ctx.beginPath();ctx.arc(next.x,next.y,blastRadius({placed:time}),0,TAU);ctx.stroke();
          ctx.setLineDash([4,6]);ctx.beginPath();ctx.moveTo(last.x,last.y);ctx.lineTo(next.x,next.y);ctx.stroke();ctx.setLineDash([]);
          last=next;
        }
        const f=mineFlight(site),radius=blastRadius({placed:time});
        ctx.strokeStyle='#d6b5ff';ctx.fillStyle='#bc8aff16';ctx.lineWidth=1.6;
        ctx.beginPath();ctx.arc(last.x,last.y,radius,0,TAU);ctx.fill();ctx.stroke();
        ctx.setLineDash([5,5]);ctx.beginPath();ctx.moveTo(f.x,f.y-f.lift);
        ctx.quadraticCurveTo((f.x+site.x)/2,(f.y-f.lift+site.y)/2-2*f.height,site.x,site.y);ctx.stroke();
        atlasStamp(trapModel,4,last.x,last.y,35);
      }
      ctx.restore();
    }
  }
}

const echoAspects=[5,10,12,9];
const kitNames = ['分身','傀儡','陷阱','箭塔'];
function reserveLimit(s) {
  if (s.role === 1) return Math.min(2+s.tier,elements.length)*s.summonFactor;
  if (s.role===3) return 3*s.summonFactor;
  return Infinity;
}

function deployReserve(point) {
  const s=game.siege;
  if (s.role===3) {
    if (!onTowerEdge(point)) return;
    point=towerEdgePoint(point.x);
  }
  if (s.units.length >= reserveLimit(s)) s.units.shift();
  let element = s.unitsPlaced++ % elements.length;
  let aspect=1<<element;
  if (s.role===1) {
    const n=Math.min(2+s.tier,elements.length);
    const allowed=[1,2,4,8].slice(0,n);
    if(s.summonFactor===2) allowed.push(...echoAspects.slice(0,n));
    aspect=allowed.find(mask=>!s.units.some(u=>u.aspect===mask));
    element=aspect & (aspect-1) ? echoAspects.indexOf(aspect) : Math.log2(aspect);
  }
  const towerHp=s.role===3 ? towerSpecs(s).hp : undefined;
  const warmup=(trained('winding') ? .35 : .7)/(s.role===1 ? puppetAttackRate(game.level) : 1);
  const unit = {...point,element,aspect,next:game.time+warmup,
    placed:game.time,size:46,blastBonus:0,boost:1,hp:s.role===3 ? towerHp : undefined,maxHp:s.role===3 ? towerHp : undefined};
  if (s.role===3){
    fitTower(unit,s);
    unit.commandUntil=game.time+(trained('command-time') ? 3.6 : 3);
  }
  if (s.role === 2) {
    const p = game.player;
    faceDirection(p,point.x-p.x,point.y-p.y);
    p.castAt = p.throwAt = game.time;
    p.throwSide = point.x >= p.x ? 1 : -1;
    unit.flight=mineFlight(point);
    unit.placed = unit.flight.release+unit.flight.duration;
    unit.blastsUsed = 0;
  }
  s.units.push(unit);
}
function mineFlight(point){
  const p=game.player,angle=Math.atan2(point.y-p.y,point.x-p.x);
  const duration = clamp(.28+distance(p,point)/1250,.28,.76)*(trained('fast-throw') ? .8 : 1);
  return {x:p.x+15*modelScale*Math.cos(angle), y:p.y+12+(7*Math.sin(angle)-12)*modelScale, lift:26*modelScale,
      release:game.time+.09, duration, height:26+duration*64, spin:point.x>=p.x ? 1 : -1};
}
function mineCharged(trap){
  return game.time-trap.placed >= (trained('short-fuse') ? 1.25 : 1.5);
}
function blastRadius(trap) {
  const base=(46+10*game.siege.tier)*1.8*(game.talents.includes('blast-ring')?1.12:1);
  const cap=base+(trained('sensitive')?8:0)+(trained('pressure')?clamp((trap.size??46)-46,0,50):0);
  const age=Math.max(0,game.time-(trap.landedAt??trap.placed));
  return Math.min(cap,base*(.5+.1*age));
}

function trapTriggered(trap) {
  if (trap.flight || trap.link || game.time < trap.rearmAt) return null;
  return nearest(trap,game.enemies,blastRadius(trap));
}

function drawFlyingMine(trap,time) {
  const f=trap.flight;
  const t=clamp((time-f.release)/f.duration,0,1);
  const x=f.x+(trap.x-f.x)*t;
  const groundY=f.y+(trap.y-f.y)*t;
  const lift=f.lift*(1-t)+4*f.height*t*(1-t);
  const shadow=1-lift/(f.height+35);
  ctx.save();
  ctx.globalAlpha=.24+.38*shadow;
  ellipse(x,groundY+3,7+6*shadow,3+2*shadow,'#17121c');
  ctx.globalAlpha=1;
  ctx.translate(x,groundY-lift);
  const rotation=f.spin*t*Math.PI*2;
  atlasStamp(trapModel.naturalWidth ? trapModel : magicArt,trapModel.naturalWidth ? 4 : 5,0,0,31+8*t,rotation);
  ctx.restore();
}

function drawMineLanding(impact,time) {
  const t=clamp((time-impact.start)/.36,0,1);
  ctx.save();
  ctx.translate(impact.x,impact.y+2);
  ctx.globalAlpha=(1-t)*.65;
  ctx.strokeStyle='#c2a28b';
  ctx.lineWidth=2*(1-t)+.5;
  ctx.beginPath();
  ctx.ellipse(0,0,8+23*t,3+9*t,0,0,TAU);
  ctx.stroke();
  for(let i=0;i<7;i++) {
    const a=i*2.4+impact.x*.07;
    const r=(12+i*3)*t;
    const x=Math.cos(a)*r, y=Math.sin(a)*r*.42;
    ellipse(x,y-28*t*(1-t),2+(i%3),1.6,i%2 ? '#866e61' : '#c4b09a');
  }
  ctx.restore();
}

function drawTrap(trap,time=game.time) {
  const mask=trap.spellMask || 0;
  ctx.save();
  ctx.strokeStyle=mask ? elements[trap.element].light : '#d0c1e5';
  ctx.globalAlpha=.17;
  ctx.lineWidth=1.5;
  ctx.beginPath();ctx.arc(trap.x,trap.y,blastRadius(trap),0,TAU);ctx.stroke();
  ctx.globalAlpha=1;
  const age=game.time-trap.placed;
  if (game.time<trap.rearmAt) ctx.globalAlpha=.5+.16*Math.cos(age*12);
  const settle = clamp(age/.17,0,1);
  if (!trap.blastsUsed && settle<1) {
    const bounce=Math.sin(settle*Math.PI);
    ctx.translate(trap.x,trap.y-4*bounce);
    ctx.scale(1+.12*(1-settle),1-.15*(1-settle));
    ctx.translate(-trap.x,-trap.y);
  }
  const frame=age<.44 ? Math.floor(age/.11) : 4+Math.floor(age*2)%2;
  if(trapModel.naturalWidth) atlasStamp(trapModel,frame,trap.x,trap.y,43);
  else atlasStamp(magicArt,5,trap.x,trap.y,45);
  if(mask)magicVolume.mist(mask,trap.x,trap.y,35,age);
  for(let i=0;i<4;i++) if(mask & (1<<i)){
    const angle=i*TAU/4-Math.PI/2;
    const x=trap.x+19*Math.cos(angle), y=trap.y+15*Math.sin(angle);
    ellipse(x,y,6,6,'#191524');
    drawMagicStamp(i,0,x,y,14,0);
  }
  ctx.restore();
  paintMineSignal(trap,time);
}

function trapBlastLimit(s,tier=s.tier) {
  return (1+Math.min(2,tier))*s.summonFactor;
}

function triggerTrap(unit) {
  const s=game.siege;
  if(!s.units.includes(unit)||unit.flight||game.time<unit.rearmAt||unit.link?.at>game.time)return;
  const index=unit.link?.index||0;
  delete unit.link;
  if(!index)linkMines(unit);
  let hitEnemy=false;
  soundscape.play('trigger',unit.element);
  const charged=mineCharged(unit);
  const radius = blastRadius(unit);
  queueBattleSpell(unit,unit,unit.spellType || 'single',unit.element,unit.spellMask || (1<<unit.element),false,radius);
  if (charged || unit.spellMask) game.bullets = game.bullets.filter(b => distance(unit,b) > radius+b.r+(trained('null-shell') ? 20 : 0));
  for(const e of game.enemies) {
    if(e.hp<=0 || distance(unit,e)>radius+e.radius) continue;
    if(!e.part)hitEnemy=true;
    const power=trapRates[index]*((trained('mine-core') ? 29 : 26)+6*game.siege.tier+(unit.castPower || 0))*unit.boost*game.power*multiplier();
    strike(e,(1+maskAffinity(unit.spellMask,e,unit.elementCounts))*power*(charged ? (trained('full-charge') ? 1.65 : 1.5) : 1)*((e.boss || e.captain) && trained('siege-mine') ? 1.12 : 1),elements[unit.element].light,1,'陷阱');
    if(e.hp<=0) continue;
    const mask=unit.spellMask || 0;
    if(mask)markImpact(e,mask);
    applyFusion(mask,e,unit,undefined,unit.elementCounts);
    const control=controlScale(e)*(e.boss?.35:1);
    if(!(mask & (mask-1))){
      if(mask & 1) {
        if(!e.mineBurn || e.mineBurn.end<=game.time) e.mineBurn={next:game.time+1};
        e.mineBurn.end=game.time+(trained('cinder') ? 4 : 3);
        e.mineBurn.damage=4*game.power*(1+affinityFor(0,e));
      }
      if((mask & 2)&&!airborne(e)) e.mineSlowUntil=game.time+(trained('brine') ? 4 : 3)*control;
      if(charged || (mask & 4)) e.rootUntil=Math.max(e.rootUntil || 0,game.time+control*(mask & 4 ? (charged ? 3 : 1.5)+(trained('anchor') ? .5 : 0) : 2));
      if(mask & 8) e.y=Math.max(24,e.y-control*(trained('wind-shear') ? 60 : 48));
    }
    e.siegeTime=game.time+2.7*controlScale(e);
    e.shot=Math.max(e.shot,(charged ? 3.5 : 1.8)*controlScale(e));
    e.aimAngle=null;
  }
  if(hitEnemy)feedback();
  unit.blastsUsed++;
  if (unit.blastsUsed < trapBlastLimit(game.siege)) {
    unit.placed = game.time;
    unit.rearmAt = game.time+(trained('reset-spring') ? 1.2 : 1.5);
  } else {
    finishMine(unit);
  }
}
function reserveCast(cast,type,cards,field) {
  const s=game.siege;
  const charge = rankedPower(cast,cast.spell.power * (1 + .3*(cards.length-1)) * cast.damageRate);
  if(s.role===1) {
    for(const u of s.units) {
      const matches = cards.filter(c=>u.aspect & (1<<c.element)).length;
      u.boost += matches*.18*(trained('inlay') ? 1.15 : 1)/u.boost;
      if (matches) {
        if(cards.length===5){
          u.overdriveUntil=game.time+3;
          adjustTempo(u);
        }
        u.nextFusion=cast.elementMask;
        u.nextWeights=cast.weights;
        u.chargedPattern=type;
        u.chargedRank=cast.rankFactor;
        u.fusionPoint={...cast.point};
        u.rapidShots = Math.min(trained('spool') ? 8 : 6, (u.rapidShots || 0) + 2*matches);
        u.next = Math.min(u.next,game.time+(trained('quick-thread') ? .09 : .18));
      }
    }
  } else if(s.role===2) {
    cast.infused??=new Set();
    const targets=s.units.filter(trap=>!trap.flight && !cast.infused.has(trap) && (field || spellOverlaps(cast,{...trap,radius:blastRadius(trap)})));
    if(!targets.length)return;
    for(const u of targets) {
      cast.infused.add(u);
      {
        u.boost+=trained('tuning') ? .40 : .35;
        if(type==='pair') u.size=Math.min(trained('pressure') ? 96 : 86,u.size+(trained('pressure') ? 25 : 20));
        u.blastBonus=Math.min(100,u.blastBonus+16+4*(cards.length-1));
      }
      u.element=cast.element;
      u.spellType=type;
      u.elementCounts ??= [0,0,0,0];
      for(const card of cards)u.elementCounts[card.element]++;
      u.spellMask=(u.spellMask || 0) | cast.elementMask;
      u.castPower=charge;
      if (!field) queueBattleSpell(cast.origin,u,type,cast.element,u.spellMask,true,blastRadius(u));
    }
    const names=spellMaterials[targets[0].spellMask].name;
    showNotice(targets.length===1 ? names+'地雷 · 爆炸半徑 '+Math.round(blastRadius(targets[0])) : '元素注入 · '+targets.length+' 枚地雷');
    for(const u of targets) if(trapTriggered(u)) triggerTrap(u);
  } else {
    s.focusEnemy = nearest(cast.point, game.enemies, trained('lock') ? 100 : 80);
    s.focusUntil = game.time + 3;
    s.focusPoint = {...cast.point};
    s.laneOrder=!s.focusEnemy && !field && !nearest(cast.point,s.units,30);
    const aimedTower = !field && nearest(cast.point,s.units,30);
    const mixed = cast.elementMask & (cast.elementMask-1);
    for(const tower of aimedTower ? [aimedTower] : s.units) {
      if (mixed) {tower.enchantment=cast.elementMask;tower.enchantWeights=cast.weights;}
      tower.element=cast.element;
      tower.spellType=type;
      tower.spellMask=tower.enchantment || cast.elementMask;
      tower.guardLane=s.laneOrder && distance(tower,cast.point)<=towerRange();
      if (aimedTower || tower.guardLane || s.focusEnemy && distance(tower,s.focusEnemy)<=towerRange()) {
        tower.commandUntil=game.time+(trained('command-time') ? 3.6 : 3);
        if(trained('field-tools'))tower.hp=Math.min(tower.maxHp,tower.hp+2);
        tower.castPower=charge*(trained('conductor') ? .8 : .65);
        tower.next=game.time;
      }
      if (!field && type!=='royal') queueBattleSpell(cast.origin,tower,type,cast.element,tower.spellMask,true);
    }
    if (mixed && !field) showNotice(spellMaterials[cast.elementMask].name+'附魔 · '+(aimedTower?'指定箭塔':'全體箭塔'));

  }
}
const puppetAttackRange = 450;
const puppetLeash = 18*characterWidth;
function puppetAttackRate(level){return 1+(level-1)*.01;}
function puppetLevelUp(){
  const ratio=puppetAttackRate(game.level-1)/puppetAttackRate(game.level);
  for(const puppet of game.siege.units){
    if(puppet.next>game.time)puppet.next=game.time+(puppet.next-game.time)*ratio;
  }
}

const puppetHeroGap=62;
const puppetPeerGap=50;

function wallLeashPoint(x,y) {
  const p=game.player;
  x=clamp(x,walkableWall.left,walkableWall.right);
  y=clamp(y,walkableWall.top,walkableWall.bottom);
  const scale=Math.min(1,puppetLeash/(Math.hypot(x-p.x,y-p.y)||1));
  return {x:p.x+(x-p.x)*scale,y:p.y+(y-p.y)*scale};
}

function puppetSpotFree(point,self) {
  return distance(point,game.player)>=puppetHeroGap &&
    game.siege.units.every(u=>u===self || distance(point,u)>=puppetPeerGap);
}

function nearestPuppetSpace(unit,x,y) {
  const anchor=wallLeashPoint(x,y);
  if (puppetSpotFree(anchor,unit)) return anchor;
  // Scan outwards from the obstructed position. Most moving contacts resolve on the first ring.
  for(let r of [3,6,12,20,32,48,64,82,104,130,162,200,240,280,330,400,480,560]){
    for(let i=0;i<24;i++){
      const angle=i*TAU/24;
      const point=wallLeashPoint(anchor.x+Math.cos(angle)*r,anchor.y+Math.sin(angle)*r);
      if(puppetSpotFree(point,unit)) return point;
    }
  }
  return null;
}

function moveToClearSpot(u,point) {
  if(distance(u,point)>18 && game.time>u.placed+.1){
    // The wall narrows to a dead end. Reel the construct back through its tether.
    u.recalledAt=game.time;
    addSparks(u.x,u.y-10,spellMaterials[u.aspect].ink,5,'star');
  }
  u.x=point.x;u.y=point.y;
}

function settlePuppets() {
  const p=game.player,units=game.siege.units;
  for(const u of units){
    const point=nearestPuppetSpace(u,u.x,u.y);
    if(point){moveToClearSpot(u,point);continue;}
    // Crowded wall corner: assign each construct the nearest remaining clear slot.
    const side=p.x<(walkableWall.left+walkableWall.right)/2?1:-1;
    const slots=[];
    for(let col=0;col<4;col++) for(const y of [walkableWall.top,walkableWall.bottom]){
      slots.push({x:p.x+side*(68+col*57),y});
    }
    for(const member of units){
      const best=slots.reduce((a,b)=>distance(member,a)<=distance(member,b) ? a : b);
      moveToClearSpot(member,best);
      slots.splice(slots.indexOf(best),1);
    }
    break;
  }
}

function patrolPuppet(u,slot,dt) {
  const player=game.player;
  if (!u.patrol || game.time>=u.patrol.next) {
    const threat=nearest(u,game.enemies);
    const angle=game.time*.85+slot*2.4;
    const flank=threat ? clamp(threat.x-player.x,-puppetLeash,puppetLeash) : 0;
    u.patrol={dx:flank+Math.cos(angle)*(threat?64:puppetLeash*.94),
      dy:Math.sin(angle)*32-(threat?12:0),next:game.time+(trained('intent') ? .38 : .55)};
  }
  const goal=wallLeashPoint(player.x+u.patrol.dx,player.y+u.patrol.dy);
  const dx=goal.x-u.x,dy=goal.y-u.y;
  const length=Math.min(Math.hypot(dx,dy),player.speed*1.2*(1+(game.level-1)*.005)*(trained('quick-feet') ? 1.15 : 1)*dt);
  const direction=Math.atan2(dy,dx),side=slot%2 ? -1 : 1;
  u.moving=false;
  if(length<=.02) return;
  for(const turn of [0,.52,-.52,1.05,-1.05,1.52,-1.52]){
    const angle=direction+turn*side;
    const point=wallLeashPoint(u.x+length*Math.cos(angle),u.y+length*Math.sin(angle));
    const moved=distance(u,point);
    if(moved<length*.20 || !puppetSpotFree(point,u)) continue;
    u.moving=true;
    const oldStride=u.stride || 0;
    u.stride=(oldStride+moved/8)%4;
    if(Math.floor(oldStride/2)!==Math.floor(u.stride/2))soundscape.play('servo',u.element);
    if(game.time-(u.firedAt ?? -1)>.30) faceDirection(u,point.x-u.x,point.y-u.y);
    u.x=point.x;u.y=point.y;
    break;
  }
}

function musterPuppets(){
  const s=game.siege;
  if (s.role!==1) return;
  while(s.units.length<reserveLimit(s)){
    const i=s.units.length;
    const x=game.player.x+(i%4<2 ? -1 : 1)*(puppetHeroGap+6+Math.floor(i/4)*58);
    const y=i%2 ? walkableWall.bottom : walkableWall.top;
    game.player.puppetPoseAt=game.time;
    deployReserve(nearestPuppetSpace(null,x,y) || wallLeashPoint(x,y));
    settlePuppets();
    const unit=s.units.at(-1);
    unit.facing=0;
    soundscape.play('summon',unit.element);if(game.introduced)soundscape.hero('skill',3);
    addSparks(unit.x,unit.y-12,elements[unit.element].light,6,'star');
  }
}

function tryPuppetFusion(leader,target,power) {
  const s=game.siege;
  if (!isOrdinaryPuppet(leader) || game.time<(s.fusionReady || 0)) return;
  const partners=s.units.filter(u=>isOrdinaryPuppet(u) && u.aspect!==leader.aspect && distance(u,target)<=puppetReach(u) && distance(leader,u)<=fusionRange());
  if (!partners.length || runRandom()>=fusionChance()) return;
  shuffle(partners);
  const team=[leader,partners.pop()];
  while (partners.length && team.length<4 && runRandom()<(trained('ensemble') ? .60 : .45)) team.push(partners.pop());
  const mask=team.reduce((value,u)=>value | u.aspect,0);
  const center={x:0,y:0};
  for (const u of team) {
    center.x+=u.x/team.length;
    center.y+=(u.y-28)/team.length;
    u.firedAt=game.time;
    faceDirection(u,target.x-u.x,target.y-u.y);
  }
  soundscape.hero('skill',3);
  s.fusionReady=game.time+fusionCooldown();
  startDuet(team,center,target,power,mask);
}

function tickReserve(dt) {
  const s=game.siege;
  if(s.role===3 && s.chains.length) advanceTowerChains(s);
  if(s.role===1) settlePuppets();
  const assigned=s.role===1?new Set():null;
  for(const u of [...s.units]) {
    if(s.role===2) {
      if (u.flight && game.time >= u.placed) {
        if(bounceMine(u))continue;
        u.landedAt=u.placed;
        delete u.flight;
        s.landings.push({x:u.x,y:u.y,start:u.placed});
        soundscape.play('mine-land');
      }
      if(u.link?game.time>=u.link.at:trapTriggered(u))triggerTrap(u);
      continue;
    }
    if(s.role===1) {
      patrolPuppet(u,s.units.indexOf(u),dt);
      u.charging=u.next>game.time && u.next-game.time<.20 && game.enemies.length>0;
    }
    const attackRange=s.role===1?puppetReach(u):towerRange();
    if(s.role===3 && u.beam){
      const target=u.beam.links[0]?.target;
      if(game.time>=u.commandUntil || game.time>=u.next)delete u.beam;
      else if(target?.hp>0 && distance(u,target)<=attackRange)u.bearing=Math.atan2(target.x-u.x,u.y-9-target.y);
    }
    if(game.time<u.next || s.role===3 && game.time>=u.commandUntil) continue;
    const focus = s.role === 3 && game.time < s.focusUntil ? s.focusEnemy : null;
    const puppetAim=s.role===1?puppetTarget(u,attackRange,assigned):null;
    const intruder=u.guardLane && game.time<s.focusUntil && nearest(u,game.enemies.filter(a=>Math.abs(a.x-s.focusPoint.x)<=52),attackRange);
    const e = intruder || puppetAim || (focus && focus.hp > 0 && distance(u,focus) <= attackRange ? focus : nearest(u,game.enemies,attackRange));
    if(!e) continue;
    const chargedShot = s.role === 3 ? u.castPower || 0 : 0;
    const basePower = s.role === 1 ? (8+2*s.tier)*(1+(game.level-1)*.015) : towerSpecs(s).power+chargedShot;
    const hitMultiplier = s.role === 1 ? 1 + (multiplier()-1)*.5 : multiplier();
    // Only the next matching puppet strike inherits the hand. Towers already
    // received their bonus in castPower, so their intrinsic damage stays flat.
    const rank=s.role===1 && u.chargedPattern ? u.chargedRank??1 : 1;
    const power=basePower*u.boost*game.power*hitMultiplier*rank;
    if(chargedShot || u.enchantment) {
      if(s.role!==3)queueBattleSpell(u,e,u.spellType,u.element,u.spellMask);
      u.castPower=0;
    }
    if(s.role===1) {u.firedAt=game.time;faceDirection(u,e.x-u.x,e.y-u.y);}
    const origin = s.role === 3 ? aimTurret(u,e) : u;
    const mask=s.role===1 ? u.aspect | (u.nextFusion || 0) : u.enchantment || u.spellMask;
    const weights=s.role===1 ? u.nextWeights : u.enchantWeights;
    const basicPower=power*(e.breachStart!=null && trained('vigil') ? 1.15 : 1)*(s.role===1 && game.talents.includes('silk-core') ? 1.1 : 1);
    const beam=s.role===3 ? {mask:mask || 1<<u.element,links:[]} : null;
    const shot=bolt(origin,e,basicPower,u.element,u.element,kitNames[s.role],mask,weights,beam);
    if(mask && !(mask & (mask-1)) && (e.lastBasicSummon??-5)+1<=game.time){
      baseEffect(e,Math.log2(mask));e.lastBasicSummon=game.time;
    }
    if (s.role===1) {
      guardSplash(e,basicPower,mask,weights);
      improvedPuppet(u,e,basicPower);
      const impact=queueBattleSpell(origin,e,u.chargedPattern || 'single',u.element,mask,true,u.chargedPattern ? 38 : 24);
      impact.target=e;
      if (mask & (mask-1)) applyFusion(mask,e,u.nextFusion ? u.fusionPoint : {x:u.x,y:e.y-24},undefined,weights);
      u.nextFusion=0;
      u.nextWeights=null;
      u.chargedPattern=null;u.chargedRank=1;
    }
    if (u.enchantment) applyFusion(u.enchantment,e,s.focusPoint || e,undefined,weights);
    if(s.role===1) weaponImpact(s.weapon,origin,e,basicPower*(trained('thread-blade') ? 1.18 : 1)*(s.weapon?.pierce ? .65 : .5),u.element,attackRange,kitNames[s.role],mask,weights);
    if(s.role===3) {
      shot.flight=towerJumpTime();
      u.beam=beam;
      if(s.tier)towerBurst(u,e,u.element,mask,weights,towerSpecs(s).power*u.boost*game.power*hitMultiplier);
      s.chains.push({tower:u,beam,last:e,struck:new Set([e]),power,element:u.element,mask:u.enchantment,weights,
        focus:s.focusPoint,percent:150,due:game.time+towerJumpTime()});
    }
    if (s.role===1 && e.hp>0) tryPuppetFusion(u,e,power);
    if(s.role===1){
      if(u.rapidShots>0)u.rapidShots--;
      const interval=u.rapidShots>0 ? (trained('accelerator') ? .26 : .32) : (trained('rhythm') ? 1.85 : 2);
      u.next=game.time+interval/(puppetAttackRate(game.level)*puppetTempo(u));
    }else{
      u.next=game.time+towerInterval(s);
    }
  }
}
