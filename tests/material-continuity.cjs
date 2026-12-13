// Diagnostic render probes, using the production canvas. No recording.
const {chromium}=require('playwright'),assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try {
 const p=await b.newPage({viewport:{width:1280,height:720}});
 const errors=[];p.on('pageerror',e=>errors.push(e.message));
 await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
 await p.click('#start');await p.click('.hero-0');await p.click('.hero-0');await p.click('.choices button');
 const report=await p.evaluate(async()=>{
  const check=(v,msg)=>{if(!v)throw Error(msg)};
  const sprites=[...heroSprites.map(im=>[im,8,4]),...[0,1,2,3].map(i=>[strideArt(i),8,10]),
    [conductorArt,8,12],[heroRelease,8,4],[puppetAtlas,20,4],[puppetGait,20,32],[palisade,1,3],
    [turretHeads,2,1],[materialArt,4,4,true],[materialFrames,10,16,true],[magicArt,4,2,true],
    [burstAtlas,4,4,true],[incantations,4,4,true],[invaders,4,2],...[...enemyModels.slice(0,6),towerModel,trapModel,emplacementModel,creatureArt].map(im=>[im,4,Math.round(im.height*4/im.width)])];
  const mats=magicVolume.blooms.slice(1);
  await Promise.all([...sprites.map(a=>a[0]),...mats].map(im=>im.decode()));
  const probe=document.createElement('canvas'),pen=probe.getContext('2d',{willReadFrequently:true});
  let leaks=0,original=0;
  for(const [im,cols,rows,fx] of sprites){
    const sheet=cleanSheet(im,cols,rows,fx);
    const w=probe.width=im.width,h=probe.height=im.height;
    const edge=(i,n,div)=>Math.abs((i+.5)-Math.round((i+.5)*div/n)*n/div)<=1;
    for(const src of [im,sheet]){
      pen.clearRect(0,0,w,h);pen.drawImage(src,0,0);
      const raw=pen.getImageData(0,0,w,h).data;
      let count=0;
      for(let y=0;y<h;y++)for(let x=0;x<w;x++)
        if(raw[4*(y*w+x)+3]&&(edge(x,w,cols)||edge(y,h,rows)))count++;
      if(src===sheet)leaks+=count;else original+=count;
    }
  }
  check(!leaks,'frame bleed '+leaks);
  const c=document.createElement('canvas');c.width=660;c.height=96*15;
  const board=c.getContext('2d');board.fillStyle='#26242d';board.fillRect(0,0,c.width,c.height);
  const peaks=[];
  ctx.save();ctx.setTransform(1,0,0,1,0,0);
  for(let m=1;m<=15;m++){
    const mass=[],seen=new Set();
    for(let i=0;i<24;i++){
      ctx.clearRect(0,0,110,96);
      magicVolume.bloom(m,55,62,92,i/30);
      const image=ctx.getImageData(0,0,110,96).data;
      let sum=0;for(let n=3;n<image.length;n+=4)sum+=image[n];
      mass.push(sum);seen.add(sum);
      const k=[1,4,7,10,14,19].indexOf(i);
      if(k>=0)board.drawImage(canvas,0,0,110,96,k*110,(m-1)*96,110,96);
    }
    const peak=Math.max(...mass);
    check(peak>5000 && mass[1]<peak*.25 && mass[23]<peak*.18 && seen.size>19,'growth '+m+' '+mass);
    peaks.push(mass.indexOf(peak));
  }
  let poses=0;
  for(let role=0;role<4;role++){
    game.siege.role=role;
    for(let facing=0;facing<8;facing++)for(let state=0;state<3;state++){
      ctx.save();ctx.translate(230,120);
      drawHeroAction(heroSprites[role],{...game.player,facing,walkFacing:facing,moving:state===1,walkPhase:.36,castAt:state===2?.88:-1},1);
      ctx.restore();poses++;
      for(let v=0;v<2;v++)drawPuppet({facing,element:role,aspect:v?[3,6,12,9][role]:1<<role,x:250,y:160,moving:state===1,stride:3,firedAt:state===2?.87:-1,placed:0},1);
    }
  }
  ctx.restore();
  const enemy={radius:15,x:316,y:107};
  game.time=1;markImpact(enemy,1);const fire=enemy.contact;
  for(const t of [1.14,1.28,1.45]){game.time=t;markImpact(enemy,1)}
  check(enemy.contact===fire && fire.start===1 && fire.pulse===1.45,'pulse reset');
  game.time=1.51;markImpact(enemy,2);check(enemy.contact!==fire,'missed distinct cast');
  return {leaks,original,peaks,poses,sheets:sprites.length,diagnostic:c.toDataURL()};
 });
 if(process.env.CONTACT_SHEET)require('node:fs').writeFileSync(process.env.CONTACT_SHEET,Buffer.from(report.diagnostic.split(',')[1],'base64'));
 delete report.diagnostic;console.log(report);assert.deepEqual(errors,[]);
 }finally{await b.close()}
})().catch(e=>{console.error(e.stack);process.exitCode=1})
