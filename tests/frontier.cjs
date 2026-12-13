// No recording. Run against a local static server with an isolated browser profile.
const assert=require('node:assert/strict'),{chromium}=require('playwright');
(async()=>{
const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
try{
 const p=await browser.newPage({viewport:{width:844,height:390},isMobile:true,hasTouch:true});
 const errors=[];
 p.on('pageerror',e=>errors.push(e.stack));
 p.on('response',r=>{if(r.status()>=400)errors.push(String(r.status())+' '+r.url());});
 p.setDefaultTimeout(15000);
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');await p.tap('.choices button');
 await p.evaluate(()=>{
   game.extraSkill=studies.find(s=>s.id==='rampart');game.extraReady=0;game.nextSpawn=999;game.spawned=1;refreshHud();
 });
 const b=await p.locator('#extra-skill').boundingBox();
 const touch=await p.context().newCDPSession(p);
 const slide=(type,dx)=>touch.send('Input.dispatchTouchEvent',{type,touchPoints:dx==null?[]:[{x:b.x+b.width/2-dx,y:b.y+b.height/2,id:3}]});
 await slide('touchStart',0);
 await slide('touchMove',41);
 await p.waitForFunction(()=>wallAim?.moved);
 assert(await p.evaluate(()=>wallAim && !wallAim.cancel && wallAim.x>RIGHT-250),'near right');
 await slide('touchMove',370);
 await p.waitForFunction(()=>wallAim?.x===LEFT+200);
 assert(await p.evaluate(()=>wallAim && wallAim.x===LEFT+200),'far left');
 await slide('touchCancel');
 assert(await p.evaluate(()=>!wallAim&&!game.rampart&&!game.extraReady),'free cancel');
 await slide('touchStart',0);await slide('touchMove',50);await slide('touchEnd');
 assert(await p.evaluate(()=>game.rampart?.x>RIGHT-300&&game.extraReady>game.time),'touch release');
 const result=await p.evaluate(async()=>{
  await Promise.all([...impactCrowns.slice(1),...frontierSheets,...flightArt,...chapterScenes].map(im=>im.decode()));
  const check=(ok,msg)=>{if(!ok)throw Error(msg)};
  trialActive=true;
  function fresh(wave,role=0){
    checkpoint.close();startGame(role);delete game.offer;setMode('playing');game.rewards=[];
    game.wave=wave-1;game.nextSpawn=999;game.siege.nextAuto=999;game.spawned=0;
    game.player.invulnerable=999;game.player.mana=8;game.randomState=2985;
  }
  const stats={waves:[],air:[],directions:0};
  for(let m=1;m<=15;m++){
    const sig=new Set(),im=impactCrowns[m];
    check(im.naturalWidth===960 && im.naturalHeight===576,'material size '+m);
    const frame=document.createElement('canvas');frame.width=frame.height=64;
    const c=frame.getContext('2d',{willReadFrequently:true});
    for(let i=0;i<15;i++){
      c.clearRect(0,0,64,64);
      c.drawImage(im,i%5*192,Math.floor(i/5)*192,192,192,0,0,64,64);
      let s=0;const d=c.getImageData(0,0,64,64).data;
      for(let k=3;k<d.length;k+=4)s+=d[k];
      sig.add(s);
    }
    check(sig.size>=14,'frozen crown '+m);
  }
  const seen=new Set();
  check(waves.length===60&&enemySpecies.length===38,'catalog');
  for(let i=0;i<38;i++){
    displaySpecies(i);check(byId('enemy-name').textContent===enemySpecies[i].name,'index');
    if(i>=14)check(cues['beast'+i].length===3,'audio '+i);
  }
  for(let w=41;w<=60;w++){
    fresh(w);
    const wave=waves[w-1],allowed=frontierPlan[w-41][1];
    while(game.spawned<wave.count)spawnBatch();
    const list=game.enemies;
    const air=list.filter(e=>isWinged(e.skin)&&!e.boss&&!e.captain).length/list.length;
    const slots=game.siege.gearCarriers.filter(i=>i>=0).length+3;
    check(slots>=19 && slots<=22,'gear '+slots);
    check(list.every(e=>allowed.includes(e.skin)) && allowed.every(id=>list.some(e=>e.skin===id)),'pool '+w);
    check(list.filter(e=>e.boss||e.captain).length===+(w%5===0),'boss '+w);
    check(new Set(list.map(e=>e.element)).size===(w%10===1?3:4),'elements '+w);
    check(air>=.085&&air<=.26,'air proportion '+w+' '+air);
    for(const e of list)seen.add(e.skin);
    stats.waves.push(list.length);stats.air.push(Math.round(air*100));
    const sample=allowed.map(id=>list.find(e=>e.skin===id));
    game.enemies=sample;
    for(const [i,e] of sample.entries()){e.x=LEFT+(RIGHT-LEFT)*(i+1)/(sample.length+1);e.y=215+i*15;}
    for(let n=0;n<120;n++){
      update(1/30);
      if(n===72 || n===118)render(game.time);
    }
    check(game.enemies.every(e=>Number.isFinite(e.hp+e.x+e.y)),'simulation '+w);
  }
  check(seen.size===24,'missing type');
  for(const id of wingIds){
    fresh(42);spawnEnemy();const e=game.enemies[0];game.enemies=[e];
    Object.assign(e,{x:640,y:281,hp:1e5,maxHp:1e5,skin:id,boss:[12,37].includes(id),element:1});
    check(airborne(e)&&spellAffinity([0,0,1,0],e)===3 && spellAffinity([1,0,1,0],e)===1.75,'earth ratio '+id);
    baseEffect(e,1);check(!e.chillUntil,'slow');
    game.extraSkill=studies.find(s=>s.id==='arc');game.extraReady=0;
    useExtraSkill();check(stunned(e)&&game.hit===1,'shock '+id);
    for(let dir=-3;dir<=4;dir++){e.direction=dir;drawEnemy(e,game.time+.1);stats.directions++;}
    const y=e.y;for(let n=0;n<10;n++)update(1/30);
    check(!airborne(e)&&stunned(e)&&e.y===y && spellAffinity([0,0,1,0],e)===1.5,'contact '+id);
    drawEnemy(e,game.time);
    for(let n=0;n<40;n++)update(1/30);
    check(!stunned(e)&&airborne(e),'lift '+id);
  }
  for(const w of [5,10,15,20,25,30,35,40,45,50,55,60]){
    fresh(w);game.spawned=waves[w-1].count-1;spawnEnemy();
    const e=game.enemies[0],r=e.radius,h=e.hp;
    check(enemyZoom(e)===(w%10===0?1.2:1.1),'boss scale '+w);
    for(const y of [40,184,315,432]){e.y=y;drawEnemy(e,game.time);}
    check(e.radius===r&&e.hp===h,'visual size changed combat');
  }
  for(const id of [24,25,36,37]){
    fresh(id===24?45:id===25?50:id===36?55:60);
    game.spawned=waves[game.wave].count-1;spawnEnemy();
    const e=game.enemies[0];e.y=225;e.hp=e.maxHp*.23;
    for(let i=0;i<390;i++){
      update(1/30);if(i%30===0)render(game.time);
    }
    check(Number.isFinite(e.hp)&&!!e.attackedAt,'boss phase '+id);
  }
  fresh(60);game.spawned=waves[59].count-1;spawnEnemy();
  const flower=game.enemies[0];flower.y=265;
  const pod=component(flower,'pod',W/2-110,WALL_BOTTOM,.024,flower,2.8);
  game.time+=.2;partStep(pod);check(pod.y===WALL_BOTTOM,'pod windup');
  game.time+=1;partStep(pod);drawFrontierWarnings(game.time);
  check(pod.x<W/2-110 && pod.y<WALL_BOTTOM,'pod curve');
  fresh(50);game.spawned=waves[49].count-1;spawnEnemy();
  const whale=game.enemies[0];whale.y=228;whale.hp=whale.maxHp*.47;
  prepareArt(whale);
  const song=whale.telegraph;check(song.gills.length===2,'paired gills');
  song.gills[0].charge=whale.maxHp*.06;
  game.time=song.at;resolveArt(whale,song);check(!game.rays,'interrupt');
  game.time+=.91;resolveArt(whale,song);drawFrontierWarnings(game.time);
  check(game.rays.length===1 && game.rays[0].x===song.gills[1].target,'second gill');
  fresh(50);spawnEnemy();game.enemies=game.enemies.slice(0,1);const target=game.enemies[0];
  target.y=347;target.x=600;game.extraSkill=studies.find(s=>s.id==='rampart');game.extraReady=0;
  useExtraSkill({x:600,y:154});check(!game.rampart&&!game.extraReady,'cancel');
  useExtraSkill({x:600,y:356});update(.04);
  check(game.rampart.hp<48&&target.y===347,'block');
  target.skin=15;update(.04);check(target.y>347,'fly past');
  fresh(41);game.player.hp=25;recoverActor(game.player,game,game.siege,1);
  check(game.player.hp===28,'regen');
  for(const n of [40,50]){
    fresh(n);game.spawned=waves[game.wave].count;game.intermission=0;update(.03);
    check(game.transition?.chapter===n/10,'transition '+n);render(game.time);
    game.transition.skip=true;update(.03);check(!game.transition && game.wave===n,'skip '+n);
  }
  for(const limit of [40,60]){
    fresh(limit);game.campaignLimit=limit;game.spawned=waves[game.wave].count;game.intermission=0;
    update(.03);check(mode==='win','finish '+limit);
  }
  return stats;
 });
 console.log(result);
 assert.deepEqual(errors,[]);
}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
