// Standalone smoke and pixel checks. Use an isolated browser on a local server.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
  try{
    const page=await browser.newPage({viewport:{width:1280,height:720}});
    const errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8160/');
    await page.click('#start');await page.click('.hero-0');await page.click('.hero-0');await page.click('.choices button');
    await page.evaluate(()=>{
      trialActive=true;
      window.restart=(role=0)=>{
        checkpoint.close();startGame(role);delete game.offer;setMode('playing');
        game.rewards=[];game.nextSpawn=999;game.siege.nextAuto=999;
      };
      restart();
      changeSelection(game.hand[0].id);
    });
    await page.mouse.move(641,348);
    await page.keyboard.press('Space');
    assert.deepEqual(await page.evaluate(()=>[mouseAim,game.handsPlayed,game.player.mana]),[true,0,6]);
    await page.mouse.click(309,120);
    assert.deepEqual(await page.evaluate(()=>[mouseAim,game.handsPlayed,game.player.mana]),[true,0,6]);
    await page.keyboard.press('Escape');
    assert.deepEqual(await page.evaluate(()=>[mouseAim,selected.size,mode]),[false,1,'playing']);
    await page.keyboard.press('Space');
    await page.click('#sound');
    assert.equal(await page.evaluate(()=>game.handsPlayed),0);
    await page.keyboard.press('Space');
    await page.keyboard.press('x');
    assert.deepEqual(await page.evaluate(()=>[mouseAim,selected.size,game.handsPlayed]),[false,0,0]);
    await page.evaluate(()=>changeSelection(game.hand[0].id));
    await page.keyboard.press('Space');
    await page.mouse.move(650,384);
    await page.keyboard.down('d');
    // Wait for an actual movement tick, even on a cold software renderer.
    await page.waitForFunction(()=>game.player.x>640,undefined,{timeout:2500});
    await page.keyboard.up('d');
    assert(await page.evaluate(()=>game.player.x>640 && Math.abs(liveHandAim().x-650)<2));
    await page.mouse.click(650,384);
    assert.deepEqual(await page.evaluate(()=>[mouseAim,game.handsPlayed,game.player.mana]),[false,1,5]);
    console.log('Space, pointer, walking, invalid point, HUD, X/Esc, LMB OK');
    await page.waitForFunction(()=>magicVolume.images.slice(1).every(i=>i.naturalWidth)&&
      Object.values(magicVolume.tempests).every(i=>i.naturalWidth));
    console.log(await page.evaluate(()=>{
      const check=(v,s)=>{if(!v)throw Error(s)};
      function mob(x,y){
        spawnEnemy();return Object.assign(game.enemies.at(-1),{x,y,skin:1,hp:100000,maxHp:100000,element:1,speed:0,shooter:true,shot:.2,aimAngle:1});
      }
      function hand(type,el){
        const cards=freshDeck().sort((a,b)=>a.id-b.id);
        if(type==='sand')return [2,2,2,3,3].map((v,i)=>cards.find(c=>c.element===v && c.rank===i+3));
        const same=cards.filter(c=>c.element===el);
        return [0,1,2,3,type==='royal'?4:6].map(i=>same[i]);
      }
      function barrage(){
        const e=mob(603,260);
        game.bullets.push({x:640,y:500});game.mortars.push({source:e,origin:e,start:game.time,delay:0,x:game.player.x,y:game.player.y,r:45,damage:17});
        game.volley.push({e,angle:1,due:game.time+.1});
        const boss=mob(536,321);boss.skin=25;boss.boss=true;boss.telegraph={gills:[{charge:0}]};
        const bite=mob(552,320);bite.skin=25;bite.telegraph={bite:true};
        for(const name of ['ball','coal','pod','hive','root'])component(boss,name,650,315,.12,{x:655,y:560},2);
        return {e,boss,bite};
      }
      let cases=0;
      for(let role=0;role<4;role++)for(const type of ['royal','flush','sand']){
        for(let el=0;el<(type==='sand'?1:4);el++){
          restart(role);
          game.siege.sand=type==='sand';
          const {e,boss,bite}=barrage();
          const cards=hand(type,el);
          const actual=handType(cards);
          check(actual===(type==='sand'?'straight':type),'hand '+actual);
          castAt({x:570,y:310},cards);
          check(!game.bullets.length&&!game.mortars.length&&!game.volley.length&&!game.enemies.some(e=>e.part),'uncleared '+type+el);
          check(!boss.telegraph && bite.telegraph?.bite && e.aimAngle===null,'wrong interruption');
          check(game.player.hp===100 && game.gate===100 && game.defeated===0,'clearing paid or hurt');
          if(el===1)check(!game.siege.ice && game.siege.fields[0].kind==='frost' && game.siege.fields[0].end===8,'book gate');
          game.bullets.push({x:611,y:308});
          game.time=1.01;tickSiege(.01);
          check(game.bullets.length===(type==='flush' && el===3?0:1),'cleared new shot '+type+el);
          cases++;
        }
      }
      // An airborne bell computes damage directly, outside the bullet arrays.
      // Prove the unprotected swing connects first, then cancel it mid-flight.
      for(const el of [-1,0,1,2,3]){
        restart();game.time=10;game.wave=44;
        const spider=Object.assign(mob(640,208),{skin:24,boss:true,shooter:false,nextArt:90});
        prepareArt(spider);spider.telegraph.at=game.time-.31;game.player.x=770;
        const friendly=queueBattleSpell(game.player,spider,'single',2,4);
        columnHit(spider,640);
        pointHit(spider,630,340,31,10);
        shotEnd(game.player,1);
        registerContact(game.player,2,false,null,true);
        const selfDestruct=Object.assign(mob(400,350),{skin:21,shooter:false});
        pointHit(selfDestruct,400,350,21,10);
        const old=game.siege.spellShows.slice();
        if(el>=0){
          castAt({x:640,y:254},hand('flush',el));
          check(game.handsPlayed===1 && !spider.telegraph,'bell still live '+el);
          check(!game.rays.length && !game.shotEnds.length && !game.player.contact,'old cues');
          check(game.siege.spellShows.includes(friendly) && game.siege.spellShows.includes(old.at(-1)) &&
            !game.siege.spellShows.some(f=>f.hostileShot),'wrong spell removed');
        }
        let hp=100;
        for(let i=0;i<38;i++){update(1/60);hp=Math.min(hp,game.player.hp);}
        check(hp===(el<0?84:100),'swing HP '+el+' '+hp);
      }
      for(let role=0;role<4;role++)for(let el=0;el<4;el++){
        restart(role);game.time=10;
        for(const skin of [7,11])Object.assign(mob(640,300),{skin,shot:.005,aimAngle:null});
        for(let i=0;i<9;i++)update(1/60);
        check(game.mortars.length && game.volley.length && game.bullets.length,'missing real volley');
        for(const e of game.enemies)e.shot=100;
        castAt({x:640,y:254},hand('flush',el));
        check(game.handsPlayed===1 && !game.volley.length && !game.bullets.length && !game.mortars.length,'real volley not cleared');
        for(let i=0;i<104;i++){update(1/60);check(game.player.hp===100,'residual damage');}
      }
      restart();barrage();game.player.mana=0;castAt(game.player,hand('royal',0));
      check(game.bullets.length===1 && game.mortars.length===1 && game.volley.length===1,'failed hand');
      game.player.mana=6;castAt(game.player,hand('sand',0));check(game.bullets.length===1,'ordinary snake');
      restart();game.siege.ice=true;
      const target=mob(640,291);
      game.hand=hand('flush',1).slice(0,3);
      castAt(target,[game.hand[0]]);
      check(game.icicles.length===2,'used card counted');
      game.time=.5;tickIceBook();tickIceBook();
      check(game.damageTotals.get('冰之書')===2*iceBookDamage*(1+affinityFor(1,target)) && game.hit===0,'icicle tally');
      restart();const sounds=[];
      const oldPlay=soundscape.play,oldAlert=soundscape.alert;
      soundscape.play=soundscape.alert=n=>sounds.push(n);
      for(const factor of [1,1.6,1.6,2,2.7,2.1,2.5]){game.time+=.1;comboHud(game,factor,false)}
      game.time+=.14;comboHud(game,2.5,false);
      const banner=byId('combo-burst');
      check(banner.dataset.value==='2.5' && !banner.hidden && +banner.style.opacity===.3,'banner');
      check(sounds.join()==='half,milestone,half,half','cues '+sounds);
      game.time+=1;comboHud(game,2.5,false);
      check(banner.hidden,'stale banner');
      soundscape.play=oldPlay;soundscape.alert=oldAlert;
      // Observe actual source rectangles, including skip and reveal, for each transition.
      let checks=0;
      const image=ctx.drawImage;
      ctx.drawImage=function(src,...a){
        if(src===terrain){check(a.length===8 && a[1]+a[3]<terrain.height*MAP_FX_EDGE/H,'wall sampled');checks++}
        return image.call(this,src,...a);
      };
      for(let ch=1;ch<=5;ch++){
        game.wave=ch*10;
        enterChapter();advanceChapter(1);drawChapter();
        advanceChapter(1.6);drawChapter();game.transition.skip=true;advanceChapter(0);
        check(!game.transition && scenery===chapterScenes[ch],'chapter '+ch);
      }
      ctx.drawImage=image;check(checks===220,'slices '+checks);
      return {cases,checks,ice:'OK',banner:'OK'};
    }));
    for(const [width,height] of [[1280,720],[844,390]]){
      await page.setViewportSize({width,height});
      await page.waitForTimeout(140);
      console.log(await page.evaluate(()=>{
        restart();
        const base=ctx.getTransform();
        const y0=Math.ceil(base.d*MAP_FX_EDGE+base.f)+1;
        function test(tag,draw){
          ctx.clearRect(viewLeft,0,viewSpan,H);
          draw();
          const data=ctx.getImageData(0,y0,canvas.width,canvas.height-y0).data;
          for(let j=3;j<data.length;j+=4)if(data[j])throw Error('wall overlap '+tag);
        }
        for(const kind of Object.keys(fieldStyles)){
          const f={kind,start:0,end:fieldStyles[kind][2],turn:.44};
          game.siege.fields=[f];
          for(const time of [.06,.31,.68]){
            test(kind,()=>magicVolume.weather(f,time));
            test(kind+' reflection',()=>reflectedLight.draw(time));
          }
        }
        for(const el of [0,2,3]){
          const f=queueBattleSpell(game.player,game.player,'royal',el,1<<el);
          f.geometry=aiming(spells.royal,game.player);
          test('royal',()=>overField(drawBattleSpell,f,game.time+.4));
        }
        for(let mask=1;mask<=15;mask++){
          const contact={mask,target:{x:640,y:WALL_TOP,phase:1,radius:22},start:0,pulse:0,mapOnly:true};
          test('contact '+mask,()=>overField(impactArtAt,contact,.32));
        }
        return [canvas.width,canvas.height,'wall pixels clear'];
      }));
    }
    assert.deepEqual(errors,[]);
  }finally{await browser.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
