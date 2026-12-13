'use strict';

const guidePanel=byId('hud-guide');
const guideButtons=[...document.querySelectorAll('[data-guide]')];
const handGuide={
  'find-hand':['找牌型','找出目前夠 MP 施放嘅合法組合，再撳可換另一組。','C／按右搖桿 R3 · 揀好後仍可自行瞄準。'],
  'cancel-hand':['取消牌型','清空已選手牌，收起手牌準星。','X／手柄右方鍵 · 保留手牌同 MP。'],
  'assist-cast':['一鍵出牌','優先施放你揀嘅牌。未揀時按敵陣揀牌，大群壓城時優先全場技，瞄準最近敵人。','F／手柄 L2 · 可在設定關閉一鍵出牌。']
};
let guideOwner=null,guideInput='',guidePress=null,guideHover=null,guideTimer=0,swallowClick=null;
let padGuideDirection=0;
let towerHold=null;
const towerHoldMs=380;

// Release deploys only for a short tap. Inspection never calls beginClone.
function holdTower(input,id=null){
  if(towerHold || mode!=='playing' || game.transition)return;
  resetHudGuide();
  const hold=towerHold={input,id,started:performance.now(),viewing:false};
  hold.timer=setTimeout(()=>{
    if(towerHold!==hold||game.transition)return;
    hold.viewing=true;openGuide(fixedSkillButton,'range');
  },towerHoldMs);
}
function releaseTower(input,cancel=false){
  const hold=towerHold;
  if(!hold||hold.input!==input)return;
  clearTimeout(hold.timer);towerHold=null;
  if(guideInput==='range')closeGuide();
  if(!cancel && !hold.viewing && performance.now()-hold.started<towerHoldMs &&
    mode==='playing' && !game.transition && game.siege.role===3)beginClone();
}
function towerReadout(s){
  const spec=towerSpecs(s);
  const span=Number(towerRange().toFixed(2));
  const status=s.units.length?'場上 '+s.units.length+'／'+reserveLimit(s)+' 座':'架塔位置預覽';
  return ['固有技能 · Lv '+(s.tier+1),signatureNames[3],
    '射程 '+span+'　每 '+towerInterval(s).toFixed(2)+' 秒照射　折射 '+refractionRange()+'　耐久 '+spec.hp+
    (s.tier?'。主擊擴散 '+spec.spread+'%（半徑 '+spec.radius+'），每座塔常駐減傷 60–80%。':'。短按架塔，向敵人出牌指揮照射。Lv.2 開啟常駐力場。'),
    status+'　·　最多折射 11 次，150% 至 50%'];
}

function guideDetails(button) {
  const s=game.siege;
  if(button===fixedSkillButton){
    if(s.role===3)return towerReadout(s);
    const descriptions=[
      '分身複製召喚時嘅 HP、能力、裝備同增幅，跟你同步出牌。各自有血量，造成 90% 傷害，承受 110% 傷害。',
      '沿牆巡守 18 身位，可邊走邊射。五張牌令相應傀儡射程 450→550、攻速 +50%，持續 3 秒。城前 150 內有 5 敵自動護城。普通傀儡相距 '+fusionRange()+' 內有 '+Math.round(100*fusionChance())+'% 合擊，冷卻 '+fusionCooldown()+' 秒。主擊 150%，半徑 300 再爆 100%。',
      `每格 ${(s.trident?3:1)*s.summonFactor} 枚，蓄力最遠 400，撞雷北彈 112。每枚可爆 ${trapBlastLimit(s)} 次，連爆 150/135/120/105%。附魔蓄滿擋兩發普通彈。命中每秒最多回 ${rivalGuard.perSecond} 點盾，上限 ${rivalGuard.maxPercent}% 最大 HP。血量低於 25% 虛化 ${rivalGuard.phaseSeconds} 秒，補至 6 格。`,
    ];
    return ['固有技能 · Lv '+(s.tier+1),signatureNames[s.role],descriptions[s.role],
      [button.dataset.state,button.dataset.count,button.dataset.stock,s.role===2?(s.phaseReady>game.time?'相位冷卻 '+Math.ceil(s.phaseReady-game.time)+' 秒':'相位就緒'):s.role===1?(s.protectReady>game.time?'護城冷卻 '+Math.ceil(s.protectReady-game.time)+' 秒':'護城就緒'):'',s.role===0 && s.clones.length ? '分身 HP '+s.clones.map(c=>Math.ceil(c.hp)+'/'+c.maxHp).join('、') : ''].filter(Boolean).join(s.role===2?' · ':'　·　')];
  }
  if(button.id==='extra-skill'){
    const skill=game.extraSkill;
    return skill ? ['固定技能二',skill.name,skill.detail.replace(/^技 2 · /,''),button.dataset.cooldown==='ready'?'就緒':'冷卻 '+button.querySelector('.skill-timer').textContent+' 秒'] :
      ['固定技能二','技能槽未裝備','到主畫面「天賦與技能」學習技能並裝備到技 2，可選護盾、定身、擊退、電擊或築牆。',''];
  }
  if(button.id==='third-skill' && game.projector)return ['跟班 · 技 3','元素力場','單元素牌注入，兩個不同力場交集形成進階區。','R／L1＋方向下 · 最多兩座 · 冷卻 6 秒'];
  if(button.id==='third-skill')return ['固定技能三','技能槽未開放','目前可以使用角色固有技，以及天賦學院提供嘅技 2。',''];
  return ['手牌操作',...handGuide[button.id]];
}

