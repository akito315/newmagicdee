'use strict';

const carryPercent = 20;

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
    const request=indexedDB.open('newmagicdee-academy',1);
    request.onupgradeneeded=()=>request.result.createObjectStore('vault');
    request.onsuccess=()=>resolve(request.result);
    request.onerror=()=>reject(request.error);
  }).catch(error=>{vaultConnection=null;throw error;});
  return vaultConnection;
}

function initialProfile() {
  const best=[0,0,0,0];
  try {
    for(let i=0;i<best.length;i++){
      const old=JSON.parse(localStorage.getItem('newmagicdee.honours.'+i));
      if(Number.isInteger(old?.best)) best[i]=Math.max(0,Math.min(20,old.best));
    }
  } catch {}
  return {gold:0,owned:[],equipped:null,best};
}

// The receipt and gold balance commit together. Read-modify-write purchases also serialize across tabs.
async function vaultAction(action={}) {
  const db=await openVault();
  return new Promise((resolve,reject)=>{
    const tx=db.transaction('vault',action.run || action.study ? 'readwrite' : 'readonly');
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

function renderAcademy(message='') {
  const list=document.getElementById('study-list');
  document.getElementById('vault-balance').textContent='金庫　'+academyProfile.gold+' 金幣';
  document.getElementById('academy-status').textContent=message;
  const focusId=document.activeElement?.dataset.study;
  list.replaceChildren();
  for(const item of studies){
    const owned=academyProfile.owned.includes(item.id);
    const equipped=item.id===academyProfile.equipped;
    const row=document.createElement('article'),detail=document.createElement('div');
    const name=document.createElement('strong'),description=document.createElement('small');
    name.textContent=item.name;description.textContent=item.detail;
    detail.append(name,description);
    const button=document.createElement('button');
    button.dataset.study=item.id;
    button.textContent=equipped ? '已裝備' : owned ? (item.cd ? '裝備' : '已學習') : item.cost+' 金幣';
    button.disabled=owned ? !item.cd || equipped : academyProfile.gold<item.cost;
    button.setAttribute('aria-label',item.name+' · '+button.textContent);
    button.onclick=async()=>{
      button.disabled=true;
      try {renderAcademy(await vaultAction({study:item,equip:owned}));}
      catch {renderAcademy('儲存失敗，請重試');}
    };
    const icon=document.createElement('img');
    icon.src='assets/study-'+item.id+'.webp';
    icon.alt='';
    row.dataset.kind=item.cd ? 'skill' : 'talent';
    row.classList.toggle('equipped',equipped);
    row.append(icon,detail,button);
    list.append(row);
  }
  if(focusId){
    const next=list.querySelector('[data-study="'+focusId+'"]:enabled') || list.querySelector('button:enabled') || document.querySelector('#academy form button');
    next.focus();
  }
}

async function showAcademy() {
  const dialog=document.getElementById('academy');
  if(dialog.open)return;
  document.getElementById('carry-percent').textContent=carryPercent+'%';
  dialog.showModal();
  try {await vaultAction();renderAcademy();}
  catch {document.getElementById('study-list').replaceChildren();document.getElementById('academy-status').textContent='無法讀取本機金庫，請重開天賦與技能。';}
}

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
