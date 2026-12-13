// Timed touch inputs, not measurements from human play.
const {chromium}=require('playwright'),assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try{
 const p=await b.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
 const errors=[];p.on('pageerror',e=>errors.push(e.message));
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');await p.tap('.choices button');
 const cdp=await p.context().newCDPSession(p);
 const touch=(type,points)=>cdp.send('Input.dispatchTouchEvent',{type:'touch'+type,touchPoints:points});
 const wait=t=>p.waitForTimeout(t);
 for(const n of [9,13])for(const legacy of [true,false]){
   const gateTime=await p.evaluate(({n,legacy})=>{
     checkpoint.close();startGame(0);delete game.offer;game.rewards=[];setMode('playing');game.nextSpawn=999;
     game.wave=39;game.handLimit=n;game.hand=[];game.deck=freshDeck().sort((a,b)=>b.id-a.id);drawHand();
     const max=legacy?74*1.325:waves[39].speed[1]*(1+13*.015);
     window.addTestEnemy=()=>{
       game.spawned=1;spawnEnemy(640);const e=game.enemies[0];
       Object.assign(e,{x:640,y:26,skin:0,speed:max,shooter:false,breacher:false,boss:false,hp:9000,maxHp:9000,shot:999});
       game.enemies=[e];game.nextSpawn=999;
     };
     addTestEnemy();refreshHud();return (WALL_TOP-9-26)/max+1.6;
   },{n,legacy});
   let left={id:1,x:75,y:215};
   await touch('Start',[left]);
   const times=[];
   for(let j=0;j<2;j++){
     if(j)await p.evaluate(()=>{game.enemies=[];addTestEnemy()});
     const start=Date.now();
     await wait(1100);
     const read=Date.now();
     left.x=j?59:91;await touch('Move',[left]);
     const card=async i=>p.evaluate(i=>{
       const el=[...handElement.children].at(i),r=el.getBoundingClientRect();
       for(let x=r.x+6;x<r.right-4;x+=3)for(let y=r.top+12;y<Math.min(innerHeight-4,r.bottom);y+=4)
         if(document.elementFromPoint(x,y)?.closest('[data-card]')===el)return {id:2,x,y};
       throw Error('no visible card '+i);
     },i);
     for(const i of [0,1]){
       const at=await card(i);await touch('Start',[left,at]);await wait(85);await touch('End',[at]);await wait(215);
     }
     assert.equal(await p.evaluate(()=>handType(chosenCards())),'pair');
     const pick=Date.now(),at=await card(0);
     await touch('Start',[left,at]);await touch('Move',[left,{...at,x:at.x+22}]);await wait(400);
     await touch('End',[{...at,x:at.x+22}]);await wait(40);
     const info=await p.evaluate(()=>[game.handsPlayed,game.gate,game.player.moving,game.time]);
     times.push([read-start,pick-read,Date.now()-pick,...info]);
     assert.equal(info[0],j+1);assert.equal(info[1],100);assert(info[2]);
   }
   await touch('End',[]);
   console.log(n,legacy?'0.5a speed':'0.5b speed',gateTime.toFixed(2),JSON.stringify(times));
 }
 assert.deepEqual(errors,[]);
 }finally{await b.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1})
