'use strict';

const byId = id => document.getElementById(id);
const stage = byId('stage');
const canvas = byId('world');
const ctx = canvas.getContext('2d');
const handElement = byId('hand');
const fixedSkillButton = byId('clone');
const ghosts = byId('ghosts');
const apprentice = new Image();
apprentice.src = 'assets/apprentice-eight.webp';
const heroArtNames = ['apprentice', 'puppeteer', 'trap-mage', 'artificer'];
const conductorArt = new Image();
conductorArt.src = 'assets/puppeteer-conduct.webp';
const conductorHands = [[43,91,116,92],[44,86,122,89],[92,94,121,82],[62,92,122,86],[61,89,118,90],[37,86,97,92],[39,82,68,94],[38,89,116,86]];
function conductorPose(player,time) {
  const dir=player.moving && time-(player.castAt??-1)>.36 ? player.walkFacing ?? player.facing : player.facing;
  const age=time-(player.castAt??-1);
  const accent=age>=0&&age<.36 ? 4*Math.sin(Math.PI*age/.36)**2:0;
  const phase=Math.floor(time*9+accent)%12;
  return {dir,phase};
}
const heroStrides = [];
const heroSprites = heroArtNames.map(name => {
  const sprite = new Image();
  sprite.src = 'assets/' + name + '-action.webp' + (name === 'trap-mage' ? '?v=0.2o' : '');
  return sprite;
});
function strideArt(role) {
  if (!heroStrides[role]) {
    const image = new Image();
    image.src = 'assets/' + heroArtNames[role] + '-stride.webp';
    heroStrides[role] = image;
  }
  return heroStrides[role];
}
const W = canvas.width;
const H = canvas.height;
let LEFT=W*.1, RIGHT=W*.9;
const baseWallTop=493, baseWallBottom=605;
const baseWalkway=baseWallBottom-baseWallTop;
const wallShift=baseWalkway*.15;
const WALL_TOP=baseWallTop+wallShift;
const WALL_BOTTOM=WALL_TOP+baseWalkway*1.125;
// The front parapet is in the terrain artwork, above the walkable surface.
// Only map-wide spell layers use this limit. It never changes hit testing.
const MAP_FX_EDGE=Math.floor(WALL_TOP-34);
function overField(draw,item,time){
  ctx.save();ctx.beginPath();ctx.rect(viewLeft,0,viewSpan,MAP_FX_EDGE);ctx.clip();
  draw(item,time);
  ctx.restore();
}
const walkableWall = {left: LEFT + 24, right: RIGHT - 24, top: WALL_TOP + 18, bottom: WALL_BOTTOM - 14};
const CAST_LIMIT = 685;
const TAU = Math.PI * 2;
const clamp = (n, min, max) => Math.min(max, Math.max(min, n));
const distance = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
const random = (min, max) => min + runRandom() * (max - min);

const elements = [
  { name: '火', ink: '#ad301d', light: '#ff8b54' },
  { name: '水', ink: '#22608f', light: '#69caff' },
  { name: '土', ink: '#725024', light: '#edc180' },
  { name: '風', ink: '#216751', light: '#a1f2cf' },
];

// Indexed by the attacking element. Fire beats wind, water beats fire, and so on.
const strongAgainst = [3, 0, 1, 2];
const weaknessOf = element => strongAgainst.indexOf(element);
const affinityStep=.5;
function affinityFor(attack, target) {
  if(target && typeof target==='object'){
    const scale=attack===2 && airborne(target)?2:1;
    return scale*(1+affinityFor(attack,target.element))-1;
  }
  if (strongAgainst[attack] === target) return affinityStep;
  if (strongAgainst[target] === attack) return -affinityStep;
  return 0;
}

function spellAffinity(weights, target) {
  const total=weights.reduce((sum,w)=>sum+w,0);
  if(total && target && typeof target==="object")return weights.reduce((sum,w,i)=>sum+w*(1+affinityFor(i,target)),0)/total;
  return total ? 1 + affinityStep*(weights[weaknessOf(target)]-weights[strongAgainst[target]])/total : 1;
}

// TEST: shape, cost, reach, radius or beam half-width, damage, pulse count.
const spells = {
  single:   { name: '單張',   cost: 1, shape: 'line', reach: 370, size: 20, power: 22, pulses: 1 },
  pair:     { name: '一對',  cost: 2, shape: 'line', reach: 365, size: 42, power: 24, pulses: 2 },
  triple:   { name: '三條',   cost: 2, shape: 'rays', reach: 405, size: 14, power: 22, pulses: 3 },
  straight: { name: '蛇',     cost: 3, shape: 'snake', reach: 500, size: 38, power: 41, pulses: 2 },
  flush:    { name: '同花',   cost: 3, shape: 'area', reach: 425, size: 116, power: 31, pulses: 3 },
  house:    { name: '骷髏',   cost: 3, shape: 'cone', reach: 470, size: .56, power: 41, pulses: 3 },
  four:     { name: '四條',   cost: 4, shape: 'sweep', reach: 465, size: 128, power: 52, pulses: 3 },
  royal:    { name: '同花順', cost: 5, shape: 'global', reach: 500, size: 0, power: 63, pulses: 4 },
};
const waves = Array.from({ length: 60 }, (_, index) => {
  const number = index + 1;
  if(number>40)return frontierWave(number);
  return {
    count: 16 + index * 3, rareAt: index === 0 ? 6 : 7,
    delay: index === 0 ? 1.7 : Math.max(.52, 1.47 - index * .055),
    speed: [18 + Math.min(16, index * 1.35), 24 + Math.min(22, index * 1.8)],
    kind: number % 10 === 0 ? 'boss' : number % 5 === 0 ? 'captain' : 'normal',
  };
});
const rarities = [
  ['普通', '#cbd3cf'], ['精良', '#92eab2'], ['稀有', '#8dcfff'], ['史詩', '#d8a7ff'], ['傳說', '#ffd28e'],
];
const rarityWeights = {
  level: [30, 30, 20, 15, 5],
  captain: [10, 25, 30, 25, 10],
  rare: [5, 20, 30, 30, 15],
  boss: [0, 0, 30, 45, 25],
};
const rewardSources = { opening:'開局', milestone:'固定技能強化門檻', level: '升級', captain: '擊倒小王', rare: '擊倒稀有怪', boss: '擊倒 Boss' };

const keys = new Set();
let game;
// One serializable PRNG per run. Drawing and audio use their own randomness.
function runRandom(){
  if(!game || game.randomState==null)return Math.random();
  let x=game.randomState;
  x^=x<<13;x^=x>>>17;x^=x<<5;
  return (game.randomState=x>>>0)/4294967296;
}
let mode = 'title';
watchIngress();
new ResizeObserver(()=>resizeBattlefield()).observe(stage);
window.addEventListener('resize',()=>resizeBattlefield());
resizeBattlefield();
let selected = new Set();
let legalGroups = null;
let finderGroups = null;
let allowedCards = new Set();
let selectionMana = -1;
let pointer = null;
let lastTime = performance.now();

const joystick = byId('joystick-zone');
const stickVisual = byId('joystick');
const rotateScreen = byId('rotate-screen');
const coarsePointer = matchMedia('(pointer: coarse)');
const portrait = matchMedia('(orientation: portrait)');
const matchReducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
let touchDevice = coarsePointer.matches;
let orientationBlocked = false;
let joystickPointer = null;
let joystickOrigin = null;
let touchMove = { x: 0, y: 0 };
let padMove = { x: 0, y: 0 };
const relativeAimSensitivity = .8;
let padAim = null;
let mouseAim=false, mousePosition=null;
function liveHandAim(){
  if(mouseAim)return mousePosition?pointFromEvent(mousePosition):
    {x:game.player.x,y:game.player.y-260};
  return thumbAim?.point || padAim || (pointer?.tray ? null : pointer?.point);
}
function stopMouseAim(){
  mouseAim=false;
  stage.classList.remove('mouse-aim');
}
function startMouseAim(){
  if(mouseAim || game.siege.placing || wallAim || towerHold)return;
  const spell=spells[handType(chosenCards())];
  if(!spell)return reject('請先選好合法牌型');
  if(game.player.mana<spell.cost)return reject('MP 不足');
  mouseAim=true;
  stage.classList.add('mouse-aim');
}
function trackMouse(event){
  if(event.pointerType==='mouse') mousePosition={clientX:event.clientX,clientY:event.clientY};
}
document.addEventListener('pointermove',trackMouse,true);
canvas.addEventListener('pointerdown',event=>{
  if(!mouseAim || event.pointerType!=='mouse' || event.button!==0 || mode!=='playing' ||
      orientationBlocked || game.transition || game.siege.placing || wallAim || pointer || thumbAim)return;
  event.preventDefault();
  castAt(pointFromEvent(event));
});
let thumbAim = null;
let padCursor = -1;
let handStickHeld = false;
function readHandStick(axis, available) {
  const strength = Math.max(Math.abs(axis.x), Math.abs(axis.y));
  if (strength < .28) handStickHeld = false;
  if (strength < .58 || handStickHeld) return;
  handStickHeld = true;
  if (!available || !game?.hand.length) return;
  if (Math.abs(axis.x) > Math.abs(axis.y)) {
    const step = Math.sign(axis.x);
    padCursor = padCursor < 0 ? (step > 0 ? 0 : game.hand.length - 1) :
      (padCursor + step + game.hand.length) % game.hand.length;
  } else {
    padCursor = Math.max(0,padCursor);
    const id = game.hand[padCursor].id;
    if (selected.has(id) !== (axis.y < 0)) changeSelection(id);
  }
  refreshSelection();
}
let padId = null;
let previousButtons = [];
let padActive = false;

function clearJoystick() {
  const id = joystickPointer;
  joystickPointer = null;
  joystickOrigin = null;
  if (id !== null && joystick.hasPointerCapture(id)) joystick.releasePointerCapture(id);
  touchMove = { x: 0, y: 0 };
  stickVisual.classList.remove('active');
}

function syncOrientation() {
  document.documentElement.classList.toggle('touch-device', touchDevice);
  const blocked = touchDevice && portrait.matches;
  if (blocked === orientationBlocked) return;
  orientationBlocked = blocked;
  syncTitleFilm();
  syncPlayClock();
  rotateScreen.hidden = !blocked;
  stage.inert = blocked;
  if (blocked) {
    if(typeof resetHudGuide==='function')resetHudGuide();
    stage.classList.remove('card-focus');
    if (trialDialog.open) trialDialog.close();
    if (settingsDialog.open) settingsDialog.close();
    if (bestiary.open) bestiary.close();
    if (detailDialog.open) detailDialog.close();
    if (academyDialog.open) academyDialog.close();
    if (game) game.siege.placing=false;
    clearPointer();
    clearThumbAim();
    clearJoystick();
    keys.clear();
    padAim = null;
  }
  soundscape.quiet(blocked || mode !== 'playing');
}

function updateJoystick(event) {
  const radius = stickVisual.offsetWidth * .34;
  const x = (event.clientX - joystickOrigin.x) / radius;
  const y = (event.clientY - joystickOrigin.y) / radius;
  touchMove = stick(x, y, .10);
  stickVisual.style.setProperty('--stick-x', touchMove.x * radius + 'px');
  stickVisual.style.setProperty('--stick-y', touchMove.y * radius + 'px');
}

function useGamepad(active) {
  if (padActive === active) return;
  if(active && guideInput && guideInput!=='pad' && guideInput!=='range')resetHudGuide();
  if(active)stopMouseAim();
  padActive = active;
  stage.classList.toggle('using-gamepad', active);
  if (game) refreshSelection();
}

coarsePointer.addEventListener('change', () => {
  touchDevice = coarsePointer.matches;
  syncOrientation();
});
portrait.addEventListener('change', syncOrientation);
document.addEventListener('pointerdown', event => {
  trackMouse(event);
  if(event.target!==canvas || event.pointerType!=='mouse')stopMouseAim();
  if (event.pointerType === 'touch' && !touchDevice) {
    touchDevice = true;
    syncOrientation();
  }
  padAim = null;
  useGamepad(false);
}, true);

for (const name of ['gesturestart', 'gesturechange', 'dblclick']) {
  document.addEventListener(name, event => {
    if (touchDevice && event.cancelable) event.preventDefault();
  }, { passive: false });
}

joystick.addEventListener('pointerdown', event => {
  if (orientationBlocked || mode !== 'playing' || event.button !== 0 || joystickPointer !== null) return;
  joystickPointer = event.pointerId;
  joystickOrigin = { x: event.clientX, y: event.clientY };
  const bounds = joystick.getBoundingClientRect();
  stickVisual.style.left = (joystickOrigin.x - bounds.left) + 'px';
  stickVisual.style.top = (joystickOrigin.y - bounds.top) + 'px';
  stickVisual.classList.add('active');
  joystick.setPointerCapture(event.pointerId);
  updateJoystick(event);
});
joystick.addEventListener('pointermove', event => {
  if (event.pointerId === joystickPointer) updateJoystick(event);
});
for (const name of ['pointerup', 'pointercancel', 'lostpointercapture']) {
  joystick.addEventListener(name, event => {
    if (event.pointerId === joystickPointer) clearJoystick();
  });
}

function stick(x = 0, y = 0, deadzone = .19) {
  const length = Math.hypot(x, y);
  const strength = clamp((length - deadzone) / (1 - deadzone), 0, 1);
  return length > deadzone ? { x: x / length * strength, y: y / length * strength } : { x: 0, y: 0 };
}

