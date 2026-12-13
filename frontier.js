'use strict';
// IDs append to the original fourteen and persist in saves.
const frontierSpecies=[["鋸鐘螺", 2, "厚螺殼排成縱列，沿牆聚到正門才伸出齒盤磨門。趁未散開以一對貫穿。"],
  ["裂音蛾", 3, "雙翼如缺口音叉。兩翼夾入同一列，交會時用骷髏掃掉。"],
  ["鏡囊水母", 1, "透明鏡囊掛在細鬚上。借一支晶柱折射短束，亮囊時沿白線反找本體。"],
  ["窯背蜈蚣", 0, "背甲逐節亮紅，轉身向側方吐出成列熔珠。橫移到暗節對應的空位。"],
  ["銀漿鰩", 1, "扁翼貼地，在礦脈分岔處橫滑一次。看尾尖指向，在出口截擊。"],
  ["耙晶鼴", 2, "推動一枚晶球靠城，抬爪才會推出。先殺鼴或打碎已滾動的球。"],
  ["管風鷺", 3, "長頸有兩排管孔，先後射出兩道平行音刃。站在兩線間或整體避開。"],
  ["爐心蠹", 0, "接近正中城門或防禦工事才收足倒數。擊退或定身可中止，單次只派一隻。"],
  ["雙喉洞螈", 1, "左右喉囊各借一柱，輪流點亮。擊破本體可一併取消未發的回聲。"],
  ["赤瓷窯靈", 0, "窯門開合，將鄰近一具空螺殼燒成投射物。趁開門集火，或避開落點。"],
  ["懸鐘蛛后", 3, "屈足吊鐘，絲線繃直前選定擺向。看鐘影移到短擺端。"],
  ["百喉岩鯨", 2, "巨顎、石管列及鰓室佔據礦床。沿發光晶脈破壞當次發聲的鰓室。"],
  ["木靴果兵", 2, "橡果大足，兩兩踏根前進。到分岔才分開，一對可在分路前打穿。"],
  ["翼籽鼯", 3, "四肢展成楓籽帆，滑到另一側合翼低飛。先看地上葉形落影。"],
  ["露壺蝸", 1, "背負透明水壺。壺滿後在前路鋪一條滑道，讓下一隊果兵換根一次。破壺可保留原路。"],
  ["燭蕊雀", 0, "細喙叼一枚燈蕊，停在枝頭後俯衝投出火種。鳥喙垂下時已鎖位，走出落圈。"],
  ["纏根獸", 2, "寬肩像兩截枯木。停步把雙根纏向最近工事，拉緊才扣耐久。沿繃緊的根反打本體。"],
  ["翻葉螳", 3, "葉翅如剪，主動越線後剪向掠過點前方。剪口朝向在半空鎖定，避開尖端。"],
  ["垂露蘭", 1, "花瓣向下蓄露，沿同一樹枝由遠至近依次滴落。跟在已落完的水滴後走。"],
  ["炭球豕", 0, "背上松果逐瓣張開，近城時將三枚炭果推向不同工事。可先控場或逐枚攔截。"],
  ["年輪龜", 2, "背負一截空心樹。果兵在其後排成一列，到岔口同時分道。提早貫穿可拆隊。"],
  ["織風天蠶", 3, "巨大纖維帆拖着長索，指揮下一支滑翔隊改道。落影鎖定前擊倒本體，隊伍回原路。"],
  ["燈籠蜂侯", 0, "腰掛雙燈巢，振翅時要將一座蜂巢送到牆前。辨認正在運送的實巢。"],
  ["倒生花母", 1, "倒懸花冠連接三條盤根。優先斬斷正門前的根，再保護兩側工事。"]];
