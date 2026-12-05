'use strict';

const roster = [
  ['主角', '元素法師', '自行走位的幻影分身，跟隨出牌同步施法。'],
  ['女主角', '傀儡召喚師', '指定據點部署傀儡，以對應元素牌強化傀儡。'],
  ['宿敵', '陷阱法師', '佈陣拘束敵群，近牆觸發可打斷攻城。'],
  ['跟班', '魔導器工匠', '建造元素炮台，魔法在敵群之間彈跳衰減。'],
];

function chooseCharacter() {
  setMode('roster');
  showPanel('選擇守城法師', '四人守護最後的城門', false, '選擇主角後挑選開局增幅');
  const actions = byId('actions');
  actions.className = 'roster';
  actions.replaceChildren(...roster.map(([name, role, detail], i) => {
    const button = document.createElement('button');
    button.className = 'hero-card hero-' + i;
    button.disabled = i !== 0;
    button.innerHTML = '<i></i><strong>' + name + '</strong><span>' + role + '</span><small>' +
      (i ? '尚未開放' : '選擇主角') + '</small>';
    button.title = detail;
    button.onclick = () => { actions.className = ''; startGame(i); };
    return button;
  }));
  actions.firstElementChild.focus();
}

const weapons = [
  {name:'燼晶杖', rarity:'精良', icon:'焰', effect:'火彈濺射 · 火系牌傷害 +15%', element:0},
  {name:'雙弦風弩', rarity:'稀有', icon:'羽', effect:'分射兩敵 · 攻速 +20%', element:3},
  {name:'星紋重錘', rarity:'稀有', icon:'鎚', effect:'重擊單體 · 作用範圍 +15%', element:null},
];

const legendaryWeapon = {name:'AK-47', rarity:'傳說', icon:'銃', effect:'連續三發無屬性攻擊 · 選牌時仍會射擊', element:null, burst:true};
function freshSiege(role) {
  return { role, units:[], unitsPlaced:0, clones:[], tier:0, cloneReady:0, placing:false, cursor:null, shots:[], fields:[],
    nextAuto:3, attackSpeed:1, ice:false, towers:[], fence:0, wallArmor:0, weapon:null,
    nextWeapon:0, weaponQueue:[], weaponIndex:0 };
}

function nearest(origin, candidates, maxDistance = Infinity) {
  let target = null;
  for (const item of candidates) {
    const gap = distance(origin, item);
    if (item.hp > 0 && gap <= maxDistance) { target = item; maxDistance = gap; }
  }
  return target;
}

function autoCast() {
  const spell = spells[handType(chosenCards())];
  if (!spell) return reject('請先砌好合法牌型');
  if (game.player.mana < spell.cost) return reject('MP 不足');
  const enemy = nearest(game.player, game.enemies.filter(e => aiming(spell, e).legal));
  if (enemy) castAt({x:enemy.x, y:enemy.y});
  else reject('射程內未有敵人');
}

function beginClone() {
  if (mode !== 'playing' || orientationBlocked) return;
  const s = game.siege;
  if (s.cloneReady > game.time || s.clones.length >= 1 + s.tier) return reject(kitNames[s.role]+'尚未就緒');
  s.placing = !s.placing;
  s.cursor = {x:game.player.x, y:game.player.y - 90};
  showNotice(s.placing ? '指定'+kitNames[s.role]+'位置 · 手柄用右搖桿及扳機' : '已取消部署');
}

function summon(point) {
  const s = game.siege;
  if (!s.placing || mode !== 'playing') return;
  if (point.x < LEFT || point.x > RIGHT || point.y < 24 || point.y > WALL_BOTTOM) return reject('請指定戰場位置');
  if (s.role) deployReserve(point);
  else s.clones.push({...point, hp:56 + 16*s.tier, end:game.time+11+s.tier, facing:0, shot:game.time+.4});
  s.cloneReady = game.time + 3;
  s.placing = false;
  addSparks(point.x,point.y,'#a5f7ff',18,'star');
}