const cancelHandButton = byId('cancel-hand');
const findHandButton = byId('find-hand');
const focusSetting = byId('focus-mode');
focusSetting.onchange = () => {
  try { localStorage.setItem('newmagicdee.cardFocus', focusSetting.checked ? 'on' : 'off'); } catch {}
};
const assistSetting = byId('assist-mode');
const assistButton = byId('assist-cast');
const settingsDialog = byId('settings');
const bestiary = byId('bestiary');
let speciesIndex = 0;
function displaySpecies(index) {
  speciesIndex = (index + enemySpecies.length) % enemySpecies.length;
  const species = enemySpecies[speciesIndex];
  const own = elements[species.element], weak = elements[weaknessOf(species.element)];
  byId('enemy-name').textContent = species.name;
  byId('enemy-rank').textContent = species.rank;
  byId('enemy-tactics').textContent = species.tactics;
  byId('enemy-element').textContent = own.name;
  byId('enemy-element').style.color = own.light;
  byId('enemy-weakness').textContent = weak.name+' · 150%';
  const resist=elements[strongAgainst[species.element]];
  byId('enemy-resist').textContent=resist.name+' · 50%';
  byId('enemy-resist').style.color=resist.light;
  byId('enemy-weakness').style.color = weak.light;
  const portrait=byId('enemy-portrait');
  portrait.style.backgroundSize=speciesIndex>=14?'400% 300%':'';
  if(isWinged(speciesIndex))byId('enemy-tactics').textContent+=' 飛行中越障、免緩速、其餘控制減半。土傷先加倍，電擊可擊落暈眩。';
  portrait.style.animation=speciesIndex>=6?'none':'';
  portrait.style.backgroundPosition=speciesIndex>=14?((speciesIndex-14)%4*100/3)+'% '+(Math.floor((speciesIndex-14)%12/4)*50)+'%':speciesIndex>=6?((speciesIndex-6)%4*100/3)+'% '+(speciesIndex>=10?100:0)+'%':'';
  byId('enemy-portrait').style.backgroundImage = 'url("' + enemyModels[speciesIndex].src + '")';
  bestiary.style.setProperty('--enemy-color', own.light);
  byId('enemy-page').textContent = (speciesIndex + 1) + ' / ' + enemySpecies.length;
}
byId('bestiary-open').onclick = () => { displaySpecies(speciesIndex); bestiary.showModal(); };
byId('prev-enemy').onclick = () => displaySpecies(speciesIndex - 1);
byId('next-enemy').onclick = () => displaySpecies(speciesIndex + 1);
bestiary.addEventListener('keydown', event => {
  if(event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return;
  event.preventDefault();
  displaySpecies(speciesIndex + (event.key === 'ArrowLeft' ? -1 : 1));
});
const settingsButton = byId('settings-open');
const trialDialog=byId('test-gate');
const trialEntry=byId('test-entry');
const walletTarget=byId('wallet-target'),walletAmount=byId('wallet-amount'),walletApply=byId('wallet-apply');
async function loadTrialBalance(){
  if(!trialActive)return;
  const target=walletTarget.value;
  walletApply.disabled=true;walletAmount.value='';
  byId('wallet-status').textContent='';
  try{
    if(target==='vault')await vaultAction();
    if(target!==walletTarget.value)return;
    walletAmount.value=String(target==='vault' ? academyProfile.gold : game.gold);
    walletApply.disabled=false;
  }catch{byId('wallet-status').textContent='讀取失敗，請重開設定';}
}
walletTarget.onchange=loadTrialBalance;
walletApply.onclick=async()=>{
  if(!trialActive || walletApply.disabled)return;
  const text=walletAmount.value.trim(), value=Number(text);
  if(!/^\d+$/.test(text) || !Number.isSafeInteger(value)){
    byId('wallet-status').textContent='請輸入有效的非負整數';return;
  }
  walletApply.disabled=true;
  try{
    if(walletTarget.value==='vault')await vaultAction({testGold:value});
    else if(mode==='paused' && game){game.gold=value;refreshHud();}
    else return;
    byId('wallet-status').textContent='已設定為 '+value+' 金';
  }catch{byId('wallet-status').textContent='未能儲存，請重試';}
  finally{walletApply.disabled=false;}
};
settingsButton.onclick=()=>{
  trialEntry.hidden=mode!=='title';
  trialEntry.textContent=trialActive ? '退出作者 Test Mode' : '作者 Test Mode';
  byId('trial-wallet').hidden=!trialActive;
  walletTarget.options[1].disabled=mode!=='paused';
  walletTarget.value=mode==='paused' ? 'run' : 'vault';
  settingsDialog.showModal();
  if(trialActive)loadTrialBalance();
};
trialEntry.onclick=()=>{
  if(mode!=='title')return;
  if(trialActive){sessionStorage.removeItem(trialSessionKey);location.reload();return;}
  byId('test-form').reset();byId('test-message').textContent='';
  trialDialog.showModal();byId('test-pin').focus();
};
byId('test-back').onclick=()=>trialDialog.close();
byId('test-form').onsubmit=async event=>{
  event.preventDefault();
  const submit=event.currentTarget.querySelector('[type=submit]');
  if(submit.disabled)return;
  submit.disabled=true;
  try{
    const input=byId('test-pin'),value=input.value;
    const proof=await trialProof(value);
    if(!trialDialog.open || input.value!==value)return;
    if(!await validTrialProof(proof)){
      byId('test-message').textContent='密碼不符，請再輸入。';input.select();input.focus();return;
    }
    sessionStorage.setItem(trialSessionKey,proof);location.reload();
  }catch{byId('test-message').textContent='瀏覽器未能啟用試玩，請使用 HTTPS 並允許分頁儲存。';}
  finally{submit.disabled=false;}
};
const titleFilm=byId('title-film');
function syncTitleFilm(){
  if(mode==='title' && byId('overlay').dataset.scene==='classic' && !document.hidden && !orientationBlocked && !matchReducedMotion.matches)titleFilm.play().catch(()=>{});
  else titleFilm.pause();
}
document.addEventListener('visibilitychange',syncTitleFilm);
document.addEventListener('pointerdown',()=>{if(titleFilm.paused && mode==='title')syncTitleFilm();});
matchReducedMotion.addEventListener('change',syncTitleFilm);
syncTitleFilm();
try {
  focusSetting.checked = localStorage.getItem('newmagicdee.cardFocus') !== 'off';
  assistSetting.checked = localStorage.getItem('newmagicdee.assistMode') === 'on';
} catch {}

let assistPointer = null;
function syncAssistMode() {
  const enabled=assistSetting.checked;
  assistButton.hidden=assistButton.parentElement.hidden=!enabled;
  assistButton.disabled=!enabled;
  byId('assist-description').hidden=!enabled;
  byId('trigger-action').textContent=enabled?'一鍵出牌':'暫停';
  if(!enabled){
    if(assistPointer!==null && assistButton.hasPointerCapture(assistPointer))assistButton.releasePointerCapture(assistPointer);
    assistPointer=null;
    if(byId('training').hasAttribute('data-lesson')){
      byId('training').replaceChildren();delete byId('training').dataset.lesson;
    }
  }
}
syncAssistMode();
assistSetting.onchange = () => {
  resetHudGuide();
  syncAssistMode();
  try { localStorage.setItem('newmagicdee.assistMode', assistSetting.checked ? 'on' : 'off'); } catch {}
};
assistButton.onpointerdown = event => {
  if (event.button !== 0 || assistPointer !== null) return;
  assistPointer = event.pointerId;
  assistButton.setPointerCapture(event.pointerId);
};
assistButton.onpointerup = event => {
  if (event.pointerId !== assistPointer) return;
  assistPointer = null;
  if (overElement(event, assistButton)) useHandShortcut();
};
assistButton.onlostpointercapture = assistButton.onpointercancel = event => {
  if (event.pointerId === assistPointer) assistPointer = null;
};
assistButton.onclick = event => { if (event.detail === 0) useHandShortcut(); };
function bindActionTap(button,act,acceptPress = () => true){
  let activeId=null;
  button.onpointerdown=event=>{
    if(event.button!==0 || activeId!==null || !acceptPress(event))return;
    activeId=event.pointerId;
    button.setPointerCapture(activeId);
  };
  button.onpointerup=event=>{
    if(event.pointerId!==activeId)return;
    activeId=null;
    if(overElement(event,button))act();
  };
  button.onpointercancel=button.onlostpointercapture=event=>{
    if(event.pointerId===activeId)activeId=null;
  };
  // Keyboard and accessibility activation have no preceding pointer release.
  button.onclick=event=>{if(event.detail===0 && !event.pointerType)act();};
}
bindActionTap(findHandButton,findHand);
bindActionTap(cancelHandButton,clearSelection);

function navigateMenu(dx, dy) {
  const buttons = [...document.querySelectorAll('#actions button:not([hidden]):not(:disabled)')];
  if(mode==='title')buttons.push(byId('scene-toggle'));
  if(mode==='roster')buttons.push(byId('roster-home'));
  const active = document.activeElement;
  if (!buttons.includes(active)) return buttons[0]?.focus();
  const origin = active.getBoundingClientRect();
  let next;
  let nearest = Infinity;
  for (const button of buttons) {
    const bounds = button.getBoundingClientRect();
    const x = bounds.left + bounds.width / 2 - origin.left - origin.width / 2;
    const y = bounds.top + bounds.height / 2 - origin.top - origin.height / 2;
    const forward = x * dx + y * dy;
    const score = forward + 3 * Math.abs(x * dy - y * dx);
    if (forward > 1 && score < nearest) {
      next = button;
      nearest = score;
    }
  }
  next?.focus();
}

function pollGamepad(dt) {
  const devices = Array.from(navigator.getGamepads?.() || []);
  const pad = devices.find(device => device?.index === padId && device.connected && device.mapping === 'standard') ||
    devices.find(device => device?.connected && device.mapping === 'standard');
  const index = pad?.index ?? null;
  if (index !== padId) {
    previousButtons = [];
    handStickHeld=false;
    padAim = null;
    padId = index;
  }
  padMove = { x: 0, y: 0 };
  if (!pad) {
    if(wallAim?.input==="pad")wallAim=null;
    if(padActive)resetHudGuide();
    useGamepad(false);
    return;
  }
  const buttons = pad.buttons.map(button => button.pressed || button.value >= .5);
  const wasPressed = previousButtons;
  previousButtons = buttons;
  const pressed = index => buttons[index] && !wasPressed[index];
  const released = index => !buttons[index] && wasPressed[index];
  if (orientationBlocked || document.hidden) return;

  const left = stick(pad.axes[0], pad.axes[1]);
  const right = stick(pad.axes[2], pad.axes[3]);
  if (buttons.some((down, index) => down && !wasPressed[index]) || left.x || left.y || right.x || right.y) useGamepad(true);

  if(mode==='playing' && (wallAim?.input==='pad' || pressed(0) && game.extraSkill?.id==='rampart')){
    padMove=left;
    if(pressed(0))beginWall('pad');
    if(pressed(1)||pressed(9))wallAim=null;
    if(wallAim)shiftWall(right.x,right.y,dt);
    if(released(0))releaseWall();
    return;
  }
  readHandStick(right, mode==='playing' && !guideOwner && !game.siege.placing && !pointer && !thumbAim && !padAim && !buttons[7] && !buttons[2] && !buttons[3]);
  if(towerHold?.input==='pad-skill'){
    padMove=left;
    if(pressed(1) || pressed(9) || game.transition)releaseTower('pad-skill',true);
    else if(released(2))releaseTower('pad-skill');
    if(!pressed(9))return;
  }
  if(mode==='playing' && pollGuidePad(pressed,right,left)) return;
  if(mode==='playing' && pressed(6)){
    padMove=left;
    if(assistSetting.checked)useHandShortcut();
    else pause();
    return;
  }
  const menuButton = pressed(9) || (mode!=='playing' && pressed(6));
  if (byId('grimoire').open && handleGrimoirePad(menuButton,pressed,right,dt)) return;
  if (detailDialog.open) {
    if(menuButton || pressed(0)) detailDialog.close();
    else if(pressed(12) || pressed(13) || pressed(14) || pressed(15)){
      const action=byId('detail-action'),close=detailDialog.querySelector('form button');
      (action.disabled || document.activeElement===action ? close : action).focus();
    } else if(pressed(1)) document.activeElement.click();
    return;
  }
  if (academyDialog.open) {
    if(menuButton || pressed(0)) academyDialog.close();
    else if(pressed(12) || pressed(13) || pressed(14) || pressed(15))
      navigateAcademy(Number(!!pressed(15))-Number(!!pressed(14)),Number(!!pressed(13))-Number(!!pressed(12)));
    else if(pressed(1)) document.activeElement.click();
    if(right.y) studyList.scrollTop+=right.y*320*dt;
    return;
  }
  if (bestiary.open) {
    if (menuButton || pressed(0)) bestiary.close();
    else if (pressed(14) || pressed(15) || pressed(1)) displaySpecies(speciesIndex + (pressed(14) ? -1 : 1));
    return;
  }
  if (trialDialog.open || settingsDialog.open) {
    const dialog=trialDialog.open ? trialDialog : settingsDialog;
    if (menuButton || pressed(0)) dialog.close();
    else if (pressed(12) || pressed(13)) {
      const controls = [...dialog.querySelectorAll('input,select,button')].filter(control => control.offsetWidth);
      const index = controls.indexOf(document.activeElement);
      controls[(index + (pressed(13) ? 1 : -1) + controls.length) % controls.length].focus();
    }
    else if(pressed(14)||pressed(15)){
      const el=document.activeElement,step=pressed(14)?-1:1;
      if(el===byId('speech-language')){
        el.selectedIndex=(el.selectedIndex+step+el.length)%el.length;
        el.dispatchEvent(new Event('change'));
      }else if(el?.type==='range'){
        el.value=clamp(+el.value+step*5,0,100);
        el.dispatchEvent(new Event('input'));
      }
    }
    else if (pressed(1)) document.activeElement.click();
    return;
  }
  if(mode==='overwrite' && pressed(0))return returnToTitle();
  if(mode==='roster' && pressed(0))return returnToTitle();
  if (mode === 'shop' && (pressed(0) || pressed(8) || menuButton)) return shopBack();
  if (mode==='leave' && (pressed(0) || menuButton)) return showPauseMenu();
  if (pressed(8) && (mode === 'playing' || mode === 'paused')) return openShop();
  if (menuButton && (mode === 'playing' || mode === 'paused')) return pause();
  if (mode !== 'playing') {
    const dx = Number(Boolean(pressed(15))) - Number(Boolean(pressed(14)));
    const dy = Number(Boolean(pressed(13))) - Number(Boolean(pressed(12)));
    if ((mode === 'win' || mode === 'lose') && right.y) byId('run-report').scrollTop += right.y*320*dt;
    if (mode === 'paused' && right.y) byId('owned-augments').scrollTop += right.y * 320 * dt;
    if (dx || dy) navigateMenu(dx, dy);
    if (pressed(0) && mode === 'paused') return pause();
    if (pressed(1)) {
      const actions = byId('actions');
      const focus = document.activeElement;
      const button = (actions.contains(focus) || (mode==='title' && focus===byId('scene-toggle')) || (mode==='roster' && focus===byId('roster-home'))) ? focus : actions.querySelector('button');
      button?.click();
    }
    return;
  }

  padMove = {
    x: left.x + Number(Boolean(buttons[15])) - Number(Boolean(buttons[14])),
    y: left.y + Number(Boolean(buttons[13])) - Number(Boolean(buttons[12])),
  };
  if(game.transition){if(pressed(0)||pressed(2))game.transition.skip=true;return;}
  if (pointer || thumbAim) return;
  if(pressed(12) && buttons[4]){padMove.y=left.y;return toggleBattleSpeed();}
  if (pressed(0) && game.extraSkill?.id!=='rampart') useExtraSkill();
  if(pressed(13) && buttons[4]){padMove.y=left.y;return deployField();}
  if (pressed(2)) game.siege.role===3 ? holdTower('pad-skill') : beginClone();
  if (game.siege.placing) {
    if (pressed(1))game.siege.placing=false;
    else if(released(2))releaseMine();
    return;
  }
  if (pressed(11) && !padAim) findHand();
  if (pressed(1)) {
    if (padAim) {
      clearSelection();
    } else clearSelection();
    return;
  }
  const step = Number(Boolean(pressed(5))) - Number(Boolean(pressed(4)));
  if (step && !padAim) {
    if (padCursor < 0) padCursor = step > 0 ? 0 : game.hand.length - 1;
    else padCursor = (padCursor + step + game.hand.length) % game.hand.length;
    refreshSelection();
  }
  if (pressed(10) && !padAim) {
    padCursor = Math.max(0, padCursor);
    changeSelection(game.hand[padCursor].id);
  }
  if (pressed(7)) {
    const spell = spells[handType(chosenCards())];
    if (!spell) return reject(selected.size ? '牌型未成立' : '右搖桿左右移，向上揀牌');
    if (spell.cost > game.player.mana) return reject('Mana 不足');
    padAim = { x: game.player.x, y: game.player.y - spell.reach * .7 };
  }
  if (!padAim) return;
  padAim.x = clamp(padAim.x + right.x * 520 * relativeAimSensitivity * dt, LEFT, RIGHT);
  padAim.y = clamp(padAim.y + right.y * 520 * relativeAimSensitivity * dt, 24, WALL_BOTTOM);
  if (released(7)) {
    const point = padAim;
    padAim = null;
    castAt(point);
  }
}

syncOrientation();

function freshDeck() {
  const cards = [];
  for (let rank = 3; rank <= 15; rank++) {
    for (let element = 0; element < 4; element++) {
      cards.push({ id: (rank - 3) * 4 + element, rank, element });
    }
  }
  shuffle(cards);
  return cards;
}

function shuffle(items) {
  for (let index = items.length - 1; index > 0; index--) {
    const other = Math.floor(runRandom() * (index + 1));
    [items[index], items[other]] = [items[other], items[index]];
  }
}

function handType(cards) {
  const count = cards.length;
  if (count === 1) return 'single';
  if (count < 2 || count > 5) return null;
  if (count < 5) {
    if (!cards.every(card => card.rank === cards[0].rank)) return null;
    return count === 2 ? 'pair' : count === 3 ? 'triple' : 'four';
  }
  const ranks = cards.map(card => card.rank).sort((a, b) => a - b);
  const sameElement = cards.every(card => card.element === cards[0].element);
  const straight = ranks[4] <= 14 && ranks.every((rank, i) => rank === ranks[0] + i);
  if (sameElement && straight) return 'royal';
  if (ranks[0] === ranks[3] || ranks[1] === ranks[4]) return 'four';
  if ((ranks[0] === ranks[2] && ranks[3] === ranks[4]) ||
      (ranks[0] === ranks[1] && ranks[2] === ranks[4])) return 'house';
  if (sameElement) return 'flush';
  return straight ? 'straight' : null;
}

// Strength is local to a legal hand. Suits affect affinity, never the numeric bonus.
function rankBonus(cards,type=handType(cards)) {
  if(!type)return 0;
  const ranks=cards.map(c=>c.rank).sort((a,b)=>a-b);
  const high=ranks.at(-1);
  if(type==='straight'||type==='royal')return .30*(high-7)/7;
  if(type==='flush'){
    // The combinatorial number system counts lower five-rank hands when
    // compared from the highest card down. Skip the eight straight flushes.
    let ordinal=0;
    for(let i=0;i<5;i++){
      let ways=1;
      for(let j=0;j<=i;j++)ways=ways*(ranks[i]-3-j)/(j+1);
      ordinal+=ways;
    }
    ordinal-=high-7;
    return .30*ordinal/1278;
  }
  // The middle card always belongs to the triplet/quad, even with a kicker.
  return .30*(ranks[Math.floor(ranks.length/2)]-3)/12;
}
function rankLabel(cards,type){
  const value=rankBonus(cards,type);
  return value?'牌力 +'+Number((100*value).toFixed(2))+'%':'牌力 +0%';
}
function rankedPower(cast,damage){
  return damage*(cast.rankFactor??1);
}


function drawHand(delay = 0) {
  selected.clear();
  padCursor = -1;
  while (game.hand.length < game.handLimit) {
    if (!game.deck.length) {
      game.deck = game.discard.splice(0);
      shuffle(game.deck);
    }
    game.hand.push(drawWeighted(game.deck));
  }
  game.hand.sort((a, b) => a.id - b.id);
  renderHand(true, delay);
}

function startGame(role = 0) {
  if (!roleAvailable(role)) return;
  strideArt(role);
  resizeBattlefield(true);
  game = {
    player: { x: W / 2, y: WALL_TOP+(WALL_BOTTOM-WALL_TOP)*60/baseWalkway, hp: 100, maxHp: 100, mana: 6, maxMana: 6, speed: 218, invulnerable: 0, facing: 0, walkPhase: 0, moving: false },
    siege: freshSiege(role), gate: 100, gateFront: [], hand: [], handLimit: 9, deck: freshDeck(), discard: [],
    hit: 0, fatigue: [0, 0, 0, 0], missTimer: 0, hurtPenalty: 0, manaTimer: 0,
    speedFactor:1, playElapsedMs:0, playStartedMs:null, castReadyMs:0, handReadyMs:0, castFeedbackUntilMs:0,
    manaRegen:0, castSpeed:0, ward:0, waveHeal:0, gateRepair:0, pickupHeal:0, time: 0, campaignLimit:waves.length, wave: 0, spawned: 0, nextSpawn: 1.4, intermission: null, defeated: 0, handsPlayed:0, damageTotals:new Map(), runId:Array.from(crypto.getRandomValues(new Uint32Array(4))).join('-'),
    devices:{levels:{},evolved:new Set(),travel:0,bountyKills:0},
    enemies: [], bullets: [], particles: [], casts: [], spellCombo: false, followUps: [], drops: [],
    xp: 0, level: 1, xpNeeded: 120, levelsSinceHandGrowth: 0,
    gold: 0, regularKillsForCoin:0, packKillsForCoin:0, shards: 0, shopStock: null, augments: [], rewards: [], rangeBonus: 0, areaBonus: 0, power: 1, hitDelay: 10,
    message: '', messageUntil: 0, impact: 0, firstCast: false,
  };
  game.randomState=crypto.getRandomValues(new Uint32Array(1))[0]||1;
  checkpoint.begin();
  prepareStrategy();
  applyStudies();
  musterPuppets();
  const skillLabel = roster[role][0] + ' · ' + kitNames[role];
  fixedSkillButton.disabled=role===1;
  fixedSkillButton.setAttribute('aria-label',skillLabel);
  ghosts.replaceChildren();
  setMode('playing');
  byId('hud').hidden = false;
  drawHand();
  soundscape.play('draw');
  showNotice('練習波 · 裂縫開啟', 2.6);
  refreshHud();
  measureIngress();
  game.rewards.push('opening');
  displayReward();
}

function stat(name, value) {
  byId(name).textContent = value;
}

function showNotice(message, seconds = 1.7) {
  game.message = message;
  game.messageUntil = game.time + seconds;
}

const multiplier = () => (10+Math.floor((game.hit+1e-9)/20)+Math.floor(game.tier.points/10))/10*(game.tier.penalty?.7:1);

function updateOrb(fill, value, maximum) {
  const fraction = clamp(value / maximum, 0, 1);
  fill.style.height = (fraction * 100) + '%';
  fill.style.setProperty('--swell', (.8 + 3 * fraction).toFixed(2) + 's');
  fill.classList.toggle('full', fraction === 1);
}

// Fade only the small part of the lower HUD covering the player's sprite.
// The mask changes paint only, so card selection and button hit areas stay put.
const lowerHud = ['vitals', 'loot'].map(byId);
function revealPlayerUnderHud() {
  const field = canvas.getBoundingClientRect();
  const scale = field.width / viewSpan;
  const radius = 38 * modelScale * scale;
  const x = field.left + (game.player.x - viewLeft) * scale;
  const y = field.top + game.player.y * scale - radius * .75;
  for (const el of lowerHud) {
    const box = el.getBoundingClientRect();
    const near = x + radius > box.left && x - radius < box.right &&
      y + radius > box.top && y - radius < box.bottom;
    el.classList.toggle('over-player', near);
    if (near) {
      el.style.setProperty('--clear-x', (x - box.left).toFixed(1) + 'px');
      el.style.setProperty('--clear-y', (y - box.top).toFixed(1) + 'px');
      el.style.setProperty('--clear-radius', radius.toFixed(1) + 'px');
    }
  }
}

// One short teaching beat per opening wave. Persist its start time with the run.
const openingLessons = [
  ['淨出單張、Pair？打法太單調，','法術傷害可能愈打愈低','！試吓換牌型！'],
  ['敵人散開？三張同點砌','三條','，分三路打！'],
  ['大軍壓城？五張同元素連號，出','同花順','轟全場！']
];
function refreshLesson(controls,notice) {
  const panel=byId('training'),wave=game.wave;
  const quiet=!notice && !selected.size && !pointer && !padAim && !thumbAim &&
    !game.siege.placing && !game.mortars.length && !game.transition && !game.intermission;
  const show=assistSetting.checked && quiet && wave<openingLessons.length && !controls && game.spawned>0 && mode==='playing' && (wave!==0 || game.time>=6);
  if(show && (game.lessonWave??-1)<wave){
    game.lessonWave=wave;
    game.lessonStart=game.time;
  }
  const age=game.time-game.lessonStart;
  if(show && game.lessonWave===wave && age<5){
    if(panel.dataset.lesson!==String(wave)){
      panel.dataset.lesson=wave;
      const [start,key,end]=openingLessons[wave],strong=document.createElement('strong');
      strong.textContent=key;panel.replaceChildren(start,strong,end);
    }
    panel.style.setProperty('--lesson-fade',matchReducedMotion.matches?1:clamp((5-age)*2,0,1));
  }else{
    delete panel.dataset.lesson;
    if(panel.textContent!==controls)panel.textContent=controls;
  }
}

function refreshHud() {
  if (!game) return;
  const { player } = game;
  showBattleSpeed();
  if (player.mana !== selectionMana) refreshSelection();
  const globalWait = castWait();
  const wait = globalWait || castWait(true);
  const handHint = byId('selection');
  handHint.hidden = game.wave !== 0 && !selected.size;
  if (wait > 0) {
    const tenths = Math.max(1, Math.ceil(wait * 10 - 1e-9));
    handHint.dataset.recovery = (globalWait ? '共用冷卻 ' : '出牌回復 ') + (tenths / 10).toFixed(1) + ' 秒';
  } else delete handHint.dataset.recovery;
  const s = game.siege;
  refreshSkillHud(s, globalWait);
  duoHud(s);
  stat('conduit-odds',biasText());
  refreshGuide();
  for (const [slot,label] of Object.entries(slotLabels)) {
    const item = s[slot], el = byId(slot+'-slot');
    el.textContent = item ? '' : {weapon:'⚔',armor:'⬡',charm:'◇'}[slot];
    setGearArt(el,item);
    if(item)delete el.dataset.ui;else el.dataset.ui=slot;
    el.title = item ? label+' · '+item.rarity+' '+gearName(item)+' · '+item.effect : label+'欄 · 空';
    el.style.color = item ? gearColors[item.rarity] : '';
    el.setAttribute('aria-label',el.title);
  }
  stat('loot-toast',s.lootUntil > game.time ? s.lootName : '');
  stat('field-state', s.fields.map(f => fieldStyles[f.kind][0] + ' ' + Math.ceil(f.end-game.time) + 's').join('　'));
  const elapsed = Math.floor(game.time);
  const wave = '第 ' + (game.wave + 1) + ' 波';
  const time = String(Math.floor(elapsed / 60)).padStart(2, '0') + ':' + String(elapsed % 60).padStart(2, '0');
  if(byId('wave-number').textContent!==wave)stat('wave-number',wave);
  if(byId('wave-clock').textContent!==time)stat('wave-clock',time);
  skipWaveButton.hidden=!trialActive;
  skipWaveButton.disabled=!canSkipWave();
  let notice = game.messageUntil > game.time ? game.message : '';
  if (playClockMs() < game.castFeedbackUntilMs) notice = '施法冷卻中';
  stat('notice', notice);
  const training = game.wave === 0 && !game.firstCast && game.time < 24 && !notice &&
    (!assistSetting.checked || game.time<12 || game.lessonWave===0 && game.time>=game.lessonStart+5);
  const tip = touchDevice && !padActive ? '砌牌後喺手牌上滑動瞄準，放手施法；快推向上自動揀敵' : padActive ? '右搖桿左右移、上揀下取消，按住 R2 瞄準' : '拖一張牌向敵人，準星變青色就放手';
  const suggestTower=towerHintActive(s) && !s.unitsPlaced && game.wave===0 && playClockMs()<12000;
  fixedSkillButton.classList.toggle('tower-hint',suggestTower);
  const deployHint=padActive ? '按 X／□／Y 在正前方架塔' : touchDevice ? '點按右側箭塔圖示，在正前方架塔' : '按 Q 在正前方架塔';
  refreshLesson(suggestTower && !notice ? deployHint+' · 箭塔可追擊多個敵人' : training ? tip : '',notice);
  if(byId('training').hasAttribute('data-lesson'))handHint.hidden=true;
  comboHud(game, multiplier(), matchReducedMotion.matches);
  stat('hp', player.hp > 0 && player.hp < 1 ? '<1' : Math.floor(player.hp + 1e-9));
  stat('mp', player.mana + '/' + player.maxMana);
  stat('level', 'Lv ' + game.level);
  stat('gate', '城門 ' + game.gate + '%');
  stat('gold', game.gold);
  updateOrb(byId('hp-fill'), player.hp, player.maxHp);
  updateOrb(byId('mp-fill'), player.mana, player.maxMana);
  revealPlayerUnderHud();
  byId('xp-fill').style.width = (100 * game.xp / game.xpNeeded) + '%';
}

const rankName = rank => ({ 11: 'J', 12: 'Q', 13: 'K', 14: 'A', 15: '2' })[rank] || String(rank);
const chosenCards = () => game.hand.filter(card => selected.has(card.id));

function applyCardArt(face,rank,element){
  face.classList.toggle('wind-tiger',element===3 && rank===15);
  face.style.backgroundPosition=((rank-3)*100/12)+'% '+(element*100/3)+'%';
}
function cardNode(card, interactive = false) {
  const element = elements[card.element];
  const node = document.createElement(interactive ? 'button' : 'span');
  node.className = 'card';
  node.style.setProperty('--element', element.ink);
  node.dataset.element = card.element;
  const rank = rankName(card.rank);
  node.innerHTML = '<span class="card-face" aria-hidden="true"><span class="card-index"><strong>' +
    rank + '</strong><i class="card-pip"></i></span></span>';
  const face=node.querySelector('.card-face');
  applyCardArt(face,card.rank,card.element);
  if (interactive) {
    node.type = 'button';
    node.dataset.card = card.id;
    node.setAttribute('aria-label', rankName(card.rank) + ' ' + element.name);
    node.title = element.name;
    if(sealFor(card)){
      const [id,name,describe]=deviceDesigns[card.element];
      const mark=augmentIcon(20+card.element);
      mark.classList.add('card-seal');
      node.querySelector('.card-index').append(mark);
      node.title=name+' · '+describe(game.devices.levels[id]);
      node.setAttribute('aria-label',rank+' '+element.name+'，'+node.title);
    }
  }
  return node;
}

// A partial straight, flush or full house stays reachable
// if a legal finishing group exists in this hand.
function listLegalGroups(hand) {
  const groups = [];
  const picked = [];
  function extend(start, mask) {
    for (let i = start; i < hand.length; i++) {
      const next = mask | (1 << i);
      picked.push(hand[i]);
      const type = handType(picked);
      if (type) groups.push({ mask: next, type, size: picked.length });
      if (picked.length < 5) extend(i + 1, next);
      picked.pop();
    }
  }
  extend(0, 0);
  // Start with the easiest multi-card suggestion. Keep single cards as a fallback.
  groups.sort((a, b) => (a.size === 1 ? 6 : a.size) - (b.size === 1 ? 6 : b.size));
  return groups;
}

// Interleave types so the first few presses showcase the patterns in this deal.
function orderFinderGroups(groups) {
  const counts = new Map();
  const rounds = [];
  for (const group of groups) {
    const round = counts.get(group.type) || 0;
    (rounds[round] ||= []).push(group);
    counts.set(group.type, round + 1);
  }
  return rounds.flat();
}

// A fresh deal only needs to know whether a single card is affordable.
function groupsForHand() {
  return legalGroups ??= listLegalGroups(game.hand);
}

function groupsForFinder() {
  return finderGroups ??= orderFinderGroups(groupsForHand());
}

function findHand() {
  if (mode !== 'playing' || game.transition || pointer || thumbAim || padAim || game.siege.placing) return;
  pickAffordableGroup();
  refreshSelection();
  soundscape.play('select');
}

// Keep the deal and finder cycle unchanged. Only rank the initial suggestion.
// Test the actual footprint once per shape. A sweep cannot rescue a wall at point blank.
function recommendedHand(groups,foes,target,preview=false) {
  if(!target)return null;
  const dense=foes.length>=8, geometry=new Map();
  const danger=dense && (preview || foes.length>=32 || foes.filter(e=>e.y>WALL_TOP-160).length>=3);
  const leader=target.boss||target.captain;
  let best=null,top=-Infinity;
  for(const group of groups){
    const {type,mask}=group,spell=spells[type];
    if(spell.cost>game.player.mana)continue;
    if(!geometry.has(type)){
      const aim=aiming(spell,target);
      geometry.set(type,aim.legal ? foes.reduce((n,e)=>n+Number(spellOverlaps(aim,e)),0) : -1);
    }
    const hits=geometry.get(type);
    if(hits<0)continue;
    // On a quiet lane a quick cast uses the existing economical order.
    // Manual find can still show stronger options before a wave closes in.
    if(!danger && !leader && hits)return group;
    const cards=game.hand.filter((_,i)=>mask&(1<<i));
    const weather=fieldType(type,cards);
    const global=!!weather || type==='royal';
    if(!global && !hits)continue;
    // Save full fields for a real surge. A quiet lane favours affordable,
    // focused casts. Let players choose when to overlap ongoing weather.
    const active=weather && game.siege.fields.some(f=>f.kind===weather && f.end-game.time>1);
    const answer=global && !active && danger;
    const coverage=answer?foes.length:hits;
    const score=(answer?20:0)+Math.min(coverage,8)*(dense?1:.45)
      +(leader?spell.power*spell.pulses/55:0)
      +(type==='four' && hits>=3?3:0)+(type==='triple' && hits>=2 ? .6 : 0)
      +rankBonus(cards,type)-spell.cost*(dense ? .65 : 1.15)-(type==='single'?1.5:0)
      -(active?5:global && !danger && !leader?3:0);
    if(score>top){top=score;best=group;}
  }
  return best;
}

function pickAffordableGroup() {
  const affordable = groupsForFinder().filter(group => spells[group.type].cost <= game.player.mana);
  if (!affordable.length) return;
  const mask = game.hand.reduce((bits, card, i) => selected.has(card.id) ? bits | (1 << i) : bits, 0);
  const current = affordable.findIndex(group => group.mask === mask);
  const foes=mask ? [] : game.enemies.filter(e=>e.hp>0 && insideCastArea(e));
  const suggested=foes.length>=8 && recommendedHand(affordable,foes,nearest(game.player,foes),true);
  const next = suggested || (current >= 0 ? affordable[(current + 1) % affordable.length]
    : affordable.find(group => (group.mask & mask) === mask) || affordable[0]);
  selected.clear();
  game.hand.forEach((card, i) => { if (next.mask & (1 << i)) selected.add(card.id); });
}

function renderHand(deal = false, delay = 0) {
  legalGroups = null;
  finderGroups = null;
  const cards = game.hand.map((card, index) => {
    const node = cardNode(card, true);
    const offset = index - (game.hand.length - 1) / 2;
    const position = offset * 2 / (game.hand.length - 1);
    node.style.setProperty('--arc', (position ** 2 * .32) + 'em');
    node.style.setProperty('--angle', (position * 9) + 'deg');
    node.style.setProperty('--index', index);
    if (deal) {
      node.style.setProperty('--deal-delay', delay + 'ms');
      node.classList.add('deal');
    }
    return node;
  });
  handElement.replaceChildren(...cards);
  refreshSelection();
}

function refreshSelection() {
  selectionMana = game.player.mana;
  cancelHandButton.disabled = selected.size === 0;
  const canPick = game.hand.length > 0 && selectionMana >= spells.single.cost;
  findHandButton.disabled = !canPick;
  const mask = game.hand.reduce((bits, card, i) => selected.has(card.id) ? bits | (1 << i) : bits, 0);
  let allowed = canPick ? (1 << game.hand.length) - 1 : 0;
  let hint = null;
  if (mask) {
    allowed = 0;
    for (const group of groupsForHand()) {
      if ((group.mask & mask) !== mask || spells[group.type].cost > selectionMana) continue;
      allowed |= group.mask;
      if (!hint && group.mask !== mask) hint = group;
    }
  }
  allowedCards.clear();
  for (const [index, node] of Array.from(handElement.children).entries()) {
    const id = Number(node.dataset.card);
    const active = selected.has(id);
    if (allowed & (1 << index)) allowedCards.add(id);
    node.disabled = !active && !allowedCards.has(id);
    node.classList.toggle('pad-cursor', index === padCursor);
    node.classList.toggle('selected', active);
    node.setAttribute('aria-pressed', active);
    if (hint && (hint.mask & (1 << index))) node.dataset.hint = hint.type;
    else delete node.dataset.hint;
  }
  const label = byId('selection');
  label.dataset.hint = hint?.type || '';
  if (!mask) {
    label.textContent = canPick ? '揀牌或撳找牌型' : '等候 MP 回復';
    return;
  }
  const cards = chosenCards(), type = handType(cards), ready = spells[type];

  const hintSpell = hint && spells[hint.type];
  const guide = hintSpell ? '跟光揀' + (hint.type === 'pair' ? '對子' : hintSpell.name) + (ready ? '' : ' · ' + hintSpell.cost + ' MP') : '';
  label.hidden=false;
  const faces=cards.map(c=>elements[c.element].name+rankName(c.rank)).join(' ');
  if(!ready){label.textContent=faces+' · 未成型 · '+guide;return;}
  const weather=fieldStyles[fieldType(type,cards)];
  const range=aiming(ready,game.player);
  const effect=type==='royal'&&!weather ? royalNames[cards[0].element]+' 全場 4 段' : weather ? weather[0]+' 全場 '+weather[2]+' 秒' :
    shapeMeasure({...ready,size:range.size})+(type==='four'?'':' · 射程 '+Math.round(range.reach));
  const badge=document.createElement('strong');
  badge.className='rank-bonus';badge.textContent=rankLabel(cards,type);
  label.replaceChildren(faces+' ｜ '+spellMaterials[cardElementMask(cards)].name+' '+ready.name+' · '+effect+' · '+ready.cost+' MP ',badge);
}

function pointFromEvent(event) {
  const bounds = canvas.getBoundingClientRect();
  return { x: viewLeft+(event.clientX - bounds.left) * viewSpan / bounds.width, y: (event.clientY - bounds.top) * H / bounds.height };
}

function overElement(event, element) {
  const bounds = element.getBoundingClientRect();
  return event.clientX >= bounds.left && event.clientX <= bounds.right &&
    event.clientY >= bounds.top && event.clientY <= bounds.bottom;
}

function clearPointer() {
  stopMouseAim();
  if (pointer && stage.hasPointerCapture(pointer.id)) stage.releasePointerCapture(pointer.id);
  pointer = null;
  stage.classList.remove('dragging');
}

function clearThumbAim() {
  if (!thumbAim) return;
  const {id, surface, placing} = thumbAim;
  thumbAim = null;
  if (placing) byId('aim-wheel').hidden=true;
  if (placing) game.siege.placing = false;
  if (surface.hasPointerCapture(id)) surface.releasePointerCapture(id);
}

function moveThumbAim(event) {
  if (thumbAim?.id !== event.pointerId) return;
  const a = thumbAim;
  const dx = event.clientX - a.x, dy = event.clientY - a.y;
  const travel = Math.hypot(dx, dy);
  a.maxTravel = Math.max(a.maxTravel, travel);
  a.cancel = a.maxTravel >= 5 && travel < 5;
  if (!a.origin || a.maxTravel < 5) return;
  const scale = viewSpan / canvas.getBoundingClientRect().width * 2.5 * relativeAimSensitivity;
  a.point = {x:clamp(a.origin.x + dx * scale, LEFT, RIGHT), y:clamp(a.origin.y + dy * scale, 24, WALL_BOTTOM)};
}

function startThumbAim(event, origin, cardId, placing) {
  const surface = event.currentTarget;
  thumbAim = {id:event.pointerId, surface, x:event.clientX, y:event.clientY,
    origin, cardId, placing, point:null, maxTravel:0, cancel:false};
  surface.setPointerCapture(event.pointerId);
}

function canStartThumbAim(event) {
  return event.pointerType === 'touch' && mode === 'playing' && !orientationBlocked && !thumbAim && !pointer;
}

handElement.addEventListener('pointerdown', event => {
  if (!canStartThumbAim(event) || game.siege.placing) return;
  const spell = spells[handType(chosenCards())];
  const card = event.target.closest('[data-card]');
  const cardId = card && !card.disabled ? Number(card.dataset.card) : null;
  let origin = null;
  if (spell) {
    const target = nearest(game.player, game.enemies.filter(e => aiming(spell,e).legal));
    origin = target ? {x:target.x, y:target.y} : {x:game.player.x, y:game.player.y - spell.reach * .5};
  }
  startThumbAim(event, origin, cardId, false);
});

let mineFinger=null;
fixedSkillButton.addEventListener('pointerdown',event=>{
  if(mode!=='playing'||game.siege.role!==2||event.button!==0||mineFinger!==null)return;
  beginClone();
  if(!game.siege.placing)return;
  mineFinger=event.pointerId;
  fixedSkillButton.setPointerCapture(mineFinger);
});
fixedSkillButton.addEventListener('pointerup',event=>{
  if(mineFinger!==event.pointerId)return;
  mineFinger=null;
  if(!game?.siege.placing)return;
  if(overElement(event,fixedSkillButton))releaseMine();
  else game.siege.placing=false;
});
for(const name of ['pointercancel','lostpointercapture'])fixedSkillButton.addEventListener(name,event=>{
  if(mineFinger!==event.pointerId)return;
  mineFinger=null;if(game)game.siege.placing=false;
});
bindActionTap(fixedSkillButton,()=>{beginClone();releaseMine();},()=>game?.siege.role!==2);

function finishThumbAim(event) {
  if (thumbAim?.id !== event.pointerId) return;
  moveThumbAim(event);
  const a = thumbAim;
  if (a.placing || mode !== 'playing') return;
  if (a.cancel) return clearSelection();
  if (a.maxTravel < 5) {
    if (a.cardId !== null) changeSelection(a.cardId);
    return;
  }
  if (!a.origin) return reject('請先點牌砌好牌型');
  const rise = a.y - event.clientY;
  if (rise >= 7 && a.maxTravel <= 18 && Math.abs(a.x-event.clientX) <= rise*.55) {
    return autoCast();
  }
  castAt(a.point);
}

for (const surface of [handElement, fixedSkillButton]) {
  surface.addEventListener('pointermove', moveThumbAim);
  surface.addEventListener('pointerup', finishThumbAim);
  for (const name of ['pointercancel', 'lostpointercapture']) {
    surface.addEventListener(name, event => {
      if (thumbAim?.id === event.pointerId) clearThumbAim();
    });
  }
}

function changeSelection(cardId) {
  if (selected.has(cardId)) selected.delete(cardId);
  else if (allowedCards.has(cardId)) selected.add(cardId);
  else return;
  soundscape.play('select');
  refreshSelection();
}

stage.addEventListener('pointerdown', event => {
  const card = event.target.closest('[data-card]');
  if (orientationBlocked || mode !== 'playing' || thumbAim || event.pointerType === 'touch' || !handElement.contains(event.target) || event.button !== 0 || pointer) return;
  const prepared = !!spells[handType(chosenCards())];
  const cardId = card && !card.disabled ? Number(card.dataset.card) : null;
  if (cardId === null && !prepared) return;
  pointer = {id:event.pointerId, prepared, maxTravel:0, start:pointFromEvent(event),
    clientX:event.clientX, clientY:event.clientY, cardId, dragging:false};
  stage.setPointerCapture(event.pointerId);
});
stage.addEventListener('pointermove', event => {
  if (!pointer || event.pointerId !== pointer.id) return;
  const point = pointFromEvent(event);
  pointer.maxTravel = Math.max(pointer.maxTravel,Math.hypot(event.clientX-pointer.clientX,event.clientY-pointer.clientY));
  if (!pointer.dragging && distance(point, pointer.start) >= 8) {
    const cards = chosenCards();
    if (!pointer.prepared && !selected.has(pointer.cardId)) cards.push(game.hand.find(card => card.id === pointer.cardId));
    const spell = spells[handType(cards)];
    if (!spell || spell.cost > game.player.mana) {
      reject(spell ? 'MP 不足' : '請先砌好合法牌型');
      clearPointer();
      return;
    }
    if (!pointer.prepared) selected.add(pointer.cardId);
    refreshSelection();
    pointer.dragging = true;
    stage.classList.add('dragging');
  }
  if (!pointer.dragging) return;
  pointer.point = point;
  pointer.tray = overElement(event, handElement);

});
stage.addEventListener('pointerup', event => {
  if (!pointer || event.pointerId !== pointer.id) return;
  const { dragging, cardId, prepared, maxTravel } = pointer;
  const rise = pointer.clientY-event.clientY;
  const side = Math.abs(pointer.clientX-event.clientX);
  const shortPush = rise >= 7 && side <= rise*1.3 && Math.max(maxTravel,Math.hypot(rise,side)) <= Math.max(70,stage.clientHeight*.19);
  const tray = overElement(event, handElement);
  const point = pointFromEvent(event);
  clearPointer();
  if (mode !== 'playing') return;
  if (shortPush && event.pointerType !== 'mouse') {
    if (!prepared && cardId !== null && !selected.has(cardId)) changeSelection(cardId);
    autoCast();
  } else if (!dragging && cardId !== null) changeSelection(cardId);
  else if (!dragging) return;
  else if (tray) {
    clearSelection();
  } else castAt(point);
});
for (const name of ['pointercancel', 'lostpointercapture']) {
  stage.addEventListener(name, event => {
    if (pointer?.id === event.pointerId && (name === 'pointercancel' || event.target === stage)) clearPointer();
  });
}
handElement.addEventListener('click', event => {
  const card = event.target.closest('[data-card]');
  if (mode === 'playing' && card && event.detail === 0) changeSelection(Number(card.dataset.card));
});
function clearSelection() {
  if (mode !== 'playing') return;
  if (assistPointer !== null) {
    if (assistButton.hasPointerCapture(assistPointer)) assistButton.releasePointerCapture(assistPointer);
    assistPointer = null;
  }
  clearPointer();
  if (!thumbAim?.placing) clearThumbAim();
  padAim = null;
  selected.clear();
  refreshSelection();
  soundscape.play('cancel');
}
stage.addEventListener('contextmenu', event => {
  event.preventDefault();
  if (mode === 'playing') clearSelection();
});

function insideCastArea(point) {
  return point.x >= LEFT && point.x <= RIGHT && point.y >= 24 && point.y <= WALL_BOTTOM;
}

// Player input recovery uses elapsed play time. Combat effects and skill-specific
// cooldowns still use the simulation clock when aiming slows the battlefield.
const globalCastMs = 700;
const speedButton=byId('battle-speed');
function battleSpeed(){return game?.speedFactor===2?2:1;}
function showBattleSpeed(){
  const label=battleSpeed()+'×';
  if(speedButton.querySelector('text').textContent===label)return;
  speedButton.setAttribute('aria-pressed',String(battleSpeed()===2));
  speedButton.querySelector('text').textContent=label;
}
function toggleBattleSpeed(){
  if(mode!=='playing'||orientationBlocked||game.transition)return;
  // Settle only elapsed time at the old rate. Never rescale an existing deadline.
  if(game.playStartedMs!==null){
    const now=performance.now();
    game.playElapsedMs+=(now-game.playStartedMs)*battleSpeed();
    game.playStartedMs=now;
  }
  game.speedFactor=battleSpeed()===1?2:1;
  showBattleSpeed();
  soundscape.play('select');
}
speedButton.onclick=toggleBattleSpeed;

function syncPlayClock() {
  if (!game) return;
  const now = performance.now();
  if (mode === 'playing' && !orientationBlocked && !document.hidden) {
    game.playStartedMs ??= now;
  } else if (game.playStartedMs !== null) {
    game.playElapsedMs += (now - game.playStartedMs)*battleSpeed();
    game.playStartedMs = null;
  }
}
document.addEventListener('visibilitychange', syncPlayClock);

function playClockMs() {
  const runningMs = game.playStartedMs === null ? 0 : performance.now() - game.playStartedMs;
  return game.playElapsedMs + runningMs*battleSpeed();
}

function castWait(forHand = false, now = playClockMs()) {
  const end = forHand ? Math.max(game.castReadyMs, game.handReadyMs) : game.castReadyMs;
  return Math.max(0, end - now) / 1000;
}

function castStillCooling(forHand = false) {
  const now = playClockMs();
  const wait = castWait(forHand, now);
  if (wait === 0) return false;
  game.castFeedbackUntilMs = now + Math.min(wait * 1000, 450);
  return true;
}

function startCastRecovery(handRecoverySeconds = 0) {
  game.castReadyMs = playClockMs() + globalCastMs;
  if (handRecoverySeconds > 0) game.handReadyMs = game.castReadyMs + handRecoverySeconds * 1000;
  game.castFeedbackUntilMs = 0;
}

function useHandShortcut(){
  if(mode!=='playing' || pointer || thumbAim || padAim || game.siege.placing)return;
  if(assistSetting.checked)castAssistedHand();
}
function castAssistedHand() {
  if (mode !== 'playing' || orientationBlocked || pointer || thumbAim || padAim || game.transition) return;
  if (game.siege.placing) return reject('請先完成部署');
  if (castStillCooling(true)) return;
  if (game.player.mana < spells.single.cost) return reject('Mana 不足');
  const foes=game.enemies.filter(e=>e.hp>0 && insideCastArea(e));
  const target=nearest(game.player,foes);
  if(!target)return reject('戰場暫時冇敵人');
  const point={x:target.x,y:target.y};
  const current=chosenCards();
  // A deliberate choice cannot be silently replaced, even when out of range.
  if(current.length)return castAt(point,current);
  const groups=groupsForFinder();
  const next=recommendedHand(groups,foes,target);
  if(next)return castAt(point,game.hand.filter((_,i)=>next.mask&(1<<i)));
  if(!groups.some(g=>spells[g.type].cost<=game.player.mana))return reject('暫時冇可施放牌型');
  reject('敵人未入射程');
}

function aiming(spell, point, origin=game.player) {
  const stats=origin===game.player ? game : origin;
  const gear=origin===game.player ? game.siege : origin;
  const relay=origin===game.player && spell===spells.triple && game.devices.portal;
  if(relay)origin=game.devices.portal;
  const north=gear.charm?.passive==='compass'&&[spells.single,spells.pair,spells.triple].includes(spell)&&
    point.y<origin.y&&Math.abs(point.x-origin.x)<=(origin.y-point.y)*Math.tan(Math.PI/15);
  const reach=Math.min(CAST_LIMIT,spell.reach+stats.rangeBonus+(gear.charm?.reach||0)+
    (relay?25*game.devices.levels.relay:0)+(north?95:0));
  return {
    relayed:!!relay,origin:{x:origin.x,y:origin.y}, point, reach, size: spell.size * (1 + stats.areaBonus + (gear.charm?.area || 0) + (gear.weapon?.name === weapons[2].name ? .15 : 0)), spell,
    angle: relay && distance(point,origin)<1 ? -Math.PI/2 : Math.atan2(point.y - origin.y, point.x - origin.x),
    legal: insideCastArea(point) && (spell.shape==='global' || distance(point, origin) <= reach),
  };
}

function cardRates(weights,fatigue,weapon) {
  const hitByLayer=[1,.9,.7,.5,.3,.2], damageByLayer=[1,1,.95,.9,.85,.8];
  const hitRate=weights.reduce((rate,w,i)=>rate+w*hitByLayer[fatigue[i]],0);
  const damage=weights.reduce((rate,w,i)=>rate+w*damageByLayer[fatigue[i]],0);
  return {hitRate,damageRate:damage*(1+(weapon?.element===0 ? .15*weights[0] : 0))};
}

function nextFatigue(fatigue,weights) {
  return fatigue.map((layer,i)=>clamp(layer+(weights[i] ? 1 : -1),0,5));
}

function castAt(point, cards = chosenCards()) {
  if(game.transition)return;
  const type = handType(cards);
  const spell = spells[type];
  if (!spell) return reject('牌型未成立');
  const aim = aiming(spell, point);
  if (!aim.legal) return reject('超出施法範圍');
  if (game.player.mana < spell.cost) return reject('Mana 不足');
  if (castStillCooling(true)) return;
  stopMouseAim();
  const siege = game.siege;
  if(type==='four')faceDirection(game.player,0,-1);
  else faceDirection(game.player, point.x - game.player.x, point.y - game.player.y);
  const weights = elements.map((_, element) => cards.filter(card => card.element === element).length / cards.length);
  const element = weights.indexOf(Math.max(...weights));
  const elementMask = cardElementMask(cards);
  const cast = {...aim,cards,rankFactor:1+rankBonus(cards,type),baseTargets:new Set(),element,elementMask,weights,...cardRates(weights,game.fatigue,siege.weapon),pulse:0,next:game.time,totalHits:0,start:game.time};
  if(!(elementMask & (elementMask-1)) && game.inscribed.has(element))cast.damageRate*=1.08;
  const echoes=prepareEchoes(type,cards,weights);
  if (!game.firstCast) {
    game.firstCast = true;
    if (game.wave === 0) showNotice('施法成功 · 手牌已刷新', 1.8);
  } else game.messageUntil = game.time;
  startCastRecovery(.23 / (1 + game.castSpeed + (siege.charm?.haste || 0)));
  game.player.castAt = game.time;
  game.player.poseKind='card';
  game.player.castMask=elementMask;
  game.handsPlayed++;
  soundscape.hero(game.handsPlayed%3===2?'draw':'cast');
  scoreTier(type);
  cast.mapOnly=type==='royal'||!!fieldType(type,cards);
  game.player.castMapOnly=cast.mapOnly;
  if (game.spellCombo && runRandom() < .5) {
    game.followUps.push({cast:{...cast,point:{...point}}, type, cards:cards.slice(), echoes:echoes.filter(e=>e.clone.spellCombo), due:game.time+.35});
  }
  if(cast.mapOnly){
    const debris=dispelBarrage();
    if(type==='flush' && element===3)cast.dispelled=debris;
  }
  startSignatureRite(cast,type);
  triggerHandDevices(cast,type,cards);
  launchMagic(cast,type,cards,echoes);
  game.player.mana -= spell.cost;
  treasureCast(cast,type,cards);
  if(game.hasResonance){
    if(game.lastHandElement!==null && game.lastHandElement!==element && game.time>=game.resonanceReady){
      game.player.mana=Math.min(game.player.maxMana,game.player.mana+1);
      game.resonanceReady=game.time+8;
      showNotice('異色共鳴 · 回復 1 MP',1.1);
    }
    game.lastHandElement=element;
  }
  game.fatigue = nextFatigue(game.fatigue,weights);
  soundscape.play('cast', element);
  soundscape.play(['release','hiss','cloth','release','splash','trigger','phase','summon'][Object.keys(spells).indexOf(type)],element);
  animateHandRelease(type, cards);
  replaceHand();
  drawHand(85);
  soundscape.play('draw');
}

function reject(message) {
  showNotice(message);
  soundscape.play('cancel');
}

function spellOverlaps(cast, enemy) {
  const { origin, point, spell, size, angle, reach } = cast;
  if (spell.shape === 'global') return true;
  if (spell.shape === 'area') return distance(point, enemy) <= size + enemy.radius;
  if (spell.shape!=='cone')return pathTouches(cast,enemy,cast.stage);
  const x = enemy.x - origin.x;
  const y = enemy.y - origin.y;
  const forward = x * Math.cos(angle) + y * Math.sin(angle);
  const side = Math.abs(x * Math.sin(angle) - y * Math.cos(angle));

  return forward >= 0 && distance(origin, enemy) <= reach + enemy.radius &&
    side <= Math.tan(size) * forward + enemy.radius;
}

function advanceCasts() {
  while (game.followUps.length && game.followUps[0].due <= game.time) {
    const {cast,type,cards,echoes} = game.followUps.shift();
    cast.start = cast.next = game.time;
    launchMagic(cast,type,cards,echoes);
    soundscape.play('cast', cast.element);
    showNotice('法術連擊', .8);
  }
  for (const cast of game.casts) {
    const sweep=cast.spell===spells.four;
    const pulses=sweep?4:cast.spell.pulses;
    if (cast.pulse >= pulses || game.time < cast.next) continue;
    if(sweep){
      cast.stage=cast.pulse;
      if(cast.sweepTimes)cast.sweepTimes[cast.stage]=game.time-cast.start;
      if(!cast.echo && game.siege.role===2)reserveCast(cast,'four',cast.cards,null);
    }
    let connected=false;
    for (const enemy of game.enemies) {
      if (enemy.hp <= 0)continue;
      const gills=enemy.telegraph?.gills?.filter(g=>!g.done && spellOverlaps(cast,g));
      if(!gills?.length && !spellOverlaps(cast, enemy))continue;
      if(sweep){
        cast.swept??=new Set();
        if(cast.swept.has(enemy))continue;
        cast.swept.add(enemy);
      }
      connected=true;
      const power=cast.echo ? cast.echoPower*cast.echoMultiplier : game.power*multiplier();
      const damage=rankedPower(cast,Math.round(cast.spell.power*power*cast.damageRate*enemyPower(enemy,cast)*spellAffinity(cast.weights,enemy)));
      const before=enemy.hp;
      applyEnemyDamage(enemy,cast.echo ? damage*cloneOutput : damage,cast.echo ? '分身' : '手牌法術');
      if(gills)for(const g of gills)g.charge+=before-enemy.hp;
      markImpact(enemy,cast.elementMask);
      if(enemy.contact){
        const contact=enemy.contact;
        if(cast.mapOnly)contact.mapOnly=true;
        spellMotion.bind(contact,cast,enemy);
      }
      if(enemy.part){if(enemy.hp<=0)defeat(enemy);continue;}
      snakeBounce(cast,enemy,cast.echo ? damage*cloneOutput : damage);
      if (cast.elementMask & (cast.elementMask-1)) {
        cast.fusedTargets ??= new Set();
        if (!cast.fusedTargets.has(enemy)) {
          applyFusion(cast.elementMask,enemy,cast.point,cast.echo ? 3*cast.echoPower*cloneOutput : undefined,cast.weights);
          cast.fusedTargets.add(enemy);
        }
      }
      else if(!cast.baseTargets.has(enemy)){
        baseEffect(enemy,cast.element,cast.echo?cast.echoPower*cloneOutput:game.power);
        cast.baseTargets.add(enemy);
      }
      enemy.flash = .13;
      game.hit += cast.hitRate;
      game.missTimer = 0;
      cast.totalHits++;
      if(cast.mapOnly && enemy.ember && cast.element===0)enemy.ember.mapOnly=true;
      addSparks(enemy.x, enemy.y, elements[cast.element].light, 5,'ember',cast.mapOnly);
      if (enemy.hp <= 0) defeat(enemy);
    }
    if (connected) soundscape.play('hit',cast.element);
    cast.pulse++;
    if(cast.pulse===pulses)soundscape.play('tail',cast.element);
    cast.next = game.time + .14;
    if (!cast.echo && cast.pulse === pulses && !cast.totalHits) game.hit *= .95;
  }
  game.casts = game.casts.filter(cast => cast.pulse < (cast.spell===spells.four?4:cast.spell.pulses) || game.time - cast.start < .69);
}

function isRangedWave() {
  return [7, 12, 17].includes(game.wave + 1);
}

function spawnEnemy(laneX) {
  const first=game.enemies.length;
  if(game.wave>=40){
    spawnFrontier(laneX);
    return prepareArrival(first);
  }
  const wave = waves[game.wave];
  const last = game.spawned === wave.count - 1;
  const boss = last && wave.kind === 'boss';
  const captain = last && wave.kind === 'captain';
  const training = game.wave === 0;
  const rare = !last && game.spawned === wave.rareAt;
  const rangedWave = isRangedWave();
  const shooter = rangedWave || boss || captain || rare || (training ? game.spawned === 4 || game.spawned === 9 : game.spawned % 3 === 1);
  const normalHp = (training ? 24 : 34 + game.wave * 5) + (shooter ? 12 : 0);
  const siegeTier = Math.floor((game.wave+1)/3);
  const baseHp = boss ? 630 + game.wave * 25 : captain ? 215 + game.wave * 16 : rare ? normalHp * 2.5 : normalHp;
  const reinforcement = training ? 0 : game.spawned / (wave.count-1);
  const veteranBonus=Math.max(0,siegeTier-1)*.025;
  const hp = Math.round(baseHp * (1 + siegeTier*.20) * (1 + reinforcement*.12) * (1 + veteranBonus));
  const x = training && game.spawned < 3 ? W / 2 + [0, -110, 120][game.spawned] : random(LEFT + 40, RIGHT - 40);
  const baseSkin = boss ? 5 : captain ? 4 : rare ? 3 : shooter ? 1 : game.spawned % 3 === 2 ? 2 : 0;
  const skin=campaignSkin(baseSkin,boss||captain||rare,rangedWave);
  const defenderHp=skin===9 ? Math.round(hp*2.6) : hp;
  // From wave four, three consecutive arrivals share a flank. The lead raider can breach.
  const flankSlot = game.spawned % 12 - 3;
  const flank = game.wave >= 3 && flankSlot >= 0 && flankSlot < 3 && !boss && !captain;
  const leftFlank = (Math.floor(game.spawned / 12) + game.wave) % 2 === 0;
  const entryX = flank ? (leftFlank ? LEFT + 170 : RIGHT - 170) + (x-W/2)*.12 : x;
  game.enemies.push({
    x: laneX ?? (boss || captain ? W / 2 : entryX), y: 26,
    carriesEquipment: game.spawned === game.siege.gearCarriers[game.wave],
    breacher: !rangedWave && flank && flankSlot === 0,
    speed: (boss ? 25 : random(...wave.speed)) * (1+siegeTier*.015), siegeTier,
    radius: boss ? 34 : captain ? 25 : rare ? 20 : shooter ? 14 : 13,
    skin, siegeTime:null, hp:defenderHp, maxHp:defenderHp, boss, captain, rare, shooter:skin>=6?[7,11,12,13].includes(skin):shooter, shot: boss ? .72 : random(.9, 1.7),
    element: enemySpecies[skin].element, phase: random(0, TAU), flash: 0,
  });
  // Regular arrivals lead packs; elites keep their own entrance and reward.
  const swarmWave = game.wave === 4 || game.wave === 14;
  if (!training && (swarmWave || game.spawned % 2 === 0) && !rare && !boss && !captain) {
    const leader=game.enemies.at(-1);
    const normalPackSize = game.wave < 5 ? 4 : game.wave < 10 ? 5 : 6;
    const count = normalPackSize + (swarmWave ? 2 : 0);
    for (let i=0;i<count;i++) {
      const packSkin=rangedWave ? 1 : i%2 ? 2 : 0;
      const bodyHp=Math.max(1,Math.round(hp*.22));
      game.enemies.push({...leader,carriesEquipment:false,x:clamp(leader.x+(i-(count-1)/2)*33,LEFT+16,RIGHT-16),
        y:leader.y+12+12*(i%2),skin:packSkin,element:enemySpecies[packSkin].element,
        hp:bodyHp,maxHp:bodyHp,phase:random(0,TAU),shot:random(.9, 2.4),shooter:rangedWave,breacher:false,pack:true,radius:12});
    }
  }
  prepareArrival(first);
  if (boss || captain) soundscape.creature(game.enemies.at(-1),'arrive');
  if (boss) showNotice(enemySpecies[skin].name+' · Boss', 3);
  else if (captain) showNotice('裂縫守衛 · 小王', 2);
  game.spawned++;
}

function enemyAim(enemy) {
  const lure=game.devices.shade;
  const target=nearestFort(enemy,250)||(!enemy.boss&&lure?.hp>0&&lure.end>game.time?lure:null)||nearest(enemy,game.siege.clones)||game.player;
  return Math.atan2(target.y - enemy.y, target.x - enemy.x);
}

function attack(enemy,lockedAngle,burst) {
  enemy.attackedAt=game.time;
  const angle = lockedAngle ?? enemy.aimAngle ?? enemyAim(enemy);
  const angles=burst || planVolley(enemy,angle);
  soundscape.creature(enemy,'attack');
  soundscape.play('enemy',enemy.element);
  for (const offset of angles) {
    const speed = enemy.boss ? 230 : game.wave === 0 ? 147 : 210;
    game.bullets.push({
      source:enemy,birth:game.time,skin:enemy.skin,element:enemy.element, x: enemy.x, y: enemy.y, vx: Math.cos(angle + offset) * speed, vy: Math.sin(angle + offset) * speed,
      r: enemy.boss ? 5 : 4, damage: (enemy.boss ? 16 : enemy.pack ? 5 : game.wave < 3 ? 6 : 10) + (enemy.siegeTier || 0),
    });
  }
}

function enemyGold(enemy) {
  if (enemy.boss) return 18;
  if (enemy.captain) return 10;
  if (enemy.rare) return 4;
  if (enemy.pack) {
    game.packKillsForCoin=(game.packKillsForCoin+1)%20;
    return game.packKillsForCoin===0 ? 1 : 0;
  }
  if (game.wave===0) return 1;
  game.regularKillsForCoin=(game.regularKillsForCoin+1)%4;
  return game.regularKillsForCoin===0 ? 1 : 0;
}

function defeat(enemy) {
  frontierDefeat(enemy);
  if(enemy.part)return;
  soundscape.creature(enemy,'death');
  soundscape.play('death',enemy.skin);
  rememberFall('enemy',enemy);
  game.defeated++;
  if(game.devices.levels.bounty && ++game.devices.bountyKills===100){
    game.devices.bountyKills=0;
    game.gold+=1+game.devices.levels.bounty;
    addSparks(enemy.x,enemy.y,'#ffda80',8,'star');
  }
  game.drops.push({
    x: enemy.x, y: enemy.y, age: 0, gear:enemy.pack ? null : rollEquipment(enemy,game.defeated), xp: enemy.pack ? 4 : enemy.boss ? 75 : enemy.captain ? 55 : enemy.rare ? 45 : 24,
    gold: enemyGold(enemy),
    reward: enemy.boss ? 'boss' : enemy.captain ? 'captain' : enemy.rare ? 'rare' : null,
  });
  addSparks(enemy.x, enemy.y, '#f6d795', enemy.boss ? 32 : 14, 'star');
}

// A fixed outer bend and a live endpoint let loot arrive even while the mage moves.
function advanceLoot(drop, player, dt) {
  drop.age += dt;
  if (drop.age <= .15) return false;
  if (!drop.flight) {
    const span = distance(drop, player);
    const midpoint = (drop.x + player.x) / 2;
    const side = midpoint < W / 2 ? 1 : -1;
    const bend = clamp(68 + span * .42, 72, 210);
    drop.flight = {
      startX: drop.x, startY: drop.y,
      bendX: clamp(midpoint + side * bend, LEFT-102, RIGHT+102),
      archY: Math.max(16, Math.min(drop.y, player.y) - bend * .68),
      duration: clamp(.46 + span / 780, .48, 1.45)
    };
  }
  const f = drop.flight;
  const t = clamp((drop.age - .15) / f.duration, 0, 1);
  const u = 1 - t;
  // The second control point keeps the final sweep coming from the same side.
  drop.x = u*u*u*f.startX + 3*u*t*f.bendX + t*t*t*player.x;
  drop.y = u*u*u*f.startY + 3*u*u*t*f.archY + 3*u*t*t*(player.y - 50) + t*t*t*player.y;
  return t === 1;
}

function collect(drop) {
  if (drop.gear) {
    game.siege.gearQueue.push(drop.gear);
    for(const actor of [game.player,...game.siege.clones]) {
      if(actor.hp<=0) continue;
      const heal=actor===game.player ? game.pickupHeal : actor.pickupHeal;
      const armor=actor===game.player ? game.siege.armor : actor.armor;
      actor.hp=Math.min(actor.maxHp,actor.hp+heal*(actor.hp<30 ? 2 : 1)+(armor?.pickupHeal || 0));
    }
  }
  game.gold += drop.gold;
  if (drop.gear || drop.reward) game.shards++;
  game.xp += drop.xp;
  while (game.xp >= game.xpNeeded) {
    game.xp -= game.xpNeeded;
    game.level++;
    game.levelGlowAt=game.time;
    if(game.siege.role===1)puppetLevelUp();
    game.xpNeeded += game.level < 5 ? 24 : 32;
    if (game.handLimit < 13) {
      game.levelsSinceHandGrowth++;
      if (runRandom() < game.levelsSinceHandGrowth / 4) {
        game.handLimit++;
        game.levelsSinceHandGrowth = 0;
      }
    }
    if (game.level % 6 === 0 && game.level <= 18) {
      const s=game.siege;
      s.tier++;
      s.rankGlowAt=game.time;
      if (s.role===0) addClones(s.summonFactor);
      if (s.role===1) musterPuppets();
      if (s.role===3) upgradeTowers(s);
      showNotice(signatureNames[s.role]+' · Lv '+(s.tier+1),2);
    }
  }
  if (drop.reward && (drop.reward !== 'rare' || (game.wave + 1) % 5 === 3)) game.rewards.push(drop.reward);
  soundscape.play('drop');
}

function hurtActor(actor,amount,source=null) {
  if(actor===game.player && game.wardUntil>game.time && game.reflectWard && source?.hp>0){
    game.reflectWard=false; sharedHit(source,.45,4,"星紋護盾");
  }
  if(actor.hp<=0 || (actor===game.player&&phaseActive()))return false;
  if(actor.invulnerable>0){if(game.wardUntil>game.time)soundscape.play('block');return false;}
  const echo=actor!==game.player;
  const armor=echo ? actor.armor : game.siege.armor;
  const ward=echo ? actor.ward : game.ward;
  const normal=Math.max(1,amount-(armor?.guard || 0));
  const taken=echo ? normal*cloneVulnerability : useFeedback(normal);
  if(taken<=0)return false;
  if(!echo)performanceLog().wounds+=Math.min(taken,actor.hp);
  actor.hp=Math.max(0,actor.hp-taken);
  if(!echo){relicHurt(taken);checkPhase();}
  actor.hitAt=game.time;
  if(!echo && actor.hp>0 && actor.hp<=actor.maxHp*.3)soundscape.hero('warning',3);
  soundscape.play('hurt',echo?1:game.siege.role);
  actor.invulnerable=.65+ward+(armor?.grace || 0);
  if(armor?.thorns) for(const enemy of game.enemies) {
    if(enemy.hp>0 && distance(enemy,actor)<=160) strike(enemy,armor.thorns*(echo ? cloneOutput : 1),'#a0d8aa',0,echo ? '分身' : '荊棘反擊');
  }
  if(echo && actor.hp===0) {
    retireClone(actor);
    addSparks(actor.x,actor.y,'#9ce4ea',12,'star');
    game.siege.clones=game.siege.clones.filter(c=>c!==actor);
  }
  return true;
}

function damagePlayer(amount,source) {
  if(!hurtActor(game.player,amount,source))return;
  if (game.hurtPenalty <= 0) {
    game.hit *= .9;
    game.hurtPenalty = 2;
  }

  game.impact = .29;
}

function movePlayer(dt) {
  const player = game.player;
  const arrow=code=>wallAim?.input!=='key' && keys.has(code);
  const keyboardX = Number(keys.has('KeyD') || arrow('ArrowRight')) - Number(keys.has('KeyA') || arrow('ArrowLeft'));
  const keyboardY = Number(keys.has('KeyS') || arrow('ArrowDown')) - Number(keys.has('KeyW') || arrow('ArrowUp'));
  const x = keyboardX + touchMove.x + padMove.x;
  const y = keyboardY + touchMove.y + padMove.y;
  const length = Math.max(Math.hypot(x, y), 1);
  const speed = player.speed * (1 + (game.siege.armor?.stride || 0)) * (phaseActive()?1.5:1);
  const previousX = player.x;
  const previousY = player.y;
  player.x = clamp(player.x + x / length * speed * dt, walkableWall.left, walkableWall.right);
  player.y = clamp(player.y + y / length * speed * dt, walkableWall.top, walkableWall.bottom);
  const travelled = Math.hypot(player.x - previousX, player.y - previousY);
  if(game.devices.levels.wheel) game.devices.travel=Math.min(180,game.devices.travel+travelled);
  player.moving = travelled > 0;
  if(travelled)relicMove(travelled,player.x-previousX);
  if (player.moving) advanceStride(player, player.x-previousX, player.y-previousY);
  const aim = liveHandAim();
  if(game.siege.placing || (aim && handType(chosenCards())==='four'))faceDirection(player,0,-1);
  else if (aim) faceDirection(player, aim.x - player.x, aim.y - player.y);
  else if (game.time-(player.castAt ?? -1)>=.36) faceDirection(player, x, y);
}

function advanceStride(actor, dx, dy) {
  const distance = Math.hypot(dx, dy);
  const step=Math.floor(actor.walkPhase*2);
  actor.walkPhase = (actor.walkPhase + distance / 86) % 1;
  if(step!==Math.floor(actor.walkPhase*2))soundscape.play(game.siege.role===3?'servo':'step',game.siege.role);
  const previousFacing=actor.walkFacing;
  actor.walkFacing = (Math.round(Math.atan2(dx, -dy) / (Math.PI / 4)) + 8) % 8;
  if(previousFacing!=null && Math.cos((actor.walkFacing-previousFacing)*Math.PI/4)<.01)soundscape.play('turn');
}

function faceDirection(player, dx, dy) {
  if (dx || dy) player.facing = (Math.round(Math.atan2(dx, -dy) / (Math.PI / 4)) + 8) % 8;
}

const breachWindup = 1.8;
function interruptBreach(enemy) {
  enemy.breachStart=null;
  enemy.breachSpent=true;
  enemy.siegeTime=game.time+2.7;
  addSparks(enemy.x,enemy.y,'#88e8ff',12,'shard');
}

function recoverActor(actor,stats,gear,dt) {
  if(actor.hp<=0)return;
  const resting=actor===game.player && !actor.moving;
  actor.hp=Math.min(actor.maxHp,actor.hp+(resting?3:.4)*dt);
  actor.invulnerable-=dt;
  if(actor.mana>=actor.maxMana) { if(actor===game.player)overflowMana(dt);stats.manaTimer=0; return; }
  stats.manaTimer+=dt*(resting?2:1)*(1+stats.manaRegen+(gear.charm?.regen || 0));
  if(stats.manaTimer>=.92) { actor.mana++; stats.manaTimer-=.92; }
}

function update(dt) {
  if(game.transition){advanceChapter(dt);return;}
  const { player } = game;
  game.time += dt;
  tickDuo(dt);
  updateStrategy();
  updateSignatureRites();
  game.impact = Math.max(0, game.impact - dt);
  game.hurtPenalty -= dt;
  movePlayer(dt);
  recoverActor(player,game,game.siege,dt);

  if(game.shotEnds)game.shotEnds=game.shotEnds.filter(f=>game.time-f.at<.42);
  updateVolleys();
  if (game.spawned < waves[game.wave].count && (game.time >= game.nextSpawn || (game.spawned && !game.enemies.length))) {
    spawnBatch();
  }
  tickSiege(dt);
  tickIceBook();
  updateFrontier(dt);
  tickRelics();
  const storm = kind => game.siege.fields.some(f=>f.kind===kind);
  const sandstorm = storm('sand');
  const fieldMoveScale = storm('frost') ? .5 : sandstorm ? .8 : 1;
  for (const enemy of game.enemies) {
    if (enemy.hp<=0) continue;
    const s = game.siege;
    if(enemy.ember && game.time>=enemy.ember.at){
      registerContact(enemy,1);
      if(enemy.ember.mapOnly)enemy.contact.mapOnly=true;
      strike(enemy,enemy.ember.damage,'#ff9360',0,'餘燼',enemy.ember.mapOnly);enemy.ember=null;
      if(enemy.hp<=0)continue;
    }
    const burn=enemy.fusionBurn;
    if (burn && game.time>=burn.next) {
      registerContact(enemy,burn.mask||1);
      strike(enemy,(burn.damage ?? 3*game.power)*(burn.affinity ?? 1),'#ff9565',0,burn.source);
      burn.next+=1;
      if (burn.next>burn.end) enemy.fusionBurn=null;
      if (enemy.hp<=0) continue;
    }
    const blind = blinded(enemy);
    if(stunned(enemy)){
      enemy.aimAngle=null;enemy.lockedFan=null;enemy.siegeTime=null;enemy.siegingGate=false;
      enemy.flash-=dt;continue;
    }
    const moveScale = airborne(enemy)?1:Math.min(fieldMoveScale,enemy.chillUntil>game.time?enemy.chill:1, enemy.mineSlowUntil > game.time ? .55 : 1);
    const barrier = enemyFront(enemy);
    const beforeX=enemy.x,beforeY=enemy.y;
    const wall=blockingWall(enemy);
    if(wall && !blind && (enemy.nextWall??0)<=game.time){
      enemy.nextWall=game.time+1.35;enemy.attackedAt=game.time;
      wall.hp-=enemy.boss?12:enemy.pack?1:4;wall.hit=game.time;soundscape.play('armor');
    }
    const special=enemy.skin>=14 && frontierStep(enemy,dt*moveScale,blind,!!wall);
    if(special==='hold' || (wall && !enemy.shooter)){
      constrainEntry(enemy);
      enemy.flash-=dt;
      if(enemy.skin===36 && Math.abs(beforeX-enemy.x)>.02)enemy.direction=2*Math.sign(enemy.x-beforeX);
      continue;
    }
    if (!wall && !special && enemy.y < barrier && !(enemy.rootUntil > game.time) && !contactFort(enemy)) {
      const inward = enemy.skin>=14?0:clamp((W/2-enemy.x)*.037,-15,15);
      enemy.x=clamp(enemy.x+(inward+(enemy.skin>=14?0:12)*Math.sin(game.time*2+enemy.phase))*dt*moveScale,LEFT+enemy.radius,RIGHT-enemy.radius);
      const previousY=enemy.y;
      enemy.y=Math.min(barrier,enemy.y+enemy.speed*dt*moveScale);
      const stride=enemy.stride??enemy.phase;
      enemy.stride=stride+(enemy.y-previousY)/(enemy.radius*2);
      if(Math.floor(stride)!==Math.floor(enemy.stride))soundscape.play(enemy.skin===12?'flap':airborne(enemy)?'wing':enemy.boss||enemy.captain?'tread':enemy.pack?'scurry':'stone',enemy.skin);
      enemy.siegeTime=null;
    }
    marchToGate(enemy,dt*moveScale,barrier,wall);
    constrainEntry(enemy);
    if(isWinged(enemy.skin)){
      const dx=enemy.x-beforeX,dy=enemy.y-beforeY;
      if(Math.abs(dx)+Math.abs(dy)>.005)enemy.direction=Math.round(Math.atan2(dx,dy)*4/Math.PI);
      if(enemy.aimAngle!=null)enemy.direction=Math.round(Math.atan2(Math.cos(enemy.aimAngle),Math.sin(enemy.aimAngle))*4/Math.PI);
    }
    enemy.flash -= dt;
    if (blind && enemy.shooter) {
      enemy.aimAngle = null;
      if(enemy.boss)enemy.lockedFan=null;
      enemy.shot = Math.max(enemy.shot,.55);
    }
    if (!blind && enemy.shooter) {
      enemy.shot-=dt;
      if (enemy.shot <= (enemy.boss ? .72 : .55) && enemy.aimAngle == null){
        if(enemy.boss)enemy.lockedFan=bossPattern(enemy);
        soundscape.creature(enemy,'charge');
        enemy.aimAngle=enemyAim(enemy);soundscape.play('charge',enemy.element);
      }
      if(enemy.shot<=0) {
        attack(enemy);
        enemy.aimAngle = null;
        if(enemy.boss)enemy.lockedFan=null;
        enemy.shot = enemy.boss ? 1.2 : enemy.pack ? random(3.0,4.2) : game.wave < 3 ? random(2.5,3.3) : random(1.6,2.4);
      }
    }
    if(wall || siegeBehavior(enemy,blind,barrier,dt))continue;
    const fort = contactFort(enemy);
    const decoy = !fort && nearest(enemy,s.clones,enemy.radius+30);
    if (decoy && !blind && (enemy.nextMelee ?? 0)<=game.time) {
      enemy.attackedAt=game.time;
      hurtActor(decoy,enemy.boss ? 12 : 4);
      enemy.nextMelee=game.time+1.8;
      addSparks(decoy.x,decoy.y,'#b3e8fd',6);
    }
    const atDefense = fort || (enemy.y>=barrier && inGateMouth(enemy.x));
    if (enemy.breachStart != null && (!atDefense || blind || decoy || enemy.rootUntil>game.time ||
        enemy.breachHp-enemy.hp>=enemy.maxHp*.15)) interruptBreach(enemy);
    enemy.siegingGate = atDefense && !fort && !blind && !decoy;
    if(atDefense && !blind && !decoy) {
      let breachBonus=0;
      if (enemy.breacher && !enemy.breachSpent) {
        if (enemy.rootUntil>game.time) continue;
        if (enemy.breachStart == null) {
          enemy.breachStart=game.time;
          enemy.breachHp=enemy.hp;
        }
        if (game.time-enemy.breachStart<breachWindup) continue;
        enemy.breachSpent=true;
        enemy.breachStart=null;
        breachBonus=2+Math.floor(enemy.siegeTier/2);
        enemy.siegeTime=game.time;
      }
      if(enemy.siegeTime===null) enemy.siegeTime=game.time+(enemy.pack ? 2.5 : 1.6);
      if(game.time>=enemy.siegeTime) {
        // Only the front rank of reinforcements can reach the same battlement.
        if (enemy.pack && !fort) {
          const section = Math.floor((enemy.x-LEFT)/128);
          const opening = game.gateFront[section] || 0;
          if (opening > game.time) {
            enemy.siegeTime = opening;
            continue;
          }
          game.gateFront[section] = game.time + 1.4;
        }
        const damage=enemy.pack ? 1+Math.floor(enemy.siegeTier/3) :
          (enemy.boss?7:enemy.captain?4:game.wave===0?1:2)+Math.floor((enemy.siegeTier || 0)/2)+breachBonus;
        enemy.attackedAt=game.time;
        soundscape.creature(enemy,'siege');
        if(fort) damageFort(fort,damage);
        else if(gateHit(damage,enemy)){
          enemy.gateImpactAt=game.time;
          if(game.gate<=25 && !game.warnedGate){game.warnedGate=true;soundscape.play('warning');soundscape.hero('warning',3);}
        }
        enemy.siegeTime=game.time+(enemy.pack ? 4 : 2.7);
        addSparks(enemy.x,enemy.y+10,'#ffba6d',8);
      }
    }
  }
  game.enemies = game.enemies.filter(enemy => enemy.hp > 0);
  advanceCasts();
  game.enemies = game.enemies.filter(enemy => enemy.hp > 0);
  // Casts, recoil and post-move dashes can displace units after path following.
  for(const enemy of game.enemies)constrainEntry(enemy);
  if(!game.enemies.length && game.spawned>=waves[game.wave].count)
    performanceLog().cleared??=game.time;
  if (game.enemies.length && player.mana >= 1) {
    game.missTimer += dt;
    if (game.missTimer >= game.hitDelay + (game.siege.charm?.linger || 0) + 1) {
      game.hit = Math.max(0, game.hit - Math.ceil(game.hit * .10));
      if(!game.hit){
        Object.assign(game.tier,{points:0,peak:0,low:0,threshold:0,penalty:false});
      }
      game.missTimer -= 1;
    }
  }
  for (const bullet of game.bullets) {
    if(!bullet.rushing && game.time-bullet.birth>.12){
      bullet.rushing=true;soundscape.play('flyby',bullet.element);
    }
    if(!(bullet.freezeUntil>game.time))moveHostileShot(bullet,dt);
  }
  game.bullets = game.bullets.filter(bullet => !bullet.spent && bullet.y < WALL_BOTTOM + 20 && bullet.y > 0 && bullet.x > LEFT && bullet.x < RIGHT);
  for (const drop of game.drops) {
    if (advanceLoot(drop, player, dt)) {
      drop.collected = true;
      collect(drop);
    }
  }
  game.drops = game.drops.filter(drop => !drop.collected);
  for (const particle of game.particles) {
    particle.life -= dt;
    particle.x += particle.vx * dt;
    particle.y += particle.vy * dt;
  }
  game.particles = game.particles.filter(particle => particle.life > 0);
  if(game.gate>25)game.warnedGate=false;
  else if(!game.warnedGate){game.warnedGate=true;soundscape.play('warning');soundscape.hero('warning',3);}
  if (!player.hp || !game.gate) return finish(false);
  if (game.siege.gearQueue.length) { equipLoot(); if(mode!=='playing') return; }
  if (game.rewards.length) return displayReward();
  if (game.spawned >= waves[game.wave].count && !game.enemies.length && !game.drops.length && !game.bullets.length && !game.mortars.length) {
    if (game.intermission === null) {
      const quick=game.wave>=20 && game.wave+1<campaignLimit() && (game.wave+1)%10!==0 && waves[game.wave+1].kind!=='boss';
      game.intermission = game.time + (quick ? .7 : 1.15);
      const nextWave=game.wave+2;
      const scout=nextWave>40 && nextWave<=60 ? frontierScout(nextWave) : [5,15].includes(nextWave) ? '繁殖潮將至 · 留 MP，用圓陣守密集敵群' :
        [7,12,17].includes(nextWave) ? '下一波全員遠攻 · 留出橫移避彈的空間' :
        nextWave%10===0 ? '領主將至 · 留意兩翼的破城兵' : '敵軍重整 · 準備下一手牌';
      showNotice(nextWave>campaignLimit() ? '裂縫正在閉合' : scout,2.4);
    }
    if (game.time >= game.intermission) {
      if (game.wave === campaignLimit() - 1) return finish(true);
      const nextDelta=nextPressure();
      for(const actor of [player,...game.siege.clones]) {
        if(actor.hp>0) actor.hp=Math.min(actor.maxHp,actor.hp+(actor===player ? game.waveHeal : actor.waveHeal)+(game.wave<4 ? 12 : 0));
      }
      game.gate = Math.min(100,game.gate+game.gateRepair+(game.gate<50 ? game.devices.levels.supply || 0 : 0));
      launchNextWave(nextDelta);
    }
  }
}

function launchNextWave(nextDelta) {
  beginNextWave(nextDelta);
  game.frontier=null;
  if(game.wave%10===0)enterChapter();
  if(waves[game.wave].kind==='boss')soundscape.alert('boss');
  else soundscape.play("wave");
  if (isRangedWave()) showNotice('遠攻軍團 · 全員發射飛行道具',4);
  if(game.wave>=40 && !game.transition)showNotice(frontierScout(game.wave+1),2.2);
  if (game.wave===4 || game.wave===14) showNotice('超大量繁殖 · 敵群湧入', 4);
  if (game.wave===3) showNotice('側翼破城兵 · 橙圈蓄力時集中攻擊或定身',4);
  if (game.wave<40 && (game.wave+1)%3===0 && game.wave!==14 && !isRangedWave()) showNotice('敵軍強化 · 第 '+Math.floor((game.wave+1)/3)+' 階',2.8);
  game.nextSpawn = game.time + .4;
  game.intermission = null;
  game.spawned = 0;
  checkpoint.write();
}

const skipWaveButton=byId('skip-wave');
function canSkipWave(){
  return trialActive && mode==='playing' && !orientationBlocked && game && !game.transition &&
    game.wave+1<campaignLimit();
}

skipWaveButton.onclick=()=>{
  if(!canSkipWave())return;
  if(!checkpoint.current())return checkpoint.stale();
  // Retire active targets without their defeat hooks. Keep drops already earned,
  // summons and the hand, and do not rate a skipped wave as a perfect defence.
  const delta=performanceLog().delta;
  dispelBarrage();
  for(const enemy of game.enemies)enemy.hp=0;
  game.enemies.length=0;
  game.siege.focusEnemy=null;
  game.siege.chains.length=0;
  game.messageUntil=0;
  launchNextWave(delta);
  refreshHud();
};

const rewards = [
  ...strategyRewards,
  {
    name:'倍化術式', icon:18, legendaryOnly:true,
    describe:()=>[
      '本局每次使用技 1，召喚雙倍分身。',
      '本局額外召喚等量進階傀儡，升技自動補員。普通傀儡可彼此合擊，進階傀儡獨立作戰。',
      '充能上限六格，每格雙投。配陷阱升級時每格六枚，每枚引爆次數上限翻倍。',
      '充能及場上上限增至六，每格部署雙塔，相隔約 6.5 個身位。'
    ][game.siege.role],
    available:()=>game.siege.summonFactor===1,
    apply:()=>{
      const s=game.siege;
      s.summonFactor=2;
      if(s.role>=2)s.deployCharges=Math.min(chargeCapacity(s),s.deployCharges+baseDeployCharges);
      musterPuppets();
    }
  },
  {
    name:'法術連擊', icon:0, legendaryOnly:true,
    describe:()=>'每次成功打出牌型，有 50% 機率向原位免費再施放一次。',
    available:()=>!game.spellCombo,
    apply:()=>{ game.spellCombo=true; }
  },
  {
    name: '時輪刻印', icon:0, legendaryOnly: true,
    describe: () => '角色固定技能冷卻縮短 30%（每局一次）',
    available: () => game.siege.skillCooldownScale === 1,
    apply: () => {
      const s = game.siege;
      s.skillCooldownScale = .7;
      if(game.extraReady>game.time) game.extraReady=game.extraStarted+game.extraSkill.cd*.7;
      if (s.cloneReady > game.time) {
        s.cloneReady = s.skillStartedAt + (s.cloneReady - s.skillStartedAt) * s.skillCooldownScale;
      }
    }
  },
  {
    name:'魔力泉源', icon:1,
    describe:n=>'MP 上限 +'+n+'，自然回復速度 +'+n*10+'%。滿 MP 出三張或以上，消去身旁一發敵彈。',
    apply:n=>{ game.player.maxMana+=n; game.player.mana+=n; game.manaRegen+=n*.1; game.devices.levels.spring=1; }
  },
  {
    name:'連詠刻印', icon:2,
    describe:n=>'額外出牌回復速度 +'+n*15+'%，HIT 衰減延後 '+n+' 秒',
    apply:n=>{ game.castSpeed+=n*.15; game.hitDelay+=n; }
  },
  {
    name:'護身藥囊', icon:6,
    describe:n=>'受擊無敵 +'+(n*.12).toFixed(2)+' 秒，拾裝回 '+n*2+' HP，低於 30 HP 時藥囊療量加倍。',
    apply:n=>{ game.ward+=n*.12; game.pickupHeal+=n*2; }
  },
  {
    name:'城門補給站', icon:5,
    describe:n=>'每波結束回復 '+n*4+' HP，修城 '+n*3+'。守過一波時城門低於一半，額外修復 '+n*2+'。',
    apply:n=>{ game.waveHeal+=n*4; game.gateRepair+=n*3; game.devices.levels.supply=(game.devices.levels.supply || 0)+n*2; }
  },
  {
    name:'遊擊步法', icon:7,
    describe:n=>'移速 +'+n*7+'%，普攻及武器攻速 +'+n*20+'%',
    apply:n=>{ game.player.speed*=1+n*.07; game.siege.attackSpeed+=.2*n; }
  },
  {
    name:'擴域符', icon:16,
    describe:n=>'施法距離 +'+n*14+'，範圍 +'+n*8+'%。瞄準 300 距離外，落點附近一敵的射擊至少延遲 1 秒。',
    apply:n=>{ game.rangeBonus+=n*14; game.areaBonus+=n*.08; game.devices.levels.lens=1; }
  },
  {
    name:'城防工事', icon:9,
    describe:n=>'柵欄耐久 +'+n*32+'，城門修復 20，攻城傷害減 1（最低 1）',
    apply:n=>{
      game.siege.fence+=32*n;
      game.siege.chippedFence.clear();
      game.gate=Math.min(100,game.gate+20);
      game.siege.wallArmor++;
    }
  },
  {name:'冰之書',icon:8,describe:()=>'每棄一張未出手的水牌，隨機向一敵落下一枚冰錐，基礎水傷 '+iceBookDamage+'。',available:()=>!game.siege.ice,apply:()=>game.siege.ice=true},
  {name:'戰塔',icon:10,describe:()=>'城牆部署連射弩塔',apply:()=>addTower('tower')},
  {name:'炮塔',icon:11,describe:()=>'部署範圍轟擊炮塔',apply:()=>addTower('cannon')},
  {name:'聚能',icon:17,describe:n=>'魔法傷害 +'+n*7+'%',apply:n=>game.power+=n*.07},
  ...deviceRewards,
  ...treasuryRewards,
  ...duoRewards,
];

function rollRarity(source) {
  let roll = runRandom() * 100;
  return (rarityWeights[source] || rarityWeights.level).findIndex(weight => (roll -= weight) < 0);
}

function setMode(next) {
  if(next!=='playing')wallAim=null;
  const previous=mode;
  mode = next;
  if(next==='title'||next==='roster')soundscape.hush(true);
  else if(next==='paused'||next==='pause')soundscape.hush();
  if(next==='playing' && !game.introduced && !game.rewards.includes('opening') && game.augments.length){
    game.introduced=true;soundscape.hero('intro',4);
  }
  byId('roster-home').hidden=next!=='roster';
  syncTitleFilm();
  syncPlayClock();
  stage.classList.remove('card-focus');
  byId('owned-augments').hidden = true;
  byId('shop-shelf').hidden = mode !== 'shop';
  byId('run-report').hidden = mode !== 'win' && mode !== 'lose';
  byId('overlay').dataset.mode = mode;
  byId('overlay').classList.toggle('title-screen', next === 'title');
  if (mode !== 'playing') {
    mineFinger=null;
    resetHudGuide();
    if (game) game.siege.placing=false;
    clearPointer();
    clearThumbAim();
    clearJoystick();
    padAim = null;
    keys.clear();
  }
  byId('overlay').hidden = mode === 'playing';
  soundscape.quiet(orientationBlocked || !['playing','title'].includes(mode));
  if (next==='playing' && ['reward','equipment','shop'].includes(previous))checkpoint.write();
}

function displayReward(pending=null) {
  setMode('reward');
  soundscape.play('level');
  const source = pending?.source ?? game.rewards.shift();
  showPanel(source==='opening' ? '開局三選一' : '三選一增幅', rewardSources[source] + ' · 選擇一項增幅', '手牌上限 ' + game.handLimit + ' 張');
  const options = rewards.filter(r=>!r.available || r.available());
  if(!pending)shuffle(options);
  const picks=[];
  const canFinish=option=>deviceEvolutions.some(recipe=>
    !game.devices.evolved.has(recipe.id) && recipe.parts.includes(option.name) &&
    recipe.parts.some(part=>part!==option.name && game.augments.some(a=>a.name===part)));
  const buttons = Array.from({length:3}, (_,slot) => {
    const rarity = pending ? pending.picks[slot].rarity : rollRarity(source);
    const eligible=option=>(!option.legendaryOnly || rarity===4) && (!option.purpleOnly || rarity===3);
    const partner=!pending && slot===1 && runRandom()<.5 ? options.findIndex(option=>eligible(option) && canFinish(option)) : -1;
    const index=pending?-1:nextChoice(options,eligible,partner,picks);
    const option=pending ? rewards[pending.picks[slot].id] : options.splice(index,1)[0];
    picks.push({id:rewards.indexOf(option),rarity});
    const [label, color] = rarities[rarity];
    const potency = rarity + 1;
    const button = document.createElement('button');
    button.type = 'button';
    button.style.setProperty('--rarity', color);
    const effect = option.describe(potency);
    button.innerHTML = '<strong>' + option.name + '</strong><small>' + label + '</small><span>' + effect + '</span>';
    const iconIndex = option.icon ?? 19;
    button.prepend(augmentIcon(iconIndex,option.skillRole));
    const hint=(recipeHint(option.name)||'')+resonanceHint(option.name,true);
    if(hint){
      const note=document.createElement('em');
      note.className='recipe-hint';note.textContent=hint;button.append(note);
    }
    button.onclick = () => {
      if (mode !== 'reward' || !button.isConnected) return;
      delete game.offer;
      game.augments.push({name:option.name,rarity:label,color,iconIndex,skillRole:option.skillRole,effect});
      option.apply(potency);
      const evolved=evolveDevices();
      if(option.conduit)return chooseConduit();
      if (game.rewards.length) displayReward();
      else {
        showNotice(source === 'opening' && game.siege.role ? '技 1 · '+kitNames[game.siege.role]+(game.siege.role===1 ? '自動巡守' : (game.siege.role===3?'，沿牆架塔後出牌指揮':'，按住蓄力，放手朝正北拋雷')) : '已獲得 · ' + option.name);
        if(evolved.length) showNotice('進化 · '+evolved.map(r=>r.name).join('、'),2.5);
        setMode('playing');
      }
    };
    return button;
  });
  const actions = byId('actions');
  actions.className='choices';
  if(!pending)game.devices.recent=[...(game.devices.recent||[]).slice(-3),...picks.map(p=>rewards[p.id].name)];
  game.offer={source,picks};checkpoint.write();
  actions.replaceChildren(...buttons);
  buttons[0].focus();
}

const startButton = byId('start');
const restartButton = byId('restart');

function showPanel(title, subtitle, note) {
  stat('heading', title);
  stat('subheading', subtitle);
  stat('footnote', note);
}

function showActions(startLabel, restart = false) {
  const actions = byId('actions');
  actions.className='';
  startButton.textContent = startLabel;
  restartButton.hidden = !restart;
  actions.replaceChildren(startButton, restartButton);
  if (mode === 'paused') actions.append(settingsButton);
  startButton.focus();
}

function augmentIcon(index,skillRole) {
  const icon = document.createElement('i');
  icon.className = 'augment-sigil';
  icon.setAttribute('aria-hidden','true');
  if (skillRole !== undefined) {
    icon.classList.add('signature-art');
    icon.dataset.role = skillRole;
    return icon;
  }
  if(index===44||index===45){
    icon.classList.add('duo-sigil');
    icon.style.backgroundPosition=index===44?'left center':'right center';
    return icon;
  }
  if(index>=32&&index<44){vaultImage(icon,index-32);return icon;}
  const isDevice=index>=20;
  if(isDevice) icon.classList.add('device-sigil');
  const cell=isDevice ? index-20 : index;
  icon.style.backgroundPosition=(cell%4*100/3)+'% '+(Math.floor(cell/4)*100/(isDevice?3:4))+'%';
  return icon;
}

function showOwnedAugments() {
  const ledger = byId('owned-augments');
  ledger.replaceChildren();
  const title = document.createElement('h2');
  title.textContent = '本局增幅 · ' + game.augments.length;
  ledger.append(title);
  const groups = new Map();
  for (const a of game.augments) {
    const key = a.name + a.rarity + a.effect;
    const row = groups.get(key);
    if (row) row.count++;
    else groups.set(key,{...a,count:1});
  }
  for(const recipe of deviceEvolutions){
    if(game.devices.evolved.has(recipe.id)) groups.set(recipe.id,{name:recipe.name,rarity:'進化',color:'#f3d388',
      iconIndex:32+deviceEvolutions.indexOf(recipe),effect:recipe.effect,count:1});
  }
  for (const a of groups.values()) {
    const row = document.createElement('article');
    row.style.setProperty('--rarity',a.color);
    const detail = document.createElement('div');
    detail.innerHTML = '<strong>'+a.name+(a.count>1?' ×'+a.count:'')+'</strong> <small>'+a.rarity+'</small><p>'+a.effect+'</p>';
    const hint=(recipeHint(a.name)||'')+resonanceHint(a.name);
    if(hint){const note=document.createElement('p');note.className='recipe-hint';note.textContent=hint;detail.append(note);}
    row.append(augmentIcon(a.iconIndex,a.skillRole),detail);
    ledger.append(row);
  }
  ledger.hidden = false;
  ledger.scrollTop = 0;
}

function pause() {
  if (mode === 'paused') {
    if(!checkpoint.current())return checkpoint.stale();
    setMode('playing');
    if(game.transition)soundscape.quiet(true);
    return;
  }
  if (mode !== 'playing') return;
  showPauseMenu();
}

function showPauseMenu() {
  setMode('paused');
  showOwnedAugments();
  showPanel('暫停', '本局裝備與增幅',
    '元素疲勞　' + elements.map((element, index) => element.name + ' ' + game.fatigue[index]).join('　'));
  showActions('繼續守城', true);
  const save=checkpoint.saveButton();
  const fatigue=document.createElement('button');
  fatigue.dataset.ui='book';
  fatigue.textContent='疲勞 · '+game.fatigue.map((n,i)=>elements[i].name+n).join(' ');
  fatigue.onclick=()=>{
    stat('footnote','技能涉及嘅元素 +1 層，其餘 −1，最多 5 層。按牌數加權。各層傷害 100/100/95/90/85/80%，HIT 100/90/70/50/30/20%。');
  };
  const leave=document.createElement('button');
  leave.dataset.ui='exit';leave.textContent='放棄本局';
  leave.onclick=()=>{
    setMode('leave');
    showPanel('返回主目錄？','中途退出會放棄本局所有獎勵，金幣亦不會入庫。','');
    const cancel=document.createElement('button'), confirm=document.createElement('button');
    cancel.dataset.ui='back';confirm.dataset.ui='close';cancel.className='primary';cancel.textContent='留在暫停選單';cancel.onclick=showPauseMenu;
    confirm.textContent='放棄本局並退出';
    confirm.onclick=()=>{ checkpoint.close();game=null;ghosts.replaceChildren();returnToTitle(); };
    byId('actions').replaceChildren(cancel,confirm);cancel.focus();
  };
  byId('actions').append(save,fatigue,leave);
  byId('actions').className='battle-pause';
  if (padActive) stat('subheading','右搖桿捲動增幅 · View／− 開商店');
}

const academyButton=byId('academy-open'), bestiaryButton=byId('bestiary-open');
const titleMarkup=byId('heading').innerHTML, titleSubtitle=byId('subheading').textContent, titleFootnote=byId('footnote').textContent;
academyButton.onclick=()=>showAcademy();
byId('academy').addEventListener('close',()=>{
  if(mode==='roster') renderRoster(academyReturnRole);
});
bindActionTap(byId('extra-skill'), useExtraSkill,()=>game.extraSkill?.id!=='rampart');
bindRampart(byId('extra-skill'));
byId('roster-home').onclick=returnToTitle;
function returnToTitle() {
  setMode('title');byId('hud').hidden=true;
  showPanel('',titleSubtitle,titleFootnote);byId('heading').innerHTML=titleMarkup;
  showActions('開始守城');byId('actions').append(academyButton,grimoireButton,bestiaryButton,settingsButton);
  checkpoint.title();
}
async function bankResult(run,cleared) {
  const coins=Math.floor(run.gold * carryPercent / 100),retry=byId('vault-retry');
  const breakdown='餘額 '+run.gold+' × '+carryPercent+'%　·　帶走 +'+coins;
  retry.hidden=true;
  stat('result-vault',breakdown+'，正在存入金庫…');
  try {
    await vaultAction({run:run.runId,role:run.siege.role,cleared,coins});
    if(game===run)stat('result-vault',breakdown+'　·　金庫 '+academyProfile.gold+' 金幣　·　最佳守住 '+academyProfile.best[run.siege.role]+' 波');
  } catch {
    if(game!==run)return;
    stat('result-vault','金庫未能儲存，本局 '+coins+' 金幣待入帳。');
    retry.hidden=false;retry.onclick=()=>bankResult(run,cleared);
  }
}
function finish(won) {
  if(mode==='win' || mode==='lose') return;
  if(!checkpoint.current())return checkpoint.stale();
  checkpoint.close();
  setMode(won ? 'win' : 'lose');
  soundscape.play(won ? 'win' : 'lose');soundscape.hero(won?'win':'lose',5);
  const role=game.siege.role, cleared=won ? campaignLimit() : game.wave;
  const detail=won ? '成功守住城門' : game.gate ? '守城法師已倒下' : '城門失守';
  const clock=Math.floor(game.time/60)+':'+String(Math.floor(game.time)%60).padStart(2,'0');
  showPanel(won ? '裂縫已封閉' : '守城失敗',roster[role][0]+' · '+detail+' · 第 '+(game.wave+1)+' 波',
    'Lv '+game.level+'　·　城門 '+game.gate+'%　·　剩餘金幣 '+game.gold);
  stat('result-stats',clock+' 戰鬥時間　·　擊倒 '+game.defeated+'　·　出牌 '+game.handsPlayed+' 次');
  void bankResult(game,cleared);
  const items=Object.keys(slotLabels).map(slot=>game.siege[slot]).filter(Boolean);
  const counts=new Map();
  for(const a of game.augments) counts.set(a.name,(counts.get(a.name)||0)+1);
  stat('result-gear', items.length ? items.map(gearName).join('、') : '未裝備');
  stat('result-augments', [...counts].map(([name,n])=>n>1 ? name+' ×'+n : name).join('、') || '未取得');
  const totals=[...game.damageTotals].sort((a,b)=>b[1]-a[1]);
  const total=totals.reduce((sum,[,v])=>sum+v,0);
  const output=byId('result-damage');
  output.replaceChildren();
  for(const [name,value] of totals){
    const row=document.createElement('div'),label=document.createElement('span'),number=document.createElement('b');
    label.textContent=name;
    const percent=Math.round(value/total*100);
    number.textContent=Math.round(value).toLocaleString()+' · '+percent+'%';
    row.style.setProperty('--share',percent+'%');
    row.append(label,number);
    output.append(row);
  }
  if(!totals.length) output.textContent='本局未造成傷害';
  byId('run-report').scrollTop=0;
  showActions('再玩一局');
  const home=document.createElement('button');home.dataset.ui='back';home.textContent='返回主畫面';home.onclick=returnToTitle;byId('actions').append(home);
}

function toggleSound() {
  byId('sound').setAttribute('aria-pressed', soundscape.toggle());
}

startButton.onclick = () => {
  if (orientationBlocked) return;
  if (mode === 'paused') return pause();
  void soundscape.start();
  if(mode==='title' && checkpoint.hasSave())return checkpoint.confirmNew();
  chooseCharacter();
};
restartButton.onclick = ()=>{
  if(mode!=='paused')return chooseCharacter();
  setMode('leave');
  showPanel('重新開始？','放棄本局所有獎勵並返回選角。','');
  const back=document.createElement('button'),again=document.createElement('button');
  back.dataset.ui='back';back.textContent='返回暫停';back.onclick=showPauseMenu;
  again.dataset.ui='restart';again.textContent='確認重開';again.onclick=()=>{checkpoint.close();game=null;chooseCharacter();};
  byId('actions').replaceChildren(back,again);back.focus();
};
byId('pause').onclick = pause;
byId('sound').onclick = toggleSound;
window.addEventListener('keydown', event => {
  if (orientationBlocked || settingsDialog.open || bestiary.open || byId('academy').open || byId('grimoire').open) return;
  useGamepad(false);
  const code = event.code;
  if (['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Escape'].includes(code)) event.preventDefault();
  if(mode==='playing' && code==='Space')event.preventDefault();
  if (code === 'KeyM' && !event.repeat) toggleSound();
  if (code === 'Escape' && !event.repeat) {
    if(mouseAim){stopMouseAim();return;}
    if(wallAim)wallAim=null;
    else if(mode==='roster'||mode==='overwrite')returnToTitle();
    else if(mode==='leave') showPauseMenu();
    else if(mode === 'shop') shopBack();
    else if(thumbAim) clearThumbAim();
    else if(game?.siege.placing) game.siege.placing=false;
    else if (pointer) clearPointer();
    else if (padAim) clearSelection();
    else pause();
  }
  if(mode==='playing' && game.transition){if(['Space','Enter'].includes(code))game.transition.skip=true;return;}
  if(mode==='playing' && code==='KeyX' && !event.repeat){clearSelection();return;}
  if(mode==='playing' && !event.repeat && !pointer && !thumbAim && !padAim) {
    if(['KeyC','KeyF','KeyR','KeyQ','KeyE'].includes(code))stopMouseAim();
    if(code==='KeyT')toggleBattleSpeed();
    if(code==='KeyC') findHand();
    if(code==='KeyF') useHandShortcut();
    if(code==='KeyR')deployField();
    if(code==='KeyQ') game.siege.role===3 ? holdTower('key') : beginClone();
    if(code==='KeyE')game.extraSkill?.id==='rampart'?beginWall('key'):useExtraSkill();
    if(code==='Space')startMouseAim();
  }
  if (mode === 'playing' && !game.transition) keys.add(code);
});
window.addEventListener('keyup',event=>{
  keys.delete(event.code);
  if(event.code==='KeyQ'){
    if(towerHold?.input==='key')releaseTower('key');
    else releaseMine();
  }
});
byId('skip-chapter').onclick=()=>{if(game?.transition)game.transition.skip=true;};
byId('third-skill').onclick=deployField;
window.addEventListener('blur', () => {
  stopMouseAim();
  if (!orientationBlocked && mode === 'playing') pause();
});

function polygon(points, fill, stroke) {
  ctx.beginPath();
  ctx.moveTo(...points[0]);
  for (const vertex of points.slice(1)) ctx.lineTo(...vertex);
  ctx.closePath();
  ctx.fillStyle = fill;
  ctx.fill();
  if (stroke) {
    ctx.strokeStyle = stroke;
    ctx.stroke();
  }
}

function ellipse(x, y, rx, ry, color) {
  ctx.beginPath();
  ctx.ellipse(x, y, rx, ry, 0, 0, TAU);
  ctx.fillStyle = color;
  ctx.fill();
}

function addSparks(x, y, color, count, shape = 'ember', mapOnly=false) {
  for (let index = 0; index < count; index++) {
    const angle = random(0, TAU);
    const speed = random(18, 133);
    const life = random(.21, .52);
    game.particles.push({mapOnly,
      x, y, color, shape, size: random(1.5, 4), life, maxLife: life,
      vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed - 19,
    });
  }
}

function drawParticle(particle) {
  const { x, y, size, shape, color } = particle;
  if(particle.mapOnly && y+size*2>=MAP_FX_EDGE)return;
  ctx.globalAlpha = Math.max(0, particle.life / particle.maxLife) * .75;
  if (shape === 'drop') ellipse(x, y, size * .67, size * 1.2, color);
  else if (shape === 'shard') polygon([[x - size, y - 2], [x + 2, y - size], [x + size, y + size]], color);
  else if (shape === 'streak') polygon([[x - size * 2, y + 2], [x, y - size], [x + size * 2, y - 2]], color);
  else if (shape === 'star') polygon([[x, y - size * 2], [x + size, y], [x, y + size * 2], [x - size, y]], color);
  else ellipse(x, y, size, size, color);
  ctx.globalAlpha = 1;
}

function drawRift(time) {
  const shimmer = game?.enemies.some(enemy => enemy.boss) ? .28 + Math.sin(time * 8) * .19 : .12;
  const glow = ctx.createLinearGradient(0, 0, 0, 41);
  glow.addColorStop(0, 'rgba(153, 78, 219, ' + shimmer + ')');
  glow.addColorStop(1, 'rgba(143, 79, 223, 0)');
  ctx.fillStyle = glow;
  ctx.fillRect(LEFT, 0, RIGHT - LEFT, 41);
  const points = [];
  for (let x = LEFT; x <= RIGHT; x += 8) {
    points.push([x, 10 + Math.sin(x * .036 + time * 2.3) * 2.6 + Math.sin(x * .283 + time * 4) * 2]);
  }
  ctx.beginPath();
  for (const [x, y] of points) ctx.lineTo(x, y);
  ctx.lineWidth = 8;
  ctx.strokeStyle = '#17091f';
  ctx.stroke();
  ctx.lineWidth = 2.1;
  ctx.strokeStyle = '#bc76ed';
  ctx.stroke();
  for (let index = 0; index < 23; index++) {
    const phase = (time * (13 + index % 3) + index * 19) % 31;
    const x = LEFT + 9 + (index * 97) % (RIGHT - LEFT - 18);
    ctx.globalAlpha = (1 - phase / 31) * .55;
    ellipse(x + 5 * Math.sin(phase * .16), phase + 12, 1.3, 1.6, '#e0a2ff');
  }
  ctx.globalAlpha = 1;
}

const heroRelease=loadModel('cast-directions');
// Eye lines are located on the idle drawings, in source pixels. No face scaling.
const lids=[
  [[102,31],[87,30,96],[76,32,87],[63,30,72],[58,31]],
  [[60,17],[51,15,57],[45,15,51],[39,15,45],[36,17]],
  [[100,28],[82,26,91],[78,28,88],[69,26,78],[60,28]],
  [[103,32],[85,34,94],[74,35,86],[66,34,75],[57,32]]
];
function blink(player,time,breath){
  const role=game.siege.role,eye=lids[role][player.facing-2];
  if(!eye||matchReducedMotion.matches)return;
  const phase=(time+(player.idlePhase??0)+role*.47)%(3.53+.28*role);
  if(phase<2.7||phase>2.83)return;
  const scale=70/(role===1?96:160);
  for(const x of [eye[0],eye[2]]){
    if(!x)continue;
    const y=-56-breath+eye[1]*(70+breath)/(role===1?96:160);
    ellipse(x*scale-35,y,1.62,1.06,'#e3ab8a');ellipse(x*scale-35,y+.38,1.56,.46,'#431e28');
  }
}
// One planted lower body. Torso and head follow a separate support curve.
// Idle breathing is taken up at the waist, leaving the face at native scale.
function bodyMotion(p,time){
  const role=game.siege.role, angle=p.facing*Math.PI/4;
  const moving=p.moving, phase=(p.walkPhase||0)*TAU, quiet=matchReducedMotion.matches;
  const t=time+(p.idlePhase??0)+(p.bornAt??0);
  const summon=role===1&&(p.puppetPoseAt??-1)>(p.castAt??-1);
  const age=time-((summon?p.puppetPoseAt:p.castAt)??-1),acting=age>=0&&age<.36;
  const kind=summon?'fixed':p.poseKind||'card';
  const cue=kind==='auto'?.043:kind==='fixed'&&role===2?.09:[.068,.084,.072,.081][role];
  const reach=acting?Math.sin(Math.PI*clamp((age-cue+.018)/(.347-cue),0,1)):0;
  const load=acting?Math.sin(Math.PI*clamp(age/cue,0,1)):0;
  const pulse=acting?Math.sin(Math.PI*age/.36):0;
  const swing=(reach*[4.6,2.2,3.9,3.1][role]-load*1.7)*(kind==='auto'?.55:1);
  const foot=Math.cos(phase);
  const rest=Math.sin(t*(1.42+role*.1)+role);
  const shift=moving?foot*[1.55,1,1.32,1.85][role]:1.8*rest;
  const lift=moving?Math.sin(phase)**2*[2.4,1.42,1.98,2.2][role]:1.16*Math.sin(t*2.95+role)+.46*rest;
  const weight=quiet?.18:1;
  const dx=weight*(shift+Math.sin(angle)*swing);
  const dy=weight*(-lift-.58*Math.cos(angle)*swing+load*[2.4,1.1,3,2][role]-reach*.74);
  return {role,t,moving,phase,angle,dx,dy,age,acting,kind,cue,load,reach,pulse,quiet};
}

// Tapered, double-sided silk following the shoulder. Control points respond
// later towards the tip. Foot contacts and spell release never move the root.
const costumeTrim=[
  ['#60142a','#d43233','#ff9361'],['#3c1325','#952d4c','#efbc77'],
  ['#231f52','#696bb8','#c8c6ff'],['#163537','#34736d','#ecb655']
];
function drawMantle(p,m){
  const {role,t,angle,moving,dx,dy,phase,age,acting,quiet}=m;
  const yaw=(moving?p.walkFacing??p.facing:p.facing)*Math.PI/4;
  const [shadow,fabric,trim]=costumeTrim[role];
  const side=Math.sin(yaw)>.1?-1:1;
  const wind=quiet?0:(moving?1:.42);
  const sway=wind*Math.sin(phase+4.1*t);
  const rise=acting&&!quiet?Math.sin(Math.PI*clamp((age-.055)/.305,0,1)):0;
  const rootY=[-34,-19,-28,-21][role]+dy;
  const length=[34,25,31,21][role]*(.76+.24*wind);
  for(let i=0;i<(role===3?1:2);i++){
    const scale=i===0?1:.74,k=i?-1:1;
    const width=[4.6,3.6,2.7,2.35][role]*scale;
    const x0=dx+side*5*k,y0=rootY+i*3;
    const x1=x0+side*k*(8+2*wind);
    const y1=y0+5+sway*k;
    const x2=x0+side*scale*(k*15+9*wind+3*rise);
    const y2=y0+length*.27+Math.cos(yaw)*6-4*sway*k;
    const x3=x0+scale*(-Math.sin(yaw)*length*.55+side*(k*13+7*wind+rise*7));
    const y3=y0+scale*(14+Math.cos(yaw)*length*.3-12*rise+wind*6*Math.sin(t*5-1.4+i));
    const g=ctx.createLinearGradient(x0,y0,x3,y3);
    g.addColorStop(0,shadow);g.addColorStop(.42,fabric);g.addColorStop(.63,shadow);g.addColorStop(.97,fabric);
    ctx.fillStyle=g;ctx.beginPath();ctx.moveTo(x0,y0);
    ctx.bezierCurveTo(x1,y1-width,x2,y2-width,x3,y3);
    ctx.bezierCurveTo(x2,y2+width*.6,x1,y1+width,x0,y0+width);ctx.fill();
    ctx.strokeStyle=trim;ctx.lineWidth=.67;
    ctx.beginPath();ctx.moveTo(x0,y0+width*.74);
    ctx.bezierCurveTo(x1,y1+width*.54,x2,y2+width*.29,x3,y3);ctx.stroke();
  }
}

function drawHeroAction(sprite,p,time){
  const m=bodyMotion(p,time);
  const {role,t,moving,angle,dx,dy,age,acting,kind,cue,reach,pulse,quiet}=m;
  const dir=p.facing,feet=moving?p.walkFacing??dir:dir;
  const idle=(t+role*.51)%(6.75+.64*role);
  const flourish=!moving&&!acting&&!quiet&&idle>4&&idle<5.18;
  const step=Math.min(9,Math.floor((p.walkPhase||0)*10));
  const stride=moving&&strideArt(role);
  const walking=!!stride?.naturalWidth;
  drawMantle(p,m);
  const cloth=role===1&&conductorArt.naturalWidth;
  const {dir:handDir,phase}=conductorPose(p,time);
  const releasing=acting&&age>=cue&&age<(kind==='auto'?.183:.245);
  const fixed=acting&&kind==='fixed';
  // Kneeling frames have their own supporting leg. Use only while stationary.
  const planted=acting&&!moving&&!quiet&&role!==1;
  const prepare=acting&&age<cue;
  const low=planted&&prepare&&kind!=='auto'&&age>=cue*.33;
  const row=low?2:releasing?3:acting&&age<.318?1:flourish&&idle<4.84?1:0;
  const frame=(image,cols,rows,x,y)=>({
    image:cleanSheet(image,cols,rows),w:image.width/cols,h:image.height/rows,x,y
  });
  const action=frame(sprite,8,4,dir,row);
  const gait=walking?frame(stride,8,10,feet,step):action;
  const hands=cloth?frame(conductorArt,8,12,handDir,phase):null;
  const legs=cloth?frame(conductorArt,8,12,feet,moving?Math.floor(p.walkPhase*12)%12:0):gait;
  const upper=hands||(!acting&&walking&&dir===feet?gait:action);
  const segment=(art,start,end,x,y,height=end-start)=>{
    const {image,w,h}=art;
    ctx.drawImage(image,art.x*w,art.y*h+start*h/70,w,h*(end-start)/70,x-35,y,70,height);
  };
  ctx.save();
  if(fixed&&releasing&&!moving&&heroRelease.naturalWidth){
    // A dedicated north/south/east/west and diagonal release for each role.
    const pose=frame(heroRelease,8,4,(dir+4)%8,role);
    const pivot=[.19,.08,.15,.105][role]*Math.sin(angle+.68)*reach;
    ctx.translate(dx*.58,9);ctx.rotate(quiet?0:pivot);
    segment(pose,0,70,0,-63,68);
  }else{
    const hip=cloth?47:45;
    // Compress at the waist; the head is translated rigidly. Keep stance
    // changes above the ankles so the soles do not skate during idle.
    const hipX=dx*.46;
    ctx.save();ctx.translate(hipX,hip-56);
    ctx.transform(1,0,-hipX/(70-hip),1,0,0);
    segment(legs,hip,70,0,0);
    ctx.restore();
    const offset=flourish?Math.sin((idle-4)*Math.PI/1.18):0;
    const turn=(role===2?-1:1)*(offset*1.76+reach*[1.6,.68,2.27,1.37][role]);
    const shoulder=24;
    const shoulderX=dx+turn*Math.cos(angle);
    const shoulderY=-56+shoulder+dy;
    ctx.save();ctx.translate(hipX,hip-56);
    ctx.transform(1,0,(hipX-shoulderX)/(hip-shoulder),1-dy/(hip-shoulder),0,0);
    segment(upper,shoulder,hip,0,shoulder-hip);
    ctx.restore();
    segment(upper,0,shoulder,shoulderX,shoulderY-shoulder);
    if(!acting&&!moving&&!row){
      ctx.save();ctx.translate(shoulderX,dy);blink(p,time,0);ctx.restore();
    }
  }
  ctx.restore();
  if(acting){
    const mask=kind==='card'&&p.castMask?p.castMask:[1,5,11,8][role];
    const x=dx+Math.sin(angle)*[21,15,21,19][role],y=-24+dy-12*Math.cos(angle);
    magicVolume.light(mask,x,y,18+12*reach,pulse*(quiet?.22:.53));
    if(kind==='card' && !p.castMapOnly)spellMotion.grip(ctx,mask,x,y,angle,age,cue);
    if(role===1){
      for(const side of [-1,1]){
        const point=conductorGrip(p,time,side,m);
        magicVolume.light(5,point.x,point.y,11+9*reach,pulse*.63);
      }
    }
  }
}
function conductorGrip(p,time,side,m=bodyMotion(p,time)){
  const {dir,phase}=conductorPose(p,time);
  const anchors=conductorHands[dir],i=side<0?0:2,t=phase*Math.PI/6;
  return {x:(-35+70*(anchors[i]/160+side*(.016+.016*Math.cos(t))))+m.dx*.62,
          y:-56+70*(anchors[i+1]/160-.054-side*.038*Math.sin(t))+m.dy*.51};
}

function drawMage(player, time) {
  if(player===game.player&&phaseActive())ctx.globalAlpha*=.62;
  else if (player.invulnerable > 0 && Math.floor(player.invulnerable * 19) % 2) ctx.globalAlpha = .55;
  ctx.save();
  ctx.translate(player.x, player.y+12);
  ctx.scale(modelScale,modelScale);
  ctx.translate(0,-12);
  ellipse(0, 12, 17, 6, '#090a13a0');
  const glowAge=time-(game.levelGlowAt ?? -5);
  const glow=player===game.player && glowAge>=0 && glowAge<1.1 ? Math.sin(Math.PI*glowAge/1.1) : 0;
  if(glow){
    ctx.save();ctx.globalAlpha*=glow;ctx.strokeStyle='#ffe7a2';ctx.lineWidth=2;
    ctx.beginPath();ctx.ellipse(0,11,18+glowAge*12,5+glowAge*3,0,0,TAU);ctx.stroke();
    if(!matchReducedMotion.matches)for(let i=0;i<6;i++){
      const t=(glowAge*.8+i/6)%1,x=Math.sin(i*2.4)*22;
      ellipse(x,6-56*t,1.2,2.4,'#ffe7ad');
    }
    ctx.restore();
    ctx.shadowColor='#ffdd80';ctx.shadowBlur=4+7*glow;
  }
  const hurtAge=time-(player.hitAt ?? -5);
  if (hurtAge<.22) ctx.rotate(.1*Math.sin(hurtAge/.22*Math.PI*2)*(1-hurtAge/.22));
  const sway = Math.sin(time * 8) * 1.5;
  const throwAge=time-(player.throwAt ?? -1);
  if (game.siege.role===2 && throwAge<.32) {
    const lean=throwAge<.09 ? -.11*Math.sin(Math.PI*throwAge/.09) : .17*Math.sin(Math.PI*(throwAge-.09)/.23);
    ctx.rotate(player.throwSide*lean);
  }
  const specialist = heroSprites[game.siege.role];
  if (specialist?.naturalWidth) {
    drawHeroAction(specialist, player, time);
  } else if (apprentice.complete && apprentice.naturalWidth) {
    const cell = apprentice.naturalWidth / 4;
    const sx = (player.facing % 4) * cell;
    const sy = Math.floor(player.facing / 4) * cell;
    ctx.drawImage(cleanSheet(apprentice,4,2), sx, sy, cell, cell, -36, -56 + sway, 72, 72);
  } else {
    polygon([[-8, -9], [8, -9], [13, 12], [0, 16], [-13, 12]], '#2a5c68', '#b0dfdb');
    ellipse(0, -9, 7, 7, '#e6b296');
    polygon([[-7, -11], [-9, -20], [-2, -16], [1, -24], [5, -17], [9, -19], [6, -11]], '#743e2e');
    polygon([[6, -4], [-12, -6], [-20, 1 + sway], [-13, 4 + sway]], '#cb5137');
  }
  ctx.restore();
  ctx.globalAlpha = 1;
}

function drawEnemy(enemy, time) {
  const { x, y, radius, shooter, boss, rare, captain } = enemy;
  const color = elements[enemy.element].light;
  drawEnemyBody(enemy,time);

  drawEnemyIntent(enemy,time);
  if(isWinged(enemy.skin))drawShock(enemy,time);
  const ground=enemy.skin>=14 && !airborne(enemy);
  const sizeRatio=ground?(isWinged(enemy.skin)?1.98:2.63):3.5;
  const headHeight=Math.min(y-11,radius*sizeRatio*modelScale*enemyZoom(enemy));
  if (enemy.breacher && !enemy.breachSpent) {
    const charging=enemy.breachStart!=null;
    ctx.save();
    ctx.strokeStyle=charging ? '#ffad55' : '#ffdf93';
    ctx.lineWidth=2.5;
    ctx.beginPath();
    ctx.moveTo(x-6,y-headHeight-9);ctx.lineTo(x,y-headHeight-3);ctx.lineTo(x+6,y-headHeight-9);
    ctx.stroke();
    if (charging) {
      ctx.beginPath();
      ctx.arc(x,y,radius+5,-Math.PI/2,-Math.PI/2+TAU*clamp((time-enemy.breachStart)/breachWindup,0,1));
      ctx.stroke();
    }
    ctx.restore();
  }
  if (enemy.aimAngle != null) {
    ctx.save();
    ctx.translate(x,y);
    ctx.rotate(enemy.aimAngle);
    ctx.strokeStyle = '#ffce85';
    ctx.globalAlpha = .55+.4*(1-clamp(enemy.shot/.55,0,1));
    ctx.lineWidth = 2;
    ctx.beginPath();
    const offsets=enemy.boss?(enemy.lockedFan||bossPattern(enemy)):enemy.captain||enemy.rare||game.wave>=4 && !enemy.pack && enemy.skin===1?archerFan:[0];
    for(const heading of offsets){
      ctx.moveTo(radius*Math.cos(heading),radius*Math.sin(heading));
      ctx.lineTo((radius+42)*Math.cos(heading),(radius+42)*Math.sin(heading));
    }
    ctx.stroke();
    ellipse(radius,0,3,3,'#fff1c8');
    ctx.restore();
  }
  if (boss || captain || rare || enemy.hp < enemy.maxHp) {
    const half=radius*(boss?1.78:captain?1.38:1),height=boss?6:4;
    // On entry, keep the gauge below a clipped silhouette and outside the wave clock.
    const entering=(boss||captain) && y-headHeight<59;
    const barX=clamp(x,viewLeft+half+3,viewLeft+viewSpan-half-3);
    const barY=entering?Math.max(131,y+radius*modelScale*enemyZoom(enemy)*1.12):y-headHeight-height;
    if(boss||captain){
      ctx.fillStyle=boss?'#a78461':'#594b4b';
      ctx.fillRect(barX-half-2,barY-1,half*2+4,height+2);
    }
    ctx.fillStyle = '#090e17';
    ctx.fillRect(barX-half,barY,half*2,height);
    ctx.fillStyle = boss ? '#da90fa' : color;
    ctx.fillRect(barX-half,barY,half*2*clamp(enemy.hp/enemy.maxHp,0,1),height);
  }
}

function traceShape(g) {
  const {spell,origin,point,reach,size,angle}=g;
  ctx.beginPath();
  if (spell.shape === 'area') {
    ctx.arc(point.x, point.y, size, 0, TAU);
  } else if (spell.shape === 'cone') {
    ctx.moveTo(origin.x, origin.y);
    ctx.arc(origin.x, origin.y, reach, angle - size, angle + size);
    ctx.closePath();
  } else {
    ctx.save();
    ctx.translate(origin.x, origin.y);
    ctx.rotate(pathAngle(g));
    traceBands(ctx,g);
    ctx.restore();
  }
}

function drawAim() {
  if (thumbAim?.placing || thumbAim?.cancel) return;
  const point = liveHandAim();
  if (!point) return;
  const cards=chosenCards(), type=handType(cards);
  const spell=spells[type];
  if (!spell) return;
  const aim = aiming(spell, point);
  ctx.save();
  ctx.beginPath();
  ctx.rect(LEFT, 24, RIGHT - LEFT, WALL_BOTTOM - 24);
  ctx.clip();
  ctx.beginPath();
  if(type!=='royal')ctx.arc(aim.origin.x, aim.origin.y, aim.reach, 0, TAU);
  ctx.setLineDash([7, 5]);
  ctx.lineWidth = 1.7;
  ctx.strokeStyle = '#a3e1fa';
  ctx.stroke();
  ctx.setLineDash([]);
  const weather=type==='royal'||fieldType(type,cards);
  if(game.siege.role===3 && !weather){
    for(const tower of game.siege.units){
      if(distance(point,tower)>towerRange())continue;
      ctx.strokeStyle='#a5ecdf';ctx.setLineDash([4,6]);
      ctx.beginPath();ctx.moveTo(tower.x,tower.y);ctx.lineTo(point.x,point.y);ctx.stroke();ctx.setLineDash([]);
    }
    if(!nearest(point,game.enemies,trained('lock')?100:80)){
      ctx.fillStyle='#72ffdb18';ctx.fillRect(point.x-52,24,104,WALL_TOP-24);
    }
  }
  if(weather){
    ctx.beginPath();
    ctx.rect(LEFT,24,RIGHT-LEFT,WALL_TOP-24);
  } else traceShape(aim);
  const legal = aim.legal && game.player.mana >= spell.cost;
  ctx.strokeStyle = legal ? '#94f4d6' : '#ff7978';
  ctx.fillStyle = legal ? '#5cf3be26' : '#ff66662c';
  ctx.fill();
  ctx.stroke();
  ctx.beginPath();
  ctx.arc(point.x, point.y, 8, 0, TAU);
  ctx.moveTo(point.x - 13, point.y);
  ctx.lineTo(point.x + 13, point.y);
  ctx.moveTo(point.x, point.y - 13);
  ctx.lineTo(point.x, point.y + 13);
  ctx.stroke();
  if(mouseAim){
    const x=clamp(point.x,LEFT+72,RIGHT-72),y=clamp(point.y+32,46,WALL_BOTTOM-18);
    ctx.font='bold 15px sans-serif';ctx.textAlign='center';
    ctx.lineWidth=3;ctx.strokeStyle='#101722';
    const prompt=legal?(weather?'左鍵施放 · 全場':'左鍵施放'):(aim.legal?'MP 不足':'超出範圍');
    ctx.strokeText(prompt,x,y);ctx.fillStyle=legal?'#b4ffdf':'#ffadab';ctx.fillText(prompt,x,y);
  }else if(weather){
    ctx.font='bold 14px sans-serif';
    ctx.fillStyle='#101722e8';ctx.fillRect(point.x+13,point.y-24,40,20);
    ctx.fillStyle=legal?'#c1f4df':'#ffadab';ctx.fillText('全場',point.x+18,point.y-9);
  }
  ctx.restore();
}

function render(time) {
  ctx.clearRect(viewLeft,0,viewSpan,H);
  drawRift(time);
  if (!game) return;
  drawGroundLight(time);
  drawGateImpact(time);
  reflectedLight.draw(time);
  drawFields();
  drawFrontierGround(time);
  paintRelics(time);
  drawTowerRanges();
  drawSiege(time);
  drawAim();
  drawFalls(time);
  for (const drop of game.drops) drawLoot(drop,time);
  for (const enemy of game.enemies.slice().sort((a,b)=>a.y-b.y)) drawEnemy(enemy, time);
  for (const effect of game.siege.spellShows){
    if(effect.geometry?.spell===spells.royal)overField(drawBattleSpell,effect,time);
    else drawBattleSpell(effect,time);
  }
  for(const rite of game.riteEffects){
    if(rite.mapOnly)overField(drawSignatureRite,rite,time);
    else drawSignatureRite(rite,time);
  }
  for (const particle of game.particles) drawParticle(particle);
  if(game.frostPulse!==undefined && time-game.frostPulse<.65){
    const t=clamp((time-game.frostPulse)/.65,0,1);
    ctx.save();
    ctx.globalCompositeOperation='screen';ctx.globalAlpha=(1-t)*.76;
    const radius=game.frostOrigin.radius*(1-Math.pow(1-t,3)), center=game.frostOrigin;
    ctx.strokeStyle='#a4e6ff';ctx.lineWidth=2;
    ctx.beginPath();ctx.arc(center.x,center.y,radius,0,TAU);ctx.stroke();
    for(let i=0;i<(matchReducedMotion.matches?4:12);i++){
      const a=i*TAU/(matchReducedMotion.matches?4:12);
      materialStamp(11,center.x+radius*Math.cos(a),center.y+radius*Math.sin(a),18+28*t,25+26*t,a);
    }
    ctx.restore();
  }
  drawIceBook(time);
  paintDuoFx(time);
  drawAcademyTechnique(time);
  for(const contact of game.siege.contacts||[]){
    if(contact.weather || contact.mapOnly)overField(impactArtAt,contact,time);
    else impactArtAt(contact,time);
  }
  drawFrontierWarnings(time);
  for(const enemy of game.enemies)drawHazards(enemy,time);
  drawMortars(time);
  if(game.wardUntil>time){
    const age=game.wardDuration-(game.wardUntil-time);
    ctx.save();ctx.translate(game.player.x,game.player.y-17);
    ctx.globalCompositeOperation='screen';ctx.globalAlpha=Math.min(1,age*8,(game.wardDuration-age)*4)*.8;
    for(let i=0;i<3;i++){
      const a=age*2+i*TAU/3;
      ctx.beginPath();ctx.strokeStyle=i===1?'#adbcff':'#fbd696';
      ctx.ellipse(0,0,22,34,Math.sin(a)*.38,a,a+Math.PI);ctx.stroke();
      ellipse(22*Math.cos(a),31*Math.sin(a),2,2,'#fff5db');
    }
    ctx.restore();
  }
  drawMage(game.player, time);
  paintRival(time);
  if (game.siege.role===2) {
    for (const trap of game.siege.units) if (trap.flight) drawFlyingMine(trap,time);
  }
  if(stage.classList.contains('card-focus')&&!matchReducedMotion.matches){
    ctx.save();ctx.globalAlpha=.28;
    for(const b of game.bullets){
      const length=Math.min(.065,Math.max(0,time-b.birth));
      for(let j=1;j<=3;j++)ellipse(b.x-b.vx*j*length/3,b.y-b.vy*j*length/3,b.r*(1-.19*j),b.r*(1-.19*j),'#d1ebff');
    }
    ctx.restore();
  }
  drawShotEnds(time);
  for(const bullet of game.bullets){
    if(bullet.freezeUntil>time)magicVolume.crystal(2,bullet.x,bullet.y,0,9,13,0,3);
    drawHostileShot(bullet,time);
  }
  if (game.impact > 0) {
    ctx.strokeStyle = 'rgba(236, 69, 62, ' + game.impact * 1.5 + ')';
    ctx.lineWidth = 11;
    ctx.strokeRect(viewLeft,0,viewSpan,H);
  }
}

function pendingSkillButton() {
  return (game.siege.role===0 && game.siege.cloneReady<=game.time && fixedSkillButton.matches(':active')) ||
    byId('extra-skill').matches(':enabled:active');
}

// Only the transparent foreground canvas contains actors, loot, missiles and spell effects.
// Sampling its hand-sized corner keeps new object types and their actual animation in sync.
const handProbe=document.createElement('canvas');
const probeInk=handProbe.getContext('2d',{willReadFrequently:true});
let probeReadable=location.protocol!=='file:';
function revealOfflineObjects(nodes,rects,board){
  const s=game.siege;
  const objects=[game.player,...s.clones,...s.fadingClones,...s.units,...s.towers,...game.enemies,...game.drops,...game.bullets];
  const dx=board.width/viewSpan,dy=board.height/H;
  const bounds=objects.map(o=>{
    const x=board.left+(o.x-viewLeft)*dx,y=board.top+o.y*dy;
    const r=o.r || o.radius || (o.gear?16:24)*modelScale;
    return {left:x-r*dx,right:x+r*dx,top:y-2.2*r*dy,bottom:y+r*.55*dy};
  });
  nodes.forEach((node,i)=>{
    const r=rects[i];
    node.classList.toggle('reveal-field',bounds.some(b=>b.right>=r.left && b.left<=r.right && b.bottom>=r.top && b.top<=r.bottom));
  });
}
function revealBattleObjects(){
  const nodes=Array.from(handElement.children);
  if(!nodes.length)return;
  const rects=nodes.map(card=>card.querySelector('.card-face').getBoundingClientRect());
  const board=canvas.getBoundingClientRect();
  if(!probeReadable)return revealOfflineObjects(nodes,rects,board);
  const left=Math.max(board.left,Math.min(...rects.map(r=>r.left)));
  const top=Math.max(board.top,Math.min(...rects.map(r=>r.top)));
  const right=Math.min(board.right,Math.max(...rects.map(r=>r.right)));
  const bottom=Math.min(board.bottom,Math.max(...rects.map(r=>r.bottom)));
  if(right<=left || bottom<=top)return;
  const w=Math.ceil((right-left)/4), h=Math.ceil((bottom-top)/4);
  if(handProbe.width!==w)handProbe.width=w;
  if(handProbe.height!==h)handProbe.height=h;
  const sx=canvas.width/board.width, sy=canvas.height/board.height;
  probeInk.clearRect(0,0,w,h);
  probeInk.drawImage(canvas,(left-board.left)*sx,(top-board.top)*sy,(right-left)*sx,(bottom-top)*sy,0,0,w,h);
  let pixels;
  try{pixels=probeInk.getImageData(0,0,w,h).data;}
  catch(error){
    if(error.name!=='SecurityError')throw error;
    probeReadable=false;return revealOfflineObjects(nodes,rects,board);
  }
  const dx=w/(right-left),dy=h/(bottom-top);
  // Thin, fast missiles can fall between samples on small WebKit canvases.
  const missiles=game.bullets.map(b=>({
    x:board.left+(b.x-viewLeft)*board.width/viewSpan,
    y:board.top+b.y*board.height/H,r:(b.r+2)*board.height/H
  }));
  const overlaps=rects.map(r=>{
    if(missiles.some(b=>b.x+b.r>=r.left && b.x-b.r<=r.right && b.y+b.r>=r.top && b.y-b.r<=r.bottom))return true;
    const x0=Math.max(0,Math.floor((r.left-left)*dx)),x1=Math.min(w,Math.ceil((r.right-left)*dx));
    const y0=Math.max(0,Math.floor((r.top-top)*dy)),y1=Math.min(h,Math.ceil((r.bottom-top)*dy));
    for(let y=y0;y<y1;y++)for(let x=x0;x<x1;x++){
      if(pixels[(y*w+x)*4+3]>=38)return true;
    }
    return false;
  });
  nodes.forEach((card,i)=>card.classList.toggle('reveal-field',overlaps[i]));
}

let handProbeAt=0;
let hudRefresh = 0;
function advanceBattleFrame(dt,focused){
  if(mode!=='playing'||orientationBlocked||document.hidden)return;
  if(game.transition){update(dt);return;}
  const steps=battleSpeed();
  for(let i=0;i<steps;i++){
    update(focused ? dt*.5 : dt);
    if(mode!=='playing' || game.transition)break;
  }
}
function frame(now) {
  const dt = Math.min((now - lastTime) / 1000, .045);
  lastTime = now;
  pollGamepad(dt);
  if (!orientationBlocked && mode === 'playing') {
    combatBudget(now,dt);
    if(wallAim?.input==="key")shiftWall(+keys.has("ArrowRight")-keys.has("ArrowLeft"),+keys.has("ArrowDown")-keys.has("ArrowUp"),dt);
    const focused=focusSetting.checked && assistPointer===null && !game.transition &&
      (wallAim || selected.size>0 || (thumbAim?.placing && !thumbAim.cancel) || game.siege.placing);
    stage.classList.toggle('card-focus',focused);
    // Use two normal steps at 2× so fast shots retain collision precision.
    // Never run the second step through a reward, defeat or chapter transition.
    advanceBattleFrame(dt,focused);
    if(mode==='playing')checkpoint.tick();
    if (now >= hudRefresh || mode !== 'playing') {
      refreshHud();
      hudRefresh = now + 85;
    }
  }
  if (game && !byId('hud').hidden) comboHud(game, multiplier(), matchReducedMotion.matches);
  if(mode!=='title')render(game ? game.time : now / 1000);
  if(game?.transition)drawChapter();
  if(game && ghosts.childElementCount) shieldRelease();
  if(mode==='playing' && !orientationBlocked && now>=handProbeAt){
    revealBattleObjects();handProbeAt=now+100;
  }
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);

for (const [slot,label] of Object.entries(slotLabels)) {
  byId(slot+'-slot').onclick = () => {
    if (mode !== 'playing') return;
    const item = game.siege[slot];
    setMode('paused');
    showPanel(item ? gearName(item) : label+'欄',item?.effect || '拾取後自動裝備',item ? item.rarity+' · '+label : label);
    showActions('繼續守城');
  };
}
