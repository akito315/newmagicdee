'use strict';
const tierPoints=[0,1,2,4,5,6,8,12];
const elementalSets=[
  ['焰芯火漆','棄火風箱','赤焰銘文','火偶・散焰'],
  ['潮汐水印','冰之書','深潮銘文','水偶・寒鎖'],
  ['鎮石印','城防工事','磐岩銘文','土偶・裂片'],
  ['逆風羽印','遊擊步法','嵐風銘文','風偶・穿雲']
];
const elementEffects=['餘燼 0.45 秒後 6→10 傷害','緩速 1.4 秒 25→36%','破甲 1.8 秒增傷 14→22%','擊退 20→32'];
const puppetEffects=['主擊向 72 內擴散 70% 傷害','單體減速 60% 持續 1.4 秒','向附近隨機分裂三枚土彈，每枚 40–70%','直線貫穿，首敵 100%，其後每敵 80%'];
const strategyRewards=[
  {name:'陷阱升級',purpleOnly:true,icon:17,available:()=>game.siege.role===2 && !game.siege.trident,describe:()=>'消耗 1 格，同時向左前、正前、右前投雷。倍化術式使三枚變六枚，每枚獨立向北續彈。',apply:()=>game.siege.trident=true},
  {name:'沙塵暴',purpleOnly:true,icon:23,available:()=>!game.siege.sand,describe:()=>'本局兩風三土或三風兩土的蛇，改為全場致盲及緩速 20%，持續 8 秒。',apply:()=>game.siege.sand=true},
  {name:'元素導流器',legendaryOnly:true,conduit:true,icon:17,available:()=>game.bias==null,describe:()=>'選一元素加權補牌。四屬均衡時約 35%，餘牌耗盡即回復一般抽法。',apply:()=>{}},
  {name:'元素力場發生裝置',icon:16,available:()=>game.siege.role===3 && !game.projector,describe:()=>'技 3 在前方放置力場，最多兩個。單元素手牌注入，交集觸發雙元素。',apply:()=>game.projector=true},
  ...elementalSets.map((names,i)=>({name:names[2],icon:20+i,available:()=>!game.inscribed.has(i),describe:()=>'純'+['火','水','土','風'][i]+'手牌傷害 +8%。',apply:()=>game.inscribed.add(i)})),
  ...elementalSets.map((names,i)=>({name:names[3],icon:20+i,available:()=>game.siege.role===1 && !game.puppetMods.has(i),describe:()=>names[3].slice(0,2)+'專用 · '+puppetEffects[i],apply:()=>game.puppetMods.add(i)}))
];
function elementResonance(i){
  return elementalSets[i].filter(name=>game.augments.some(a=>a.name===name)).length;
}
function resonanceHint(name,preview=false){
  const i=elementalSets.findIndex(list=>list.includes(name));
  if(i<0)return '';
  const count=elementResonance(i);
  const add=preview && !game.augments.some(a=>a.name===name);
  return ' · '+elements[i].name+'共鳴 '+count+(add?'→'+(count+1):'')+'/2　'+elementEffects[i];
}
function prepareStrategy(){
  Object.assign(game,{tier:{points:0,peak:0,low:0,threshold:0,penalty:false},mortars:[],volley:[],inscribed:new Set(),
    puppetMods:new Set(),zones:[],reserve:new Set(),locked:new Set(),zoneReady:0});
  swapScene(0);
  byId('skip-chapter').hidden=true;
  byId('action-rail').inert=byId('cards').inert=false;
  byId('third-skill').disabled=true;
  byId('third-skill').classList.remove('projector');
  byId('tier-readout').textContent='Tier 0';
  byId('tier-alert').textContent='';
}
function scoreTier(type){
  const index=Object.keys(spells).indexOf(type),t=game.tier;
  t.points+=tierPoints[index];
  t.peak=Math.max(index,t.peak);
  if(t.peak-index>=3){
    if(t.low===0)t.threshold=4+Math.floor(Math.random()*4);
    t.low++;
    t.penalty=t.low>=t.threshold;
  }else{
    t.low=t.threshold=0;t.penalty=false;
  }
  byId('tier-readout').textContent='Tier '+t.points;
  byId('tier-alert').textContent=t.low ? (t.penalty?'×0.70　':'低牌 ')+t.low+'/'+t.threshold+' · '+Object.values(spells)[t.peak-2].name+'↑ 解除' : '';
}
function drawWeighted(deck){
  if(game.bias==null)return deck.pop();
  const w=21/13;
  const count=deck.filter(c=>c.element===game.bias).length;
  if(!count)return deck.pop();
  let target=Math.random()*(deck.length+count*(w-1));
  for(let i=deck.length-1;i>=0;i--){
    target-=deck[i].element===game.bias?w:1;
    if(target<=0)return deck.splice(i,1)[0];
  }
  return deck.pop();
}
function biasText(){
  if(game.bias==null)return '';
  const deck=game.deck.length?game.deck:game.discard;
  const n=deck.filter(c=>c.element===game.bias).length;
  return elements[game.bias].name+'導流 '+(100*21*n/Math.max(1,13*deck.length+8*n)).toFixed(1)+'%';
}
function chooseConduit(){
  showPanel('元素導流器','選擇之後補牌偏向的元素','本局有效 · 依牌庫餘量變動');
  const row=byId('actions');row.className='conduit-options';
  row.replaceChildren(...elements.map((e,i)=>{
    const b=document.createElement('button');b.append(augmentIcon(20+i),e.name);
    b.onclick=()=>{
      game.bias=i;
      if(game.rewards.length)displayReward();
      else setMode('playing');
    };return b;
  }));
  row.firstChild.focus();
}
function holdSelection(){
  if(mode!=='playing'||!byId('hold-mode').checked)return;
  const cards=chosenCards();
  if(!cards.length){game.reserve.clear();return refreshSelection();}
  if(cards.length>2 || cards.some(c=>game.locked.has(c.id)))return reject('後著最多兩張，同一張不能連留');
  game.reserve=new Set(cards.map(c=>c.id));clearSelection();refreshSelection();
}
function replaceHand(cards){
  const used=new Set(cards.map(c=>c.id));
  const keep=game.hand.filter(c=>byId('hold-mode').checked && game.reserve.has(c.id) && !used.has(c.id) && !game.locked.has(c.id));
  game.discard.push(...game.hand.filter(c=>!keep.includes(c)));
  game.hand=keep;game.locked=new Set(keep.map(c=>c.id));game.reserve.clear();
}
function improvedPuppet(u,e,power){
  if(!isOrdinaryPuppet(u) || !game.puppetMods.has(u.element))return;
  const element=u.element;
  const others=game.enemies.filter(a=>a!==e && a.hp>0 && distance(a,u)<=puppetAttackRange);
  const hit=(a,k)=>{
    bolt(e,a,power*k,element,element,elementalSets[element][3],1<<element);
    if((a.lastBasicSummon??-5)+1<=game.time){baseEffect(a,element);a.lastBasicSummon=game.time;}
  };
  if(element===0)others.filter(a=>distance(a,e)<=72).forEach(a=>hit(a,.7));
  if(element===1){e.chillUntil=game.time+(e.boss?.49:1.4);e.chill=e.boss?.79:.4;}
  if(element===2){
    const near=others.filter(a=>distance(a,e)<165);shuffle(near);
    near.slice(0,3).forEach(a=>hit(a,random(.4,.7)));
  }
  if(element===3){
    const angle=Math.atan2(e.y-u.y,e.x-u.x);
    for(const a of others){
      const dx=a.x-u.x,dy=a.y-u.y;
      if(dx*Math.cos(angle)+dy*Math.sin(angle)>distance(u,e) && Math.abs(dy*Math.cos(angle)-dx*Math.sin(angle))<a.radius+8)hit(a,.8);
    }
  }
}
function deployField(){
  if(mode!=='playing' || !game.projector || game.zoneReady>game.time || game.transition)return;
  if(game.zones.length===2)game.zones.shift();
  game.zones.push({x:game.player.x,y:WALL_TOP-138,radius:104,mask:0});
  game.zoneReady=game.time+6;
  soundscape.play('field');
}
function chargeFields(cast,weather){
  if(!game.projector || (cast.elementMask&(cast.elementMask-1)))return;
  for(const z of game.zones)if(weather || spellOverlaps(cast,z))z.mask=cast.elementMask;
}
function updateStrategy(){
  const s=game.siege;
  if(s.placing && s.role===2)s.cursor=mineCursor();
  if(!game.projector)return;
  const button=byId('third-skill');
  button.disabled=game.zoneReady>game.time;
  button.classList.add('projector');
  button.removeAttribute('data-ui');
  button.setAttribute('aria-label','元素力場 · R');
  button.textContent=button.disabled?Math.ceil(game.zoneReady-game.time):'';
  for(const e of game.enemies){
    if(e.hp<=0)continue;
    const mask=game.zones.reduce((m,z)=>distance(e,z)<=z.radius?m|z.mask:m,0);
    if(!mask || (e.zoneMask&mask)===mask)continue;
    e.zoneMask=(e.zoneMask||0)|mask;
    if(mask&(mask-1))applyFusion(mask,e,game.zones[0]);
    else baseEffect(e,Math.log2(mask));
  }
}
function drawFields(){
  for(const [index,z] of game.zones.entries()){
    const color=spellMaterials[z.mask]?.ink||'#b796ff';
    ellipse(z.x,z.y,z.radius,z.radius,color+'18');
    ctx.strokeStyle=color;ctx.lineWidth=1.3;ctx.beginPath();ctx.arc(z.x,z.y,z.radius,0,TAU);ctx.stroke();
    if(z.mask)magicVolume.mist(z.mask,z.x,z.y,65,game.time);
    else stampEffect(11,z.x,z.y,40);
    ctx.beginPath();ctx.arc(z.x,z.y,z.radius,0,TAU);
    ctx.fillStyle=color;ctx.font='bold 16px serif';ctx.fillText(spellMaterials[z.mask]?.name||'待注入',z.x-13,z.y+26);
    const a=game.zones[0];
    if(index && a.mask && z.mask && z.mask!==a.mask && distance(a,z)<208){
      const m=spellMaterials[a.mask|z.mask];
      ctx.save();ctx.clip();ctx.fillStyle=m.ink+'44';ctx.strokeStyle=m.ink;
      ctx.beginPath();ctx.arc(a.x,a.y,a.radius,0,TAU);ctx.fill();ctx.stroke();ctx.restore();
      ctx.fillStyle=m.ink;ctx.fillText(m.name,(z.x+a.x)/2-14,z.y-40);
    }
  }
}
function mineCursor(){
  const p=game.player,t=clamp((performance.now()-game.siege.holdAt-130)/1100,0,1);
  return {x:p.x,y:Math.max(24,(WALL_TOP-23)*(1-t)+(p.y-400)*t)};
}
function releaseMine(){
  const s=game?.siege;
  if(!s?.placing || s.role!==2)return;
  const point=mineCursor();summon(point);s.placing=false;
}
function bouncePoint(p){
  if(p.y<=24 || !game.siege.units.some(u=>u!==p && !u.flight && distance(p,u)<32))return null;
  return {x:p.x,y:Math.max(24,p.y-112)};
}
function bounceMine(u){
  const destination=bouncePoint(u);
  if(!destination || destination.y>=u.y)return false;
  u.bounced=true;u.hops=(u.hops||0)+1;
  const origin={x:u.x,y:u.y};
  addSparks(u.x,u.y,'#ffd695',8,'star');soundscape.play('mine-land');
  u.flight={...origin,lift:0,release:game.time,duration:.32,height:52,spin:1};
  u.y=destination.y;u.placed=game.time+.32;
  return true;
}
