'use strict';

const carryPercent = 20;
const roleCost = 150;
const rolePurchases = ['','hero-puppeteer','hero-trapper','hero-engineer'];
let authorEdition = false;
const editionReady = (async () => {
  const token = new URLSearchParams(location.hash.slice(1)).get('atelier');
  if (!token || !/^[A-Za-z0-9_-]{43}$/.test(token) || !globalThis.crypto?.subtle) return;
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(token)));
  authorEdition = Array.from(digest, b=>b.toString(16).padStart(2,'0')).join('') === '1f6d2ce015ed5898fddd592dc99917219f87abce4999c6e0ddf9820401aafae2';
  if (authorEdition) document.getElementById('author-edition').hidden=false;
})().catch(()=>{});

function roleAvailable(index) {
  return index === 0 || (index > 0 && index < rolePurchases.length &&
    (authorEdition || academyProfile.owned.includes(rolePurchases[index])));
}

const studies = [
  {id:'stride',name:'輕步',cost:80,detail:'所有角色移速 +7%。'},
  {id:'mana',name:'魔力儲備',cost:150,detail:'開局 MP 及 MP 上限 +1。'},
  {id:'masonry',name:'城牆修繕',cost:200,detail:'每守完一波，城門回復 2 點耐久。'},
  {id:'ward',name:'星紋護盾',cost:300,cd:18,detail:'技 2 · 令自己無敵 2 秒。冷卻 18 秒。'},
  {id:'frost',name:'霜鎖結界',cost:400,cd:16,detail:'技 2 · 定身自己周圍 250 距離內的敵人 2 秒。冷卻 16 秒。'},
];

let academyProfile={gold:0,owned:[],equipped:null,best:[0,0,0,0]};
let vaultConnection;
function openVault() {
  if (!vaultConnection) vaultConnection=new Promise((resolve,reject)=>{
    const request=indexedDB.open(authorEdition ? 'newmagicdee-author-academy' : 'newmagicdee-academy',1);
    request.onupgradeneeded=()=>request.result.createObjectStore('vault');
    request.onsuccess=()=>resolve(request.result);
    request.onerror=()=>reject(request.error);
  }).catch(error=>{vaultConnection=null;throw error;});
  return vaultConnection;
}

function initialProfile() {
  const best=[0,0,0,0];
  try {
    for(let i=0;!authorEdition && i<best.length;i++){
      const old=JSON.parse(localStorage.getItem('newmagicdee.honours.'+i));
      if(Number.isInteger(old?.best)) best[i]=Math.max(0,Math.min(20,old.best));
    }
  } catch {}
  return {gold:0,owned:[],equipped:null,best};
}

// The receipt and gold balance commit together. Read-modify-write purchases also serialize across tabs.
async function vaultAction(action={}) {
  await editionReady;
  const db=await openVault();
  return new Promise((resolve,reject)=>{
    const tx=db.transaction('vault',action.run || action.study || action.unlockRole ? 'readwrite' : 'readonly');
    const store=tx.objectStore('vault');
    const read=store.get('profile');
    let profile, message='';
    read.onsuccess=()=>{
      profile=read.result || initialProfile();
      if(action.run){
        const key='run/'+action.run;
        const receipt=store.get(key);
        receipt.onsuccess=()=>{
          if(receipt.result!==undefined) return;
          profile.gold+=action.coins;
          profile.best[action.role]=Math.max(profile.best[action.role],action.cleared);
          store.put(action.coins,key);
          store.put(profile,'profile');
        };
      } else if (action.unlockRole) {
        const index=action.unlockRole, id=rolePurchases[index];
        if (!id || authorEdition || profile.owned.includes(id)) return;
        if (profile.gold<roleCost) {message='金庫金幣不足';return;}
        profile.gold-=roleCost;
        profile.owned.push(id);
        store.put(profile,'profile');
        message=roster[index][0]+'已解鎖，可以出陣';
      } else if(action.study){
        const item=action.study;
        if(!profile.owned.includes(item.id)){
          if(profile.gold<item.cost){message='金庫金幣不足';return;}
          profile.gold-=item.cost;
          profile.owned.push(item.id);
          if(item.cd && !profile.equipped) profile.equipped=item.id;
          message='已解鎖'+item.name;
        } else if(item.cd && action.equip){
          profile.equipped=item.id;
          message='已裝備'+item.name;
        } else return;
        store.put(profile,'profile');
      }
    };
    tx.oncomplete=()=>{academyProfile=profile;resolve(message);};
    tx.onabort=()=>reject(tx.error || Error('金庫未能儲存'));
  });
}

const academyItems=[...studies,...roster.map(([name,role,detail],i)=>({
  id:'role-'+i,name,cost:i ? roleCost : 0,role:i,detail:role+'。'+detail
}))];
const academyDialog=document.getElementById('academy');
const detailDialog=document.getElementById('academy-detail');
const studyList=document.getElementById('study-list');
let detailItem=null;
let vaultReadable=false;