const fieldStyles = {
  frost:['暴風雪',4,8,3], sand:['沙塵暴',6,8,3], fire:['天火雨',0,6,7],
  tide:['退潮巨浪',1,1,28], gale:['逆風嘯',3,4,6], quake:['裂地震波',2,1,34],
};
function fieldType(type, cards) {
  const element = cards[0]?.element;
  if (type === 'flush') return ['fire', game.siege.ice ? 'frost' : null, 'quake','gale'][element];
  if (type === 'royal' && element === 1) return 'tide';
  if (type === 'straight' && cards.every(c => c.element >= 2)) {
    const earth = cards.filter(c => c.element === 2).length;
    if (earth === 2 || earth === 3) return 'sand';
  }
  return null;
}
function strike(enemy, amount, color, hit = 1) {
  if (enemy.hp <= 0) return;
  enemy.hp -= amount;
  enemy.flash = .12;
  game.hit += hit;
  game.missTimer = 0;
  addSparks(enemy.x,enemy.y,color,4);
  if (enemy.hp <= 0) defeat(enemy);
}

function bolt(origin, enemy, damage, art, element = null) {
  game.siege.shots.push({from:{x:origin.x,y:origin.y},to:{x:enemy.x,y:enemy.y},start:game.time,art});
  const factor = element === null ? 1 : [3,0,1,2][element] === enemy.element ? 1.26 :
    [3,0,1,2][enemy.element] === element ? .84 : 1;
  strike(enemy, damage * factor, elements[element]?.light || '#c9deef');
}

function weaponFire(weapon, origin, enemy) {
  const power = game.power * multiplier();
  bolt(origin, enemy, (weapon.element === null ? 18 : 10)*power, weapon.element ?? 2, weapon.element);
  if (weapon.burst) {
    for(let i=0;i<2;i++) { const next=nearest(origin,game.enemies); if(next) bolt(origin,next,7*power,7); }
  } else if (weapon.element === 3) {
    const other = nearest(enemy,game.enemies.filter(e => e !== enemy),240);
    if (other) bolt(origin,other,9*power,3,3);
  } else if (weapon.element === 0) {
    for (const other of game.enemies) if (other !== enemy && distance(enemy,other)<68) strike(other,6*power,'#ffa46d');
  }
}

