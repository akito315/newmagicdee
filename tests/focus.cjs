const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try {
 const p=await b.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
 const errors=[];p.on('pageerror',e=>errors.push(e.message));
 p.setDefaultTimeout(6000);
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 await p.tap('#start');await p.tap('.hero-0');assert.equal(await p.evaluate(()=>mode),'roster');
 await p.tap('.hero-0');await p.tap('.choices button');
 await p.tap('#pause');await p.tap('#restart');assert.equal(await p.evaluate(()=>mode),'leave');
 await p.tap('#actions button:first-child');await p.tap('#actions button:last-child');
 assert.equal(await p.evaluate(()=>mode),'leave');await p.tap('#actions button:first-child');await p.tap('#start');
 console.log('roster & pause confirmations ok');
 await p.evaluate(()=>{window.log=[];for(const t of ['pointerdown','pointermove','pointerup','pointercancel','lostpointercapture'])document.addEventListener(t,e=>log.push([t,e.target.id||e.target.parentElement?.id,e.clientX,e.pointerId,e.button]),true)});
 const cdp=await p.context().newCDPSession(p);
 const touch=(type,points)=>cdp.send('Input.dispatchTouchEvent',{type:'touch'+type,touchPoints:points});
 const point=async id=>{let r=await p.locator(id).boundingBox();return {id:2,x:r.x+r.width/2,y:r.y+r.height/2}};
 const l={id:1,x:132,y:215};
 for(const n of [9,13]){
  await p.evaluate(n=>{checkpoint.close();trialActive=true;startGame(0);delete game.offer;focusSetting.checked=true;game.rewards=[];setMode('playing');game.nextSpawn=999;game.handLimit=n;drawHand();refreshHud()},n);
  await p.waitForTimeout(900);
  const find=await point('#find-hand');
  await touch('Start',[{...l,x:75}]);await touch('Move',[l]);
  await touch('Start',[l,find]);await touch('End',[find]);
  await p.waitForTimeout(115);
  const result=await p.evaluate(()=>[game.hand.length,selected.size,game.player.x,stage.classList.contains('card-focus')]);
  console.log('moving + find',result,await p.evaluate(()=>log));
  assert(result[1]>0 && result[2]>640 && result[3]);
  const card=await point('#hand [data-card]:last-child');
  for(const enabled of [true,false]){
   await p.evaluate(v=>focusSetting.checked=v,enabled);
   await touch('Start',[l,card]);await touch('Move',[l,{...card,y:card.y-32}]);
   await p.waitForTimeout(125);
   assert.equal(await p.evaluate(()=>stage.classList.contains('card-focus')),enabled);
   await touch('Move',[l,card]);await touch('End',[card]);await p.waitForTimeout(115);
   assert(await p.evaluate(()=>!thumbAim && !game.handsPlayed));
   assert.equal(await p.evaluate(()=>selected.size),0);await p.waitForTimeout(95);
   assert(!await p.evaluate(()=>stage.classList.contains('card-focus')));
   if(enabled)await p.evaluate(()=>findHand());
  }
  await touch('End',[]);console.log(n,'focus toggle and cancel ok');
 }
 await p.evaluate(()=>{
  focusSetting.checked=true;game.hand=freshDeck().sort((a,b)=>a.id-b.id).slice(0,13);
  renderHand();changeSelection(0);
 });
 const slow=async()=>{await p.waitForTimeout(110);return p.evaluate(()=>stage.classList.contains('card-focus'))};
 assert(await slow(),'single');
 await p.evaluate(()=>changeSelection(4));assert(await slow(),'assembling a hand');
 await p.evaluate(()=>changeSelection(4));assert(await slow(),'legal again');
 await p.keyboard.press('x');assert(!await slow(),'cancel');
 await p.evaluate(()=>{spawnEnemy();Object.assign(game.enemies[0],{x:game.player.x,y:game.player.y-175,hp:999});game.siege.nextAuto=999});
 await p.keyboard.press('f');assert.equal(await p.evaluate(()=>game.handsPlayed),0,'F is disabled until assist mode is enabled');
 await p.evaluate(()=>assistSetting.click());
 await p.keyboard.press('f');assert(!await slow(),'one-key cast');assert.equal(await p.evaluate(()=>game.handsPlayed),1);
 assert(!await p.evaluate(()=>byId('hold-mode')||byId('reserve-hand')));
 for(const role of [2,3]){
  await p.evaluate(role=>{checkpoint.close();startGame(role);delete game.offer;game.rewards=[];setMode('playing');game.nextSpawn=999;refreshHud()},role);
  const skill=await point('#clone');
  if(role===2){
    await touch('Start',[skill]);await touch('Move',[{...skill,x:skill.x-110}]);await touch('End',[]);
    assert(await p.evaluate(()=>game.siege.deployCharges===3 && !game.siege.placing));
  }
  await touch('Start',[skill]);await touch('End',[]);
  const state=await p.evaluate(()=>[game.siege.units.length,game.siege.deployCharges,game.siege.units[0]?.x,game.siege.units[0]?.y]);
  console.log('skill',role,state);assert(state[0]===1 && state[1]===2);
 }
 assert(!errors.length,errors.join(';'));
 }finally{await b.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1})
