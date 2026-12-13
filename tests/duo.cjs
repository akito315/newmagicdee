// Fast deterministic interaction checks. Set STILL_QA=1 for isolated HUD stills.
const {chromium}=require('playwright'),assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try{
 const p=await b.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
 const errors=[];p.on('pageerror',e=>errors.push(e.stack));
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');await p.tap('.choices button');
 const report=await p.evaluate(()=>{
   let checks=0;
   const ok=(v,m)=>{if(!v)throw Error(m);checks++};
   const near=(x,y,m)=>ok(Math.abs(x-y)<1e-6,m+' '+x+' expected '+y);
   checkpoint.close();trialActive=true;
   const fresh=role=>{
     checkpoint.close();startGame(role);delete game.offer;game.rewards=[];setMode('playing');
     game.time=20;game.signature=new Set();game.nextSpawn=1e5;game.siege.nextAuto=1e5;
     game.messageUntil=0;game.firstCast=true;
     return game.siege;
   };
   const foe=(x,y,extra={})=>{
     const e={x,y,hp:10000,maxHp:10000,radius:14,skin:0,element:0,speed:45,shot:99,phase:0,flash:0,...extra};
     game.enemies.push(e);return e;
   };
   const advance=t=>{game.time+=t;tickDuo(t)};
   const mine=(x,y,opts={})=>{
     const u={x,y,boost:1,element:0,aspect:1,placed:game.time-6,landedAt:game.time-6,blastsUsed:0,...opts};
     game.siege.units.push(u);return u;
   };
   const bullet=(x,y,boss=false)=>({x,y,vx:0,vy:500,r:4,element:0,damage:10,skin:1,source:{boss}});
   const raw=runRandom;
   let s=fresh(1);
   ok(duoRewards[0].available()&&!duoRewards[1].available(),'conductor only');
   const [a,c]=s.units;
   Object.assign(a,{x:540,y:544});Object.assign(c,{x:740,y:544});
   const primary=foe(640,285),edge=foe(940,285),out=foe(941,285);
   runRandom=()=>0;
   const base=100*.64*(1+maskAffinity(3,primary));
   tryPuppetFusion(a,primary,100);
   near(10000-primary.hp,1.5*base,'first target');near(edge.hp,10000,'no early splash');
   near(s.fusionReady,22,'base CD');near(fusionChance(),.30,'base rate');
   advance(.17);near(edge.hp,10000,'stagger');
   advance(.011);
   near(10000-primary.hp,2.5*base,'center');near(10000-edge.hp,base,'radius 300');
   near(out.hp,10000,'outside 300');near(game.hit,.35,'no hit farming');advance(.3);
   near(10000-primary.hp,2.5*base,'burst once');
   game.signature=new Set(['encore','duet','link-span']);
   near(fusionCooldown(),1.5,'trained cooldown');near(fusionChance(),.35,'trained rate');near(fusionRange(),225,'trained range');
   s.fusionReady=0;c.x=766;tryPuppetFusion(a,primary,100);ok(!s.duetWaves.length,'too far');
   c.x=740;c.aspect=5;tryPuppetFusion(a,primary,100);tryPuppetFusion(c,primary,100);
   ok(!s.duetWaves.length,'advanced cannot join or lead');
   c.aspect=2;
   for(let j=0;j<2;j++)foe(500+j*35,WALL_TOP-60);
   defendWall(s);ok(!protecting(),'two near');
   const intruder=foe(550,WALL_TOP-65);
   foe(520,WALL_TOP-120);foe(555,WALL_TOP-40);defendWall(s);
   ok(protecting()&&puppetTempo(a)===1.4,'emergency');const splashHP=intruder.hp;
   guardSplash(game.enemies[3],40,1);near(splashHP-intruder.hp,10,'guard splash');
   const cards=Array.from({length:5},(_,i)=>({element:0,rank:3+i}));
   reserveCast({elementMask:1,spell:spells.royal,damageRate:1,rankFactor:1,point:primary,weights:[1,0,0,0]},'royal',cards,true);
   near(puppetTempo(a),1.9,'overclock and alert additive');near(puppetReach(a),550,'range boost');
   near(puppetReach(c),450,'unmatched puppet');advance(3.1);near(puppetReach(a),450,'overclock expired');
   advance(2);ok(!protecting(),'guard expired');advance(10);ok(protecting(),'guard rearmed');
   s=fresh(1);s.tier=2;s.summonFactor=2;musterPuppets();duoRewards[0].apply();
   ok(!duoRewards[0].available(),'unique symphony');
   s.units.forEach((u,i)=>Object.assign(u,{x:530+42*(i%4),y:550}));
   const chief=foe(640,310);tryPuppetFusion(s.units[0],chief,100);
   ok(s.duetWaves.length===2&&s.duetWaves[1].encore&&s.spellShows.at(-1).contributors.length===4,'four ordinary');
   advance(.2);advance(.4);near(10000-chief.hp,100*.88*3.5,'symphony extra');
   game.enemies=[];
   const pack=foe(506,340);foe(519,336);foe(512,318);const sprinter=foe(650,295,{speed:150});
   const tank=foe(713,415,{hp:20000});const ranged=foe(830,261,{shooter:true});
   for(const e of game.enemies)if(e!==tank)e.hp=10;
   const aim=i=>puppetTarget(s.units[i],450,new Set());
   ok(aim(0).x<=520&&aim(1)===sprinter&&aim(2)===tank&&aim(3)===ranged,'element priorities');
   ranged.breachStart=1;ok(aim(0)===ranged,'save gate first');

   s=fresh(2);
   ok(!duoRewards[0].available()&&duoRewards[1].available(),'rival only');
   const bombs=[0,1,2,3,4].map(i=>mine(300+110*i,350));
   const enemies=bombs.map(q=>foe(q.x,q.y));
   // First four links only. Advance reserved links manually to isolate their damage.
   triggerTrap(bombs[0]);
   ok(!bombs[4].link&&bombs[3].link.index===3,'four links');
   triggerTrap(bombs[1]);near(enemies[1].hp,10000,'no premature link');
   for(let i=0;i<4;i++){
     if(i){advance(.141);triggerTrap(bombs[i]);}
     near(10000-enemies[i].hp,26*1.5*(1.5-i*.15),'chain '+i);
     near(bombs[i].blastsUsed,1,'blast count');
     near(s.shield,[4,8,12,14][i],'actual gain from link '+i);
   }
   triggerTrap(bombs[0]);near(s.shield,14,'no reuse');
   useFeedback(5);feedback();near(s.shield,9,'spending shield does not reset the budget');
   advance(.577);feedback();feedback();near(s.shield,13,'only first grant expired at 1s');
   advance(.14);feedback();near(s.shield,13,'second grant still inside window');
   advance(.001);feedback();near(s.shield,17,'second grant expires independently');
   s=fresh(2);s.tier=2;
   const lone=mine(540,330);
   for(let i=0;i<7;i++)foe(540,330);
   triggerTrap(lone);near(s.shield,4,'one grant per blast');triggerTrap(lone);near(s.shield,4,'rearm');
   for(let i=0;i<9;i++)feedback();
   near(s.shield,14,'1s cap');advance(.99);feedback();near(s.shield,14,'sliding window');
   advance(.011);for(let j=0;j<8;j++)feedback();near(s.shield,28,'next second');
   advance(1.1);feedback();feedback();near(s.shield,35,'max HP cap');
   advance(13.9);near(s.shield,35,'hold');feedback();advance(14);near(s.shield,35,'reset delay');
   advance(.5);near(s.shield,33,'4 per second');
   hurtActor(game.player,10);near(s.shield,23,'block');near(game.player.hp,100,'no loss');
   hurtActor(game.player,27);near(game.player.hp,96,'overflow');near(performanceLog().wounds,4,'actual wounds');
   s=fresh(2);game.player.maxHp=110;s.shield=37;feedback();
   near(s.shield,38.5,'fractional HP cap');useFeedback(20);
   for(let i=0;i<5;i++)feedback();
   near(s.shield,31,'partial gains count at their true value');
   game.player.maxHp=80;advance(.1);near(s.shield,28,'smaller max HP clamps shield');
   // 0.6c stored pulse times without amounts and a five-second end time.
   s=fresh(2);
   Object.assign(s,{shield:44,feedbackPulses:[18,19.75],lastFeedback:19.75,
     phaseReady:64,phaseEnd:24,deployCharges:4});
   restoreRivalGuard(game);near(s.shield,35,'old save cap');
   near(s.phaseEnd,22,'old save keeps elapsed phase time');
   near(s.deployCharges,4,'migration never refunds spent charges');
   useFeedback(20);for(let i=0;i<4;i++)feedback();
   near(s.shield,25,'old pulse uses four points of the current budget');
   restoreRivalGuard(game);feedback();near(s.shield,25,'loading twice preserves amounts');
   advance(.75);feedback();near(s.shield,29,'old pulse rolls off');
   s.phaseReady=61;s.phaseEnd=21;restoreRivalGuard(game);
   ok(!phaseActive()&&s.phaseReady===61,'expired legacy phase stays on cooldown');
   s=fresh(2);s.deployCharges=1;game.player.hp=26;hurtActor(game.player,2);
   ok(phaseActive()&&s.deployCharges===6&&s.cloneReady===0,'phase refill');
   near(s.phaseReady,65,'phase cd');refreshHud();
   near(s.phaseEnd,23,'three-second phase');
   ok(byId('kit-state').textContent==='虛化 3s','HUD phase duration');
   const tip=guideDetails(fixedSkillButton)[2];
   ok(tip.includes('35%')&&tip.includes('14 點盾')&&tip.includes('虛化 3 秒'),'skill guide');
   ok(byId('clone').querySelectorAll('.skill-pips i.filled').length===6,'six pips');
   const priorX=game.player.x;keys.add('KeyD');movePlayer(.1);keys.clear();
   near(game.player.x-priorX,game.player.speed*.15,'phase speed');
   game.player.invulnerable=0;
   advance(2.99);hurtActor(game.player,20);near(game.player.hp,24,'phase immune');
   advance(.01);hurtActor(game.player,2);near(game.player.hp,22,'phase ends');
   refreshHud();ok(byId('kit-state').hidden,'phase HUD ends');
   for(let j=0;j<4;j++){
     game.castReadyMs=0;beginClone();releaseMine();
     near(s.deployCharges,5-j,'spend extra '+j);
   }
   advance(4);refillDeployCharges(s);near(s.deployCharges,3,'normal capacity');
   s.summonFactor=2;s.deployCharges=2;advance(37);near(s.deployCharges,2,'not ready at 44s');
   advance(1);near(s.deployCharges,6,'doubled cap after 45s');
   s=fresh(2);s.tier=1;
   const t=mine(480,310,{spellMask:1});
   const shots=[bullet(480,100),bullet(480,100),bullet(480,100),bullet(480,100,true)];
   for(const b of shots)moveHostileShot(b,.8);
   ok(shots[0].spent&&shots[1].spent&&!shots[2].spent&&!shots[3].spent&&t.blastsUsed===0,'two intercepts');
   const another=mine(720,310,{spellMask:2});const bossShot=bullet(720,100,true);moveHostileShot(bossShot,.8);
   ok(!bossShot.spent&&mineBlocks(another),'boss bypass');
   s=fresh(2);duoRewards[1].apply();runRandom=()=>.349;
   const spent=mine(640,320);triggerTrap(spent);const reborn=s.units[0];
   ok(reborn.rebuilt&&!mineCharged(reborn)&&!reborn.spellMask,'fresh mine');
   advance(2);triggerTrap(reborn);ok(!s.units.length,'no second rebirth');
   runRandom=()=>.35;triggerTrap(mine(640,320));ok(!s.units.length,'35% threshold');
   runRandom=raw;
   fresh(0);ok(!duoRewards.some(item=>item.available()),'hero exclusion');
   fresh(3);ok(!duoRewards.some(item=>item.available()),'engineer exclusion');
   // Exercise the real reward selection, including availability by role,
   // non-gold exclusions and icon CSS in the active choice panel.
   const rarity=rollRarity;
   let seed=1206;
   for(const role of [1,2]){
     s=fresh(role);
     const item=duoRewards[role-1];
     runRandom=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296);
     const roll=rank=>{
       rollRarity=()=>rank;
       game.rewards=['level'];displayReward();
       return [...byId('actions').children].find(b=>b.querySelector('strong')?.textContent===item.name);
     };
     let card=null;
     for(let rank=0;rank<4;rank++)ok(!roll(rank),'only gold '+rank);
     for(let n=0;n<200&&!card;n++)card=roll(4);
     ok(card&&getComputedStyle(card.querySelector('.duo-sigil')).backgroundImage.includes('siege-legends.webp'),'gold art and offer '+role);
     card.click();
     ok(!item.available()&&game.augments.at(-1).name===item.name&&(role===1?s.symphony:s.rebirth),'purchase '+role);
   }
   rollRarity=rarity;runRandom=raw;
   showChapter('roles');
   ok(bookContents.innerText.includes('250%')||bookContents.textContent.includes('250%'),'duet in codex');
   ok(bookContents.textContent.includes('35%')&&bookContents.textContent.includes('回復 14 點')&&
     bookContents.textContent.includes('虛化 3 秒')&&bookContents.textContent.includes('連續 14 秒'),'shield in codex');

   s=fresh(1);
   const dying=foe(580,320,{hp:1}),other=foe(310,320);
   startDuet(s.units,{x:600,y:500},dying,100,3);
   dying.x=1210;
   advance(.2);ok(other.hp<10000,'saved impact after death');
   s=fresh(2);
   const first=mine(310,315),adjacent=mine(490,315),far=mine(671,315);
   triggerTrap(first);
   ok(adjacent.link&&!far.link&&!s.shield,'180 boundary and no shield for an empty blast');
   advance(.14);tickReserve(.14);
   ok(!s.units.includes(adjacent)&&s.units.includes(far),'scheduled detonation');
   const freshTrap=mine(780,340,{placed:game.time,spellMask:1});
   ok(!mineBlocks(freshTrap),'unprimed mine');
   advance(1.5);ok(mineBlocks(freshTrap),'armed after charge');
   window.duoScene=role=>{
     s=fresh(role);s.tier=2;s.summonFactor=role===1?2:1;game.wave=9;game.nextSpawn=999;
     game.siege.nextAuto=999;
     if(role===1){
       musterPuppets();
       s.units.forEach((u,i)=>{u.x=310+92*i;u.y=540+(i%2)*47;u.next=999;u.overdriveUntil=23;u.facing=i;u.patrol={next:999,dx:u.x-640,dy:u.y-game.player.y}});
       for(let i=0;i<8;i++)foe(312+82*i,WALL_TOP-80-(i%3)*18);
       defendWall(s);
       startDuet(s.units.slice(0,4),{x:470,y:525},foe(610,270),90,15);
     }else{
       s.deployCharges=2;game.player.hp=21;checkPhase();
       for(let i=0;i<8;i++){feedback();mine(288+i*100,405,{spellMask:1<<(i%4),element:i%4})}
       moveHostileShot(bullet(388,220),.4);
     }
     refreshHud();
   };
   duoScene(1);
   return {checks};
 });
 console.log(report);
 await p.evaluate(async()=>{
   const art=new Image();art.src='assets/siege-legends.webp';await art.decode();
   if(art.width!==art.height*2)throw Error('wrong reward atlas dimensions');
 });
 await p.waitForFunction(()=>game.siege.duoFx?.some(f=>f.kind==="chorus"));
 await p.waitForTimeout(160);
 if(process.env.STILL_QA)await p.screenshot({path:'/tmp/duo1.jpg'});
 await p.evaluate(()=>duoScene(2));
 await p.waitForTimeout(275);
 if(process.env.STILL_QA)await p.screenshot({path:'/tmp/duo2.jpg'});
 await p.evaluate(()=>{pause()});
 const t=await p.evaluate(()=>game.time);
 await p.waitForTimeout(100);assert.equal(await p.evaluate(()=>game.time),t);
 await p.tap('#save-exit');await p.tap('#resume-run');
 assert.equal(await p.evaluate(()=>mode==='paused'&&game.siege.deployCharges===6&&phaseActive()&&game.siege.shield===14&&game.siege.units.length===8),true);
 assert.equal(await p.evaluate(()=>game.time),t);
 assert.deepEqual(errors,[]);
 console.log('two HUDs, pause & resume OK');
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
