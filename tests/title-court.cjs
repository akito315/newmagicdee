const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
  try{
    const p=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
    p.setDefaultTimeout(5500);
    const errors=[];
    p.on('pageerror',e=>errors.push(e.message));
    await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
    for(const [width,height] of [[1366,768],[1024,768],[844,390],[667,310],[568,320]]){
      await p.setViewportSize({width,height});
      await p.waitForTimeout(150);
      const issues=await p.evaluate(()=>{
        const buttons=[...document.querySelectorAll('#actions button:not([hidden]),#scene-toggle')];
        return buttons.filter(b=>{
          const r=b.getBoundingClientRect();
          return r.height<43.9 || r.width<43.9 || r.left<0 || r.top<0 ||
            r.bottom>innerHeight || r.right>innerWidth ||
            !b.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2));
        }).map(b=>b.id);
      });
      assert.deepEqual(issues,[],width+' touch bounds');
    }
    for(const name of ['academy','grimoire','bestiary','settings']){
      await p.tap('#'+name+'-open');
      await p.waitForSelector('#'+name+'[open]');
      await p.evaluate(()=>document.querySelector('dialog[open]').close());
    }
    await p.tap('#scene-toggle');
    await p.waitForFunction(()=>!document.querySelector('#title-film').paused);
    await p.reload();
    assert.equal(await p.getAttribute('#overlay','data-scene'),'classic');
    await p.emulateMedia({reducedMotion:'reduce'});
    await p.waitForFunction(()=>document.querySelector('#title-film').paused);
    await p.tap('#scene-toggle');
    assert.equal(await p.getAttribute('#overlay','data-scene'),'court');
    await p.tap('#start');await p.tap('#roster-home');
    assert.ok(await p.isVisible('#court'));
    assert.deepEqual(errors,[]);
    console.log('Title layout, secondary navigation, scene switching, persistence, reduced motion and return passed');
  }finally{await browser.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