function pulseField(field) {
  const [,art,,power] = fieldStyles[field.kind];
  if (field.kind === 'gale') game.bullets.length = 0;
  for (const enemy of game.enemies) {
    if (enemy.hp <= 0) continue;
    if (field.kind === 'tide') enemy.y = Math.max(24,enemy.y-95);
    if (field.kind === 'quake') { enemy.shot = Math.max(enemy.shot,1.5); enemy.siegeTime = game.time+2; }
    const ramp = field.kind === 'fire' ? 1 + .2*(game.time-field.start) : 1;
    strike(enemy, power*ramp*field.power, elements[art]?.light || '#d1dffe',field.hit);
  }
}
function launchMagic(cast, type, cards) {
  const kind = fieldType(type,cards);
  const s = game.siege;
  if (s.role) reserveCast(cast,type,cards);
  if (kind) {
    // Weather control uses one shared expiry; echoes add damage, never multiply slow.
    s.fields = s.fields.filter(f => f.kind !== kind);
    const echo = s.clones.length * (.45+.08*s.tier);
    const field = {kind,start:game.time,end:game.time+fieldStyles[kind][2],next:game.time+1,
      power:game.power*cast.damageRate*multiplier()*(1+echo),hit:cast.hitRate};
    s.fields.push(field);
    pulseField(field);
    showNotice(fieldStyles[kind][0]);
    for (const clone of s.clones) addSparks(clone.x,clone.y,'#b9faff',12,'star');
    return;
  }
  if (s.role) return;
  game.casts.push(cast);
  for (const clone of s.clones) {
    const target = nearest(clone,game.enemies,cast.reach) || cast.point;
    const point = {x:target.x,y:target.y};
    game.casts.push({...cast,origin:{x:clone.x,y:clone.y},point,angle:Math.atan2(point.y-clone.y,point.x-clone.x),
      damageRate:cast.damageRate*(.45+.08*s.tier), echo:true});
  }
}
function addTower(kind) {
  const towers = game.siege.towers;
  const i = towers.length;
  const x = [390,890,490,790,565,715][i % 6];
  towers.push({kind,x,y:WALL_TOP+6+Math.floor(i/6)*10,next:game.time});
}
function tickSiege(dt) {
  const s = game.siege, time = game.time;
  s.fields = s.fields.filter(f=>time<f.end);
  for (const f of s.fields) {
    if (time>=f.next) { pulseField(f); f.next+=1; }
  }
  s.shots = s.shots.filter(shot=>time-shot.start<.32);
  s.clones = s.clones.filter(c=>c.hp>0 && time<c.end);
  tickReserve(dt);
  const enemy = nearest(game.player,game.enemies);
  if (enemy && time>=s.nextAuto) {
    bolt(game.player,enemy,7*game.power*multiplier(),7);
    s.nextAuto=time+3.4/(s.attackSpeed+(s.weapon?.element === 3 ? .2 : 0));
  }
  if (enemy && s.weapon && time>=s.nextWeapon) {
    weaponFire(s.weapon, game.player,enemy);
    s.nextWeapon=time+(s.weapon.element===3?1.9:2.6)/(s.attackSpeed+(s.weapon?.element === 3 ? .2 : 0));
  }
  for (const c of s.clones) {
    const e = nearest(c,game.enemies);
    if (!e) continue;
    const dx=e.x-c.x, dy=e.y-c.y, d=Math.max(1,Math.hypot(dx,dy));
    if(d>105) { c.x+=dx/d*83*dt; c.y+=dy/d*83*dt; }
    faceDirection(c,dx,dy);
    if(time>=c.shot) { bolt(c,e,5+2*s.tier,7); c.shot=time+2.8; }
  }
  for (const t of s.towers) {
    const e = nearest(t,game.enemies,t.kind==='cannon'?350:435);
    if(!e || time<t.next) continue;
    const cannon=t.kind==='cannon';
    bolt(t,e,cannon?16:9,cannon?0:7);
    if(cannon) for(const other of game.enemies) if(other!==e && distance(e,other)<65) strike(other,8,'#ffbc80');
    t.next=time+(cannon?3.3:1.9);
  }
}

function weaponLoot() {
  const s=game.siege, next=s.weaponQueue.shift();
  if (!s.weapon) { s.weapon=next; showNotice('取得武器 · '+next.name); return; }
  setMode('equipment');
  showPanel('比較武器','保留其中一件，另一件分解為 8 金幣。',false,'武器附加攻擊與開局普攻並行');
  const actions=byId('actions');
  actions.className='choices';
  actions.replaceChildren(...[s.weapon,next].map((w,i)=>{
    const button=document.createElement('button');
    button.innerHTML='<strong>'+w.name+'</strong><small>'+(i?'新取得':'已裝備')+' · '+w.rarity+'</small><span>'+w.effect+'</span>';
    button.onclick=()=>{s.weapon=w; game.gold+=8; setMode('playing');};
    return button;
  }));
  actions.firstElementChild.focus();
}

const creatureArt = new Image();
creatureArt.src='assets/siege-units.webp';
const magicArt = new Image();
magicArt.src='assets/spell-art.webp';

function atlasStamp(image, id, x,y,size, rotation=0) {
  if (!image.naturalWidth) return;
  const cell=image.naturalWidth/4;
  ctx.save();
  ctx.translate(x,y);
  if(rotation) ctx.rotate(rotation);
  ctx.drawImage(image,id%4*cell,Math.floor(id/4)*cell,cell,cell,-size/2,-size/2,size,size);
  ctx.restore();
}

