'use strict';

const carryPercent = 25;
const roleCost = 150;
const rolePurchases = ['','hero-puppeteer','hero-trapper','hero-engineer'];
const trialSessionKey='newmagicdee.authorTrial';
const trialDigest='707bb36a906474b4da9bc8f498314d5273ca1ac50735359f1f4b9d59fd42ff89';
let trialActive=false;
const authorAccess=()=>trialActive || authorEdition;
let authorEdition=false;
async function validTrialProof(proof){
  if(!/^[0-9a-f]{64}$/.test(proof || ''))return false;
  const bits=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(proof));
  return Array.from(new Uint8Array(bits),v=>v.toString(16).padStart(2,'0')).join('')===trialDigest;
}
async function trialProof(value){
  const encoder=new TextEncoder();
  const key=await crypto.subtle.importKey('raw',encoder.encode(value),'PBKDF2',false,['deriveBits']);
  const bits=await crypto.subtle.deriveBits({name:'PBKDF2',salt:encoder.encode('dee-fortress.trial.v1'),iterations:120000,hash:'SHA-256'},key,256);
  return Array.from(new Uint8Array(bits),v=>v.toString(16).padStart(2,'0')).join('');
}
const editionReady = (async () => {
  try{trialActive=await validTrialProof(sessionStorage.getItem(trialSessionKey));}catch{}
  if(trialActive){
    const badge=document.getElementById('author-edition');
    badge.hidden=false;badge.textContent='作者 Test Mode · 四名角色已開放';
  }
  const token = new URLSearchParams(location.hash.slice(1)).get('atelier');
  if (!token || !/^[A-Za-z0-9_-]{43}$/.test(token) || !globalThis.crypto?.subtle) return;
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(token)));
  authorEdition = Array.from(digest, b=>b.toString(16).padStart(2,'0')).join('') === '1f6d2ce015ed5898fddd592dc99917219f87abce4999c6e0ddf9820401aafae2';
  if (authorEdition) document.getElementById('author-edition').hidden=false;
})().catch(()=>{});

function roleAvailable(index) {
  return index === 0 || (index > 0 && index < rolePurchases.length &&
    (authorAccess() || academyProfile.owned.includes(rolePurchases[index])));
}

const puppetTechniqueNotes = {
  ward:'操偶師無敵 3.5 秒，首次擋下反擊 45%。',
  frost:'操偶師定身 340 單位內敵人 3 秒，冰環衝擊 25%。',
  surge:'操偶師護住前方 165 單位、左右各 260 單位，擊退 120，領主 30，衝擊 35%。',
  arc:'操偶師電擊七敵，跳距 220，首擊 95% 波次基準威力，後續 85／70／55／40／30／20%。擊落飛行怪暈眩 1.5 秒。'
};
const studies = [
  {id:'stride',name:'輕步',cost:80,detail:'四名角色移速 +7%。',tactic:'遠攻波橫移避彈時，更快穿過兩輪射擊之間的空隙。'},
  {id:'mana',name:'魔力儲備',cost:150,detail:'開局 MP 與上限各 +1。',tactic:'同花順消耗 5 MP。留多一點魔力，可以接出一手對子。'},
  {id:'masonry',name:'城牆修繕',cost:200,detail:'每守完一波，城門回復 2 點耐久，最多回復至 100。',tactic:'適合守得住攻勢、但每波都有零星敵人摸到城門的打法。'},
  {id:'ward',name:'星紋護盾',cost:300,cd:12,detail:'技 2 · 自身無敵 2 秒。首次擋下攻擊反擊 45% 波次基準威力。冷卻 12 秒。',tactic:'敵彈交疊、退路被封時啟動。護盾只保護施術者。'},
  {id:'frost',name:'霜鎖結界',cost:400,cd:10,detail:'技 2 · 定身身邊 250 單位內的敵人 2 秒。冰環衝擊 25% 波次基準威力。冷卻 10 秒。',tactic:'靠近正蓄力破門的敵人再開結界，可以打斷蓄力。'},
  {id:'resonance',name:'異色共鳴',cost:240,detail:'連續兩手打出不同主元素，第二手回復 1 MP。每 8 秒可觸發一次。',tactic:'主元素取張數最多的元素，同數依火、水、土、風排序。第一手建立共鳴，免費追擊不會消耗共鳴。'},
  {id:'surge',name:'退軍號角',cost:350,cd:11,detail:'技 2 · 城牆前方 120 單位、你左右各 180 單位內，敵軍被推後 80 單位，領主被推後 20。衝擊 35% 波次基準威力。冷卻 11 秒。',tactic:'走到被包圍的城段吹響號角，替下一手牌爭取時間。'},
  {id:'rampart',name:'地脈長垣',cost:380,cd:12,detail:'技 2 · 在近城半場築起闊 400 的岩牆。耐久 48，維持 6 秒。攔住陸地怪，空中怪和飛彈可越過。冷卻 12 秒。',tactic:'拖動圖示選址，放手築牆。手柄按住下方鍵用右搖桿，鍵盤按住 E 配方向鍵，Esc 取消。'},
  {id:'arc',name:'連星引雷',cost:420,cd:8,detail:'技 2 · 擊中最接近城牆的敵人，再跳向 160 單位內的敵人，最多五敵。首擊 80% 波次基準威力，後續 85／70／55／40%。電擊令飛行怪墜地暈眩 1.5 秒，首領另計抗性。冷卻 8 秒。',tactic:'敵人排成隊時出手。閃電會跳向最近的新目標，每個目標最多受擊一次。'},
];

