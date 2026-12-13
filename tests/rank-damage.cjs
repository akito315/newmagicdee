// Isolated profile. Validate relative strength and real damage paths independently.
const {chromium}=require('playwright'),assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH,args:['--no-sandbox']});
 try{
  const p=await browser.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true});
  const errors=[];p.on('pageerror',e=>errors.push(e.message));
  await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
  await p.tap('#start');await p.tap('.hero-0');await p.tap('.hero-0');await p.tap('.choices button');
  console.log(await p.evaluate(()=>{
    const check=(v,name)=>{if(!v)throw Error(name)};
    const equal=(a,b,name)=>check(Math.abs(a-b)<1e-7,name+' '+a+' / '+b);
    const cards=(ranks,mono=false)=>ranks.map((rank,i)=>{
      const element=mono?0:i%4;
      return {rank,element,id:4*(rank-3)+element};
    });
    const bonus=(ranks,mono)=>rankBonus(cards(ranks,mono));
    for(let rank=3;rank<=15;rank++){
      for(let n=1;n<=4;n++)equal(bonus(Array(n).fill(rank)),(rank-3)*.025,'same');
      for(let side=3;side<=15;side++){
        if(rank===side)continue;
        equal(bonus([side,rank,rank,rank,side]),(rank-3)*.025,'house');
        equal(bonus([rank,rank,rank,rank,side]),(rank-3)*.025,'four');
      }
    }
    const flushes=[];
    for(let a=3;a<=11;a++)for(let b=a+1;b<=12;b++)for(let c=b+1;c<=13;c++)
      for(let d=c+1;d<=14;d++)for(let e=d+1;e<=15;e++){
        const ranks=[e,d,c,b,a];
        if(e<=14 && e-a===4){
          for(const mono of [false,true])equal(bonus(ranks,mono),.30*(e-7)/7,'sequence');
        }else flushes.push(ranks);
      }
    flushes.sort((a,b)=>{for(let i=0;i<5;i++)if(a[i]!==b[i])return a[i]-b[i];return 0;});
    check(flushes.length===1279,'flush count');
    flushes.forEach((r,i)=>equal(bonus(r,true),.30*i/1278,'flush '+r));
    check(!handType(cards([11,12,13,14,15]))&&bonus([3,4])===0,'illegal');
    trialActive=true;
    function fresh(role=0){
      checkpoint.close();startGame(role);delete game.offer;game.rewards=[];setMode('playing');game.nextSpawn=999;game.spellCombo=false;
      spawnEnemy(640);const e=game.enemies[0];Object.assign(e,{x:640,y:315,hp:5000,maxHp:5000,element:0,radius:18,skin:0});
      return e;
    }
    const out={flushes:flushes.length};
    function single(rank){
      const e=fresh();castAt(e,cards([rank]));advanceCasts();
      check(game.hit===1&&game.handsPlayed===1&&game.player.mana===5,'resources');
      return 5000-e.hp;
    }
    out.single=[single(3),single(9),single(15)].map(x=>+x.toFixed(2));
    equal(single(15),1.3*single(3),'player');
    function echo(rank){
      const e=fresh();beginClone();game.castReadyMs=0;
      game.spellCombo=true;
      const old=runRandom;runRandom=()=>.1;
      try{castAt(e,cards([rank]));}finally{runRandom=old;}
      advanceCasts();
      const dealt=game.damageTotals.get('分身');
      check(dealt>0,'clone hit');
      game.time=.36;advanceCasts();
      equal(game.damageTotals.get('手牌法術'),singleBase(rank)*2,'repeat');
      return dealt;
    }
    const singleBase=r=>22*(1+(r-3)*.025);
    equal(echo(15),echo(3)*1.3,'clone');
    function weather(high){
      const e=fresh();castAt(e,cards(high?[11,12,13,14,15]:[3,4,5,6,8],true));
      check(game.siege.fields[0].kind==='fire','weather');
      return 5000-e.hp;
    }
    equal(weather(true),weather(false)*1.3,'weather bonus');
    function summonCharge(role,rank){
      const e=fresh(role),s=game.siege;
      if(role===2){beginClone();summon({x:640,y:400});game.time=s.units[0].placed;tickReserve(0);}
      if(role===3)beginClone();
      game.castReadyMs=0;
      const u=s.units[0];
      if(role===1){
        s.fusionReady=999;for(const v of s.units)v.next=999;
        u.next=0;e.x=u.x;
      }
      castAt(e,cards([rank]));
      if(role!==1)return u.castPower;
      tickReserve(.01);
      check(!u.chargedPattern&&u.chargedRank===1,'clear puppet');
      return 5000-e.hp;
    }
    for(const role of [1,2,3]){
      const small=summonCharge(role,3),big=summonCharge(role,15);
      check(small>0,'charge '+role);equal(big,small*1.3,'role '+role);
      out[role]=[small,big];
    }
    fresh();game.hand=cards([15,15,15,9,9]);renderHand();
    game.hand.forEach(c=>selected.add(c.id));refreshSelection();
    check(byId('selection').textContent.includes('+30%'),'badge');
    clearSelection();check(!byId('selection').querySelector('strong'),'badge cleared');
    return out;
  }));
  assert.deepEqual(errors,[]);
 }finally{await browser.close();}
})().catch(e=>{console.error(e.stack);process.exitCode=1});
