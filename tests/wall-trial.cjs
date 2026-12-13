// Isolated browser profiles. AUTHOR_TEST_PIN enables the real Test Mode flow.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
  const url=process.env.GAME_URL||'http://127.0.0.1:8160/';
  try{
    for(const mobile of [false,true]){
      const viewport=mobile?{width:844,height:390}:{width:1280,height:720};
      const page=await browser.newPage({viewport,isMobile:mobile,hasTouch:mobile});
      page.setDefaultTimeout(9000);
      const errors=[];
      page.on('pageerror',error=>errors.push(error.message));
      const tap=id=>mobile?page.tap(id):page.click(id);
      const run=fn=>page.evaluate(fn);
      const start=async()=>{
        for(const selector of ['#start','.hero-0','.hero-0','.choices button'])await tap(selector);
        await page.waitForFunction(()=>mode==='playing');
      };
      await page.goto(url);
      await start();
      assert(await page.isHidden('#skip-wave'));
      assert.deepEqual(await run(()=>{
        byId('skip-wave').onclick();
        return [game.wave,byId('wave-number').textContent,byId('wave-clock').textContent.includes(':')];
      }),[0,'第 1 波',true]);
      const old=await run(()=>[walkableWall.left,walkableWall.right,game.runId]);
      await tap('#pause');await tap('#save-exit');
      await page.setViewportSize({width:1680,height:720});
      await page.reload();await tap('#resume-run');
      assert.deepEqual(await run(()=>[walkableWall.left,walkableWall.right,game.runId]),old);
      assert(await run(()=>terrainLayout.offset>terrainLayout.extra && Math.abs(152-terrainLayout.extra-walkableWall.left)<1e-6));
      await tap('#start');
      await run(()=>finish(false));
      assert(!(await page.textContent('#subheading')).includes('／'));
      console.log('Regular run, hidden guard, cross-aspect save and result OK',viewport);
      if(!process.env.AUTHOR_TEST_PIN){await page.close();continue;}
      await page.setViewportSize(viewport);
      await page.reload();
      await tap('#settings-open');await tap('#test-entry');
      await page.fill('#test-pin',process.env.AUTHOR_TEST_PIN);
      await Promise.all([page.waitForEvent('load'),tap('#test-form [type=submit]')]);
      await page.waitForFunction(()=>trialActive);
      await start();
      await page.waitForSelector('#skip-wave:enabled');
      const state=await run(()=>{
        game.nextSpawn=999;
        spawnEnemy();
        game.bullets.push({x:640,y:50,vx:0,vy:1,damage:100,r:3,birth:game.time,element:0});
        game.gold=93;game.gate=84;
        return game.hand.map(c=>c.id);
      });
      await tap('#skip-wave');
      assert.deepEqual(await run(()=>[game.wave,game.gold,game.gate,game.defeated,game.hand.map(c=>c.id),game.bullets.length]),[1,93,84,0,state,0]);
      await page.waitForFunction(()=>game.enemies.length>0);
      await run(()=>{game.nextSpawn=999;pause();byId('skip-wave').onclick()});
      assert.equal(await run(()=>game.wave),1);
      await tap('#save-exit');await page.reload();await tap('#resume-run');
      assert.equal(await run(()=>game.wave),1);await tap('#start');
      await page.waitForSelector('#skip-wave:enabled');
      const chapters=await run(()=>{
        const count=campaignLimit(),list=[];
        for(let i=2;i<count;i++){
          if(byId('skip-wave').disabled)throw Error('disabled '+i);
          byId('skip-wave').click();
          if(game.wave!==i||game.spawned!==0||game.enemies.length||game.intermission!==null)throw Error('step '+i);
          if(i%10===0){
            if(!game.transition||!byId('skip-wave').disabled)throw Error('transition');
            byId('skip-chapter').click();advanceChapter(.02);refreshHud();
            if(scenery!==chapterScenes[i/10])throw Error('wrong scene');
            list.push(i+1);
          }
        }
        byId('skip-wave').onclick();
        if(game.wave!==count-1||mode!=='playing'||!byId('skip-wave').disabled)throw Error('final');
        return list;
      });
      assert.deepEqual(chapters,[11,21,31,41,51]);
      console.log('Trial, tap, persistence, transitions, last wave OK',viewport);
      await run(()=>{game.nextSpawn=999;game.wave=10;refreshHud();});
      for(const [width,height] of (mobile?[[568,320],[667,320],[844,390]]:[[1280,720],[1680,720],[2560,1080],[2560,720]])){
        await page.setViewportSize({width,height});
        const limits=await run(async()=>{
          await Promise.all(chapterScenes.map(s=>s.decode()));
          resizeBattlefield(true);refreshHud();
          const box=id=>byId(id).getBoundingClientRect(),b=box('skip-wave');
          if(Math.abs((b.left+b.right)-innerWidth)>2)throw Error('button off centre '+b.left);
          if(b.left<box('wave-number').right||b.right>box('wave-clock').left||b.bottom>box('battle-messages').top+1)throw Error('overlap');
          const {extra,offset}=terrainLayout;
          if(Math.abs(152-extra-walkableWall.left)>.001||Math.abs(1128+extra-walkableWall.right)>.001)throw Error('wall');
          for(let n=0;n<6;n++){
            swapScene(n);
            const c=terrain.getContext('2d');
            for(const x of [0,terrain.width-1]){
              const rgba=c.getImageData(x,0,1,terrain.height).data;
              for(let j=3;j<rgba.length;j+=4)if(!rgba[j])throw Error('blank edge');
            }
          }
          return [extra,offset-extra].map(v=>+v.toFixed(1));
        });
        console.log(width,height,'wall / scenery',limits);
      }
      assert.deepEqual(await run(()=>{
        const checks=[];
        for(let role=0;role<4;role++){
          checkpoint.close();startGame(role);delete game.offer;setMode('playing');
          for(const side of [-1,1]){
            const x=side<0?walkableWall.left:walkableWall.right;
            keys.add(side<0?'KeyA':'KeyD');movePlayer(12);keys.clear();
            if(game.player.x!==x||towerEdgePoint(x).x!==x)throw Error('feet');
            if(role===0)addClones(1);
            if(role===1)settlePuppets();
            if(role===3)deployReserve(towerEdgePoint(x));
            if([...game.siege.clones,...game.siege.units].some(u=>u.x<walkableWall.left||u.x>walkableWall.right))throw Error('outside');
          }
          checks.push(game.siege.clones.length+game.siege.units.length);
        }
        return checks;
      }),[2,2,0,2]);
      assert.deepEqual(errors,[]);await page.close();
    }
  }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