let academyProfile={gold:0,owned:[],equipped:null,best:[0,0,0,0]};
let vaultConnection;
function vaultName(){
  return trialActive ? 'newmagicdee-trial-academy' : authorEdition ? 'newmagicdee-author-academy' : 'newmagicdee-academy';
}
function vaultLabel(){
  return trialActive ? '試玩金庫' : authorEdition ? '作者捷徑金庫' : '玩家金庫';
}
function openVault() {
  if (!vaultConnection) vaultConnection=new Promise((resolve,reject)=>{
    const request=indexedDB.open(vaultName(),1);
    request.onupgradeneeded=()=>request.result.createObjectStore('vault');
    request.onsuccess=()=>{
      const db=request.result;
      db.onversionchange=()=>{db.close();vaultConnection=null;};
      resolve(db);
    };
    request.onerror=()=>reject(request.error);
  }).catch(error=>{vaultConnection=null;throw error;});
  return vaultConnection;
}

function initialProfile() {
  const best=[0,0,0,0];
  try {
    for(let i=0;!authorAccess() && i<best.length;i++){
      const old=JSON.parse(localStorage.getItem('newmagicdee.honours.'+i));
      if(Number.isInteger(old?.best)) best[i]=Math.max(0,Math.min(60,old.best));
    }
  } catch {}
  return {gold:0,owned:[],equipped:null,best};
}

function validProfile(value){
  return value && Number.isSafeInteger(value.gold) && value.gold>=0 && Array.isArray(value.owned) &&
    Array.isArray(value.best) && value.best.length===4 && value.best.every(Number.isSafeInteger);
}