function positionGuide() {
  if(!guideOwner)return;
  const box=guideOwner.getBoundingClientRect(),panel=guidePanel.getBoundingClientRect(),area=guidePanel.parentElement.getBoundingClientRect();
  const anchor=box.left-area.left;
  const left=anchor>=panel.width+16? anchor-panel.width-9 : clamp(anchor+(box.width-panel.width)/2,6,area.width-panel.width-6);
  const top=anchor>=panel.width+16 ? box.top-area.top+(box.height-panel.height)/2 : box.top-area.top-panel.height-8;
  guidePanel.style.left=left+'px';
  let y=clamp(top,6,area.height-panel.height-6);
  // Keep translucent instructions away from other letters, especially when
  // a right-hand skill is inspected with a legal hand already selected.
  const prompts=['wave','field-state','selection','training','notice'];
  for(const id of prompts){
    const node=byId(id);
    if(!node?.textContent)continue;
    const r=node.getBoundingClientRect();
    if(r.right<=area.left+left||r.left>=area.left+left+panel.width)continue;
    if(r.bottom<=area.top+y||r.top>=area.top+y+panel.height)continue;
    const below=r.bottom-area.top+6;
    if(below+panel.height<=area.height-6)y=below;
  }
  guidePanel.style.top=y+'px';
}
function refreshGuide() {
  if(!guideOwner)return;
  const [kind,name,detail,state]=guideDetails(guideOwner);
  for(const [id,copy] of [['guide-kind',kind],['guide-name',name],['guide-effect',detail],['guide-state',state]]){
    const part=byId(id);if(part.textContent!==copy)part.textContent=copy;
  }
  positionGuide();
}
function closeGuide() {
  guideOwner?.classList.remove('inspected');
  guideOwner?.removeAttribute('aria-describedby');
  guideOwner=null;guideInput='';guidePanel.hidden=true;
}
function openGuide(button,input) {
  if(mode!=='playing' || orientationBlocked || !button.offsetWidth)return;
  closeGuide();
  guideOwner=button;guideInput=input;
  button.classList.add('inspected');
  button.setAttribute('aria-describedby','hud-guide');
  const icon=byId('guide-icon'),face=button.querySelector('.skill-face'),img=button.querySelector('img');
  icon.style.backgroundImage=face?getComputedStyle(face).backgroundImage:img?'url("'+img.src+'")':'none';
  icon.style.backgroundSize=face?getComputedStyle(face).backgroundSize:'contain';
  icon.style.backgroundPosition=face?getComputedStyle(face).backgroundPosition:'center';
  icon.textContent=icon.style.backgroundImage==='none'?'◇':'';
  guidePanel.style.setProperty('--guide-color',getComputedStyle(button).getPropertyValue('--skill-accent').trim()||'#d9bc85');
  guidePanel.hidden=false;refreshGuide();
}
function resetHudGuide() {
  if(towerHold)releaseTower(towerHold.input,true);
  clearTimeout(guideTimer);guideHover=null;guidePress=null;padGuideDirection=0;
  closeGuide();
}

