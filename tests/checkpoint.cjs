const assert=require('node:assert/strict'),{chromium}=require('playwright');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
 try{
 const p=await browser.newPage({viewport:{width:844,height:390},isMobile:true,hasTouch:true});
 const errors=[];p.on('pageerror',e=>{console.log(e.message);errors.push(e.stack)});
 p.setDefaultTimeout(4500);
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 const run=f=>p.evaluate(f);
 const snap=()=>run(()=>({wave:game.wave,coins:game.gold,player:game.player.hp,id:game.runId,hand:game.hand.map(c=>c.id),
   deck:game.deck.map(c=>c.id),xp:game.xp,gate:game.gate,units:game.siege.units.length,selected:[...selected],
   time:game.time,rng:game.randomState,cast:game.casts.length, role:game.siege.role,
   pressure:game.pressure,history:game.devices.gearHistory,recent:game.devices.recent,portal:game.devices.portal,staff:game.siege.weapon?.name}));
 await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');
 await p.waitForSelector('.choices button');
 const offer=await p.locator('.choices button').allTextContents();
 await p.reload();await p.tap('#resume-run');
 await p.waitForSelector('.choices button');
 assert.deepEqual(await p.locator('.choices button').allTextContents(),offer);
 await p.tap('.choices button');
 await run(()=>{
   game.nextSpawn=999;game.wave=13;game.gold=267;game.player.hp=76;game.gate=85;game.time=39;
   game.siege.nextAuto=999;spawnEnemy();
   const e=game.enemies[0];Object.assign(e,{x:game.player.x,y:game.player.y-185,hp:999,maxHp:999});
   castAt(e,[game.hand[0]]);
   registerContact(e,1);game.casts[0].baseTargets.add(e);game.siege.focusEnemy=e;
   performanceLog().delta=8;performanceLog().wounds=7;
   game.siege.weapon=equipmentChoice([treasuryGear[0]],'weapon');
   game.devices.levels.relay=3;game.devices.portal={x:e.x,y:e.y};
   game.damageTotals.set('試',149);game.inscribed.add(2);selected.add(game.hand[0].id);refreshSelection();pause();
 });
 const state=await snap();
 await p.screenshot({path:'/tmp/paused-d.png'});
 await p.tap('#save-exit');await p.waitForSelector('#resume-run');
 await p.screenshot({path:'/tmp/continue-d.png'});
 await p.tap('#start');await p.tap('#actions button:first-child');
 await p.reload();await p.tap('#resume-run');
 assert.equal(await run(()=>mode),'paused');
 assert.deepEqual(await snap(),state);
 assert(await run(()=>game.damageTotals.get('試')===149 && game.inscribed.has(2) && game.siege.focusEnemy===game.enemies[0] &&
   game.siege.contacts[0].target===game.enemies[0] && game.enemies[0].contact===game.siege.contacts[0] &&
   game.casts[0].spell===spells.single && game.casts[0].baseTargets.has(game.enemies[0]) && scenery===chapterScenes[1]));
 await p.tap('#start');await run(()=>{game.gold=700;window.dispatchEvent(new Event('pagehide'))});
 assert.equal(await run(()=>mode),'paused');await p.reload();await p.tap('#resume-run');
 assert.equal(await run(()=>game.gold),700);
 await run(()=>{const save=Storage.prototype.setItem;Storage.prototype.setItem=()=>{throw Error('quota')};byId('save-exit').click();Storage.prototype.setItem=save;});
 assert.equal(await run(()=>mode),'paused');
 await run(()=>{byId('actions').lastChild.click();byId('actions').lastChild.click()});
 assert.equal(await run(()=>checkpoint.hasSave()),false);
 const roles=await run(()=>{
  trialActive=true;const out=[];
  for(let i=0;i<4;i++){
   startGame(i);byId('actions').firstChild.click();game.gold=249;
   if(mode==='reward')byId('actions').firstChild.click();
   if(i!==1)beginClone();
   game.handLimit=13;drawHand();game.wave=[10,20,40,50][i];enterChapter();advanceChapter(2.7);
   if(!i)delete game.campaignLimit; // pre-0.6a suspended battle
   const id=game.runId;pause();byId('save-exit').click();byId('resume-run').click();
   if(game.runId!==id||game.hand.length!==13||game.siege.role!==i||!game.transition.revealed||mode!=='paused')throw Error('bad chapter '+i);
   if(campaignLimit()!==(i?60:40)||scenery!==chapterScenes[game.wave/10])throw Error('wrong campaign '+i);
   pause();game.transition.skip=true;advanceChapter(.01);
   if(game.transition||byId('cards').inert)throw Error('skip');
   out.push(game.siege.role);checkpoint.close();game=null;returnToTitle();
  }
  return out;
 });
 assert.deepEqual(roles,[0,1,2,3]);
 await run(()=>{trialActive=false;startGame();byId('actions').firstChild.click();finish(false)});
 assert.equal(await run(()=>checkpoint.hasSave()),false);
 await run(()=>{
   startGame();byId('actions').firstChild.click();
   const key=vaultName()+'.battle',future=JSON.stringify({schema:777});
   localStorage.setItem(key,future);
   if(checkpoint.write()||localStorage.getItem(key)!==future||mode!=='conflict')throw Error('unknown format overwritten');
 });
 assert.deepEqual(errors,[]);
 console.log('OK offers, deck, shared objects, active spells, suspend, quota, discard, 4 roles, chapters, finish');
 }finally{await browser.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
