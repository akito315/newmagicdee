// Optional balance run. Point GAME_URL at a local build, never a player's profile.
// Without arguments use the same ten opening seeds as the 0.6c test.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
  const seeds=process.argv.slice(2).map(Number);
  try{
    for(const seed of seeds.length?seeds:Array.from({length:10},(_,i)=>121305+i)){
      const page=await browser.newPage({viewport:{width:844,height:390},isMobile:true,hasTouch:true});
      const errors=[];
      page.on('pageerror',e=>errors.push(e.message));
      await page.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
      const run=await page.evaluate(seed=>{
        let rng=seed,wall=performance.now();
        const original=crypto.getRandomValues.bind(crypto);
        Math.random=()=>((rng=(Math.imul(1664525,rng)+1013904223)>>>0)/4294967296);
        crypto.getRandomValues=a=>a instanceof Uint32Array&&a.length===1?(a[0]=seed,a):original(a);
        performance.now=()=>wall;
        trialActive=true;assistSetting.checked=true;focusSetting.checked=true;
        startGame(2);
        const p=game.player,s=game.siege;
        if(s.role!==2||game.talents.length)throw Error('Unexpected profile');
        const row={version:byId('version').textContent,seed,opening:game.hand.map(c=>c.id),
          hurt15:0,full15:0,seconds15:0,hurt:0,full:0,phases:0,gateLost:0};
        const hurt=hurtActor;
        hurtActor=function(actor,...args){
          const hp=actor.hp,result=hurt(actor,...args);
          if(actor===p&&hp>p.hp){
            row.hurt+=hp-p.hp;
            if(game.wave<15)row.hurt15+=hp-p.hp;
          }
          return result;
        };
        function decide(){
          const buttons=[...byId('actions').querySelectorAll('button')];
          const score=b=>rarities.findIndex(([name])=>b.querySelector('small').textContent.includes(name));
          if(!game.choosingElement)buttons.sort((a,b)=>score(b)-score(a));
          buttons[0].click();
        }
        let next=1.5,skillNext=0,dir=1,frame=0;
        const dt=1/30;
        for(let step=0;step<30*4800;step++){
          if(mode==='reward'||mode==='equipment'){decide();continue;}
          if(mode!=='playing')break;
          wall+=1000*dt;frame++;
          if(game.transition){update(dt);continue;}
          if(p.x<=walkableWall.left+36)dir=1;
          if(p.x>=walkableWall.right-36)dir=-1;
          keys.clear();
          if(frame%90<72)keys.add(dir>0?'KeyD':'KeyA');
          const t=game.time,early=game.wave<15,gate=game.gate,phase=s.phaseEnd;
          if(t+1e-5>=next&&castWait(true)<.00001&&game.enemies.length){
            if(game.enemies.some(e=>e.hp>0&&insideCastArea(e)))useHandShortcut(false);
            ghosts.replaceChildren();
            next=t+1.5;
          }
          if(next-t>.71&&t>=skillNext&&!castWait()&&s.deployCharges&&game.enemies.length>=2){
            const charges=s.deployCharges;
            beginClone();releaseMine();
            if(s.deployCharges<charges)skillNext=t+3;
          }
          update(dt);
          if(early)row.seconds15+=dt;
          if(s.shield>=feedbackCap()-1e-7){
            row.full+=dt;
            if(early)row.full15+=dt;
          }
          if(s.phaseEnd!==phase)row.phases++;
          row.gateLost+=Math.max(0,gate-game.gate);
        }
        return {...row,result:mode,wave:game.wave+1,hp:p.hp,gate:game.gate,seconds:game.time,hands:game.handsPlayed};
      },seed);
      assert.deepEqual(errors,[]);
      assert.ok(['win','lose'].includes(run.result),JSON.stringify(run));
      console.log(JSON.stringify(run,(_,v)=>typeof v==='number'?+v.toFixed(3):v));
      await page.close();
    }
  }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
