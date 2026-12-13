// Exercise the actual browser renderer without capturing video.
const assert=require('node:assert/strict');
const {chromium}=require('playwright');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
  const errors=[];
  try{
    const p=await browser.newPage({viewport:{width:844,height:390},isMobile:true,hasTouch:true});
    p.on('pageerror',e=>errors.push(e.message));
    await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
    for(const target of ['#start','.hero-0','.hero-0','.choices button'])await p.tap(target);
    console.log(await p.evaluate(async()=>{
      const check=(ok,msg)=>{if(!ok)throw Error(msg)};
      await Promise.all([...magicVolume.blooms,...magicVolume.images,...magicVolume.flows,
        ...Object.values(magicVolume.tempests),...impactCrowns].filter(Boolean).map(im=>im.decode()));
      trialActive=true;checkpoint.close();startGame(0);delete game.offer;setMode('playing');
      game.time=4;game.rewards=[];game.nextSpawn=999;game.siege.nextAuto=999;
      // Legal pair. Separate contacts must inherit the same trajectory but
      // the close enemy should receive the crest before the distant one.
      const make=y=>{
        spawnEnemy();
        return Object.assign(game.enemies.at(-1),{x:640,y,speed:0,shooter:false,hp:9999,maxHp:9999,skin:0});
      };
      const near=make(game.player.y-96),far=make(game.player.y-301);
      const cards=freshDeck().filter(c=>c.rank===7&&c.element<2);
      castAt({x:640,y:game.player.y-300},cards);advanceCasts();
      const {turn,geometry}=game.siege.spellShows.find(v=>v.type==='pair'&&v.geometry);
      const a=near.contact,b=far.contact;
      check(a.mask===3&&b.mask===3&&a.seed===turn&&b.seed===turn,'seed transfer');
      check(a.travel>0&&a.travel<b.travel&&b.travel<.2,'front travel');
      for(const [q,dist] of [[a,96],[b,301]]){
        const distance=spellMotion.fraction('pair',q.travel/handLifetimes.pair)*geometry.reach;
        check(Math.abs(distance-dist)<.001,'crest does not match victim');
      }
      const first=game.hit;game.time+=.15;advanceCasts();
      check(first>0&&game.hit>first&&near.contact===a&&a.start===4&&a.pulse===4.15,'pulse reset');
      ctx.save();ctx.setTransform(1,0,0,1,0,0);
      const hash=(w,h)=>{
        const pixels=ctx.getImageData(0,0,w,h).data;
        let n=0;for(let i=0;i<pixels.length;i+=8)n=(Math.imul(n,31)+pixels[i]*11+pixels[i+1]*7+pixels[i+3])|0;
        return n;
      };
      const signatures=new Set();let frames=0;
      for(let mask=1;mask<=15;mask++){
        const q={target:{x:92,y:115,phase:.83,radius:20},start:0,pulse:0,mask,seed:1.23,dir:-1.94,travel:.13};
        const strand=[];
        for(let i=0;i<24;i++){
          ctx.clearRect(0,0,184,175);impactArtAt(q,i/30);
          strand.push(hash(184,175));frames++;
        }
        check(strand[0]&&new Set(strand).size>=22,'stalled material '+mask);
        ctx.clearRect(0,0,184,175);impactArtAt(q,.8);check(hash(184,175)===0,'stale contact '+mask);
        signatures.add(strand.join());
      }
      check(signatures.size===15,'duplicated contact animation');
      const shapeCount={};
      for(const type of ['single','pair','triple','straight','house','four','royal']){
        const g=aiming(spells[type],{x:640,y:240});let draws=0;
        for(let mask=1;mask<=15;mask++){
          const f={geometry:g,type,mask,x:640,y:240,ox:g.origin.x,oy:g.origin.y,start:0,turn:.8,scatter:[[.3,.4],[.9,.8]]};
          for(const t of [0,.1667,.3,.53,.71]){
            magicVolume.spell(f,t);draws++;
          }
        }
        shapeCount[type]=draws;
      }
      ctx.restore();
      for(const kind of ['frost','quake']){
        const f={kind,start:0,end:fieldStyles[kind][2],turn:.312};
        const test=t=>{
          ctx.clearRect(viewLeft,0,viewSpan,H);magicVolume.weather(f,t);
          return hash(canvas.width,canvas.height);
        };
        const seq=Array.from({length:30},(_,i)=>test(i/30));
        check(seq[10]&&new Set(seq).size>=28,kind+' motion');
        check(test(10/30)===seq[10]&&test(10/30)===seq[10],kind+' unstable sample');
        check(test(f.end)===0,kind+' did not clear');
      }
      return {frames,materials:signatures.size,shapeCount,travel:[a.travel,b.travel],weather:'stable'};
    }));
    assert.deepEqual(errors,[]);
  }finally{await browser.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