// Keep the original database and record keys across releases. Purchases and run receipts
// always read the current balance inside the same serialized transaction as the write.
async function vaultAction(action={}) {
  await editionReady;
  const db=await openVault();
  const backupKey=vaultName()+'.recovery';
  return new Promise((resolve,reject)=>{
    const tx=db.transaction('vault','readwrite'), store=tx.objectStore('vault');
    let profile, snapshot, message='', failure;
    const read=store.get('profile');
    read.onsuccess=()=>{
      if(validProfile(read.result)){
        profile=read.result;
        transact(!profile.vaultRevision);
        return;
      }
      const backup=store.get('profile.recovery');
      backup.onsuccess=()=>{
        if(validProfile(backup.result)){profile=backup.result;transact(true);return;}
        let copy;
        try {
          const raw=localStorage.getItem(backupKey);
          if(raw!==null)copy=JSON.parse(raw);
        } catch(error){
          if(error instanceof SyntaxError){fail('金庫備份無法讀取');return;}
        }
        if(validProfile(copy?.profile) && Array.isArray(copy.runs) && copy.runs.every(k=>typeof k==='string' && k.startsWith('run/'))){
          profile=copy.profile;
          for(const key of copy.runs)store.put(true,key);
          transact(true);return;
        }
        const count=store.count();
        count.onsuccess=()=>{
          if(count.result || copy!==undefined){fail('金庫記錄不完整，已保留原檔');return;}
          profile=initialProfile();
          transact(true);
        };
      };
    };
    function fail(reason){failure=Error(reason);tx.abort();}
    function save(){
      if(!validProfile(profile)){fail('金庫金額超出可儲存範圍');return;}
      profile.vaultRevision=(profile.vaultRevision || 0)+1;
      store.put(profile,'profile');
      store.put(profile,'profile.recovery');
      const keys=store.getAllKeys(IDBKeyRange.bound('run/','run/\uffff'));
      keys.onsuccess=()=>{snapshot={profile,runs:keys.result};};
    }
    function transact(recovered){
      if(action.run){
        const key='run/'+action.run;
        const receipt=store.get(key);
        receipt.onsuccess=()=>{
          if(receipt.result!==undefined){if(recovered)save();return;}
          if(!Number.isSafeInteger(action.coins) || action.coins<0){fail('無效入帳金額');return;}
          profile.gold+=action.coins;
          profile.best[action.role]=Math.max(profile.best[action.role],action.cleared);
          store.put(action.coins,key);
          save();
        };
        return;
      }
      if(Object.hasOwn(action,'testGold')){
        if(!trialActive || !Number.isSafeInteger(action.testGold) || action.testGold<0){
          fail('試玩金額無效');return;
        }
        profile.gold=action.testGold;
      } else if(action.unlockRole || action.study){
        const item=action.study, id=item?.id || rolePurchases[action.unlockRole];
        if(!id || (!item && authorAccess())){if(recovered)save();return;}
        if(!profile.owned.includes(id)){
          if(item?.requires && !profile.owned.includes(item.requires)){
            message='請先學習前置天賦';
          } else if(profile.gold<(item?.cost ?? roleCost)){
            message='金庫金幣不足';
          } else {
            profile.gold-=item?.cost ?? roleCost;
            profile.owned.push(id);
            if(item?.cd && !profile.equipped)profile.equipped=id;
            message=item ? '已解鎖'+item.name : roster[action.unlockRole][0]+'已解鎖，可以出陣';
            save();return;
          }
        } else if(item?.cd && action.equip){
          profile.equipped=id;message='已裝備'+item.name;save();return;
        }
        if(recovered)save();return;
      } else if(!recovered)return;
      save();
    }
    tx.oncomplete=()=>{
      if(snapshot){
        try{localStorage.setItem(backupKey,JSON.stringify(snapshot));}catch{}
      }
      academyProfile=profile;resolve(message);
    };
    tx.onabort=()=>reject(failure || tx.error || Error('金庫未能儲存'));
  });
}

const signatureRoots=[
  {id:'afterimage',hero:0,name:'留影沙漏',cost:200,detail:'主角分身持續時間延長 2 秒，技能冷卻與持續時間的差距維持原值。',tactic:'在敵群抵達前召喚，讓同一批幻影多跟一手牌。'},
  {id:'silk-core',hero:1,name:'牽絲銘印',cost:200,detail:'女主角傀儡的普通攻擊基礎威力提高 10%。',tactic:'傀儡會優先狙擊攻城敵人，遠處走位時仍能支援城門。'},
  {id:'blast-ring',hero:2,name:'擴爆刻環',cost:200,detail:'宿敵地雷的爆炸半徑增加 12%。',tactic:'在敵彈密集的路線部署，蓄滿的地雷可以在更大範圍消除敵彈。'},
  {id:'far-sight',hero:3,name:'遠星瞄鏡',cost:200,detail:'跟班元素戰塔的首次索敵及指揮射程增加 12%。',tactic:'架塔後瞄準遠處敵人出牌，可以提早指揮戰塔連射。'}
];
const specialTalents=[...signatureRoots,...createSignatureNodes(signatureRoots)];
const academyItems=[...studies,...specialTalents,...roster.map(([name,role,detail],i)=>({
  id:'role-'+i,name,cost:i ? roleCost : 0,role:i,detail:role+'。'+detail
}))];
const academyDialog=document.getElementById('academy');
const detailDialog=document.getElementById('academy-detail');
const studyList=document.getElementById('study-list');
let detailItem=null;
let vaultReadable=false;
const sectionButtons=[...document.querySelectorAll('#academy-sections button')];
let academySection='shared', specialtyHero=0;
const heroPicker=document.getElementById('specialty-heroes');
roster.forEach(([name],hero)=>{
  const button=document.createElement('button');
  button.type='button';button.textContent=name;
  button.className='hero-tab';button.style.setProperty('--hero-x',hero*100/3+'%');
  button.setAttribute('aria-pressed',String(hero===0));
  button.onclick=()=>{
    specialtyHero=hero;
    [...heroPicker.children].forEach((tab,i)=>tab.setAttribute('aria-pressed',String(i===hero)));
    studyList.scrollTop=0;
    renderAcademy();
  };
  heroPicker.append(button);
});
function selectAcademySection(section){
  academySection=section;
  heroPicker.hidden=section!=='special';
  sectionButtons.forEach(b=>b.setAttribute('aria-pressed',String(section===b.dataset.section)));
  document.getElementById('equipped-study').hidden=section!=='skills';
  studyList.setAttribute('aria-label',sectionButtons.find(b=>b.dataset.section===section).textContent);
  studyList.scrollTop=0;
}
sectionButtons.forEach(b=>b.onclick=()=>{
  selectAcademySection(b.dataset.section);renderAcademy();
});

