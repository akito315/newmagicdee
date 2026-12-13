const {chromium}=require('playwright');
(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try {
 const p=await b.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
 const errors=[];p.on('pageerror',e=>errors.push(e.message));
 await p.addInitScript(()=>{
 const connect=AudioNode.prototype.connect;
 AudioNode.prototype.connect=function(out,...args){
   if(out===this.context.destination){
      window.meter=this.context.createAnalyser();
      connect.call(this,meter);
   }
   return connect.call(this,out,...args);
 };
 });
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 await p.tap('#settings-open');await p.waitForFunction(()=>window.meter?.context.state==='running');
 await p.evaluate(async()=>{await soundscape.start();window.intensity=()=>{let data=new Float32Array(meter.fftSize);meter.getFloatTimeDomainData(data);return Math.max(...data.map(Math.abs))};});
 await p.waitForFunction(()=>intensity()>.001);
 console.log('menu peak',await p.evaluate(()=>intensity()));
 await p.evaluate(()=>{toggleSound()});await p.waitForTimeout(420);console.log('muted',await p.evaluate(()=>intensity()));
 await p.evaluate(()=>{toggleSound();settingsDialog.close()});
 await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');await p.tap('.choices button');
 console.log(await p.evaluate(async()=>{
  const assert=(test,m)=>{if(!test)throw Error(m)};
  const wait=ms=>new Promise(r=>setTimeout(r,ms));
  const eventNames=new Set(),species=new Set(),played=new Set();
  let bad=[];
  const play=soundscape.play,creature=soundscape.creature;
  soundscape.play=(name,...a)=>{if(!cues[name])bad.push(name);eventNames.add(name);play(name,...a)};
  soundscape.creature=(e,action)=>{species.add(e.skin);creature(e,action)};
  const start=AudioBufferSourceNode.prototype.start;
  AudioBufferSourceNode.prototype.start=function(...args){played.add(this.buffer.duration<85?'dialogue':Object.keys(cues).find(k=>cues[k].some(x=>x[0]===args[1])));return start.apply(this,args)};
  trialActive=true;
  function fresh(i=0){startGame(i);setMode('playing');game.rewards=[];game.nextSpawn=999;game.siege.nextAuto=999}
  for(let w=0;w<40;w++){
   fresh(w%4);game.wave=w;
   for(let i=0;i<waves[w].count;i++){
    game.spawned=i;game.enemies=[];spawnEnemy();
    const e=game.enemies[0];if(!e)throw Error('spawn');
    if(e.shooter)attack(e);
    e.hp=0;defeat(e);
   }
   game.bullets=[];game.drops=[];game.enemies=[];game.mortars=[];game.volley=[];game.intermission=0;update(.01);
   if(w<39)assert(game.wave===w+1,'advance');
   else assert(mode==='win','win');
   if(game.transition){game.transition.skip=true;advanceChapter(.02)}
   if(w%10===9)await wait(180);
  }
  fresh();
  game.gate=25;spawnEnemy();const enemy=game.enemies[0];enemy.y=WALL_TOP-9;enemy.siegeTime=0;update(.01);
  assert(game.gate<25 && enemy.gateImpactAt===game.time,'gate');
  collect({xp:1,gold:1});damagePlayer(3);beginClone();game.hit=190;comboHud(game,multiplier(),false);game.hit=420;comboHud(game,multiplier(),false);
  await wait(300);
  game.hit=0;comboHud(game,multiplier(),false);game.gate=0;update(.02);
  const simulated=[];
  for(const hp of [450,700])for(const keep of [false,true]){
   fresh();byId('hold-mode').checked=keep;
   const deck=freshDeck().sort((a,b)=>a.id-b.id);
   game.hand=[0,1,8,12,16,20,24,28,32].map(i=>deck[i]);game.handLimit=9;
   game.deck=[37,33,5,9,13,17,21,25,2].map(i=>deck[i]);game.discard=[];renderHand();
   if(keep){selected.add(0);selected.add(1);holdSelection();}
   castAt({x:640,y:300},[deck[8]]);
   game.casts=[];game.siege.spellShows=[];game.time=1;game.castReadyMs=game.handReadyMs=0;
   spawnEnemy();const priest=game.enemies[0];
   Object.assign(priest,{skin:8,element:3,hp,maxHp:hp,speed:0,x:640,y:300,prayer:{end:2.6,hp}});
   const chosen=game.hand.filter(c=>c.rank===3),type=handType(chosen);
   castAt({x:640,y:300},chosen);
   for(let tick=0;tick<12;tick++)update(.04);
   simulated.push([keep,type,game.handsPlayed,game.time,!!priest.prayer,priest.hp]);
  }
  assert(!bad.length && species.size===14,'missing cue or species');
  return {simulated,events:[...eventNames],species:[...species],unknown:bad,heard:[...played]};
 }));
 if(errors.length)throw Error(errors.join(' '));
 }finally{await b.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1})
