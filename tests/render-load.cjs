const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});try{
for(const [width,height] of [[844,390],[1280,720]]){
 const p=await b.newPage({viewport:{width,height},isMobile:width<1000,hasTouch:width<1000});
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');p.on('pageerror',e=>console.log('err',e.message));
 await p.click('#start');await p.click('.hero-0');await p.click('.hero-0');await p.click('.choices button');
 const result=await p.evaluate(async()=>{
 await Promise.all([...magicVolume.blooms,...magicVolume.images,...magicVolume.flows,...Object.values(magicVolume.tempests)].filter(Boolean).map(im=>im.decode()));
 game.wave=26;game.nextSpawn=999;game.enemies=[];
 for(let j=0;j<11;j++)spawnEnemy();
 game.enemies=game.enemies.slice(0,32);
 game.enemies.forEach((e,i)=>Object.assign(e,{hp:3000,x:235+(i%8)*115,y:70+Math.floor(i/8)*80,shot:999,speed:3}));
 const arr=[];
 for(let n=0;n<3;n++){
  if(n===2) game.siege.fields=[{kind:'frost',start:game.time,end:game.time+8,next:999,turn:.38}];
  const start=performance.now();let frames=0,cast=-1;
  while(performance.now()-start<2000){
   const t=game.time;
   if(t>cast+.65){
    cast=t;
    for(let j=0;j<(n?5:1);j++){
      const point={x:480+j*58,y:300},type=['straight','triple','house','four','royal'][j];
      queueBattleSpell(game.player,point,type,0,[10,9,11,4,15][j]).geometry=aiming(spells[type],point);
    }
    if(n)game.enemies.slice(0,8).forEach(e=>attack(e,Math.PI/2,[-.2,0,.2]));
   }
   await new Promise(requestAnimationFrame);frames++;
  }
  arr.push([game.enemies.length,+(frames*1000/(performance.now()-start)).toFixed(1)]);
 }
 return arr;
 });console.log(width,result);await p.close();
}}finally{await b.close()}})()