function academyState(item) {
  if(item.role===0) return '初始角色';
  if(item.role!==undefined) {
    if(academyProfile.owned.includes(rolePurchases[item.role])) return '已解鎖';
    return authorAccess() ? '作者試玩' : '';
  }
  if(academyProfile.equipped===item.id) return '已裝備';
  return academyProfile.owned.includes(item.id) ? '已學習' : '';
}

function academyArt(item) {
  if(item.hero!==undefined){
    const icon=document.createElement('i');icon.className='talent-emblem';
    if(item.column!==undefined){
      icon.classList.add('path-emblem');
      icon.style.backgroundImage='url("assets/specialty-'+item.hero+'.webp")';
      icon.style.backgroundPosition=item.depth*25+'% '+item.column*100/3+'%';
    }else icon.style.setProperty('--x',item.hero*100/3+'%');
    return icon;
  }
  if(item.role!==undefined) {
    const art=document.createElement('span');
    art.className='hero-'+item.role+(roleAvailable(item.role) ? '' : ' sealed');
    art.append(rolePortrait(item.role));
    return art;
  }
  const img=document.createElement('img');
  img.src='assets/academy-'+item.id+'.webp';img.alt='';
  return img;
}
function goldPrice(value) {
  const price=document.createElement('span'),coin=document.createElement('span');
  price.className='gold-price';price.setAttribute('aria-label',value+' 金幣');
  coin.className='gold-icon';coin.setAttribute('aria-hidden','true');
  price.append(coin,String(value));
  return price;
}
function renderAcademy() {
  document.getElementById('vault-label').textContent=vaultLabel();
  document.getElementById('vault-gold').textContent=vaultReadable ? academyProfile.gold : '—';
  const equipped=studies.find(s=>s.id===academyProfile.equipped);
  document.getElementById('equipped-study').textContent='出陣技 2　'+(equipped ? equipped.name+'　·　冷卻 '+equipped.cd+' 秒' : '空置　·　學習技能後可裝備一招');
  const scroll=studyList.scrollTop;
  const tree=academySection==='shared' || academySection==='special';
  const visible=academySection==='special' ? specialTalents.filter(i=>i.hero===specialtyHero && i.requires).sort((a,b)=>a.depth-b.depth || a.column-b.column) : academySection==='roles' ? academyItems.filter(i=>i.role!==undefined)
    : academySection==='skills' ? studies.filter(i=>i.cd) : ['stride','masonry','mana','resonance'].map(id=>studies.find(i=>i.id===id));
  studyList.dataset.section=academySection;
  function tileFor(item){
    const tile=document.createElement('button'),art=document.createElement('span'),name=document.createElement('strong');
    const state=academyState(item);
    tile.dataset.kind=item.role!==undefined ? 'role' : item.cd ? 'skill' : 'talent';
    tile.className='academy-tile';tile.dataset.state=state?'owned':academyProfile.gold>=item.cost?'ready':'saving';tile.dataset.item=item.id;
    tile.setAttribute('aria-haspopup','dialog');
    tile.setAttribute('aria-label',[item.name,item.cost+' 金幣',state,'查看詳情'].filter(Boolean).join(' · '));
    art.className='catalog-art';art.append(academyArt(item));
    if(state){
      const tick=document.createElement('b');tick.className='owned-mark';tick.textContent='✓';tick.setAttribute('aria-hidden','true');
      art.append(tick);
    }
    name.textContent=item.name;
    tile.append(art,name,goldPrice(item.cost));tile.onclick=()=>showItem(item);
    if(item.requires && !academyProfile.owned.includes(item.requires)){
      tile.dataset.state='locked';
      tile.setAttribute('aria-label',tile.getAttribute('aria-label')+' · 尚欠前置天賦');
    }
    return tile;
  }
  studyList.replaceChildren(...visible.map(tileFor));
  if(tree){
    const branches=document.createElement('div');branches.className='talent-branches';
    const labels=academySection==='shared'?['守城','施法']:[...signaturePaths[specialtyHero].map(path=>path[0]),'牌型秘術'];
    for(const [i,label] of labels.entries()){
      const branch=document.createElement('span'),icon=document.createElement('i');
      icon.className='branch-emblem';icon.setAttribute('aria-hidden','true');
      if(academySection==='special'){icon.classList.add('signature-art');icon.dataset.role=specialtyHero;}
      else icon.classList.add(i?'arcane-branch':'guard-branch');
      branch.append(icon,label);branches.append(branch);
    }
    studyList.prepend(branches);
    const root=document.createElement('div');root.className='talent-root';if(academySection==='special'){
      root.append(tileFor(signatureRoots[specialtyHero]));
    }else{
      root.setAttribute('aria-hidden','true');root.append(document.createElement('i'));
    }
    studyList.prepend(root);
  }
  studyList.scrollTop=scroll;
}
function renderItem(item,message='') {
  const state=academyState(item), equip=!!item.cd && state==='已學習';
  const action=document.getElementById('detail-action');
  document.getElementById('detail-kind').textContent=item.role!==undefined ? '角色契約' : item.cd ? '固定技能 · 技 2' : item.hero!==undefined ? roster[item.hero][0]+'專屬天賦' : '共通天賦';
  document.getElementById('detail-name').textContent=item.name;
  document.getElementById('detail-copy').textContent=[item.detail,puppetTechniqueNotes[item.id]].filter(Boolean).join(' ');
  document.getElementById('detail-tactic').textContent=item.tactic || ['分身跟牌施法。把大牌留到分身仍在場時打出。','走位和配牌交給你，傀儡自行選敵。適合專心熟習牌型。','先佈雷再用混合牌掃過地雷，準備迎擊密集敵群。','瞄準箭塔可單獨下令。瞄準敵人可一邊直擊，一邊指揮附近箭塔。'][item.role];
  document.getElementById('detail-art').replaceChildren(academyArt(item));
  document.getElementById('detail-price').replaceChildren(goldPrice(item.cost));
  action.dataset.ui=equip ? 'confirm' : item.role!==undefined ? 'unlock' : 'talent';
  action.textContent=equip ? '裝備到技 2' : state || (item.role!==undefined ? '解鎖角色' : '學習');
  const prerequisite=specialTalents.find(parent=>parent.id===item.requires);
  const locked=prerequisite && !academyProfile.owned.includes(prerequisite.id);
  if(locked)action.textContent='尚未開放';
  action.disabled=locked || !vaultReadable || (state ? !equip : academyProfile.gold<item.cost);
  const shortage=!state && vaultReadable && academyProfile.gold<item.cost;
  document.getElementById('detail-status').textContent=message || (locked ? '先學習「'+prerequisite.name+'」即可派生。' : shortage ? '金庫尚欠 '+(item.cost-academyProfile.gold)+' 金' : '');
}
function showItem(item) {
  studyList.querySelector('[data-item="'+item.id+'"]')?.focus();
  detailItem=item;
  renderItem(item);
  detailDialog.showModal();
  detailDialog.querySelector('form button').focus();
}
document.getElementById('detail-action').onclick=async event=>{
  const item=detailItem;
  if(!item || event.currentTarget.disabled)return;
  event.currentTarget.disabled=true;
  try {
    const message=await vaultAction(item.role===undefined ? {study:item,equip:!!academyState(item)} : {unlockRole:item.role});
    if(academyDialog.open)renderAcademy();
    if(detailDialog.open && detailItem===item)renderItem(item,message);
  } catch {
    if(detailDialog.open && detailItem===item)renderItem(item,'儲存失敗，請重試');
  }
};
detailDialog.addEventListener('close',()=>{
  if(detailDialog.open)return;
  if(academyDialog.open && detailItem && !studyList.contains(document.activeElement))studyList.querySelector('[data-item="'+detailItem.id+'"]')?.focus();
  detailItem=null;
});

