'use strict';

const grimoireDialog=byId('grimoire'), grimoireButton=byId('grimoire-open');
const bookNav=[...grimoireDialog.querySelectorAll('nav button')];
const bookContents=byId('grimoire-content');
const handRecipes={
  single:'任意一張', pair:'兩張同點', triple:'三張同點', straight:'五張連號',
  flush:'五張同元素',house:'三張同點配一對',four:'四張同點，可加一張',royal:'同元素五張連號'
};
const handNames={pair:'對子',house:'骷髏（葫蘆）'};
const fieldRecipes={
  fire:['火同花','六秒火雨，愈落愈痛。'],frost:['水同花＋冰之書','持續低傷害，全軍移速減半。'],
  quake:['土同花','震擊全軍，推遲射擊及攻城。'],gale:['風同花','起風一刻及其後每秒，清除場上敵彈。'],
  tide:['水同花順 · 5 MP','一波巨浪，將全軍推後最多 95 單位。'],sand:['紫色增幅「沙塵暴」＋土風蛇（兩土三風或三土兩風）','減速 20% 並致盲，全軍暫停攻擊。']
};
const bookRoles=[
  '直接打出圖示的形狀。分身會各自朝目標跟牌施法。',
  '傀儡在你 18 個身位內沿牆巡守，同時普攻。每升一級，威力 +1.5%、攻速 +1%、移速 +0.5%。元素牌替相應傀儡充能。射程 450。命中範圍與穿透取決於武器。四款專屬增幅只強化指定基礎傀儡。'+puppetEffects.join('。')+'。',
  '技 1 短按投到牆前，蓄力最遠 400。碰到舊雷向北再彈 112，直至空位或邊界。每格充能 1 枚，倍化 2 枚，陷阱升級 3 枚，兩者齊備 6 枚。手牌攻擊範圍內可注入元素。落地半徑 50%，每秒增 10 個百分點，5 秒到基礎上限，天賦可再提高上限。',
  '對敵可按圖示直擊，威力為標準的 65%。對塔出牌則指揮該塔；朝敵人出牌亦可指揮元素塔照射，從主目標向 156 內最近的新敵人折射，最多 11 跳（150% 至 50%）。朝空地出牌可指揮射程內的塔封鎖路線。長按技 1 查看射程。技 1 四級射程 442／458／474／490，基礎傷害 13／17／21／25，耐久 16／17／18／19，護甲減傷 0／1／2／3%。Lv.2 起每塔常駐力場獨立減傷 60–80%。主光束落點半徑 38／46／54，向最近三敵各擴散基礎威力的 15／20／25%，折射不擴散。取得元素力場裝置後，可用技 3 放置兩座力場，注入不同單元素可在交集觸發融合。'
];
function bookNode(tag,copy,cls=''){
  const n=document.createElement(tag);n.textContent=copy;if(cls)n.className=cls;return n;
}
function shapeMeasure(spell){
  if(spell.shape==='global')return '地圖炮 · 全戰場';
  if(spell.shape==='rays')return '三線散射 · 每道闊 '+Math.round(spell.size*2);
  if(spell.shape==='snake')return 'S 形貫穿 · 闊 '+Math.round(spell.size*2)+' · 追擊 35%';
  if(spell.shape==='sweep')return '正北橫掃 300／350／400／450';
  if(spell.shape==='line')return '直線闊 '+Math.round(spell.size*2);
  if(spell.shape==='area')return '圓形半徑 '+Math.round(spell.size);
  return '扇形 '+Math.round(2*spell.size*180/Math.PI)+'°';
}
function drawRange(canvas,spell){
  // All eight plates use the same world-to-canvas scale and the same example aim point.
  const c=canvas.getContext('2d');
  canvas.width=600;canvas.height=288;
  c.scale(2,2);
  const scale=.28,ox=66,oy=72;
  const color={line:'#8adddd',area:'#ebbd73',cone:'#b6a2ef'}[spell.shape];
  c.fillStyle='#111c25';c.fillRect(0,0,300,144);
  c.strokeStyle='#31404a';c.lineWidth=.55;
  for(let x=ox;x<300;x+=32*scale){c.beginPath();c.moveTo(x,0);c.lineTo(x,144);c.stroke();}
  for(let y=oy% (32*scale);y<144;y+=32*scale){c.beginPath();c.moveTo(0,y);c.lineTo(300,y);c.stroke();}
  if(spell.shape==='global'){
    const glow=c.createLinearGradient(0,0,300,120);
    for(const [i,col] of ['#f09a70','#6dcdfe','#ebbd73','#78e5ca'].entries())glow.addColorStop(i/3,col);
    c.strokeStyle=c.fillStyle=glow;c.lineWidth=2;c.strokeRect(7,7,286,115);
    c.globalAlpha=.33;c.fillRect(7,7,286,115);c.globalAlpha=1;
    for(const [x,y] of [[17,19],[80,85],[162,34],[212,92],[278,47],[56,112]]){
      c.beginPath();c.arc(x,y,5,0,Math.PI*2);c.fill();
    }
    c.fillStyle='#fff6da';c.beginPath();c.arc(150,132,5,0,Math.PI*2);c.fill();return;
  }
  // The long dimension is horizontal. A uniform scale preserves the fan angle and circle diameter.
  c.setTransform(2*scale,0,0,2*scale,ox*2,oy*2);
  const aim=300,reach=spell.reach;
  c.strokeStyle='#7f9299';c.lineWidth=2;c.setLineDash([8,8]);
  c.beginPath();c.moveTo(0,0);c.lineTo(reach,0);c.stroke();c.setLineDash([]);
  c.beginPath();
  if(!['area','cone'].includes(spell.shape))traceBands(c,{spell,size:spell.size,reach});
  else if(spell.shape==='area')c.arc(aim,0,spell.size,0,Math.PI*2);
  else {c.moveTo(0,0);c.arc(0,0,reach,-spell.size,spell.size);c.closePath();}
  c.fillStyle=(color||'#aeceef')+'42';c.fill();c.lineWidth=3.5;c.strokeStyle=color||'#aeceef';c.stroke();
  c.beginPath();c.moveTo(reach,-12);c.lineTo(reach,12);c.lineWidth=3;c.strokeStyle='#b1bec0';c.stroke();
  c.beginPath();c.arc(0,0,7,0,2*Math.PI);c.fillStyle='#ffeed0';c.fill();
  c.beginPath();c.moveTo(aim-9,0);c.lineTo(aim+9,0);c.moveTo(aim,-9);c.lineTo(aim,9);c.lineWidth=3;c.strokeStyle='#fff6da';c.stroke();
}
function handPlate([id,spell]){
  const article=bookNode('article','','hand-plate');
  const rankRule={
    single:'按單張點數',pair:'按對子點數',triple:'按三張同點',
    straight:'比尾牌，7 最小，A 最大',royal:'比尾牌，7 最小，A 最大',
    flush:'由最高張逐張比較',house:'只比三條，對子不計',four:'只比四條，副牌不計'
  };
  const top=document.createElement('header');
  top.append(bookNode('h3',handNames[id] || spell.name),bookNode('b',spell.cost+' MP','book-cost'));
  const diagram=document.createElement('canvas');diagram.setAttribute('aria-hidden','true');
  drawRange(diagram,spell);
  article.append(top,bookNode('p',handRecipes[id],'book-recipe'),diagram,bookNode('strong',shapeMeasure(spell)),
    bookNode('small',id==='royal'?'火、土、風各 4 段 · 水一浪擊退 95':spell===spells.four?'四帶依次爆破 · 起飛段無傷害':'射程 '+spell.reach+'　·　'+spell.pulses+' 段'));
  article.append(bookNode('small',rankRule[id],'book-rank'));
  return article;
}
function reactionText(m){
  const parts=[];
  if(m.pull)parts.push('牽引最多 '+m.pull+' 單位');
  if(m.push)parts.push('擊退最多 '+m.push+' 單位');
  if(m.root)parts.push('定身 '+m.root+' 秒');
  if(m.blind)parts.push('致盲 '+m.blind+' 秒');
  if(m.slow)parts.push('減速 45%，持續 '+m.slow+' 秒');
  if(m.scorch)parts.push('灼燒 '+m.scorch+' 秒');
  if(m.delay)parts.push('射擊至少延遲 '+m.delay+' 秒');
  return parts.join('，')+'。';
}
function bookEntry(name,recipe,detail,color){
  const article=bookNode('article','','book-entry');article.style.setProperty('--accent',color);
  article.append(bookNode('small',recipe),bookNode('h3',name),bookNode('p',detail));
  return article;
}
function fusionPlate(mask, material, suits){
  const recipe=suits.map(i=>elements[i].name).join('＋');
  const article=bookEntry(material.name,recipe,reactionText(material),material.ink);
  const minimal=suits.map(element=>({rank:7,element}));
  // Four earth and one wind make a local sand reaction, bypassing the weather recipe.
  const sequence=mask===12 ? [2,2,2,2,3] : suits;
  const straight=[3,4,5,6,7].map((rank,i)=>({rank,element:sequence[i%sequence.length]}));
  for(const cards of [minimal,straight]){
    const type=handType(cards),spell=spells[type];
    const line=bookNode('div','','recipe-hand');
    line.append(bookNode('strong',(handNames[type] || spell.name)+' · '+spell.cost+' MP · '+rankLabel(cards,type)));
    const faces=bookNode('span','','recipe-cards');
    for(const {rank,element} of cards){
      const face=bookNode('span',elements[element].name+rank,'recipe-card');
      face.dataset.element=element;
      face.style.setProperty('--card-ink',elements[element].ink);
      applyCardArt(face,rank,element);
      faces.append(face);
    }
    line.append(faces);
    article.append(line);
  }
  return article;
}
function showChapter(chapter){
  bookNav.forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.chapter===chapter)));
  const grid=bookNode('div','','book-grid '+chapter);
  let note;
  if(chapter==='hands'){
    note='牌力按同一牌型的點數由 +0% 至 +30%。3 最小，2 最大。例：一對 3 原傷、一對 9 加 15%、一對 2 加 30%。元素克制、疲勞與連擊另計。白點是施術者，十字是瞄準點，亮色是命中範圍。四條圖向右代表正北。火餘燼 0.45 秒後 6 傷，水緩速 25% 1.4 秒，土增傷 14% 1.8 秒，風擊退 20。每 20 HIT 及每 10 Tier 各加 0.10。八牌依次加 0、1、2、4、5、6、8、12 分。四條後連出蛇或更低，滿隨機 4–7 手即 ×0.70，例第 5 手 ×2.00→×1.40。同花以上即解除。';
    grid.append(...Object.entries(spells).map(handPlate));
  } else if(chapter==='weather'){
    note='四人都可施放。同花順選戰場內任意位置，無射程上限。其餘天候須在射程內發動，同種刷新。';
    for(const i of [0,2,3])grid.append(bookEntry(royalNames[i],elements[i].name+'同花順　·　5 MP','全場四段，按尾牌加傷。'+['餘燼延時引爆。','','短暫破甲。','小幅擊退。'][i],elements[i].light));
    for(const [id,[recipe,detail]] of Object.entries(fieldRecipes)){
      const f=fieldStyles[id];
      grid.append(bookEntry(f[0],recipe+'　·　'+f[2]+' 秒',detail,({fire:'#ed9970',frost:'#a1dff4',quake:'#d9b78d',gale:'#96d4b5',tide:'#90c7ed',sand:'#e9c488'})[id]));
    }
  } else if(chapter==='fusion'){
    note='同一手合法牌集齊指定元素，就會引發對應融合。傷害按牌內各元素張數加權，弱點 150%、抗性 50%、其餘 100%。每款列出兩手實例。點數可以換，出牌形狀與 MP 跟牌型。持有紫色沙塵暴增幅，土風蛇若為三土兩風或兩土三風，會改放全場沙塵暴。';
    const entries=Object.entries(spellMaterials).map(([key,material])=>{
      const mask=Number(key);
      return {mask,material,suits:elements.map((_,i)=>i).filter(i=>mask & (1<<i))};
    });
    for(const count of [2,3,4]){
      grid.append(bookNode('h3',count+' 元素配方','recipe-section'));
      for(const {mask,material,suits} of entries){
        if(suits.length===count)grid.append(fusionPlate(mask,material,suits));
      }
    }
  } else {
    note='四人共用同一副牌，各自用不同方式將牌型送到戰場。';
    roster.forEach(([name,role],i)=>grid.append(bookEntry(name,role,bookRoles[i],'#dbb981')));
    grid.append(
      bookEntry('分工與超頻','女主角 · 自動巡守','優先救城。火找密集敵群，水追快敵，土壓制重甲，風優先對空及遠攻。打出五張牌，相應傀儡超頻 3 秒，攻速 +50%，射程增至 550。','#8bdfd0'),
      bookEntry('緊急護城','女主角 · 元素螢光','城牆前緣 150 內有 5 敵時，全隊攻速 +40%，普攻對周圍半徑 72 內的其他敵人追加 25% 傷害。持續 5 秒，冷卻 15 秒。','#8bdfd0'),
      bookEntry('傀儡合擊','女主角 · 普通傀儡限定','200 內有同樣打得到目標的同伴時，30% 機率合擊，冷卻 2 秒。先打 150%，命中點半徑 300 再爆 100%，中心共 250%。進階傀儡獨立攻擊。金色「萬絲交響曲」讓四具同時合擊時再爆 100%。','#8bdfd0'),
      bookEntry('連鎖爆破','宿敵 · 連接相鄰地雷','每爆可接上 180 內最近一枚蓄滿的地雷，最多四爆，各按本身威力的 150%、135%、120%、105% 結算。蓄滿的元素雷可在圈內攔截兩發普通敵彈。金色「無限魔雷陣」讓每枚雷在最後一爆有 35% 機率重生一次。','#cfacf9'),
      bookEntry('虛空反饋','宿敵 · 紫色護盾',`每次爆破命中敵人回復最多 ${rivalGuard.perBlast} 點護盾。任意一秒內最多回復 ${rivalGuard.perSecond} 點，護盾上限為最大 HP 的 ${rivalGuard.maxPercent}%。連續 ${rivalGuard.decayDelay} 秒沒有爆破命中後，每秒流失 4 點護盾。`,'#cfacf9'),
      bookEntry('緊急相位轉移','宿敵 · 低血量自動觸發',`生命低於 25% 時虛化 ${rivalGuard.phaseSeconds} 秒，免疫傷害，移速 +50%，地雷補滿至 6 格。冷卻 ${rivalGuard.phaseCooldown} 秒。未取得「倍化術式」時，額外紫色充能用完後只會回充至 3 格。`,'#cfacf9')
    );
  }
  const intro=bookNode('div','','book-intro');
  intro.append(bookNode('p',note,'book-legend'));
  if(chapter==='hands' || chapter==='fusion'){
    const label=chapter==='fusion'?'0.5g 實機 · 十一元素':'0.5g 實機 · 施法示範';
    const play=bookNode('button',label,'book-preview');play.dataset.ui='play';
    play.type='button';
    play.onclick=()=>{
      const running=bookContents.querySelector('video');
      if(running){running.pause();running.remove();play.textContent=label;return;}
      const film=document.createElement('video');
      film.src=chapter==='fusion'?'design/0.5g-elements.mp4':'design/0.5g-spells.mp4';film.controls=true;film.playsInline=true;
      film.setAttribute('aria-label',label);
      intro.after(film);play.textContent='收起示範';film.play().catch(()=>{});
    };
    intro.append(play);
  }
  bookContents.replaceChildren(intro,grid);
  bookContents.scrollTop=0;
}
function openGrimoire(chapter='hands'){
  if(!grimoireDialog.open){showChapter(chapter);grimoireDialog.showModal();bookNav.find(b=>b.dataset.chapter===chapter).focus();}
}
bookNav.forEach(b=>b.onclick=()=>showChapter(b.dataset.chapter));
grimoireButton.onclick=()=>openGrimoire();
grimoireDialog.addEventListener('close',()=>{if(!grimoireDialog.open)bookContents.replaceChildren();});
function handleGrimoirePad(menu,pressed,right,dt){
  if(!grimoireDialog.open)return false;
  if(menu || pressed(0))grimoireDialog.close();
  else if(pressed(1) && bookContents.querySelector('.book-preview'))bookContents.querySelector('.book-preview').click();
  else if(pressed(14)||pressed(15)){
    const current=bookNav.findIndex(b=>b.getAttribute('aria-pressed')==='true');
    const b=bookNav[(current+(pressed(15)?1:-1)+bookNav.length)%bookNav.length];
    b.click();b.focus();
  } else bookContents.scrollTop+=right.y*320*dt+(pressed(13)?100:pressed(12)?-100:0);
  return true;
}
const requestedBook=new URLSearchParams(location.search).get('book');
if(requestedBook==='1')openGrimoire();
else if(requestedBook==='fusion')openGrimoire('fusion');