const frontierPlan=[["第一聲", [14, 15, 16], "鋸鐘螺列隊入場，蛾群斜切。第一隻水母單獨借左柱折射，右側留空。可沿脈追殺或先清前排。"],
  ["冷窯", [14, 15, 16, 17], "蜈蚣橫身封一段走道，熔珠過後才有第二束折射。趁轉身以三條打開兩邊。"],
  ["雙喉", [14, 15, 16, 17, 22], "首隻稀有洞螈取代一組水母。左柱先響、右柱後響，拉出一條斜向退路。"],
  ["岔脈", [14, 15, 17, 18, 19], "鰩群橫滑換線，鼴鼠推球靠近。可用蛇掃過兩列，或先攔下距牆較近的球。"],
  ["鐘擺", [14, 15, 16, 17, 24], "前半段是一列一束。清掉折射手後，蛛后從側壁垂落。擺鐘期間沒有新折射。"],
  ["窯火", [14, 15, 17, 18, 21], "首隻爐心蠹由中路入場，鰩群先行引開注意。腹部收緊時仍可中斷。"],
  ["管風", [15, 16, 17, 19, 20], "兩隻鷺指向相鄰走道，沿同一方向錯時開火。音刃過後鼴鼠才放球。"],
  ["空殼", [14, 15, 18, 20, 23], "螺群在中路留下標記空殼，窯靈在側後開門。先攻側後可阻止投殼，先清前線則要移位。"],
  ["四脈齊鳴", [14, 15, 16, 17, 18, 19, 20, 21], "前組螺、蛾、水母、蜈蚣。後組鰩、鼴、鷺、蠹。每次只排一項高危攻城招。"],
  ["礦床醒來", [14, 15, 16, 17, 25], "兩列敵人向外讓路。鯨顎破土，左右鰓室交替亮起。晶柱控制權交給岩鯨。"],
  ["葉落向東", [26, 27, 28], "果兵走中根，翼籽鼯由左滑向右。首隊的葉影先亮，右側暫無遠攻。"],
  ["火種", [26, 27, 28, 29], "雀群點名玩家舊位置，翼籽鼯從反方向掠過。把第一圈引離下個守點。"],
  ["樹洞行軍", [26, 27, 28, 29, 34], "年輪龜帶長列果兵靠近分岔。先用一對沿隊列貫穿，若分散則轉用三條。"],
  ["雙根絞索", [26, 27, 28, 29, 30], "兩隻纏根獸錯時盯住不同工事。跟班可架交叉火線。無工事時看清落點，只有正門範圍會扣城門耐久。"],
  ["懸燈入城", [26, 27, 28, 29, 36], "初段滑翔隊逼玩家換線。蜂侯在風停後運巢，照亮真正的載重索。"],
  ["剪葉", [26, 28, 29, 30, 31], "翻葉螳剪向下風側，纏根獸從原側進場。可先截落點，再回身截根。"],
  ["枝上雨", [26, 27, 29, 32], "蘭花和雀群交替射擊。水滴由遠到近，火種最後才鎖定，玩家可追着已落完的水滴換位。"],
  ["逆向風", [26, 27, 28, 29, 31, 35], "天蠶先亮出指揮方向，然後才鎖定新落影。先殺天蠶可減少一次分兵。"],
  ["百果壓城", [26, 27, 28, 29, 30, 31, 32, 33], "前段炭球豕混在果兵中，後段剪葉隊與垂露蘭掩護纏根獸。兩段中間不追射。"],
  ["日蝕開花", [26, 27, 29, 32, 37], "清掉第一隊後，花冠倒轉。三根從地表伸向不同城段，最後改由花心吸回種莢。"]];