function guideAt(event) {
  const button=event.target.closest?.('[data-guide]');
  if(button)return button;
  // Disabled native buttons remain inspectable via their containing control strip.
  if(!event.target.closest?.('#skills,#hand-top'))return null;
  return guideButtons.find(b=>b.disabled && b.offsetWidth && overElement(event,b)) || null;
}
document.addEventListener('pointerdown',event=>{
  if(mode!=='playing' || orientationBlocked || event.button!==0)return;
  const button=guideAt(event);
  if(button===fixedSkillButton && game.siege.role===3){
    event.preventDefault();event.stopImmediatePropagation();
    if(!towerHold){
      holdTower('pointer',event.pointerId);
      button.setPointerCapture(event.pointerId);
    }
    return;
  }
  if(towerHold)return;
  if(event.pointerType==='touch' && guidePress && event.pointerId!==guidePress.id)return;
  clearTimeout(guideTimer);guideHover=null;swallowClick=null;closeGuide();
  if(event.pointerType!=='touch' || !button)return;
  if(button===fixedSkillButton && game.siege.role===2)return;
  guidePress={id:event.pointerId,button,x:event.clientX,y:event.clientY,inspecting:false};
  guideTimer=setTimeout(()=>{
    if(!guidePress || mode!=='playing' || orientationBlocked)return;
    guidePress.inspecting=true;
    if(assistPointer===guidePress.id)assistPointer=null;
    openGuide(button,'touch');
  },440);
},true);
document.addEventListener('pointermove',event=>{
  if(mode!=='playing' || orientationBlocked)return;
  if(towerHold){
    if(towerHold.id===event.pointerId && !overElement(event,fixedSkillButton))releaseTower('pointer',true);
    return;
  }
  if(event.pointerType==='touch'){
    if(guidePress?.id!==event.pointerId)return;
    if(guidePress.inspecting && (wallAim?.pointer===event.pointerId || thumbAim?.placing && thumbAim.id===event.pointerId) &&
        Math.hypot(event.clientX-guidePress.x,event.clientY-guidePress.y)>=(thumbAim?.placing ? 10 : 5)){
      closeGuide();guidePress=null;return;
    }
    if(guidePress.inspecting){
      if(!overElement(event,guidePress.button))closeGuide();
      event.stopPropagation();return;
    }
    if(Math.hypot(event.clientX-guidePress.x,event.clientY-guidePress.y)>=(thumbAim?.placing ? 10 : 5)){
      clearTimeout(guideTimer);guidePress=null;
    }
    return;
  }
  if(event.buttons || pointer || thumbAim || padAim || event.pointerType!=='mouse')return;
  const button=guideAt(event);
  if(button===guideHover)return;
  clearTimeout(guideTimer);guideHover=button;closeGuide();
  if(button)guideTimer=setTimeout(()=>openGuide(button,'mouse'),220);
},true);
document.addEventListener('pointerout',event=>{
  if(event.pointerType==='mouse' && guideHover && !guideHover.contains(event.relatedTarget)){
    clearTimeout(guideTimer);guideHover=null;if(guideInput==='mouse')closeGuide();
  }
},true);
for(const type of ['pointerup','pointercancel']){
  document.addEventListener(type,event=>{
    if(towerHold?.id===event.pointerId){
      event.preventDefault();event.stopImmediatePropagation();
      releaseTower('pointer',type!=='pointerup' || !overElement(event,fixedSkillButton));
      return;
    }
    if(guidePress?.id!==event.pointerId)return;
    clearTimeout(guideTimer);
    if(guidePress.inspecting){
      swallowClick=guidePress.button;
      if(wallAim?.pointer===event.pointerId)wallAim=null;
      if(thumbAim?.placing && thumbAim.id===event.pointerId)clearThumbAim();
      event.preventDefault();event.stopImmediatePropagation();closeGuide();
    }
    guidePress=null;
  },true);
}
stage.addEventListener('click',event=>{
  if(swallowClick && guideAt(event)===swallowClick && event.detail!==0){
    event.preventDefault();event.stopImmediatePropagation();swallowClick=null;
  }
},true);
stage.addEventListener('contextmenu',event=>{
  if(towerHold || guidePress || guideAt(event)){event.preventDefault();event.stopImmediatePropagation();}
},true);
let keyboardGuideFocus=false;
document.addEventListener('keydown',()=>{keyboardGuideFocus=true;},true);
document.addEventListener('pointerdown',()=>{keyboardGuideFocus=false;},true);
window.addEventListener('lostpointercapture',event=>{
  if(towerHold?.id===event.pointerId)releaseTower('pointer',true);
  if(guidePress?.id===event.pointerId){clearTimeout(guideTimer);guidePress=null;closeGuide();}
},true);
stage.addEventListener('focusin',event=>{
  if(keyboardGuideFocus && event.target.matches('[data-guide]:focus-visible') && (guideInput!=='touch' && !guidePress))openGuide(event.target,'keyboard');
});
stage.addEventListener('focusout',()=>{if(guideInput==='keyboard')closeGuide();});
window.addEventListener('blur',resetHudGuide);
document.addEventListener('visibilitychange',()=>{if(document.hidden)resetHudGuide();});
new ResizeObserver(positionGuide).observe(guidePanel.parentElement);

function pollGuidePad(pressed,right,left) {
  if(pressed(3) && !padAim && !pointer && !thumbAim && !game.siege.placing){
    if(guideInput==='pad')resetHudGuide();
    else openGuide(fixedSkillButton,'pad');
    padMove=left;
    return true;
  }
  if(guideInput!=='pad')return false;
  padMove=left;
  if(pressed(0)||pressed(1)){resetHudGuide();return true;}
  if(pressed(9)){resetHudGuide();pause();return true;}
  const axis=Math.abs(right.x)>Math.abs(right.y)?right.x:right.y;
  const direction=Math.abs(axis)>.55?Math.sign(axis):0;
  const step=pressed(15)||pressed(13)?1:pressed(14)||pressed(12)?-1:direction!==padGuideDirection?direction:0;
  padGuideDirection=direction;
  if(step){
    const buttonsInView=guideButtons.filter(button=>button.offsetWidth);
    const next=(buttonsInView.indexOf(guideOwner)+step+buttonsInView.length)%buttonsInView.length;
    openGuide(buttonsInView[next],'pad');
  }
  return true;
}
