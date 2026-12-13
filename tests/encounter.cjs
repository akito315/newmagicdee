// Standalone regression tests, run with GAME_URL and CHROMIUM_PATH.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try{
  for(const [width,height,left,right] of [[1280,720,0,0],[1280,589,84,84],[844,390,47,0],[844,390,0,47],[667,320,48,48]]){
   const phone=height<700;
   const p=await browser.newPage({viewport:{width,height},hasTouch:phone,isMobile:phone});
   const errors=[];p.on('pageerror',e=>errors.push(e.message));
   await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
   if(left||right)await p.evaluate(async({left,right})=>{
     for(const el of document.querySelectorAll('link[rel=stylesheet]')){
       const css=await (await fetch(el.href)).text();
       const style=document.createElement('style');
       style.textContent=css.replace(/env\(safe-area-inset-(left|right)[^)]*\)/g,(_,side)=>(side==='left'?left:right)+'px');
       el.replaceWith(style);
     }
   },{left,right});
   const tap=selector=>phone?p.tap(selector):p.click(selector);
   await tap('#start');await tap('.hero-0');await tap('.hero-0');await tap('.choices button');
   const edges=await p.evaluate(()=>{
     const check=(ok,msg)=>{if(!ok)throw Error(msg)};
     game.nextSpawn=9999;game.siege.nextAuto=9999;
     let count=0;
     const rect=id=>byId(id).getBoundingClientRect();
     for(const enabled of [false,true])for(const n of [13,9]){
       assistSetting.checked=enabled;game.handLimit=n;game.hand=[];game.deck=freshDeck();drawHand();
       refreshHud();measureIngress();
       check(rect('pause').left>=0&&rect('pause').left<=8&&rect('loot').left<=8,'left edge');
       check(rect('combo').top>=rect('pause').bottom,'combo overlaps controls');
       check(rect('combo').left<=(innerHeight<=350?rect('hud').left:0)+8,'combo inset');
       check(mode==="playing"&&game.hand.length===n,'hand');
       for(const wave of [2,9,10,20,40,59]){
         game.wave=wave;
         for(const k of [0,1,waves[wave].count-1]){
           game.spawned=k;game.enemies=[];
           for(const lane of [LEFT+1,RIGHT-1]){game.spawned=k;spawnEnemy(lane);}
           for(const e of game.enemies){
             const r=e.radius*modelScale*enemyZoom(e);
             for(let y=e.y;y<WALL_TOP;y+=7){
               e.y=y;constrainEntry(e);
               if(y<=ingress.bottom+3.4*r)check(e.x-2*r>=ingress.left-1e-5,'HIT overlap '+wave);
               check(e.x+2*r<=ingress.right+1e-5,'rail overlap '+wave);
             }
             count++;
           }
         }
       }
     }
     game.wave=2;game.frontier=null;game.enemies=[];game.spawned=1;
     for(const x of [LEFT,RIGHT]){game.spawned=1;spawnEnemy(x);game.enemies.at(-1).y=124;}
     game.spawned=3;game.firstCast=true;game.messageUntil=0;game.time=20;
     game.siege.weapon=treasuryGear[0];game.siege.armor=treasuryGear[6];game.siege.charm=treasuryGear[9];refreshHud();
     return [count,...['pause','combo','loot'].map(id=>Math.round(rect(id).left))];
   });
   console.log('HUD',width,height,left,right,edges);
   if(process.env.HUD_CHECK){
     await p.waitForTimeout(420);
     await p.screenshot({path:'/tmp/hud-'+width+'-'+height+'-'+left+'.jpg'});
   }
   if(!phone)await p.evaluate(async()=>{
     const start=academyProfile.gold;
     const run={gold:647,runId:'06b-check',siege:{role:0}};
     await bankResult(run,7);await bankResult(run,7);
     if(academyProfile.gold!==start+161)throw Error('25% single credit');
   });
   if(process.env.HUD_CHECK&&width===1280&&phone){
     await p.evaluate(()=>{
       game.handLimit=13;game.hand=[];game.deck=freshDeck();drawHand();
       game.siege.nextWeapon=game.time+60;refreshHud();
     });
     await p.waitForTimeout(970);
     await p.screenshot({path:'/tmp/06b-wide13.jpg'});
     await p.evaluate(()=>displayReward({source:'opening',picks:[0,1,2].map(i=>({id:rewards.indexOf(treasuryRewards[i]),rarity:i+1}))}));
     await p.waitForTimeout(450);
     await p.screenshot({path:'/tmp/06b-reward.jpg'});
   }
   if(!phone)console.log(await p.evaluate(()=>{
     function check(ok,msg){if(!ok)throw Error(msg)}
     checkpoint.close();trialActive=true;
     function fresh(){
       checkpoint.close();startGame(0);delete game.offer;setMode('playing');
       game.rewards=[];game.nextSpawn=999;game.randomState=197604;
     }
     fresh();
     for(const w of [0,8,9,10,40,59]){
       game.wave=w;game.pressure=null;
       const log=performanceLog();log.lastArrival=20;log.cleared=21;
       check(nextPressure()===(w<9?0:4),'easy '+w);
       log.wounds=game.player.maxHp*.4;
       check(nextPressure()===(w<9?0:-6),'injury '+w);
       log.wounds=0;log.gate=9;check(nextPressure()===(w<9?0:-6),'gate '+w);
       if(w>=10){
         log.delta=-18;check(nextPressure()===-18,'floor');log.gate=0;
         log.delta=23;check(nextPressure()===24,'ceiling');
         log.gate=1;check(nextPressure()===21,'recovery');
       }
     }
     game.wave=10;game.spawned=0;game.pressure=null;
     const hp=delta=>{performanceLog().delta=delta;game.enemies=[];game.spawned=0;spawnEnemy(640);return game.enemies[0].hp};
     const base=hp(0);check(hp(24)===Math.round(1.24*base)&&hp(-18)===Math.round(.82*base),'spawn health');
     fresh();
     const s=game.siege,p=game.player;
     const shot=()=>({x:p.x,y:WALL_TOP-150,vx:0,vy:720,damage:10,element:1,r:5});
     for(const dt of [.5/30,1/30,2/30,.5]){
       for(const target of ['fence','clone','tower']){
         const tower={x:p.x,y:p.y-17,hp:100},clone={x:p.x,y:p.y-55,hp:100,invulnerable:0,ward:0};
         s.fence=target==='fence'?1:0;
         s.towers=[tower];s.clones=target==='clone'?[clone]:[];
         const b=shot(),before=game.shotEnds?.length||0;
         for(let i=0;i<100;i++)moveHostileShot(b,dt);
         check(b.spent&&p.hp===p.maxHp&&game.shotEnds.length===before+1,'single contact '+target);
         check(!s.fence&&tower.hp===(target==='tower'?90:100)&&clone.hp===(target==='clone'?89:100),'front wins '+target);
       }
     }
     s.clones=[];s.towers=[];
     const endCount=game.shotEnds.length,miss=shot();miss.x+=140;
     moveHostileShot(miss,1);check(!miss.spent&&endCount===game.shotEnds.length,'miss');
     game.mortars=[{origin:{x:p.x,y:100},x:p.x,y:p.y,delay:0,start:game.time-2,damage:10,element:3,r:48}];
     updateVolleys();updateVolleys();drawShotEnds(game.time+.12);
     check(p.hp===p.maxHp-10&&game.shotEnds.length===endCount+1,'mortar damage and release');
     fresh();
     const original=nextChoice;
     const offers=(modern,seed)=>{
       if(!modern)nextChoice=(options,eligible,partner)=>partner>=0?partner:options.findIndex(eligible);
       else nextChoice=original;
       game.randomState=seed;game.devices.recent=[];
       let repeats=0;const seen=new Set();
       for(let i=0;i<60;i++){
         const prev=game.devices.recent.slice();
         game.rewards=['opening'];displayReward();
         const names=game.offer.picks.map(q=>rewards[q.id].name);
         check(new Set(names).size===3,'duplicate');
         for(const name of names){seen.add(name);if(prev.includes(name))repeats++;}
       }
       return [repeats,seen.size];
     };
     const comparisons=[6543,57123,30377,9121].map(seed=>[offers(false,seed),offers(true,seed)]);
     for(const [before,after] of comparisons)check(after[0]<before[0],'recent device repeats');
     const restore=game.offer,previous=JSON.stringify(game.devices.recent);
     displayReward(restore);
     check(previous===JSON.stringify(game.devices.recent)&&JSON.stringify(restore)===JSON.stringify(game.offer),'pending offer');
     let partners=0;
     game.augments.push({name:'棄火風箱'});
     for(let i=0;i<24;i++){
       game.rewards=['opening'];displayReward();
       if(game.offer.picks.some(p=>rewards[p.id].name==='聚能'))partners++;
     }
     check(partners>3,'evolution assistance');
     const unrolled=new Set(treasuryGear.map(o=>o.name));
     for(const slot of ['weapon','armor','charm']){
       for(const rarity of ['普通','精良','稀有','史詩']){
         const pool=gearCatalog.filter(o=>o.slot===slot&&o.rarity===rarity);
         let prior='';
         for(let i=0;i<45;i++){
           const item=equipmentChoice(pool,slot);
           check(pool.length<2||item.name!==prior,'adjacent gear '+prior);
           prior=item.name;unrolled.delete(prior);
         }
       }
     }
     check(!unrolled.size,'missing gear');
     fresh();
     treasuryRewards.forEach(r=>r.apply(3));
     const d=game.devices,hero=game.player,gear=game.siege;
     const point={x:hero.x,y:hero.y-144};
     game.time=6;game.wave=1;game.spawned=1;spawnEnemy(hero.x);
     const e=game.enemies[0];Object.assign(e,{...point,hp:99999,maxHp:99999,aimAngle:1});
     const cast=(type,element,n,q=point)=>treasureCast({...aiming(spells[type],q),element},type,game.hand.slice(0,n));
     weaponTrick(treasuryGear[0],hero,e,1,'bell');check(e.bellUntil>game.time,'mark');paintRelics(game.time);
     cast('pair',0,2);check(d.portal&&e.aimAngle===null,'relay and disrupt');
     const next=aiming(spells.triple,point);check(next.origin.y===point.y&&next.angle===-Math.PI/2,'relay origin');
     game.bullets=[shot()];cast('flush',1,5,{x:point.x+45,y:point.y});
     check(d.thread&&game.bullets[0].freezeUntil>game.time&&e.hp<99999,'loom glass masks');
     cast('house',2,5);check(d.bridge&&d.types.length===0,'bridge codex');paintRelics(game.time);
     hero.hp=70;hero.mana=2;cast('four',3,5);
     check(hero.mana===3&&hero.hp===79&&d.beacon,'harp pillar');
     e.y=d.beacon.y;tickRelics();check(!d.beacon,'pillar trigger');
     cast('straight',1,5);check(d.ring,'ouro');game.time+=1;tickRelics();check(!d.ring,'ouro pull');
     e.y=WALL_TOP-28;relicMove(230,1);cast('pair',2,2);
     check(!d.miles&&e.y<WALL_TOP-60,'wind trail');
     gear.armor=treasuryGear[7];hero.hp=0;relicHurt(80);
     check(hero.hp===25&&d.thornReady>game.time&&d.crystal,'ash thorn plate');
     hero.hp=0;relicHurt(1);check(!hero.hp,'once per chapter');hero.hp=90;
     for(const item of treasuryGear.slice(1,4))for(let i=0;i<4;i++)weaponTrick(item,hero,e,1,item.name);
     check(hero.mana===4&&e.rootUntil>game.time&&d.forkCount===1,'weapons');
     gear.armor=treasuryGear[4];check(absorbShot({})&&!absorbShot({}),'padded');
     gear.armor=treasuryGear[5];relicMove(1,1);relicMove(1,-1);check(d.iceReady>game.time,'boots');
     gear.armor=treasuryGear[6];hero.moving=true;checkDodge({x:hero.x+30,y:hero.y+1},0,hero.y-1);
     check(d.shade,'cloak');paintRelics(game.time);
     const reach=aiming(spells.pair,point).reach;
     gear.charm=treasuryGear[8];check(aiming(spells.pair,point).reach>reach,'compass');
     gear.charm=treasuryGear[9];game.gate=80;for(let j=0;j<5;j++)cast('pair',0,2);
     check(game.gate===81,'beetle');
     gear.charm=treasuryGear[10];cast('pair',0,2);
     gear.charm=treasuryGear[11];hero.mana=hero.maxMana;overflowMana(3);check(d.guard&&absorbShot({}),'watch');
     fresh();
     return {comparisons:JSON.stringify(comparisons),partners,gear:treasuryGear.length,devices:treasuryRewards.length,totalGear:gearCatalog.length,totalRewards:rewards.length};
   }));
   assert.deepEqual(errors,[]);await p.close();
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
