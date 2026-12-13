// Run against a local static server. All changes use a disposable Chromium profile.
const {chromium}=require('playwright');
(async()=>{
const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox','--autoplay-policy=no-user-gesture-required']});
try {
const page=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
const errors=[];
page.on('pageerror',e=>errors.push(e.stack));
page.on('console',m=>{if(m.type()==='warning')console.log(m.text().slice(0,130))});
await page.addInitScript(()=>{
 window.samples=[];
 const fn=AudioBufferSourceNode.prototype.start;
 AudioBufferSourceNode.prototype.start=function(...args){window.sampleClock=this.context;samples.push(args[1]);return fn.apply(this,args)};
});
await page.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');

await page.tap('#start');await page.tap('.hero-0');await page.tap('.hero-0');await page.tap('.choices button');
await page.waitForFunction(()=>samples.length>0,null,{timeout:4500});
console.log(await page.evaluate(async()=>{
 const assert=(value,msg)=>{if(!value)throw Error(msg)};
 trialActive=true;
 function fresh(role=0){checkpoint.close();startGame(role);delete game.offer;setMode('playing');game.rewards=[];game.nextSpawn=999;}
 const summary={};
 fresh();game.hit=160;game.tier.points=20;assert(multiplier()===2,'tier');
 for(const n of [4,7]){
  fresh();const rng=runRandom;runRandom=()=>n===4?0:.99999;
  scoreTier('four');scoreTier('straight');scoreTier('flush');assert(game.tier.low===0,'two tiers');
  for(let i=1;i<=n;i++){scoreTier('straight');assert(game.tier.penalty===(i===n),'threshold');}
  scoreTier('flush');assert(!game.tier.penalty,'recovery');runRandom=rng;
 }
 summary.tier='160/20, 4 & 7, reset ok';
 for(const type of ['pair','triple','straight','four']){
  const p=game.player,g=aiming(spells[type],{x:p.x,y:p.y-320});
  const hit=(dx,d)=>spellOverlaps(g,{x:p.x+dx,y:p.y-d,radius:0});
  if(type==='pair')assert(hit(41,300)&&!hit(43,300),'pair');
  if(type==='triple')assert(hit(0,300)&&hit(100,300)&&hit(-100,300)&&!hit(50,300),'rays');
  if(type==='straight')assert(hit(65,125)&&hit(-65,375)&&!hit(-65,125),'s');
  if(type==='four')assert(!hit(0,210)&&hit(230,300)&&!hit(230,450)&&hit(0,450),'sweep');
 }
 summary.shapes='4/4';
 for(let i=0;i<4;i++){
  fresh();spawnEnemy();let e=game.enemies[0];e.y=300;e.hp=e.maxHp=100;
  baseEffect(e,i);assert([e.ember,e.chillUntil,e.crackUntil,e.y<300][i],'element '+i);
 }
 const sand=[2,2,2,3,3].map((element,i)=>({element,rank:3+i}));
 assert(!fieldType('straight',sand),'locked storm');game.siege.sand=true;assert(fieldType('straight',sand)==='sand','storm unlocked');
 assert(fieldType('flush',[{element:1}])==='frost','blizzard without book');
 fresh(2);beginClone();releaseMine();let mine=game.siege.units[0];game.time=mine.placed;tickReserve(0);
 const min=blastRadius(mine);game.time+=5;assert(blastRadius(mine)===min*2,'radius');game.time+=10;assert(blastRadius(mine)===min*2,'cap');
 game.castReadyMs=0;beginClone();releaseMine();const second=game.siege.units.at(-1);game.time=second.placed;tickReserve(0);
 assert(second.bounced && second.y<mine.y,'bounce');summary.mine=[min,blastRadius(mine),mine.y-second.y];
 for(const w of [10,20,30]){
  fresh();game.wave=w;enterChapter();let original=game.hand.map(c=>c.id).join();
  for(let i=0;i<120;i++)update(.045);
  assert(!game.transition && game.hand.map(c=>c.id).join()===original && game.gate===100,'transition');
  enterChapter();game.transition.skip=true;update(.02);assert(!game.transition && scenery===chapterScenes[w/10],'skip');
 }
 fresh();game.wave=20;spawnBatch();assert(new Set(game.enemies.map(e=>e.element)).size>=3,'21');
 summary.waves=[];
 for(let i=0;i<waves.length;i++){
   fresh();game.wave=i;game.spawned=waves[i].count-1;update(.01);assert(game.spawned===waves[i].count,'clear spawn');
   const end=game.enemies[0];
   if((i+1)%10===0)assert(end.boss,'boss missing');
   for(const e of game.enemies){e.shot=.01;e.y=350;}
   for(let j=0;j<6;j++){update(.045);render(game.time);}
   summary.waves.push(end.skin);
 }
 fresh();let seed=7123;const old=runRandom;runRandom=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296);
 game.bias=0;let count=0;
 for(let n=0;n<10000;n++){let deck=freshDeck();if(drawWeighted(deck).element===0)count++;}
 summary.bias=count/10000;assert(count>3250&&count<3750,'bias');
 const deck=freshDeck(),ids=new Set();while(deck.length)ids.add(drawWeighted(deck).id);assert(ids.size===52,'duplicate');runRandom=old;
 fresh();const previous=game.hand.slice();replaceHand();drawHand();
 assert(!byId('hold-mode')&&!byId('reserve-hand')&&previous.every(c=>game.discard.includes(c))&&game.hand.length===9,'all cards discarded');
 fresh(3);beginClone();assert(game.siege.units[0].x===game.player.x,'tower');game.projector=true;deployField();game.time=7;game.player.x+=90;deployField();
 game.zones[0].mask=2;game.zones[1].mask=4;spawnEnemy();const mob=game.enemies[0];Object.assign(mob,{x:game.player.x,y:WALL_TOP-138});updateStrategy();assert(mob.zoneMask===6 && mob.mineSlowUntil>7,'mixed zone');
 summary.zones=mob.zoneMask;
 fresh(1);game.siege.summonFactor=2;game.siege.tier=3;musterPuppets();game.puppetMods=new Set([0,1,2,3]);
 for(let i=0;i<14;i++){spawnEnemy();let e=game.enemies.at(-1);e.y=342;e.x=game.player.x+i*6;e.hp=1250;}
 for(let i=0;i<52;i++){update(.045);render(game.time);}
 summary.puppets=game.siege.units.length;
 fresh();const before=samples.length;
 // Element impacts share a polyphony limit. Send them on distinct audio ticks.
 for(const name of Object.keys(cues)){
   if(name.startsWith('element')){
     // The mixer limits voices on the audio clock, which can lag a busy main thread.
     const until=sampleClock.currentTime+.145,timeout=performance.now()+2000;
     while(sampleClock.currentTime<until){
       assert(performance.now()<timeout,'audio clock stalled at '+name);
       await new Promise(done=>setTimeout(done,16));
     }
   }
   soundscape.play(name);
 }
 summary.audio=Object.entries(cues).filter(([k,vs])=>!vs.some(v=>samples.includes(v[0]))).map(([k])=>k);
 summary.samples=samples.length-before;
 assert(!summary.audio.length,'missing sounds '+summary.audio);
 for(let i=0;i<enemySpecies.length;i++)displaySpecies(i);
 for(let i=0;i<4;i++){
  fresh();game.augments=elementalSets[i].slice(0,2).map(name=>({name}));
  const target={hp:200,y:300};baseEffect(target,i);
  assert([target.ember?.damage===10,target.chill===.64,target.fracture===1.22,target.y===268][i],'resonance '+i);
  const boss={hp:200,boss:true,y:300};baseEffect(boss,i);
  if(i===1)assert(boss.chill>target.chill && boss.chillUntil<target.chillUntil,'slow resistance');
  if(i===3)assert(boss.y>target.y,'push resistance');
  assert(game.hit===0,'combo leak');
 }
 function targetAt(x,d){
  spawnEnemy();const e=game.enemies.at(-1);
  Object.assign(e,{x:game.player.x+x,y:game.player.y-d,hp:999,maxHp:999,radius:1,element:1,skin:0});return e;
 }
 fresh();
 const snake=aiming(spells.straight,{x:game.player.x,y:game.player.y-200});
 snake.element=2;
 const a=targetAt(0,250),b=targetAt(85,250),far=targetAt(160,250);
 snakeBounce(snake,a,100);snakeBounce(snake,a,100);
 assert(b.hp===964 && far.hp===999 && game.hit===0 && !b.ember,'bounce once');
 fresh();
 const alone=targetAt(0,250);snakeBounce({...snake,bounced:false},alone,100);
 assert(alone.hp===999 && !game.siege.shots.length,'no bounce');
 fresh();
 const targets=[210,300,350,400,450].map(d=>targetAt(0,d));
 const four=[0,1,2,3].map((element,i)=>({id:i,rank:3,element}));
 castAt({x:game.player.x+200,y:game.player.y},four);
 advanceCasts();assert(targets.every(t=>t.hp===999),'early sweep');
 for(let n=1;n<5;n++){
   game.time+=.15;advanceCasts();
   const moments=game.siege.spellShows.find(f=>f.type==='four').geometry.sweepTimes;
   assert(moments.length===n && Math.abs(moments[n-1]-n*.15)<1e-6,'strike animation clock');
   assert(targets.every((t,i)=>(t.hp<999)===(i>0&&i<=n)),'sweep order '+n);
 }
 assert(game.tier.points===8,'four points');
 fresh();beginClone();game.castReadyMs=0;
 castAt({x:game.player.x,y:game.player.y-150},four);
 assert(game.siege.clones.length && game.casts.length===2 && game.tier.points===8,'echo credited twice');
 castAt(game.player,[]);clearSelection();assert(game.tier.points===8,'invalid cast scored');
 fresh();
 game.campaignLimit=40;game.wave=39;game.spawned=waves[39].count;game.intermission=0;update(.01);assert(mode==='win','wave 40');
 fresh();game.gate=0;update(.01);assert(mode==='lose','defeat');
 summary.extra='base resonance 4/4, boss slow/push, snake, sweep order, echo, end states';
 for(const type of ['pair','triple','straight','four','royal']){
   for(const side of [0,1]){
     fresh(2);
     const p=game.player;
     const point=side?{x:p.x+290,y:p.y}:{x:p.x,y:p.y-300};
     const cast={...aiming(spells[type],point),element:0,elementMask:1,damageRate:1};
     for(const [x,y] of [[p.x,p.y-300],[p.x+290,p.y],[p.x-390,p.y-225]]){
       game.siege.units.push({x,y,placed:0,boost:1,size:46,blastBonus:0});
     }
     if(type==='four')cast.stage=0;
     reserveCast(cast,type,[{element:0}],null);
     const infused=game.siege.units.map(u=>!!u.spellMask);
     const north=!side || type==='four';
     assert(type==='royal' ? infused.every(Boolean) : infused[0]===north && infused[1]!==north && !infused[2],'shape injection '+type+' '+side);
     reserveCast({...cast,infused:new WeakSet()},'flush',[{element:0}],'fire');
     assert(game.siege.units.every(u=>u.spellMask===1),'weather injection');
   }
 }
 fresh(2);game.siege.holdAt=performance.now()-2000;game.siege.placing=true;
 const first=mineCursor();assert(Math.abs(first.y-game.player.y+400)<.01,'distance');
 releaseMine();const leftMine=game.siege.units[0];game.time=leftMine.placed;tickReserve(0);
 game.castReadyMs=0;beginClone();game.siege.holdAt=performance.now()-2000;releaseMine();
 const bounce=game.siege.units[1];game.time=bounce.placed;tickReserve(0);
 assert(bounce.bounced && game.player.y-bounce.y>400 && leftMine.y===first.y,'extended bounce');
 fresh(3);beginClone();const tower=game.siege.units[0];
 game.castReadyMs=0;beginClone();assert(game.siege.deployCharges===2 && game.siege.units.length===1,'blocked tower');
 const order={x:tower.x+90,y:tower.y-190};
 const aim={...aiming(spells.pair,order),element:0,elementMask:1,damageRate:1};
 reserveCast(aim,'pair',[{element:0}],null);
 assert(tower.guardLane && game.siege.laneOrder,'lane order');
 const intruder=targetAt(90,220),other=targetAt(0,130);
 tickReserve(.01);assert(intruder.hp<999 && other.hp===999,'lane priority');
 reserveCast({...aim,point:other},'pair',[{element:0}],null);
 tickReserve(.01);assert(other.hp<999 && !tower.guardLane,'focus priority');
 fresh();seed=12;runRandom=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296);
 for(let i=0;i<200;i++){
  const num=3+equipmentCarriers().filter(n=>n>=0).length;
  assert(num>=19&&num<=22,'gear count');
 }
 let purple=false;
 for(let i=0;i<400 && !purple;i++){
   game.rewards=['boss'];displayReward();
   const card=Array.from(document.querySelectorAll('.choices button')).find(b=>b.querySelector('strong')?.textContent==='沙塵暴');
   if(card){assert(card.querySelector('small').textContent==='史詩','storm rarity');card.click();purple=game.siege.sand;}
 }
 runRandom=old;assert(purple,'storm reward missing');
 summary.tactics='10 mine angles, weather, 400 + bounce, blocking, lane and focus, 200 gear draws, purple unlock';
 fresh();game.handLimit=13;drawHand();refreshHud();
 return summary;
}));
if(errors.length)throw Error(errors.join('\n'));
}finally{await browser.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1})