async function showAcademy(selectedRole=null) {
  if(academyDialog.open)return;
  selectAcademySection(selectedRole===null ? 'shared' : 'roles');
  document.getElementById('carry-percent').textContent=carryPercent+'%';
  vaultReadable=false;
  document.getElementById('vault-label').textContent=vaultLabel();
  document.getElementById('vault-gold').textContent='…';
  studyList.replaceChildren();
  document.getElementById('academy-status').textContent='';
  academyDialog.showModal();
  try {await vaultAction();vaultReadable=true;}
  catch {document.getElementById('academy-status').textContent='金庫暫時無法讀取，請重開天賦與技能。';}
  if(!academyDialog.open)return;
  renderAcademy();
  studyList.scrollTop=0;
  if(selectedRole!==null){
    const item=academyItems.find(item=>item.role===selectedRole);
    if(item)showItem(item);
  } else studyList.querySelector('button')?.focus();
}

function navigateAcademy(dx,dy) {
  const close=academyDialog.querySelector('form button');
  const tiles=[...studyList.querySelectorAll('button')], index=tiles.indexOf(document.activeElement);
  const active=document.activeElement,tab=sectionButtons.indexOf(active);
  const pickers=[...heroPicker.children],picker=pickers.indexOf(active);
  if(picker>=0){
    if(dx)pickers[Math.max(0,Math.min(3,picker+dx))].focus();
    if(dy<0)sectionButtons[1].focus();
    if(dy>0)tiles[0]?.focus();
    return;
  }
  if(tab!==-1){
    if(dx)sectionButtons[Math.max(0,Math.min(sectionButtons.length-1,tab+dx))].focus();
    else if(dy>0)(academySection==='special' ? pickers[specialtyHero] : tiles[0])?.focus();
    else if(dy<0)close.focus();
    return;
  }
  if(index<0){sectionButtons.find(b=>b.dataset.section===academySection)?.focus();return;}
  const columns=academySection==='shared' || academySection==='special' ? 4 : 6;
  if(academySection==='special'){
    if(index===0){if(dy>0)tiles[1]?.focus();else if(dy<0)pickers[specialtyHero].focus();return;}
    if(dy<0 && index<=4){tiles[0].focus();return;}
  }
  if(academySection!=='special' && dy<0 && index<columns){sectionButtons.find(b=>b.dataset.section===academySection)?.focus();return;}
  const next=dy ? Math.min(tiles.length-1,index+dy*columns) : index+dx;
  if(next>=0 && next<tiles.length)tiles[next].focus();
}
academyDialog.addEventListener('keydown',event=>{
  const steps={ArrowLeft:[-1,0],ArrowRight:[1,0],ArrowUp:[0,-1],ArrowDown:[0,1]};
  if(steps[event.key] && !detailDialog.open){event.preventDefault();navigateAcademy(...steps[event.key]);}
});

