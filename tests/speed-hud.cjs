// Isolated input and timing checks. No capture of play sessions.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try{
  for(const [width,height,mobile] of [[844,390,true],[1280,720,false]]){
   const p=await browser.newPage({viewport:{width,height},hasTouch:mobile,isMobile:mobile});
   p.setDefaultTimeout(7000);
   const errors=[];p.on('pageerror',e=>errors.push(e.message));
   const tap=sel=>mobile?p.tap(sel):p.click(sel);
   await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
   await tap('#settings-open');
   assert(await p.isVisible('#assist-mode'));assert(!await p.isVisible('#assist-description'));
   await tap('#assist-mode');assert(await p.isVisible('#assist-description'));
   await p.reload();
   assert(await p.isChecked('#assist-mode'));
   await tap('#start');await tap('.hero-0');await tap('.hero-0');await tap('.choices button');
   const badge=await p.evaluate(()=>{
     game.nextSpawn=999;game.spawned=1;game.time=12;game.firstCast=true;game.messageUntil=0;
     refreshHud();
     const check=(ok,msg)=>{if(!ok)throw Error(msg)};
     const box=id=>byId(id).getBoundingClientRect();
     const w=box('combo').width,old=Math.max(116,Math.min(218,box('hud').width*.145));
     check(Math.abs(w/old-1.1)<.001,'HIT size');
     check(box('battle-speed').left>box('sound').right && box('battle-speed').bottom<=box('combo').top,'top controls');
     check(box('combo').right<box('training').left,'lesson');
     check(box('assist-cast').width && byId('training').dataset.lesson==='0','enabled');
     openGuide(assistButton,'keyboard');
     assistSetting.click();
     check(!guideOwner && !box('assist-cast').width && !assistButton.parentElement.offsetWidth,'disabled');
     check(box('find-hand').width>0 && box('cancel-hand').width>0,'manual controls');
     for(let wave=0;wave<3;wave++){
       game.wave=wave;game.time+=6;refreshHud();
       check(!byId('training').textContent,'off wave '+wave);
     }
     game.wave=0;game.firstCast=false;game.time=7;refreshHud();
     check(byId('training').textContent && !byId('training').dataset.lesson,'keep basic controls');
     const now=game.time;
     advanceBattleFrame(.025,false);check(Math.abs(game.time-now-.025)<1e-6,'1x');
     toggleBattleSpeed();
     advanceBattleFrame(.025,false);check(Math.abs(game.time-now-.075)<1e-6,'2x');
     advanceBattleFrame(.025,true);check(Math.abs(game.time-now-.1)<1e-6,'2x + focus');
     const oldNow=performance.now.bind(performance);
     let ms=performance.now();
     performance.now=()=>ms;
     startCastRecovery();
     ms+=200;check(Math.abs(castWait()-.3)<1e-6,'2x cooldown');
     toggleBattleSpeed();ms+=100;check(Math.abs(castWait()-.2)<1e-6,'switch during cooldown');
     toggleBattleSpeed();ms+=100;check(castWait()===0,'cooldown');
     performance.now=oldNow;
     return [old,w];
   });
   await p.keyboard.press('f');assert.equal(await p.evaluate(()=>game.handsPlayed),0);
   await tap('#battle-speed');assert.equal(await p.evaluate(()=>battleSpeed()),1);
   await p.keyboard.press('t');assert.equal(await p.evaluate(()=>battleSpeed()),2);
   await tap('#pause');
   const t=await p.evaluate(()=>game.time);
   await p.waitForTimeout(120);assert.equal(t,await p.evaluate(()=>game.time));
   await tap('#save-exit');await p.reload();await tap('#resume-run');
   assert.deepEqual(await p.evaluate(()=>[mode,battleSpeed(),byId('battle-speed').getAttribute('aria-pressed'),assistButton.hidden]),['paused',2,'true',true]);
   await p.evaluate(()=>{
     pause();
     const pad={index:0,connected:true,mapping:'standard',axes:[0,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))};
     Object.defineProperty(navigator,'getGamepads',{configurable:true,value:()=>[pad]});
     pollGamepad(.01);pad.buttons[4].pressed=pad.buttons[12].pressed=true;pollGamepad(.01);pollGamepad(.01);
     if(battleSpeed()!==1)throw Error('pad speed');
     pad.buttons[4].pressed=pad.buttons[12].pressed=false;pollGamepad(.01);
     pad.buttons[6].pressed=true;pollGamepad(.01);if(mode!=='paused')throw Error('L2 off');
   });
   assert.deepEqual(errors,[]);
   console.log(width,height,'HIT',badge,'assist toggle, persistence, 1x, 2x, focus, clock, pad, save OK');
   await p.close();
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
