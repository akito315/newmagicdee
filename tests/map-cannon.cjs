// Run against a local static server. All changes use a disposable Chromium profile.
const {chromium}=require('playwright');
(async()=>{
const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox','--autoplay-policy=no-user-gesture-required']});
try {
const page=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
const errors=[];
page.on('pageerror',e=>errors.push(e.stack));
page.on('console',m=>{if(m.type()==='warning')console.log(m.text().slice(0,130))});
await page.addInitScript(()=>{
 window.samples=[];
 const fn=AudioBufferSourceNode.prototype.start;
 AudioBufferSourceNode.prototype.start=function(...args){window.sampleClock=this.context;samples.push(args[1]);return fn.apply(this,args)};
});
await page.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');

await page.tap('#start');await page.tap('.hero-0');await page.tap('.hero-0');await page.tap('.choices button');
await page.waitForFunction(()=>samples.length>0,null,{timeout:4500});
console.log(await page.evaluate(async()=>{
 const assert=(value,msg)=>{if(!value)throw Error(msg)};
 trialActive=true;
 function fresh(role=0){checkpoint.close();startGame(role);delete game.offer;setMode('playing');game.rewards=[];game.nextSpawn=999;}
 function mob(x,y){
   spawnEnemy(); const e=game.enemies.at(-1);
   return Object.assign(e,{x,y,hp:9999,maxHp:9999,speed:0,element:2,shooter:false,skin:0});
 }
 function deal(element,n){
   const deck=freshDeck().sort((a,b)=>a.id-b.id);
   const five=deck.filter(c=>c.element===element).slice(0,5);
   game.hand=five.concat(deck.filter(c=>!five.includes(c)).slice(0,n-5)).sort((a,b)=>a.id-b.id);
   game.deck=deck.filter(c=>!game.hand.includes(c));game.handLimit=n;
   renderHand();five.forEach(c=>selected.add(c.id));refreshSelection();return five;
 }
 for(let role=0;role<4;role++){
   fresh(role);
   const p=game.player;p.hp=10;p.mana=0;
   for(let n=0;n<100;n++)update(.01);
   assert(Math.abs(p.hp-13)<.001&&p.mana===2,'stationary');
   keys.add('KeyD');for(let n=0;n<100;n++)update(.01);keys.clear();
   assert(Math.abs(p.hp-13.4)<.001&&p.mana===3,'moving');
   const echo={...p,hp:10,moving:false};recoverActor(echo,game,game.siege,.5);
   assert(echo.hp===10.2,'echo');
   for(let el=0;el<4;el++){
     fresh(role);
     game.player.x=RIGHT-70;
     const a=mob(LEFT+1,195),b=mob(RIGHT-2,32),c=mob(LEFT+2,WALL_TOP-4);
     const cards=deal(el,el%2?9:13);
     padAim=a;drawAim();padAim=null;
     assert(aiming(spells.royal,a).legal && !aiming(spells.pair,a).legal,'range');
     if(el%2)castAt(a,cards);else autoCast();
     assert(game.player.mana===1&&game.tier.points===12,'cost/tier '+role+' '+el);
     assert(ghosts.querySelectorAll('.card-cast').length===5,'ghost');
     for(let n=0;n<4;n++){
       advanceCasts();render(game.time);game.time+=.15;
     }
     assert([a,b,c].every(e=>e.hp<9999),'flanks '+role+' '+el);
     if(el===1)assert(a.y===195 && !game.casts.length && game.siege.fields[0]?.kind==='frost','blizzard without book or knockback');
     else assert(game.hit>=12,'4 pulses');
   }
 }
 fresh();beginClone();game.castReadyMs=0;deal(0,9);
 const far=mob(LEFT+3,30);castAssistedHand();advanceCasts();
 assert(game.casts.length===2 && game.hit===2 && far.hp<9999 && game.tier.points===12,'assisted + echo');
 fresh(3);beginClone();
 const tower=game.siege.units[0];tower.next=0;
 const line=Array.from({length:13},(_,i)=>mob(tower.x+31*i,tower.y-108));
 tickReserve(.01);const hp=line[0].hp;
 assert(tower.beam.links.length===1 && !game.siege.shots.length,'single');
 for(let j=0;j<70;j++){game.time+=.02;tickReserve(.02);illuminateTower(tower,game.time);}
 const links=tower.beam.links;
 assert(links.length===12 && links.every((l,i)=>l.target===line[i]),'12 distinct');
 assert(hp===line[0].hp && line[12].hp===9999,'no extra hit');
 const loss=line.slice(0,12).map(e=>9999-e.hp);
 assert(loss.every((d,i)=>Math.abs(d-loss[0]*(i?1.6-.1*i:1))<.001),'decay '+loss);
 game.time=tower.commandUntil;tickReserve(.01);assert(!tower.beam,'stop');
 fresh(3);beginClone();const u=game.siege.units[0];u.next=0;
 mob(u.x,u.y-105);mob(u.x+157,u.y-105);
 tickReserve(.01);game.time+=.2;tickReserve(.01);
 assert(u.beam.links.length===1,'jump range');
 return {loss,roles:4,royals:16};
}));
if(errors.length)throw Error(errors[0]);
}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