function spellTrail(cast,age) {
  ctx.save();
  ctx.globalCompositeOperation='lighter';
  ctx.globalAlpha=(1-age)*(cast.echo ? .53 : .82);
  const point=cast.point;
  const progress=Math.min(1,age*3);
  const x=cast.origin.x+(point.x-cast.origin.x)*progress;
  const y=cast.origin.y+(point.y-cast.origin.y)*progress;
  atlasStamp(magicArt,5,cast.origin.x,cast.origin.y,42+age*27,age);
  if(cast.spell.shape==='cone' || cast.spell.shape==='line') {
    const rays=cast.spell.shape==='cone'?5:1;
    for(let i=0;i<rays;i++){
      const angle=cast.angle+(rays>1?(i/2-1)*cast.size:0);
      const travel=cast.reach*progress;
      ctx.beginPath();
      ctx.moveTo(cast.origin.x,cast.origin.y);
      const tipX=cast.origin.x+Math.cos(angle)*travel, tipY=cast.origin.y+Math.sin(angle)*travel;
      ctx.lineTo(tipX,tipY);
      ctx.strokeStyle=elements[cast.element].light;
      ctx.lineWidth=2;ctx.stroke();
      atlasStamp(magicArt,cast.element,tipX,tipY,39+age*25,age*2);
    }
  } else atlasStamp(magicArt,cast.element,x,y,Math.max(25,cast.size*1.9*progress),age*1.8);
  ctx.restore();
}
function drawSiege(time) {
  const s=game.siege;
  for(const f of s.fields){
    const [,art,duration]=fieldStyles[f.kind];
    const age=time-f.start;
    ctx.save();
    ctx.beginPath();ctx.rect(LEFT,20,RIGHT-LEFT,WALL_BOTTOM-20);ctx.clip();
    const fade = Math.min(1, .3 + age*4, (duration-age)*3);
    const width = RIGHT-LEFT;
    if (f.kind === 'frost' || f.kind === 'sand') {
      const snow = f.kind === 'frost';
      ctx.strokeStyle = snow ? '#bbebff' : '#f4bf7d';
      const drift = snow ? -68 : 130;
      for (let i=0; i<80; i++) {
        const seed = ((i+13)*(i+89)*137) % 4001;
        const x = LEFT + ((seed*19 + age*drift + width*4) % width);
        const y = 20 + ((seed*47 + age*(snow ? 81 : 14)) % (WALL_TOP-10));
        ctx.globalAlpha = fade*(.12+(i%6)*.05);
        ctx.lineWidth = .7+i%3*.35;
        ctx.beginPath();
        ctx.moveTo(x,y);
        if (snow) ctx.lineTo(x-5,y+7);
        else ctx.quadraticCurveTo(x+10,y-5,x+27,y-4);
        ctx.stroke();
        if (i%11===0) atlasStamp(magicArt,art,x,y, snow ? 17+i%18 : 58+i%52,age*.7+i);
      }
    } else {
      ctx.globalAlpha=.45*fade;
      for(let i=0;i<18;i++){
        const seed=((i+23)*(i+12)*61)%4001;
        const x=LEFT+(seed*31+age*36)%width;
        const y=22+((seed*67+age*(f.kind==='tide'?-365:55)+H*12)%(WALL_TOP-15));
        atlasStamp(magicArt,art,x,y,38+seed%82,age*.5+i);
      }
    }
    ctx.restore();
  }
  for(const u of s.units) atlasStamp(s.role===3 ? creatureArt : magicArt,s.role===3 ? 7 : s.role===2 ? 5 : u.element,u.x,u.y,45);
  for(const t of s.towers) atlasStamp(creatureArt,t.kind==='cannon'?7:6,t.x,t.y-11,52);
  if(s.fence>0){
    const y=WALL_TOP-44;
    ctx.fillStyle='#39291f';ctx.fillRect(LEFT,y-7,RIGHT-LEFT,5);ctx.fillRect(LEFT,y+2,RIGHT-LEFT,4);
    for(let x=LEFT;x<RIGHT;x+=19)
      polygon([[x,y+8],[x,y-10],[x+3,y-17],[x+7,y-10],[x+7,y+8]],'#996d47','#372823');
  }
  for(const c of s.clones){
    ctx.save();ctx.globalAlpha=.68;ctx.filter='hue-rotate(150deg) saturate(1.3)';
    drawMage(c,time);ctx.restore();
    atlasStamp(magicArt,5,c.x,c.y+8,28,time*.8);
  }
  for(const shot of s.shots){
    const u=clamp((time-shot.start)/.22,0,1);
    const x=shot.from.x+(shot.to.x-shot.from.x)*u,y=shot.from.y+(shot.to.y-shot.from.y)*u;
    ctx.save();ctx.globalAlpha=Math.min(1,(.32-time+shot.start)*10);
    atlasStamp(magicArt,shot.art,x,y,u<1?22:35);ctx.restore();
  }
  if(s.placing && s.cursor){
    ctx.strokeStyle='#9df5f7';ctx.lineWidth=2;
    ctx.beginPath();ctx.arc(s.cursor.x,s.cursor.y,23,0,TAU);ctx.stroke();
    atlasStamp(magicArt,5,s.cursor.x,s.cursor.y,48,time*.7);
  }
}

