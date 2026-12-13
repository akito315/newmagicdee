// Disposable Playwright profile. No video, no live account.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
  try{
    const page=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
    const errors=[];
    page.on('pageerror',e=>errors.push(e.stack));
    page.setDefaultTimeout(7000);
    await page.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
    await page.tap('#start');await page.tap('.hero-0');await page.tap('.hero-0');await page.tap('.choices button');
    console.log(await page.evaluate(()=>{
      const check=(ok,msg)=>{if(!ok)throw Error(msg);};
      trialActive=true;assistSetting.checked=true;syncAssistMode();
      window.resetTrial=(role=3,n=9)=>{
        checkpoint.close();startGame(role);delete game.offer;game.rewards=[];setMode('playing');
        game.nextSpawn=999;game.handLimit=n;drawHand();refreshHud();
      };
      function enemy(x,y){
        spawnEnemy();const e=game.enemies.at(-1);
        return Object.assign(e,{x,y,element:0,hp:10000,maxHp:10000,radius:12,speed:0,skin:0,shooter:false});
      }
      for(let n of [9,13])for(let role=0;role<4;role++){
        resetTrial(role,n);game.firstCast=true;game.siege.unitsPlaced=1;game.spawned=1;game.messageUntil=0;
        for(let w=0;w<4;w++){
          game.wave=w;game.time=25+10*w;refreshHud();
          const el=byId('training');
          if(w<3){
            check(el.textContent===openingLessons[w].join(''),'lesson '+w+' role '+role+' '+el.textContent);
            check(el.getBoundingClientRect().right<byId('skills').getBoundingClientRect().left,'skill overlap');
            check(getComputedStyle(el).pointerEvents==='none','touch');
          }else check(!el.textContent,'late lesson');
          game.time+=6;refreshHud();check(!el.textContent,'fade');
        }
      }
      resetTrial(0);scoreTier('royal');for(let j=0;j<7;j++)scoreTier('single');
      game.bias=1;refreshHud();
      check(game.tier.penalty && Math.abs(multiplier()-.77)<1e-5,'penalty');
      check(!/Tier|低牌|解除|0.70/.test(byId('combo').innerText) && byId('conduit-odds').textContent.includes('導流'),'combo UI');
      resetTrial(0);
      game.hand=[0,1,8,16,24,32,5,29,37].map(id=>freshDeck().find(c=>c.id===id));
      renderHand();game.player.mana=6;
      for(let j=0;j<24;j++)enemy(600+j*3,345);
      findHand();check(fieldType(handType(chosenCards()),chosenCards())==='fire','weather recommendation');
      clearSelection();selected.add(0);selected.add(1);refreshSelection();castAssistedHand();
      check(game.player.mana===4 && game.siege.fields.length===0,'selected pair');
      resetTrial(0);
      game.hand=[3,0,11,19,27,35,5,29,37].map(id=>freshDeck().find(c=>c.id===id));
      renderHand();game.player.mana=6;
      for(let j=0;j<32;j++)enemy(600+2*j,340);
      game.bullets=[{x:650,y:350}];castAssistedHand();
      const gale=game.siege.fields[0];
      check(gale?.kind==='gale' && !game.bullets.length && game.hit===32,'crowd priority');
      game.siege.nextAuto=99;
      for(let k=1;k<=4;k++){
        game.time=k;game.bullets=[{x:640,y:250}];tickSiege(.01);
        check(game.bullets.length===(k===4?1:0),'wind dispel '+k);
        check(game.hit===32*Math.min(k+1,4),'wind hit '+k);
      }
      check(!game.siege.fields.length,'wind expired');
      resetTrial(0);game.wave=39;game.spawned=waves[39].count-1;spawnEnemy();
      const boss=game.enemies.at(-1);update(.02);
      check(boss.boss && boss.aimAngle!=null && boss.lockedFan.length===7,'boss entry');
      const start=boss.lockedFan;boss.hp=boss.maxHp*.49;
      check(planVolley(boss,0)===start,'phase during windup');
      boss.lockedFan=null;check(planVolley(boss,0)===splitFan,'split phase');
      resetTrial(3);beginClone();const u=game.siege.units[0];
      check(u.maxHp===16 && u.shieldPct==null && towerRange()===442,'level 1');
      damageFort(u,4);
      game.level=5;collect({xp:game.xpNeeded,gold:0});
      const ward=u.shieldPct;
      check(ward>=60 && ward<=80 && u.hp===13 && towerRange()===458,'existing tower');
      const old=u.hp;damageFort(u,10);
      check(Math.abs((old-u.hp)-9.9*(1-ward/100))<1e-5,'damage reduction');
      game.level=11;collect({xp:game.xpNeeded,gold:0});
      game.level=17;collect({xp:game.xpNeeded,gold:0});
      check(ward===u.shieldPct && towerRange()===490 && u.maxHp===19,'level 4');
      const first=enemy(u.x,u.y-470),near=enemy(u.x+30,u.y-470),far=enemy(u.x+100,u.y-470);
      u.next=0;tickReserve(.01);
      check(first.hp===9975 && near.hp===9993.75 && far.hp===10000 && game.hit===.35,'primary scatter');
      game.time+=.11;tickReserve(.01);
      check(near.hp===9956.25 && far.hp===10000,'no scatter on refraction');
      game.signature.add('bridge');game.talents.push('far-sight');
      check(Math.abs(towerRange()-548.8)<1e-6 && refractionRange()===176,'talent reach');
      const hp=u.hp;pause();byId('save-exit').click();byId('resume-run').click();
      const restored=game.siege.units[0];
      check(restored.shieldPct===ward && hp===restored.hp && mode==='paused','suspend restore');
      pause();resetTrial(3);
      game.siege.tier=1;const rng=runRandom;
      for(const [i,roll] of [0,.5,.999999].entries()){
        runRandom=()=>roll;deployReserve(towerEdgePoint(410+i*140));
      }
      runRandom=rng;
      check(game.siege.units.map(t=>t.shieldPct).join()==='60,70,80','roll range');
      addTower('cannon');const other=game.siege.towers[0];damageFort(other,10);
      check(other.hp===other.maxHp-10,'tower-only');
      const state=game.randomState;
      for(let i=0;i<128;i++){
        const cast={turn:i/128},track=magicVolume.galeTracks(cast);
        const sectors=new Set();
        for(let j=0;j<114;j++)for(const [k,b] of track[j].entries()){
          for(const x of [b.x-.025,b.x+.025])for(const y of [b.y-.06,b.y+.06])
            sectors.add(Math.floor(x*8)+8*Math.floor(y*5));
          const next=track[j+1][k];
          check(Math.hypot(2*(b.x-next.x),b.y-next.y)<.05,'gale discontinuity');
        }
        check(track.length===121 && sectors.size===40 && track===magicVolume.galeTracks(cast),'coverage '+i);
      }
      check(state===game.randomState,'cosmetic RNG');
      return '3 waves × 4 roles × 2 hands, tier, finder, boss, tower damage & reload, 128 gale tracks OK';
    }));
    const cdp=await page.context().newCDPSession(page);
    const touch=(type,points)=>cdp.send('Input.dispatchTouchEvent',{type:'touch'+type,touchPoints:points});
    const count=()=>page.evaluate(()=>[game.siege.units.length,game.siege.deployCharges,guideOwner?.id||'']);
    for(const n of [9,13]){
      await page.evaluate(n=>resetTrial(3,n),n);
      const box=await page.locator('#clone').boundingBox(),skill={id:2,x:box.x+box.width/2,y:box.y+box.height/2};
      const left={id:1,x:132,y:215};
      await touch('Start',[{...left,x:75}]);await touch('Move',[left]);
      await touch('Start',[left,skill]);await page.waitForSelector('#hud-guide:not([hidden])');
      assert.match(await page.innerText('#guide-effect'),/442.*156/);
      assert.deepEqual(await count(),[0,3,'clone']);
      await touch('End',[left]);await touch('End',[]);
      assert.deepEqual(await count(),[0,3,'']);
      await page.tap('#clone');assert.deepEqual(await count(),[1,2,'']);
      await touch('Start',[skill]);await page.waitForSelector('#hud-guide:not([hidden])');
      await touch('Move',[{...skill,x:skill.x-100}]);await touch('End',[]);
      assert.deepEqual(await count(),[1,2,'']);
    }
    await page.evaluate(()=>resetTrial());
    await page.keyboard.down('q');await page.waitForSelector('#hud-guide:not([hidden])');
    await page.keyboard.up('q');assert.deepEqual(await count(),[0,3,'']);
    await page.keyboard.press('q');assert.deepEqual(await count(),[1,2,'']);
    await page.evaluate(()=>resetTrial());
    await page.locator('#clone').hover();await page.mouse.down();await page.waitForSelector('#hud-guide:not([hidden])');
    await page.mouse.up();assert.deepEqual(await count(),[0,3,'']);
    await page.evaluate(()=>{
      resetTrial();
      window.testPad={index:0,connected:true,mapping:'standard',axes:[.75,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))};
      Object.defineProperty(navigator,'getGamepads',{value:()=>[testPad]});
      pollGamepad(.02);testPad.buttons[2].pressed=true;pollGamepad(.02);
    });
    await page.waitForSelector('#hud-guide:not([hidden])');
    await page.evaluate(()=>{testPad.buttons[2].pressed=false;pollGamepad(.02);});
    assert.deepEqual(await count(),[0,3,'']);
    await page.evaluate(()=>{
      testPad.buttons[2].pressed=true;pollGamepad(.02);testPad.buttons[2].pressed=false;pollGamepad(.02);
    });
    assert.deepEqual(await count(),[1,2,'']);
    assert.deepEqual(errors,[]);
    console.log('Q, mouse, simulated gamepad, moving + touch, release and slide-away OK');
  }finally{await browser.close();}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
