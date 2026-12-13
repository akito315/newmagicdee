// Isolated visual diagnostics in a new browser context. No video recording.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const fs=require('node:fs');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try{
  const page=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
  const errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
  for(const node of ['#start','.hero-0','.hero-0','.choices button'])await page.tap(node);
  const report=await page.evaluate(async()=>{
    const check=(condition,msg)=>{if(!condition)throw Error(msg)};
    await Promise.all([scenery,conductorArt,heroRelease,...heroSprites,...[0,1,2,3].map(strideArt),
      ...magicVolume.blooms.slice(1),...magicVolume.images.slice(1),...magicVolume.flows.slice(1),
      ...Object.values(magicVolume.tempests)].map(im=>im.decode()));
    const deck=freshDeck(),sample=document.createElement('div');stage.append(sample);
    const schemes=new Map();
    for(const card of deck){
      const el=cardNode(card);sample.append(el);
      const face=el.firstChild,style=getComputedStyle(face);
      const tiger=card.element===3&&card.rank===15;
      const src=tiger?'wind-white-tiger.webp':'grimoire-deck.webp';
      check(style.backgroundImage.includes(src)&&style.backgroundImage.includes('gradient'),'missing paper '+src);
      if(tiger){
        const im=new Image();im.src='assets/'+src;await im.decode();
        check(style.backgroundSize.endsWith('100% 100%')&&im.width>=184,'tiger size');
        check(face.cloneNode(true).classList.contains('wind-tiger'),'ghost missing tiger');
      }
      const [x,y]=face.style.backgroundPosition.split(' ').map(parseFloat);
      check(Math.abs(x-(card.rank-3)*100/12)<.001&&Math.abs(y-card.element*100/3)<.001,'rank or suit mismatch');
      check(style.backgroundBlendMode==='multiply, color, normal','wash');
      const ink=style.getPropertyValue('--wash');
      if(schemes.has(card.element))check(schemes.get(card.element)===ink,'wash inconsistency');
      schemes.set(card.element,ink);
    }
    check(sample.querySelectorAll(".wind-tiger").length===1,"only wind 2");
    check(deck.length===52&&new Set(schemes.values()).size===4,'four washes');
    for(let m=1;m<16;m++){
      if(!(m&(m-1)))continue;
      const suits=[0,1,2,3].filter(i=>(1<<i)&m);
      const plate=fusionPlate(m,spellMaterials[m],suits);sample.append(plate);
      for(const c of plate.querySelectorAll('.recipe-card')){
        check(getComputedStyle(c).getPropertyValue('--wash')===schemes.get(+c.dataset.element),'codex mismatch');
      }
    }
    sample.remove();
    game.time=15;game.enemies=[];game.nextSpawn=999;game.siege.nextAuto=999;
    game.firstCast=true;game.messageUntil=0;game.wave=1;game.siege.spellShows=[];
    for(let i=0;i<8;i++)spawnEnemy();
    game.enemies.forEach((e,i)=>Object.assign(e,{x:350+i*110,y:235+i%3*65,hp:1000,maxHp:1000,speed:0,shot:999}));
    window.probeHand=n=>{
      game.hand=Array.from({length:n},(_,i)=>deck.find(c=>c.rank===i+3&&c.element===(i===12?3:i%4)));
      game.handLimit=n;game.deck=deck.filter(c=>!game.hand.includes(c));game.discard=[];renderHand();
    };
    probeHand(13);refreshHud();
    update=()=>{};render(15);
    openGuide(fixedSkillButton,'keyboard');
    for(const id of ['notice','training','selection','field-state','conduit-odds','hud-guide']){
      const el=byId(id),text=el.textContent;
      if(!text)el.textContent='test';
      const css=getComputedStyle(el);
      check(css.backgroundColor==='rgba(12, 18, 32, 0.3)'&&css.opacity==='1',id+' '+css.backgroundColor);
      if(!text)el.textContent='';
    }
    closeGuide();
    const contact=document.createElement('canvas');
    contact.width=8*102;contact.height=4*4*106;const pen=contact.getContext('2d');
    pen.fillStyle='#39343c';pen.fillRect(0,0,contact.width,contact.height);
    ctx.save();ctx.setTransform(1,0,0,1,0,0);const saveScale=modelScale;
    modelScale=1.13;
    let frames=0;
    for(let role=0;role<4;role++){
      game.siege.role=role;
      for(let facing=0;facing<8;facing++)for(let state=0;state<6;state++){
        const actor={...game.player,x:51,y:84,moving:state===1||state===5,
          poseKind:state===3?'fixed':state===4?'auto':'card',facing,
          walkFacing:state===5?(facing+2)%8:facing,castAt:state>=2?1:-1,castMask:1<<role};
        for(let i=0;i<12;i++){
          actor.walkPhase=i/12;ctx.clearRect(0,0,102,106);
          drawMage(actor,1+i/30);frames++;
          if(i===4&&state<4)pen.drawImage(canvas,0,0,102,106,102*facing,(role*4+state)*106,102,106);
        }
      }
    }
    ctx.restore();modelScale=saveScale;game.siege.role=0;
    const pt={x:630,y:WALL_TOP-28};
    const f=queueBattleSpell(game.player,pt,'flush',0,1);f.geometry=aiming(spells.flush,pt);f.start=14.73;
    const measure=y=>{
      const pixels=ctx.getImageData(Math.round((pt.x-viewLeft)*canvas.width/viewSpan)-25,Math.round(y*canvas.height/H),50,8).data;
      let sum=0;for(let i=3;i<pixels.length;i+=4)sum+=pixels[i];return sum;
    };
    ctx.clearRect(viewLeft,0,viewSpan,H);reflectedLight.draw(15);
    const ground=measure(WALL_TOP-80),wall=measure(WALL_TOP+12);
    check(wall>0&&ground>0&&measure(45)===0,'light bounds');
    ctx.clearRect(viewLeft,0,viewSpan,H);reflectedLight.draw(16);
    check(measure(WALL_TOP)===0,'lingering light');
    game.siege.spellShows=[];render(15);
    return {frames,ground,wall,cards:deck.length,board:contact.toDataURL()};
  });
  const {board,...counts}=report;console.log(counts);
  const dir=process.env.ART_PROBES;
  if(dir){
    fs.writeFileSync(dir+'/roles.png',Buffer.from(board.split(',')[1],'base64'));
    await page.screenshot({path:dir+'/hand-13.png'});
    await page.evaluate(()=>{probeHand(9);changeSelection(game.hand[0].id);openGuide(fixedSkillButton,'keyboard')});
    await page.waitForTimeout(280);
    await page.screenshot({path:dir+'/guide-9.png'});
    assert(await page.evaluate(()=>guidePanel.getBoundingClientRect().top>=byId('selection').getBoundingClientRect().bottom));
  }
  await page.emulateMedia({reducedMotion:'reduce'});
  await page.evaluate(()=>{
    if(!matchReducedMotion.matches)throw Error('media');
    for(let i=1;i<16;i++)queueBattleSpell(game.player,{x:570,y:352},'burst',0,i,false,55);
    render(15.24);render(15.24);
  });
  assert.deepEqual(errors,[]);
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