const wingIds=[2,12,15,16,20,27,29,31,35,36,37];
const frontierSheets=['crystal-clan','crown-clan','grounded'].map(loadModel);
for(const [i,[name,element,tactics]] of frontierSpecies.entries()){
  const skin=i+14,chapter=i>=12?5:4;
  const rank=['稀有','稀有','小王','首領'][i%12-8]||'主兵';
  const debut=41+frontierPlan.findIndex(row=>row[1].includes(skin));
  enemySpecies.push({name,element,tactics,rank:chapters[chapter]+' · 第 '+debut+' 波 · '+rank});
  enemyModels.push(frontierSheets[chapter-4]);
}
function campaignLimit(){return game?.campaignLimit??waves.length;}
function isWinged(id){return wingIds.includes(id);}
function stunned(e){return e.fallState?.end>game.time;}
function airborne(e){return !e.part && isWinged(e.skin) && !(stunned(e)&&game.time>=e.fallState.contact);}
function controlScale(e){return airborne(e)?.5:1;}
function blinded(e){
  const t=game.time;
  if(e.fusionBlindUntil>t)return true;
  const f=game.siege.fields.find(f=>f.kind==='sand' && t<f.end);
  if(!f)return false;
  if(e.sandStart!==f.start){
    e.sandStart=f.start;e.sandExpiry=t+(f.end-t)*controlScale(e)*(e.boss?.35:1);
  }
  return e.sandExpiry>t;
}
function downEnemy(e,duration,electric=true){
  if(e.hp<=0 || !isWinged(e.skin) || e.part)return;
  const t=game.time;
  if(stunned(e)){
    if(!electric)e.fallState.end=Math.max(e.fallState.end,t+duration);
    return;
  }
  const f=e.fallState={start:t,contact:t+Math.min(.30,duration*.34),end:t+duration,electric};
  // A flyer over a chasm must fall towards solid ground, without snapping
  // across the rim on the frame its airborne flag changes.
  if(e.entrant){
    const point={...e,skin:0};
    constrainEntry(point);
    if(point.x!==e.x||point.y!==e.y)f.landing={x:e.x,y:e.y,dx:point.x-e.x,dy:point.y-e.y};
  }
  f.side=Math.sin(e.phase)>0?1:-1;
  e.siegeTime=null;e.aimAngle=null;e.lockedFan=null;e.telegraph=null;
  e.siegingGate=false;e.breachStart=null;
  e.shot=Math.max(e.shot||0,.8);
  game.volley=game.volley.filter(v=>v.e!==e);
  if(electric)soundscape.play('shard');
}
function frontierWave(n){
  const rare=[43,48,53,58].includes(n);
  return {count:[72,80,84,88,70,88,92,96,100,64][(n-1)%10],
    delay:.52,speed:[34,46],rareAt:rare?7:-1,kind:n%10===0?'boss':n%5===0?'captain':'normal'};
}
function frontierScout(n){
  const [title]=frontierPlan[n-41];
  const advice={41:'沿晶光找水母',45:'集火承重足截斷鐘擺',50:'打亮鰓阻止音束',51:'留意葉影換線',55:'打破繃緊索下的實巢',60:'沿根光截斷汲水'};
  return '第 '+n+' 波 · '+title+'　'+(advice[n]||'');
}
function vanguard(){
  if(!game.frontier||game.frontier.wave!==game.wave)
    game.frontier={wave:game.wave,air:0,total:0,shells:[],nextDanger:0,columns:[{x:LEFT+100,y:178},{x:RIGHT-100,y:178}]};
  return game.frontier;
}
function frontierBatch(){
  const i=game.spawned,n=waves[game.wave].count;
  const lanes=[.18,.8,.49];
  for(let j=0;j<(i===0?3:1)&&game.spawned<n;j++)
    spawnEnemy(i===0?LEFT+(RIGHT-LEFT)*lanes[j]:null);
  game.nextSpawn=game.time+.52;
}
function ordinaryHealth(index=game.wave){
  const tier=Math.floor((index+1)/3);
  return Math.round((index?34+index*5:24)*(1+tier*.2)*(1+Math.max(0,tier-1)*.025));
}
function spawnFrontier(laneX){
  const f=vanguard(),i=game.spawned++,n=game.wave+1,w=waves[game.wave];
  const pool=frontierPlan[n-41][1], main=pool.filter(id=>(id-14)%12<8);
  const elite=i===w.rareAt || (i===w.count-1 && w.kind!=='normal');
  const tier=Math.floor(n/3),base=ordinaryHealth();
  const target=n<45?.13:n<56?.18:.23;
  const x=laneX??(elite?W/2:random(LEFT+75,RIGHT-75));
  const count=!elite && i%2===0?4+i%3:1;
  for(let j=0;j<count;j++){
    const pack=j>0;
    let id;
    if(elite)id=pool.at(-1);
    else if(!pack && i<main.length)id=main[i];
    else {
      const chooseAir=f.air<(f.total+1)*target;
      let allowed=main.filter(k=>isWinged(k)===chooseAir && k!==21 && k!==33);
      if(n===41 && i<5)allowed=[14];
      if(n===49 && i<35)allowed=allowed.filter(k=>k<=17);
      if(n===59 && i<40)allowed=allowed.filter(k=>k<=29);
      id=allowed[Math.floor(runRandom()*allowed.length)]??main[0];
      if(!pack && i===52 && main.includes(21) && !game.enemies.some(e=>e.skin===21))id=21;
    }
    if(!elite){f.total++;if(isWinged(id))f.air++;}
    const boss=id===25||id===37,captain=id===24||id===36,rare=elite&&!boss&&!captain;
    const hp=Math.round(base*(boss?21:captain?10:rare?2.5:pack?.22:id===21?2.4:1)*(1+.12*i/w.count));
    const pos=clamp(x+(j?Math.ceil(j/2)*34*(j%2?1:-1):0),LEFT+18,RIGHT-18);
    const e={skin:id,element:enemySpecies[id].element,hp,maxHp:hp,boss,captain,rare,pack,
      radius:boss?39:captain?30:rare?21:pack?11:15,x:pos,y:28+j*6,phase:random(0,TAU),
      speed:elite?39:random(...w.speed)*(1+tier*.015),siegeTier:tier,shot:2,flash:0,siegeTime:null,
      carriesEquipment:!pack && game.siege.gearCarriers[game.wave]===i,
      nextArt:game.time+(elite?2:random(1.6,3.1))};
    if(id===15)e.lane=W/2+Math.sign(W/2-pos)*60;
    if(id===26 && pack)e.lane=x;
    if(id===14 && pack)e.lane=x;
    game.enemies.push(e);
    if(boss||captain){soundscape.creature(e,'arrive');showNotice(enemySpecies[id].name+' · '+(boss?'首領':'小王'),2);}
  }
}
function frontierDefeat(e){
  if(e.skin===14&&!e.part)vanguard().shells.push({x:e.x,y:e.y,until:game.time+12});
  if(e.part==='hive'&&e.owner.hp>0){
    const another=game.enemies.some(u=>u!==e && u.owner===e.owner && u.part==='hive' && u.hp>0);
    downEnemy(e.owner,another?1:2,false);
  }
  if(e.boss||e.captain)for(const p of game.enemies)if(p.owner===e)p.hp=0;
}
function component(owner,part,x,y,ratio,to,life){
  const hp=Math.ceil(owner.maxHp*ratio);
  const e={owner,part,skin:owner.skin,element:owner.element,x,y,radius:part==='hive'?19:14,hp,maxHp:hp,
    phase:owner.phase,flash:0,shot:9,pack:true,siegeTime:null,speed:0,siegeTier:0,start:game.time,until:game.time+life,origin:{x,y},to};
  game.enemies.push(e);return e;
}
function damageLine(p,amount){
  const fort=nearestFort(p,76);
  if(fort){damageFort(fort,amount);return true;}
  return gateHit(amount,p);
}
// Use one return curve for the painted pod trail and the moving contact.
function podPoint(e,u){
  const a=e.origin,b=e.to;
  const k=clamp((u-.16)/.84,0,1),v=k*k*(3-2*k);
  const bend=68*Math.sin(v*Math.PI)*(a.x<b.x?-1:1);
  return {x:clamp(a.x+(b.x-a.x)*v+bend,LEFT,RIGHT),y:a.y+(b.y-a.y)*v};
}
function partStep(e){
  const t=game.time,u=clamp((t-e.start)/(e.until-e.start),0,1),o=e.origin;
  if(e.to){
    e.x=o.x+(e.to.x-o.x)*u;e.y=o.y+(e.to.y-o.y)*u;
    if(e.part==='pod'){
      Object.assign(e,podPoint(e,u));
      if(u<.16)return;
      for(const a of [game.player,...game.siege.clones])if(distance(e,a)<22 && !e.hit){
        hurtActor(a,13,e.owner);shotEnd(e,e.element,e.x-o.x,e.y-o.y,63);e.hit=true;
      }
    }
  }
  if(u<1)return;
  if(e.part==='hive' && !e.arrived){
    e.arrived=true;e.start=t;e.until=t+1.8;e.origin={x:e.x,y:e.y};e.to=null;return;
  }
  if(e.part!=='pod')shotEnd(e,e.element,e.x-o.x,e.y-o.y,70);
  if(e.part!=='pod' && !(e.part==='coal' && e.owner.coalHit===e.batch)){
    const hit=damageLine(e,e.part==='hive'?13:e.part==='root'?10:6);
    if(hit && e.part==='coal')e.owner.coalHit=e.batch;
  }
  e.hp=0;
}
function updateFrontier(dt){
  const t=game.time,wall=game.rampart;
  if(game.rays)game.rays=game.rays.filter(r=>t-r.start<.43);
  if(game.beamTraces)game.beamTraces=game.beamTraces.filter(l=>t-l.at<.36);
  if(wall && (wall.hp<=0 || t>=wall.end)){
    game.ruins={...wall,start:t};game.rampart=null;soundscape.play('collapse');
  }
  if(game.frontier)game.frontier.shells=game.frontier.shells.filter(s=>s.until>t);
  for(const e of game.enemies){
    const f=e.fallState;
    if(!f)continue;
    if(!f.landed && f.landing){
      const u=clamp((t-f.start)/(f.contact-f.start),0,1);
      const {x,y,dx,dy}=f.landing;
      e.x=x+dx*u;e.y=y+dy*u*u;
    }
    if(!f.landed && t>=f.contact){
      f.landed=true;soundscape.play('land',e.element);
      addSparks(e.x,e.y,game.wave>=50?'#d79542':'#bbdcdf',e.boss?12:5,'shard');
    }
    if(t>=f.end){delete e.fallState;soundscape.play('wing');}
  }
}
function blockingWall(e){
  const w=game.rampart;
  return w && !airborne(e) && !e.part && e.y<=w.y && e.y+e.radius>=w.y-3 && Math.abs(e.x-w.x)<=200 && w.hp>0?w:null;
}
function sharedHit(e,scale,mask,name){
  markImpact(e,mask);strike(e,ordinaryHealth()*game.power*scale,spellMaterials[mask].ink,0,name);
}