// Shared skill limits also apply to the three reserve kits. Their roster cards
// stay locked; tuning their abilities does not change public availability.
const kitNames = ['分身','傀儡','陷阱','魔炮'];
function deployReserve(point) {
  const s=game.siege;
  if (s.units.length >= s.tier+1) s.units.shift();
  s.units.push({...point,anchor:{...point},element:s.unitsPlaced++%4,next:game.time+.7,
    placed:game.time,size:46,boost:1});
}
function triggerTrap(unit) {
  const charged=game.time-unit.placed>=1.5;
  for(const e of game.enemies) {
    if(e.hp<=0 || distance(unit,e)>unit.size+e.radius) continue;
    strike(e,(22+5*game.siege.tier)*unit.boost,elements[unit.element].light);
    if(charged) e.rootUntil=game.time+2;
    e.siegeTime=game.time+2.7;
    e.shot=Math.max(e.shot,1.3);
  }
  game.siege.units=game.siege.units.filter(u=>u!==unit);
}
function reserveCast(cast,type,cards) {
  const s=game.siege;
  if(s.role===1) {
    for(const u of s.units) {
      u.boost+=cards.filter(c=>c.element===u.element).length*.18;
      u.next=game.time;
    }
  } else if(s.role===2) {
    let u=s.units.find(u=>distance(u,cast.point)<u.size);
    if(!u) { deployReserve(cast.point); u=s.units.at(-1); }
    else { u.boost+=.35; if(type==='pair') u.size+=20; }
    u.element=cast.element;
    if(nearest(u,game.enemies,u.size)) triggerTrap(u);
  } else {
    for(const u of s.units) { u.element=cast.element; u.next=game.time; }
  }
}
function tickReserve(dt) {
  const s=game.siege;
  for(const u of [...s.units]) {
    if(s.role===2) {
      if(nearest(u,game.enemies,u.size)) triggerTrap(u);
      continue;
    }
    if(s.role===1) {
      const phase=game.time+u.placed;
      u.x=u.anchor.x+Math.cos(phase)*22;
      u.y=u.anchor.y+Math.sin(phase)*14;
    }
    if(game.time<u.next) continue;
    const e=nearest(u,game.enemies,310);
    if(!e) continue;
    const power=(13+4*s.tier)*u.boost;
    bolt(u,e,power,u.element,u.element);
    if(s.role===3) {
      const struck=new Set([e]);
      let last=e;
      for(let hop=1;hop<=2;hop++){
        const next=nearest(last,game.enemies.filter(enemy=>!struck.has(enemy)),120);
        if(!next) break;
        bolt(last,next,power*Math.pow(.65,hop),u.element,u.element);
        struck.add(next);last=next;
      }
    }
    u.next=game.time+2;
  }
}
