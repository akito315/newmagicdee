// Start a local server on 8160. All game state lives in a disposable browser context.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
  try{
    const page=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
    const errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    page.setDefaultTimeout(12000);
    const url=process.env.GAME_URL||'http://127.0.0.1:8160/';
    await page.addInitScript(()=>{
      window.played=[];
      const start=AudioBufferSourceNode.prototype.start;
      AudioBufferSourceNode.prototype.start=function(t,at,len){
        played.push([this.buffer.duration,at,len]);
        return start.apply(this,arguments);
      };
    });
    await page.goto(url);
    await page.tap('#settings-open');
    await page.selectOption('#speech-language','en');
    await page.waitForFunction(()=>played.some(([d,a])=>d<85&&a===0));
    await page.reload();
    assert.equal(await page.inputValue('#speech-language'),'en');
    await page.tap('#start');await page.tap('.hero-0');await page.tap('.hero-0');await page.tap('.choices button');
    await page.waitForFunction(()=>played.some(([d,a])=>d<85&&a===0));
    console.log(await page.evaluate(async()=>{
      const check=(ok,k)=>{if(!ok)throw Error(k)};
      const result={},audio=new AudioContext();
      for(const [key,entries,file] of [['en',Object.values(lines.en),'voices-en'],['ja',Object.values(lines.ja),'voices-ja'],['fx',Object.values(cues).flat(),'score']]){
        const buffer=await audio.decodeAudioData(await (await fetch('assets/'+file+'.mp3')).arrayBuffer());
        const db=[];
        const offline=new OfflineAudioContext(1,Math.ceil(buffer.duration*24000),24000);
        for(const [start,length] of entries){
          const src=offline.createBufferSource();
          src.buffer=buffer;src.connect(offline.destination);src.start(start,start,length);
        }
        const rendered=await offline.startRendering();
        for(const [start,len] of entries){
          const samples=rendered.getChannelData(0).subarray(Math.round(start*24000),Math.round((start+len)*24000));
          const rms=Math.sqrt(samples.reduce((sum,v)=>sum+v*v,0)/samples.length);
          check(rms>.001 && start+len<=buffer.duration,key+' '+start);
          db.push(20*Math.log10(rms));
        }
        result[key]=[db.length,+Math.min(...db).toFixed(2),+Math.max(...db).toFixed(2)];
      }
      check(Object.keys(lines.en).every(k=>k in lines.ja),'voice mismatch');
      await audio.close();
      await Promise.all([...magicVolume.blooms,...magicVolume.images,...magicVolume.flows,...Object.values(magicVolume.tempests)].filter(Boolean).map(img=>img.decode()));
      trialActive=true;
      function fresh(role=2){checkpoint.close();startGame(role);delete game.offer;game.rewards=[];setMode('playing');game.nextSpawn=999;return game.siege;}
      for(let m=0;m<4;m++){
        const s=fresh();
        if(m&1)rewards.find(r=>r.name==='倍化術式').apply();
        if(m&2)rewards.find(r=>r.name==='陷阱升級').apply();
        const before=s.deployCharges;
        beginClone();const sites=skillSites(s,mineCursor());releaseMine();
        check(s.units.length===[1,2,3,6][m]&&s.deployCharges===before-1,'charge '+m);
        check(s.units.every((u,i)=>distance(u,sites[i])<1),'preview');
        for(const x of [LEFT+20,640,RIGHT-20]){
          game.player.x=x;
          const cluster=skillSites(s,{x,y:game.player.y-400});
          check(new Set(cluster.map(u=>u.x)).size===s.units.length,'overlap');
          check(cluster.every(u=>distance(u,game.player)<400.01 && u.x>=LEFT && u.x<=RIGHT && u.y<WALL_TOP),'edge');
        }
      }
      result.mines=[];
      for(const [ys,stop,n] of [[[],420,0],[[420],308,1],[[420,308,196],84,3],[[420,196],308,1],[[420,308,196,84,24],24,4]]){
        const s=fresh();s.units=ys.map(y=>({x:640,y,placed:-2,blastsUsed:1,spellMask:6,size:46}));
        const old=JSON.stringify(s.units);
        beginClone();summon({x:640,y:420});
        const u=s.units.at(-1);
        for(let i=0;i<8&&u.flight;i++){game.time=u.placed;tickReserve(0);}
        check(u.y===stop && !u.flight && (u.hops||0)===n && s.deployCharges===2 && game.hit===0,'chain '+stop);
        check(old===JSON.stringify(s.units.slice(0,-1)),'changed anchor');
        result.mines.push([stop,n]);
      }
      const s=fresh(),mine={x:640,y:380,size:46,placed:0,boost:1,blastBonus:0};
      s.units.push(mine);
      const base=blastRadius(mine)*2;
      game.signature=new Set(['sensitive','pressure']);
      for(let i=0;i<3;i++)reserveCast({...aiming(spells.pair,mine),element:0,elementMask:1},'pair',[{element:0},{element:0}],null);
      result.growth=[0,1,5,6,14,20].map(t=>{game.time=t;return +blastRadius(mine).toFixed(2);});
      check(result.growth[2]===base && result.growth.at(-1)===base+58,'cap');
      game.signature.clear();check(blastRadius(mine)===base,'plain');
      let purple=false;
      for(let i=0;i<650&&!purple;i++){
        game.rewards=['boss'];displayReward();
        const card=[...document.querySelectorAll('.choices button')].find(c=>c.querySelector('strong')?.textContent==='陷阱升級');
        if(card){check(card.querySelector('small').textContent==='史詩','rarity');card.click();purple=s.trident;}
      }
      check(purple,'purple never drawn');
      fresh(0);
      for(let mask=1;mask<=15;mask++)for(const [type,spell] of Object.entries(spells)){
        const point={x:640,y:270},geometry=aiming(spell,point);
        const f=queueBattleSpell(game.player,point,type,0,mask);f.geometry=geometry;
        for(let k=0;k<30*handLifetimes[type];k++)magicVolume.spell(f,k/30);
      }
      for(const kind in fieldStyles)magicVolume.weather({kind,start:0,end:1,turn:.37},.3);
      result.rendered='15 x 8 and six weather effects';
      return result;
    }));
    assert.deepEqual(errors,[]);
  }finally{await browser.close();}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