function academyState(item) {
  if(item.role===0) return '初始角色';
  if(item.role!==undefined) {
    if(academyProfile.owned.includes(rolePurchases[item.role])) return '已解鎖';
    return authorEdition ? '作者試玩' : '';
  }
  if(academyProfile.equipped===item.id) return '已裝備';
  return academyProfile.owned.includes(item.id) ? '已學習' : '';
}

function academyArt(item) {
  if(item.role!==undefined) {
    const art=document.createElement('span');
    art.className='hero-'+item.role+(roleAvailable(item.role) ? '' : ' sealed');
    art.append(rolePortrait(item.role));
    return art;
  }
  const img=document.createElement('img');
  img.src='assets/study-'+item.id+'.webp';img.alt='';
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
  document.getElementById('vault-gold').textContent=academyProfile.gold;
  const scroll=studyList.scrollTop;
  studyList.replaceChildren(...academyItems.map(item=>{
    const tile=document.createElement('button'),art=document.createElement('span'),name=document.createElement('strong');
    const state=academyState(item);
    tile.className='academy-tile';tile.dataset.item=item.id;
    tile.setAttribute('aria-haspopup','dialog');
    tile.setAttribute('aria-label',[item.name,item.cost+' 金幣',state,'查看詳情'].filter(Boolean).join(' · '));
    art.className='catalog-art';art.append(academyArt(item));
    if(state){
      const tick=document.createElement('b');tick.className='owned-mark';tick.textContent='✓';tick.setAttribute('aria-hidden','true');
      art.append(tick);
    }
    name.textContent=item.name;
    tile.append(art,name,goldPrice(item.cost));tile.onclick=()=>showItem(item);
    return tile;
  }));
  studyList.scrollTop=scroll;
}
function renderItem(item,message='') {
  const state=academyState(item), equip=!!item.cd && state==='已學習';
  const action=document.getElementById('detail-action');
  document.getElementById('detail-kind').textContent=item.role!==undefined ? '角色契約' : item.cd ? '固定技能 · 技 2' : '共用天賦';
  document.getElementById('detail-name').textContent=item.name;
  document.getElementById('detail-copy').textContent=item.detail;
  document.getElementById('detail-art').replaceChildren(academyArt(item));
  document.getElementById('detail-price').replaceChildren(goldPrice(item.cost));
  action.textContent=equip ? '裝備到技 2' : state || (item.role!==undefined ? '解鎖角色' : '學習');
  action.disabled=!vaultReadable || (state ? !equip : academyProfile.gold<item.cost);
  const shortage=!state && vaultReadable && academyProfile.gold<item.cost;
  document.getElementById('detail-status').textContent=message || (shortage ? '金庫尚欠 '+(item.cost-academyProfile.gold)+' 金' : '');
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
  document.getElementById('carry-percent').textContent=carryPercent+'%';
  vaultReadable=false;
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
  } else studyList.firstElementChild?.focus();
}

function navigateAcademy(dx,dy) {
  const close=academyDialog.querySelector('form button');
  const tiles=[...studyList.children], index=tiles.indexOf(document.activeElement);
  if(!tiles.length)return;
  if(index<0){tiles[0].focus();return;}
  if(dy<0 && index<6) {close.focus();return;}
  const next=dy ? Math.min(tiles.length-1,index+dy*6) : index+dx;
  if(next>=0 && next<tiles.length)tiles[next].focus();
}
academyDialog.addEventListener('keydown',event=>{
  const steps={ArrowLeft:[-1,0],ArrowRight:[1,0],ArrowUp:[0,-1],ArrowDown:[0,1]};
  if(steps[event.key] && !detailDialog.open){event.preventDefault();navigateAcademy(...steps[event.key]);}
});

function applyStudies() {
  const owned=academyProfile.owned;
  if(owned.includes('stride')) game.player.speed*=1.07;
  if(owned.includes('mana')){game.player.maxMana++;game.player.mana++;}
  if(owned.includes('masonry')) game.gateRepair+=2;
  game.extraSkill=studies.find(item=>item.cd && item.id===academyProfile.equipped);
  game.extraReady=0;
}

function useExtraSkill() {
  if(mode!=='playing' || orientationBlocked || !game.extraSkill || game.extraReady>game.time) return;
  if (castStillCooling()) return;
  startCastRecovery();
  const {player,extraSkill}=game;
  if(extraSkill.id==='ward'){
    player.invulnerable=Math.max(player.invulnerable,2);
    game.wardUntil=game.time+2;
    addSparks(player.x,player.y,'#ffdfa0',18,'star');
  } else {
    for(const enemy of game.enemies){
      if(enemy.hp<=0 || distance(player,enemy)>250)continue;
      enemy.rootUntil=Math.max(enemy.rootUntil || 0,game.time+2);
      addSparks(enemy.x,enemy.y,'#a8e4ff',6,'shard');
    }
    game.frostPulse=game.time;
    game.frostOrigin={x:player.x,y:player.y};
  }
  game.extraStarted=game.time;
  game.extraReady=game.time+extraSkill.cd*game.siege.skillCooldownScale;
  showNotice(extraSkill.name);soundscape.play('cast',extraSkill.id==='ward'?2:1);refreshHud();
}