function applyStudies() {
  const owned=academyProfile.owned;
  game.talents=studies.filter(item=>!item.cd && owned.includes(item.id)).map(item=>item.id);
  const specialties=specialTalents.filter(item=>item.hero===game.siege.role && owned.includes(item.id));
  game.signature=new Set(specialties.map(i=>i.id));
  game.rites=new Map(specialties.filter(i=>i.pattern).map(i=>[i.pattern,i]));
  game.riteEffects=[];
  game.talents.push(...game.signature);
  if(trained('mana-well')){game.player.maxMana++;game.player.mana++;}
  if(trained('long-rune'))game.rangeBonus+=20;
  if(trained('wide-rune'))game.areaBonus+=.06;
  if(trained('steady-rune'))game.hitDelay+=2;
  if(trained('blood-seal')){game.player.maxHp+=8;game.player.hp+=8;}
  if(trained('mirror-ward'))game.ward+=.12;
  if(trained('field-balm'))game.pickupHeal+=2;
  if(trained('return-banner'))game.waveHeal+=3;
  if(trained('repair-gate'))game.gateRepair+=2;
  if(owned.includes('stride')) game.player.speed*=1.07;
  if(owned.includes('mana')){game.player.maxMana++;game.player.mana++;}
  if(owned.includes('masonry')) game.gateRepair+=2;
  game.extraSkill=studies.find(item=>item.cd && item.id===academyProfile.equipped);
  if(game.siege.role===1 && puppetTechniqueNotes[game.extraSkill?.id]){
    const skill=game.extraSkill;
    game.extraSkill={...skill,detail:'技 2 · '+puppetTechniqueNotes[skill.id]+' 冷卻 '+skill.cd+' 秒。'};
  }
  game.extraReady=0;
  game.hasResonance=owned.includes('resonance');
  game.lastHandElement=null;
  game.resonanceReady=0;
}

