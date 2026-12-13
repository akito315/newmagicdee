'use strict';

const signatureNames = ['幻影分身','傀儡巡守','元素地雷','元素箭塔'];

function cooldownLabel(seconds) {
  return seconds >= 1 ? String(Math.ceil(seconds)) : (Math.ceil(seconds * 10) / 10).toFixed(1);
}

function skillDial(button, remaining, total, shared) {
  const personal = remaining > 0 && remaining >= shared;
  const time = personal ? remaining : shared;
  const fraction = time > 0 ? time / (personal ? total : globalCastMs/1000) : 0;
  button.style.setProperty('--sweep', Math.min(360, Math.max(0,fraction*360)).toFixed(1)+'deg');
  button.dataset.cooldown = time <= 0 ? 'ready' : personal ? 'skill' : 'shared';
  button.querySelector('.skill-timer').textContent = time > 0 ? cooldownLabel(time) : '';
  return time;
}

function refreshSkillHud(s, shared) {
  const first = fixedSkillButton, second = byId('extra-skill');
  const passive = s.role === 1, charged = s.role >= 2;
  const capacity = charged ? (s.deployCharges>chargeCapacity(s)?6:chargeCapacity(s)) : 0;
  const charges = charged ? s.deployCharges : 0;
  const recharge = Math.max(0,s.cloneReady-game.time);
  const total = s.cloneReady-s.skillStartedAt;
  const remaining = passive || (charged && charges>0) ? 0 : recharge;
  first.dataset.role = s.role;
  const ranked=game.time-(s.rankGlowAt ?? -5)<1.5;
  first.classList.toggle('ranked',ranked);
  first.querySelector('.rank-flare').textContent=ranked ? 'Lv '+(s.tier+1) : '';
  first.classList.toggle('armed',s.placing);
  first.classList.toggle('passive',passive);
  first.classList.toggle('charged',charged);
  const visibleCd = skillDial(first,remaining,total,passive ? 0 : shared);
  const badge = first.querySelector('.skill-mark');
  badge.textContent = passive ? 'AUTO' : charged ? String(charges) : '';
  const pips = first.querySelector('.skill-pips');
  if (pips.childElementCount !== capacity) {
    pips.replaceChildren(...Array.from({length:capacity},()=>document.createElement('i')));
  }
  // A partially refilled pip shows time to the next charge even while the skill is usable.
  const nextFraction = total > 0 ? Math.max(0, Math.min(1, 1-recharge/total)) : 0;
  for (let i=0;i<capacity;i++) {
    const pip=pips.children[i];
    const fraction=i<charges ? 1 : i===charges ? nextFraction : 0;
    pip.style.setProperty('--fill',(100*fraction).toFixed(1)+'%');
    pip.classList.toggle('filled',i<charges);
    pip.classList.toggle('phase-pip',i>=chargeCapacity(s));
  }
  let count = '';
  if (passive) count = '傀儡 '+s.units.length+'/'+reserveLimit(s);
  if (s.role===2) count = '場上 '+s.units.length;
  if (s.role===3) count = '場上 '+s.units.length+'/'+reserveLimit(s);
  if (s.role===0) count = '場上 '+s.clones.length+' 個分身 · 每次召喚 '+clonesPerCast(s)+' 個';
  if (count) first.dataset.count=count; else delete first.dataset.count;
  const stock=charged ? (s.role===2 ? '充能 ' : '備用 ')+charges+'/'+capacity : '';
  if (charged) first.dataset.stock=stock; else delete first.dataset.stock;
  const state = passive ? '自動巡守' : s.placing ? (s.role===2?'蓄力中':'選擇部署位置') : visibleCd>0 ? '冷卻 '+cooldownLabel(visibleCd)+' 秒' : '就緒';
  const label = [signatureNames[s.role],state,count,stock].filter(Boolean).join(' · ');
  first.setAttribute('aria-label',label);
  first.dataset.state=state;

  const skill=game.extraSkill;
  const left=skill ? Math.max(0,game.extraReady-game.time) : 0;
  second.dataset.skillId=skill?.id || 'locked';
  second.disabled=!skill || left>0;
  const cd=skillDial(second,left,left>0 ? game.extraReady-game.extraStarted : 0,skill ? shared : 0);
  second.querySelector('.skill-mark').textContent='';
  const extraLabel=skill ? skill.name+(cd>0 ? ' · 冷卻 '+cooldownLabel(cd)+' 秒' : ' · 就緒')+' [E／手柄下方鍵]' : '到主畫面解鎖技 2';
  second.setAttribute('aria-label',extraLabel);
}
