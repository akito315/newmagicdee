'use strict';
// Keep the save slot separate from the permanent vault. A single synchronous
// write is atomic even if the browser closes immediately after pagehide.
const checkpoint=(()=>{
  const key=()=>vaultName()+'.battle';
  const spellKeys=new Map(Object.entries(spells).map(([name,s])=>[s,name]));
  let revision=null, next=0, frozen=false, notice='', activeKey='';
  // Preserve shared references (targets, echoes, towers, spells), Sets and
  // Maps. No executable objects or DOM nodes are reconstructed.
  function pack(state){
    const seen=new Map(),nodes=[];
    function encode(x){
      if(x===undefined)return {absent:true};
      if(typeof x==='number'&&!Number.isFinite(x))return {number:String(x)};
      if(!x || typeof x!=='object')return x;
      if(seen.has(x))return {ref:seen.get(x)};
      const id=nodes.length;
      seen.set(x,id);nodes.push(null);
      const spell=spellKeys.get(x);
      if(spell)nodes[id]=['spell',spell];
      else if(x instanceof Set)nodes[id]=['set',Array.from(x,encode)];
      else if(x instanceof Map)nodes[id]=['map',[...x].map(([k,v])=>[encode(k),encode(v)])];
      else if(Array.isArray(x))nodes[id]=['array',x.map(encode)];
      else nodes[id]=['object',Object.keys(x).map(k=>[k,encode(x[k])])];
      return {ref:id};
    }
    encode(state);return nodes;
  }
  function unpack(nodes){
    const objects=nodes.map(([kind,data])=>{
      switch(kind){
        case 'spell': if(Object.hasOwn(spells,data))return spells[data];break;
        case 'set':return new Set();
        case 'map':return new Map();
        case 'array':return [];
        case 'object':return {};
      }
      throw Error('save format');
    });
    function decode(v){
      if(!v||typeof v!=='object')return v;
      if(v.absent)return undefined;
      if('number' in v)return Number(v.number);
      if(!Number.isInteger(v.ref)||!objects[v.ref])throw Error('save reference');
      return objects[v.ref];
    }
    nodes.forEach(([kind,items],i)=>{
      const x=objects[i];
      if(kind==='array')for(const v of items)x.push(decode(v));
      if(kind==='set')for(const v of items)x.add(decode(v));
      if(kind==='map')for(const [k,v] of items)x.set(decode(k),decode(v));
      if(kind==='object')for(const [k,v] of items){
        if(['__proto__','constructor','prototype'].includes(k))throw Error('save key');
        x[k]=decode(v);
      }
    });
    const g=objects[0];
    if(!g?.runId||!waves[g.wave]||!roster[g.siege?.role]||!(g.damageTotals instanceof Map)||
      !g.player?.hp||g.gate<=0||!Array.isArray(g.hand)||!Array.isArray(g.enemies))throw Error('invalid battle');
    g.campaignLimit??=40;
    if(![40,60].includes(g.campaignLimit)||g.wave>=g.campaignLimit)throw Error("invalid campaign");
    return g;
  }
  function read(){
    const raw=localStorage.getItem(key());
    if(raw===null)return null;
    const save=JSON.parse(raw);
    if(save.schema!==1||!save.rev||!Array.isArray(save.nodes))throw Error('version');
    return save;
  }
  function current(){
    if(frozen)return false;
    if(activeKey!==key())return false;
    try{return (read()?.rev??null)===revision;}
    catch(error){
      // A blocked browser can still play, but a foreign or malformed slot
      // must never be silently overwritten by the next automatic save.
      return error.name==='SecurityError';
    }
  }
  function begin(){
    frozen=false;notice='';next=8;activeKey=key();revision=null;
  }
  function write(){
    if(!game||frozen||!['playing','paused','equipment','reward','shop','leave'].includes(mode))return false;
    try{
      if(!current())return stale();
      const save={schema:1,rev:crypto.getRandomValues(new Uint32Array(3)).join('-'),date:Date.now(),
        extension:fieldExtension,elapsed:playClockMs(),selected:[...selected],nodes:pack(game)};
      localStorage.setItem(key(),JSON.stringify(save));
      revision=save.rev;next=game.time+8;notice='';
      return true;
    }catch{
      next=game.time+15;notice='儲存失敗 · 請檢查瀏覽器儲存空間';
      showNotice(notice,4);return false;
    }
  }
  function close(){
    if(current()&&revision)try{localStorage.removeItem(key());}catch{}
    frozen=true;revision=null;
  }
  function stale(){
    frozen=true;
    if(!game||mode==='title')return false;
    setMode('conflict');
    showPanel('進度已更新','其他分頁已接管或結束本局。','此分頁不會覆蓋存檔。');
    const home=document.createElement('button');home.dataset.ui='back';home.textContent='返回主目錄';
    home.onclick=()=>{game=null;returnToTitle();};
    byId('actions').replaceChildren(home);home.focus();return false;
  }
  function saveButton(){
    const b=document.createElement('button');
    b.id='save-exit';b.dataset.ui='save';b.textContent='保存並離開';
    b.onclick=()=>{
      if(!write()){if(mode==='paused')stat('footnote',notice);return;}
      game=null;ghosts.replaceChildren();returnToTitle();
    };
    return b;
  }
  function restore(save){
    if(mode!=='title'||orientationBlocked)return;
    try{
      if(read()?.rev!==save.rev)return title();
      const state=unpack(save.nodes);
      if(!Number.isFinite(save.elapsed)||!Number.isFinite(save.extension))throw Error('clock');
      restoreRivalGuard(state);
      // The removed one-shot wave already paid its damage on cast in old runs.
      for(const a of state.augments)if(a.name==='冰之書')a.effect=rewards.find(r=>r.name===a.name).describe();
      state.siege.fields=state.siege.fields.filter(f=>f.kind!=='tide');
      state.siege.contacts=(state.siege.contacts||[]).filter(c=>c.weather!=='tide');
      for(const echo of state.followUps||[]){
        for(const e of echo.echoes||[])if(echo.cards?.[0]?.element===1 && ['royal','flush'].includes(echo.type))e.weather='frost';
      }
      game=state;begin();revision=save.rev;
      if(game.extraSkill){
        const skill=studies.find(s=>s.id===game.extraSkill.id)??game.extraSkill;
        game.extraSkill=game.siege.role===1 && puppetTechniqueNotes[skill.id]?
          {...skill,detail:'技 2 · '+puppetTechniqueNotes[skill.id]+' 冷卻 '+skill.cd+' 秒。'}:skill;
      }
      game.playStartedMs=null;game.playElapsedMs=save.elapsed;
      game.siege.placing=false;game.siege.cursor=null;
      selected=new Set(save.selected.filter(id=>game.hand.some(c=>c.id===id)));
      padCursor=-1;assistPointer=null;mineFinger=null;keys.clear();
      setBattleFlanks(save.extension);
      const role=game.siege.role;
      upgradeTowers(game.siege);
      strideArt(role);resizeBattlefield();
      swapScene(Math.floor(game.wave/10)-(game.transition&&!game.transition.revealed?1:0));
      byId('skip-chapter').hidden=!game.transition;
      byId('action-rail').inert=byId('cards').inert=!!game.transition;
      fixedSkillButton.disabled=role===1;
      fixedSkillButton.setAttribute('aria-label',roster[role][0]+' · '+kitNames[role]);
      ghosts.replaceChildren();byId('hud').hidden=false;
      // Old saves can contain units over the former full-width spawn line.
      measureIngress();
      for(const e of game.enemies)if(!e.part){
        e.entrant=true;
        constrainEntry(e);
      }
      void soundscape.start();
      renderHand();refreshHud();
      if(game.offer)displayReward(game.offer);
      else if(game.choosingElement){setMode('reward');chooseConduit();}
      else if(game.offerGear)equipLoot();
      else{showPauseMenu();write();stat('subheading',roster[role][0]+' · 第 '+(game.wave+1)+' 波 · 進度已載入');}
    }catch{
      game=null;returnToTitle();stat('subheading','存檔未能載入 · 已保留原檔');
    }
  }
  function hasSave(){
    try{return localStorage.getItem(key())!==null;}catch{return false;}
  }
  function title(){
    if(mode!=='title')return;
    byId('resume-run')?.remove();
    const actions=byId('actions');actions.classList.remove('saved-run');
    try{
      const save=read();if(!save)return;
      const g=unpack(save.nodes);
      const b=document.createElement('button');
      b.id='resume-run';b.dataset.ui='play';
      const label=document.createElement('strong'),date=new Date(save.date);
      label.textContent='繼續守城';
      const info=document.createElement('small');
      info.textContent=roster[g.siege.role][0]+' · 第 '+(g.wave+1)+' 波 · '+(date.getMonth()+1)+'/'+date.getDate()+' '+date.toTimeString().slice(0,5);
      b.append(label,info);b.onclick=()=>restore(save);
      actions.prepend(b);actions.classList.add('saved-run');
      if(document.activeElement===startButton)b.focus();
    }catch{if(hasSave())stat('subheading','舊存檔未能讀取 · 已保留');}
  }
  function confirmNew(){
    let old;
    try{old=localStorage.getItem(key());}catch{return;}
    setMode('overwrite');
    showPanel('放棄已有進度？','開始新一局會刪除中斷存檔，本局金幣不會入庫。','天賦、已購項目及金庫不受影響。');
    const back=document.createElement('button'),yes=document.createElement('button');
    back.dataset.ui='back';back.textContent='返回主目錄';back.onclick=returnToTitle;
    yes.dataset.ui='restart';yes.textContent='放棄並重新開始';
    yes.onclick=()=>{
      try{
        if(localStorage.getItem(key())!==old)return returnToTitle();
        localStorage.removeItem(key());chooseCharacter();
      }catch{stat('footnote','刪除失敗 · 未開始新局');}
    };
    byId('actions').replaceChildren(back,yes);back.focus();
  }
  function suspend(){
    if(!game||frozen)return;
    if(mode==='playing')showPauseMenu();
    write();
  }
  document.addEventListener('visibilitychange',()=>{if(document.hidden)suspend();});
  window.addEventListener('pagehide',suspend);
  window.addEventListener('pageshow',e=>{if(e.persisted && game && !frozen && !current())stale();});
  window.addEventListener('storage',e=>{
    if(e.key!==key())return;
    if(mode==='title')title();
    else if(game&&!frozen&&!current())stale();
  });
  editionReady.then(title);
  return {title,begin,write,close,hasSave,saveButton,confirmNew,stale,current,tick(){
    if(game.time>=next)write();
  }};
})();