function useExtraSkill(site) {
  if(mode!=='playing' || game.transition || orientationBlocked || !game.extraSkill || game.extraReady>game.time) return;
  if (castStillCooling()) return;
  const {player,extraSkill}=game;
  const conductor=game.siege.role===1;
  const depth=conductor ? 165 : 120, width=conductor ? 260 : 180;
  if(extraSkill.id==='rampart' && !legalRampart(site))return reject('拖動技 2 在近城半場選址');
  const arcPower=conductor?[1,.85,.70,.55,.40,.30,.20]:[1,.85,.70,.55,.40];
  const arcBase=Math.max(conductor?60:48,ordinaryHealth()*(conductor?.95:.80))*game.power;
  let targets;
  if(extraSkill.id==='surge'){
    targets=game.enemies.filter(e=>e.hp>0 && e.y>=WALL_TOP-depth && e.y<=WALL_TOP && Math.abs(e.x-player.x)<=width);
  } else if(extraSkill.id==='arc'){
    const first=game.enemies.reduce((best,e)=>e.hp>0 && (!best || e.y>best.y) ? e : best,null);
    targets=first ? [first] : [];
    while(targets.length && targets.length<arcPower.length){
      const next=nearest(targets.at(-1),game.enemies.filter(e=>e.hp>0 && !targets.includes(e)),conductor ? 220 : 160);
      if(!next)break;
      targets.push(next);
    }
  }
  if(targets && !targets.length)return reject(extraSkill.id==='surge' ? '這段城牆前方沒有敵人' : '場上沒有敵人');
  startCastRecovery();
  if(extraSkill.id==='rampart'){
    game.rampart={x:site.x,y:site.y,start:game.time,end:game.time+6,hp:48};
    soundscape.play('land',2);
  } else if(extraSkill.id==='ward'){
    game.reflectWard=true;
    game.wardDuration=conductor ? 3.5 : 2;
    player.invulnerable=Math.max(player.invulnerable,game.wardDuration);
    game.wardUntil=game.time+game.wardDuration;
    addSparks(player.x,player.y,'#ffdfa0',18,'star');
  } else if(extraSkill.id==='surge'){
    for(const enemy of targets){
      enemy.y=Math.max(24,enemy.y-controlScale(enemy)*(enemy.boss ? 20 : 80)*(conductor ? 1.5 : 1));
      if(enemy.breachStart!=null) interruptBreach(enemy);
      sharedHit(enemy,.35,8,extraSkill.name);
      addSparks(enemy.x,enemy.y,'#91e7d6',6,'shard');
    }
    game.techEffect={kind:'surge',depth,width,start:game.time,x:player.x,y:WALL_TOP};
  } else if(extraSkill.id==='arc'){
    const points=[{x:player.x,y:player.y-18}];
    for(const [i,enemy] of targets.entries()){
      points.push({x:enemy.x,y:enemy.y-10});
      downEnemy(enemy,1.5*(enemy.boss?.35:1));
      strike(enemy,arcPower[i]*arcBase,'#dac1ff',1,extraSkill.name);
    }
    game.techEffect={kind:'arc',start:game.time,points};
  } else if(extraSkill.id==='frost'){
    for(const enemy of game.enemies){
      if(enemy.hp<=0 || distance(player,enemy)>(conductor ? 340 : 250))continue;
      enemy.rootUntil=Math.max(enemy.rootUntil || 0,game.time+controlScale(enemy)*(conductor ? 3 : 2));
      sharedHit(enemy,.25,2,extraSkill.name);
      addSparks(enemy.x,enemy.y,'#a8e4ff',6,'shard');
    }
    game.frostPulse=game.time;
    game.frostOrigin={x:player.x,y:player.y,radius:conductor ? 340 : 250};
  }
  game.extraStarted=game.time;
  game.extraReady=game.time+extraSkill.cd*game.siege.skillCooldownScale;
  showNotice(extraSkill.name);soundscape.play('cast',extraSkill.id==='ward'?2:1);refreshHud();
}
