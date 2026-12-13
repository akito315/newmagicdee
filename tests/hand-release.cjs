const {chromium}=require('playwright');
(async()=>{
const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
try{
const p=await b.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
const errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));
await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');await p.tap('.choices button');
for(const quiet of [false,true]){
 await p.emulateMedia({reducedMotion:quiet?'reduce':'no-preference'});
 console.log(await p.evaluate(quiet=>{
  const check=(t,m)=>{if(!t)throw Error(m)};
  trialActive=true;
  let count=0;
  for(const n of [9,13])for(let r=0;r<4;r++)for(const multi of [true,false]){
   checkpoint.close();startGame(r);delete game.offer;game.rewards=[];setMode('playing');game.nextSpawn=999;
   game.handLimit=n;game.hand=freshDeck().sort((a,b)=>a.id-b.id).slice(0,n);renderHand();refreshHud();
   const sel=game.hand.slice(0,multi?3:1);
   for(const c of sel)selected.add(c.id);refreshSelection();
   const pos=game.player;
   pos.x=multi?RIGHT-110:640;
   castAt({x:pos.x,y:pos.y-120});
   check(game.handsPlayed===1,'cast');check(ghosts.querySelectorAll('.card-cast').length===sel.length,'count');
   check(ghosts.querySelectorAll('.ghost').length===n-sel.length,'discard');
   const played=ghosts.querySelector('.card-cast');
   const start=played.getBoundingClientRect().top;
   const anim=played.getAnimations()[0];anim.pause();anim.currentTime=quiet?48:185;
   const rise=start-played.getBoundingClientRect().top;
   check(quiet?rise===0:rise>7,'rise '+rise);
   const mask=ghosts.style.maskImage;pos.x=multi?RIGHT-160:RIGHT-50;
   // Use complete projectiles. A frame may run between the two motion settings.
   attack({skin:1,element:0,x:pos.x+4,y:pos.y,hp:1},Math.PI/2,[0]);
   planVolley({skin:7,element:1,x:pos.x,y:220,hp:1},Math.PI/2);
   shieldRelease();
   check(mask!==ghosts.style.maskImage && ghosts.style.maskImage.includes('gradient'),'mask');
   check([...ghosts.querySelectorAll('*')].every(n=>getComputedStyle(n).pointerEvents==='none'),'hit test');
   const rect=byId('find-hand').getBoundingClientRect();
   check(document.elementFromPoint(rect.x+rect.width/2,rect.y+rect.height/2).closest('button')===byId('find-hand'),'rail');
   findHand();check(selected.size>0,'find after cast');
   count++;
  }
  return {count,quiet};
 },quiet));
}
await p.emulateMedia({reducedMotion:'no-preference'});
console.log(await p.evaluate(()=>{
 checkpoint.close();startGame(0);delete game.offer;game.rewards=[];setMode('playing');game.nextSpawn=999;
 let pad={connected:true,mapping:'standard',index:0,axes:[.85,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))};
 Object.defineProperty(navigator,'getGamepads',{value:()=>[pad]});
 const tick=()=>{pollGamepad(.02);movePlayer(.02)};
 tick();pad.axes[3]=-1;tick();pad.axes[3]=0;tick();
 pad.buttons[7].pressed=true;tick();pad.buttons[7].pressed=false;tick();
 if(game.handsPlayed!==1||game.player.x<=640||!ghosts.childElementCount)throw Error('pad cast');
 pad.axes[3]=-1;tick();if(!selected.size)throw Error('next hand');
 return 'simulated stick + R2 ok';
}));
if(errors.length)throw Error(errors.join());
}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