// A single timeline per caster drives pose, warnings, contact and interruption.
// Slots space dangerous barrages apart, including under 2× simulation.
function prepareArt(e){
  const f=vanguard(),t=game.time,p=game.player,id=e.skin;
  const wave=game.wave+1,half=e.hp<e.maxHp*.5;
  const x=clamp(p.x,LEFT+55,RIGHT-55);
  const a={start:t,at:t+1.8,hp:e.hp,x,y:p.y,half,kind:id};
  if([16,17,19,20,22,23,29,31,32].includes(id)){
    if(t<f.nextDanger || (wave===45 && game.enemies.some(u=>u.skin===24)))return;
    f.nextDanger=t+(id===22?2.9:1.18);
  }
  if(id===16||id===22||id===25){
    const side=id===16 && wave===41?0:Number(x>W/2);
    a.column=f.columns[side];a.second=f.columns[1-side];
  }
  switch(id){
    case 17:a.columns=[-2,-1,0,1,2].filter(k=>k!==1).map(k=>x+k*62);break;
    case 19:case 33:a.y=WALL_TOP-8;a.x=e.x;break;
    case 20:a.columns=[x-52,x+52];break;
    case 21:if(e.y<WALL_TOP-64 && !contactFort(e))return;break;
    case 23:{
      const shell=f.shells.shift();
      if(!shell){e.y=Math.max(26,e.y-32);e.nextArt=t+2.5;return;}
      a.shell=shell;break;
    }
    case 24:{
      a.sign=(e.swings||0)%2===0?1:-1;
      a.y=clamp(p.y,WALL_TOP+15,WALL_BOTTOM-15);
      a.arc=half && a.sign<0?255:166;a.x=clamp(x,LEFT+120,RIGHT-120);
      e.swings=(e.swings||0)+1;break;
    }
    case 25:{
      a.bite=e.hp<=e.maxHp*.25;a.at=t+(a.bite?2.4:2);
      if(!a.bite){
        a.gills=[-1,1].slice(0,half?2:1).map((sign,k)=>({
          x:e.x+sign*72,y:e.y-27,radius:28,charge:0,at:a.at+k*.9,
          column:f.columns[k],target:half?clamp(x+sign*91,LEFT+35,RIGHT-35):x}));
      }break;
    }
    case 28:case 34:a.x=e.x;a.y=e.y+66;break;
    case 30:{
      const fort=nearestFort(e,235);
      if(!fort && e.y<WALL_TOP-195)return;
      a.target=fort;a.x=fort?.x??e.x;a.y=fort?.y??WALL_TOP;break;
    }
    case 31:a.x=clamp(e.x+(e.x<W/2?96:-96),LEFT,RIGHT);break;
    case 32:a.columns=[x-65,x,x+65];break;
    case 35:a.x=e.x<W/2?RIGHT-140:LEFT+140;break;
    case 36:a.x=clamp(e.x+Math.sin(t)*222,LEFT+165,RIGHT-165);break;
    case 37:{
      const roots=e.roots??=[-1,0,1];
      const last=e.hp<e.maxHp*.30;
      a.pod=e.hp<e.maxHp*.65 && (e.sequence||0)%2===1;
      if(!a.pod && roots.length){
        a.index=roots[(e.sequence||0)%roots.length];
        if(last)roots.splice(roots.indexOf(a.index),1);
        a.x=W/2+a.index*(RIGHT-LEFT)*.29;
      }else a.pod=true;
      a.at=t+.72;e.sequence=(e.sequence||0)+1;break;
    }
  }
  e.telegraph=a;soundscape.creature(e,'charge');
}
function finishArt(e,a,delay=3.4){
  e.telegraph=null;e.attackedAt=game.time;e.nextArt=game.time+delay;
  soundscape.creature(e,'attack');
}
function columnHit(e,x,r=32,column=e.telegraph?.column,source=e){
  const a={x:source.x,y:source.y-22};
  const joints=column?[a,column,{x,y:WALL_TOP}]:[a,{x,y:e.y+30}];
  (game.rays??=[]).push({joints:[...joints,{x,y:WALL_BOTTOM}],x,r,mask:1<<e.element,start:game.time});
  queueBattleSpell({x,y:34},{x,y:WALL_TOP},'single',e.element,1<<e.element,false,30).hostileShot=true;
  for(const actor of [game.player,...game.siege.clones])if(Math.abs(x-actor.x)<r+10)
    hurtActor(actor,e.boss?16:10,e);
}
function pointHit(e,x,y,r,damage){
  const p={x,y};
  queueBattleSpell(p,p,'pair',e.element,1<<e.element,false,r).hostileShot=e.skin!==21;
  for(const actor of [game.player,...game.siege.clones])if(distance(actor,p)<r+10){
    shotEnd(actor,e.element,x-e.x,y-e.y,61,e.skin===21);hurtActor(actor,damage,e);
  }
}
function bellPoint(a,t){
  const u=clamp((t-a.at)/1.12,0,1);
  return {x:a.x+a.sign*a.arc*Math.sin((u-.5)*Math.PI),y:a.y-52*Math.sin(u*Math.PI)};
}
function resolveArt(e,a){
  const t=game.time,dt=t-a.at,f=vanguard(),id=e.skin;
  if((id===24 || a.bite) && a.hp-e.hp>=e.maxHp*(a.bite?.05:.08)){
    e.telegraph=null;e.nextArt=t+1.5;soundscape.play('shard');
    addSparks(e.x,e.y-22,'#faeac4',13,'shard');return;
  }
  if(dt<0)return;
  const step=a.step||0;
  let wait=3.4;
  switch(id){
    case 16:case 22:
      columnHit(e,a.x);
      if(id===22 && !step){a.column=a.second;a.step=1;a.at=t+1.8;a.x=clamp(a.x+(a.x>W/2?-128:128),LEFT,RIGHT);return;}
      break;
    case 17:case 20:case 32:{
      const delay=id===20?.45:.22;
      if(dt<step*delay)return;
      const col=a.columns[step];
      if(id===32)pointHit(e,col,a.y-44+step*33,32,9);
      else columnHit(e,col,id===17?15:19);
      a.step=step+1;
      if(a.step<a.columns.length)return;
      break;
    }
    case 19:component(e,'ball',e.x,e.y,.52,{x:e.x,y:WALL_TOP},2.2);wait=5;break;
    case 21:damageLine(e,9);pointHit(e,e.x,e.y,70,10);e.hp=0;rememberFall('enemy',e);return;
    case 23:case 29:case 31:pointHit(e,a.x,a.y,id===31?47:40,11);break;
    case 24:{
      const pos=bellPoint(a,t);a.hits??=new Set();
      for(const unit of [game.player,...game.siege.clones])if(!a.hits.has(unit)&&distance(unit,pos)<=47){
        hurtActor(unit,16,e);a.hits.add(unit);
      }
      if(dt<1.12)return;
      wait=a.half&&a.sign===1?.22:1.6;break;
    }
    case 25:
      if(a.bite){damageLine(e,12);wait=1.15;}
      else {
        for(const g of a.gills)if(!g.done && t>=g.at){
          if(g.charge<.06*e.maxHp)columnHit(e,g.target,48,g.column,g);
          g.done=true;
        }
        if(a.gills.some(g=>!g.done))return;
        wait=1.75;
      }break;
    case 28:case 34:case 35:{
      const squad=game.enemies.filter(u=>u.hp>0 && !u.switchAt && (id===35?[27,31].includes(u.skin):u.skin===26) && u.y<=e.y+60);
      for(const [i,u] of squad.slice(0,6).entries()){
        u.lane=id===35?a.x:e.x;u.nextLane=e.x+(i%2?138:-138);
      }
      if(id===28)f.slide={x:e.x,y:e.y,start:t};
      break;
    }
    case 30:
      if(a.target?.hp>0)damageFort(a.target,9);
      else if(!a.target)damageLine(a,6);
      break;
    case 33:
      for(let i=-1;i<=1;i++)component(e,'coal',e.x,e.y,.24,{x:clamp(e.x+i*94,LEFT,RIGHT),y:WALL_TOP},2.3).batch=t;
      wait=7;break;
    case 36:
      for(const side of a.half?[-1,1]:[1])component(e,'hive',e.x+side*45,e.y,a.half?.065:.13,
        {x:a.x+side*110,y:WALL_TOP-12},3.4+(side===1?.75:0));
      wait=6;break;
    case 37:
      if(a.pod){
        for(const k of [-1,0,1])component(e,'pod',clamp(a.x+k*123,LEFT,RIGHT),WALL_BOTTOM,.024,{x:e.x,y:e.y},2.8);
      }else component(e,'root',a.x,WALL_TOP-38,.05,null,2.2);
      wait=2.25;break;
  }
  finishArt(e,a,wait);
}
function frontierStep(e,dt,blind,blocked){
  const t=game.time,id=e.skin;
  if(e.part){partStep(e);return 'hold';}
  const rooted=e.rootUntil>t;
  if(id===21){
    if(rooted||blind||blocked||(!contactFort(e) && (e.y<enemyFront(e)-6 || !inGateMouth(e.x)))){
      e.telegraph=null;return blocked?'hold':false;
    }
  }
  if(blind || rooted && id===30)e.telegraph=null;
  if(!rooted && !blocked){
    if(e.lane!=null && e.y<enemyFront(e)){
      const dx=clamp(e.lane,LEFT+20,RIGHT-20)-e.x;
      e.x+=clamp(dx,-dt*105,dt*105);
      if(e.y>228 && id!==15 && (!e.switchAt||Math.abs(dx)<2)){
        e.lane=e.nextLane??null;e.nextLane=null;
      }
    }
    if([18,27,31].includes(id)&&!e.switchAt && e.y>154){
      e.switchAt=t+1;e.lane=clamp(e.nextLane??e.x+(e.x<W/2?206:-206),LEFT+30,RIGHT-30);e.nextLane=null;
    }
    if(id===36 && e.y>165)e.x+=clamp(W/2+Math.sin(t*.6)*210-e.x,-125*dt,125*dt);
    if(id===25 && e.hp<=e.maxHp*.25 && e.y<WALL_TOP-64)e.y+=dt*99;
    if(id===37 && e.hp<e.maxHp*.3 && e.y<WALL_TOP-146)e.y+=dt*80;
  }
  if([14,15,18,26,27].includes(id))return false;
  const stationary=e.boss || e.captain;
  const stance=id===37?265:id===25?223:204;
  if(!blind && !e.telegraph && e.nextArt<=t && (!stationary || e.y>=stance))prepareArt(e);
  if(e.telegraph)resolveArt(e,e.telegraph);
  return stationary && e.y>=stance || id===21 && e.telegraph?'hold':false;
}


