// No live profile, recording or interaction with the production vault.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
  try{
    for(const [width,height] of [[1280,720],[844,390],[1680,720],[2560,720]]){
      const mobile=height<500;
      const p=await browser.newPage({viewport:{width,height},hasTouch:mobile,isMobile:mobile});
      const errors=[];p.on('pageerror',e=>errors.push(e.message));
      await p.goto(process.env.GAME_URL||'http://127.0.0.1:8160/');
      const result=await p.evaluate(async()=>{
        const check=(ok,msg)=>{if(!ok)throw Error(msg)};
        await Promise.all(chapterScenes.map(im=>im.decode()));
        trialActive=true;
        function reset(w){
          checkpoint.close();startGame(0);delete game.offer;setMode('playing');game.rewards=[];
          game.wave=w-1;game.spawned=0;game.nextSpawn=999;game.siege.nextAuto=999;
          game.player.invulnerable=999;game.randomState=4118;
          measureIngress();
        }
        const stats={ground:0,air:0,marches:0,contacts:0};
        const original=gateHit;
        gateHit=(n,e)=>{
          const before=game.gate,ok=original(n,e);
          if(game.gate!==before){
            check(ok && e.x>=592 && e.x<=688 && e.y>425,'side damage '+JSON.stringify([e.x,e.y]));
            stats.contacts++;
          }
          return ok;
        };
        function valid(e){
          const {lo,hi}=entryBounds(e);
          check(e.x>=lo-.001 && e.x<=hi+.001 && e.y<=enemyFront(e)+.001,
            'bounds '+[game.wave+1,e.skin,e.x,e.y,lo,hi]);
          if(airborne(e))return;
          const ch=Math.floor(game.wave/10);
          check(e.y>=[24,28,24,159,155,137][ch],'above floor');
          if(ch===0&&e.y>=84&&e.y<=141)check(e.x<=terrainX(691)||e.x>=terrainX(837),'on ridge');
          if(ch===4&&e.y<206)check(e.x>LEFT+119&&e.x<RIGHT-119,'on prism');
        }
        reset(1);
        for(let i=0;i<60;i++){
          game.wave=i;game.spawned=0;game.enemies=[];
          while(game.spawned<waves[i].count)spawnBatch();
          for(const e of game.enemies){
            valid(e);stats[airborne(e)?'air':'ground']++;
          }
        }
        function unit(id,x,y){
          const first=game.enemies.length;
          spawnEnemy(x);
          const [e]=game.enemies.splice(first);
          Object.assign(e,{skin:id,x,y,speed:46,shot:999,nextArt:id===21?0:999,shooter:false,
            radius:15,hp:1e5,maxHp:1e5,pack:false,breacher:false,lane:null});
          game.enemies.push(e);constrainEntry(e);return e;
        }
        for(let ch=0;ch<6;ch++){
          reset(ch*10+1);swapScene(ch);
          const y=[40,50,50,205,213,194][ch];
          const party=[LEFT+1,RIGHT-1].map(x=>unit(ch<4?0:ch===4?14:26,x,y));
          if(!ch)party.push(unit(0,terrainX(767),30));
          for(let tick=0;tick<1200;tick++){
            update(1/30);
            for(const e of party)valid(e);
            if(party.every(e=>e.gateImpactAt!=null))break;
          }
          for(const e of party){
            check(e.gateImpactAt!=null,'stranded '+[ch,e.skin,e.x,e.y,game.time]);
            stats.marches++;
          }
          check(party[0].x<640 && party[1].x>640,'flanks stacked');
          render(game.time);
          const before=game.gate;
          for(const x of [LEFT,591,689,RIGHT])check(!damageLine({x,y:WALL_TOP},4),'outside jambs');
          check(!damageLine({x:640,y:250},4)&&game.gate===before,'remote damage');
          for(const x of [592,640,688])check(damageLine({x,y:WALL_TOP},4),'inside jambs');
          check(game.gate===before-12,'damage count');
        }
        reset(41);
        const wing=unit(15,310,36);
        check(wing.y===36,'air route blocked');
        downEnemy(wing,1);
        for(let i=0;i<5;i++)update(1/30);
        check(wing.y>36 && wing.y<155,'drop must be smooth');
        for(let i=0;i<6;i++)update(1/30);
        check(!airborne(wing)&&wing.fallState.landed,'not grounded');valid(wing);
        for(const skin of [9,21]){
          reset(skin===9?21:41);
          const bomb=unit(skin,416,500);
          for(let i=0;i<72;i++)update(1/30);
          check(game.gate===100&&bomb.hp>0&&!bomb.fuse&&!bomb.telegraph,'flank detonation '+skin);
          for(let i=0;i<210&&bomb.hp>0;i++)update(1/30);
          check(game.gate===91&&bomb.hp<=0,'gate detonation '+[skin,game.gate,bomb.x]);
          reset(skin===9?21:41);game.siege.fence=50;
          const intercepted=unit(skin,370,385);
          for(let i=0;i<180&&intercepted.hp>0;i++)update(1/30);
          check(game.gate===100&&intercepted.hp<=0&&game.siege.fence<50,'fence detonation '+skin);
        }
        reset(60);
        const owner=unit(37,420,210);
        function land(part,x,batch){
          const a=component(owner,part,owner.x,owner.y,.1,{x,y:WALL_TOP-12},1);
          a.batch=batch;game.time+=1.1;partStep(a);
          if(part==='hive'){game.time+=2;partStep(a)}
          check(a.hp===0,'part still live');
        }
        for(const [part,loss] of [['ball',6],['hive',13],['root',10],['coal',6]]){
          const before=game.gate;
          land(part,490,120);land(part,840,120);
          check(game.gate===before,'side '+part);
          land(part,637,120);
          if(part==='coal')land(part,642,120);
          check(game.gate===before-loss,'centre '+part);
        }
        reset(1);
        const tower={kind:'cannon',x:366,y:WALL_TOP+6,hp:24,maxHp:24,next:999};
        game.siege.towers.push(tower);
        unit(0,366,452);
        for(let i=0;i<115;i++)update(1/30);
        check(tower.hp<24&&game.gate===100,'flank tower bypass');
        reset(1);game.siege.fence=50;
        const raider=unit(0,355,360);
        for(let i=0;i<125;i++)update(1/30);
        check(game.siege.fence<50&&game.gate===100&&raider.x<592,'fence bypass');
        return stats;
      });
      assert.deepEqual(errors,[]);console.log(width,height,result);
      await p.close();
    }
  }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1;});