// Input state lives outside the save. No resource is spent until a valid release.
let wallAim=null;
function legalRampart(p){
  return p && !p.cancel && p.x>=LEFT+200 && p.x<=RIGHT-200 && p.y>=WALL_TOP/2 && p.y<WALL_TOP;
}
function beginWall(input){
  if(mode!=='playing'||game.transition||game.extraReady>game.time || wallAim)return;
  wallAim={input,x:clamp(game.player.x,LEFT+200,RIGHT-200),y:WALL_TOP-112};
}
function shiftWall(dx,dy,dt){
  wallAim.x=clamp(wallAim.x+dx*dt*730,LEFT+200,RIGHT-200);
  wallAim.y=clamp(wallAim.y+dy*dt*415,WALL_TOP/2,WALL_TOP-12);
}
function releaseWall(){
  const p=wallAim;wallAim=null;
  if(legalRampart(p))useExtraSkill(p);
}
function bindRampart(button){
  const project=e=>{
    const w=wallAim;
    if(w?.pointer!==e.pointerId)return;
    const p=pointFromEvent(e);
    if(e.pointerType==='mouse'){
      w.x=clamp(p.x,LEFT+200,RIGHT-200);w.y=p.y;
      w.cancel=p.x<LEFT||p.x>RIGHT||overElement(e,button);
    }else{
      const dx=p.x-w.from.x,dy=p.y-w.from.y;
      // The thumb starts on the right rail. A short left stroke reaches
      // the nearest legal position. Continuing left traverses the entire wall.
      w.x=clamp(RIGHT-200+Math.min(0,dx+54)*2.25,LEFT+200,RIGHT-200);
      w.y=clamp(WALL_TOP-90+dy*1.28,WALL_TOP/2,WALL_TOP-12);
      w.cancel=Math.hypot(dx,dy)<25 || overElement(e,button);
    }
    if(!w.cancel)w.moved=true;
  };
  button.addEventListener('pointerdown',e=>{
    if(e.button!==0 || game?.extraSkill?.id!=='rampart'||wallAim)return;
    beginWall('touch');if(!wallAim)return;
    Object.assign(wallAim,{pointer:e.pointerId,from:pointFromEvent(e),cancel:true});
    button.setPointerCapture(e.pointerId);
  });
  button.addEventListener('pointermove',project);
  button.addEventListener('pointerup',e=>{
    if(wallAim?.pointer!==e.pointerId)return;
    project(e);releaseWall();
  });
  for(const name of ['pointercancel','lostpointercapture'])button.addEventListener(name,e=>{
    if(wallAim?.pointer===e.pointerId)wallAim=null;
  });
  window.addEventListener('keyup',e=>{if(e.code==='KeyE'&&wallAim?.input==='key')releaseWall();});
  window.addEventListener('blur',()=>wallAim=null);
}
