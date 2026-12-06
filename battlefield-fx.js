'use strict';

const burstAtlas = new Image();
burstAtlas.src = 'assets/element-bursts.webp';

// Tile order follows the four rows of the illustrated material atlas.
const spellMaterials = {
  1:{name:'火',tile:0,ink:'#ff8641',motion:'plume'},
  2:{name:'水',tile:1,ink:'#8cdeff',motion:'wave'},
  4:{name:'土',tile:2,ink:'#dfba83',motion:'spires'},
  8:{name:'風',tile:3,ink:'#a9fada',motion:'vortex'},
  3:{name:'蒸汽',tile:4,ink:'#ffe2ca',motion:'cloud',blind:1.2},
  5:{name:'熔岩',tile:5,ink:'#ff7834',motion:'fissure',scorch:3},
  9:{name:'烈焰旋風',tile:6,ink:'#ff9b36',motion:'vortex',push:28,scorch:1},
  6:{name:'泥流',tile:7,ink:'#cf9d69',motion:'wave',slow:2.4},
  10:{name:'水龍捲',tile:8,ink:'#8fcbff',motion:'waterspout',pull:44,delay:1.2},
  12:{name:'沙塵',tile:9,ink:'#ebc18d',motion:'gust',blind:.8,slow:1.4},
  7:{name:'火山',tile:10,ink:'#ffa372',motion:'eruption',scorch:2,delay:1.6},
  11:{name:'蒸汽風暴',tile:11,ink:'#d9f4ff',motion:'burst',root:.95,blind:.65},
  13:{name:'熔岩風暴',tile:12,ink:'#ffad66',motion:'meteor',push:48,delay:1.4},
  14:{name:'大地洪流',tile:13,ink:'#8ef1da',motion:'whirlpool',pull:52,slow:1.8},
  15:{name:'四象共鳴',tile:14,ink:'#e9b3ff',motion:'rift',pull:32,root:1.2,delay:1.8},
};

const materialArt = new Image();
materialArt.src='assets/spell-materials.webp';
const materialFrames = new Image();
materialFrames.src='assets/material-strikes.webp';

function cardElementMask(cards) {
  return cards.reduce((mask,card)=>mask | (1<<card.element),0);
}

function applyFusion(mask,enemy,center,burnDamage,weights) {
  if (!(mask & (mask-1)) || enemy.hp<=0) return;
  const m=spellMaterials[mask], now=game.time;
  if (m.blind) enemy.fusionBlindUntil=Math.max(enemy.fusionBlindUntil || 0,now+m.blind);
  if (m.slow) enemy.mineSlowUntil=Math.max(enemy.mineSlowUntil || 0,now+m.slow);
  if (m.root) enemy.rootUntil=Math.max(enemy.rootUntil || 0,now+m.root);
  if (m.delay) { enemy.shot=Math.max(enemy.shot,m.delay); enemy.aimAngle=null; }
  if (m.push) enemy.y=Math.max(24,enemy.y-m.push);
  if (m.pull) {
    const step=Math.min(1,m.pull/(distance(center,enemy)||1));
    enemy.x=clamp(enemy.x+(center.x-enemy.x)*step,LEFT,RIGHT);
    enemy.y=clamp(enemy.y+(center.y-enemy.y)*step,24,WALL_TOP-9);
  }
  if (m.scorch) {
    const old=enemy.fusionBurn;
    enemy.fusionBurn={next:old?.next ?? now+1,end:Math.max(old?.end || 0,now+m.scorch),source:m.name,damage:burnDamage,affinity:1+maskAffinity(mask,enemy.element,weights)};
  }
}

// Continuous shear keeps the crest intact as it rolls over its grounded base.
function materialStamp(tile,x,y,w,h,turn=0,shear=0,phase=0,frame=null) {
  const animated=materialFrames.naturalWidth>0;
  const sheet=animated ? materialFrames : materialArt;
  if(!sheet.naturalWidth) return;
  const cell=sheet.naturalWidth/(animated ? 10 : 4);
  const col=animated ? (frame===null ? 6 : 4+Math.min(5,Math.floor(clamp(frame,0,1)*6))) : tile%4;
  const row=animated ? tile : Math.floor(tile/4);
  ctx.save();
  ctx.imageSmoothingEnabled=true;
  ctx.translate(x,y);ctx.rotate(turn);
  ctx.transform(1,0,Math.sin(phase)*shear/Math.max(1,h),1,0,0);
  ctx.drawImage(sheet,col*cell,row*cell,cell,cell,-w*.5,-h*.5,w,h);
  ctx.restore();
}

// Local coordinates span one impact radius. All trajectories are evaluated in
// continuous time; particles do not depend on redraw count or gameplay RNG.
function flameJets(t,ink){
  for(let i=0;i<8;i++){
    const u=(t*1.7+i*.387)%1;
    const base=Math.sin(i*2.4)*.36;
    const x=base+Math.sin(u*5+i)*.17;
    const y=-u*(.62+.26*Math.sin(i));
    const half=.085*Math.sin(Math.PI*u);
    const heat=ctx.createLinearGradient(0,.12,0,y-.01);
    heat.addColorStop(0,'#ff9c3d08');heat.addColorStop(.5,ink+'88');heat.addColorStop(1,'#ffe2a20c');
    ctx.fillStyle=heat;
    ctx.beginPath();ctx.moveTo(base-half,.12);
    ctx.quadraticCurveTo(x-half*1.8,y*.44,x,y);
    ctx.quadraticCurveTo(x+half,y*.54,base+half,.09);ctx.fill();
  }
}

function liquidCrests(t,ink,muddy){
  for(let i=0;i<4;i++){
    const u=(t+i*.22)%1,x=(u-.5)*1.6,y=.17-i*.08;
    ctx.strokeStyle=i%2 ? ink : muddy ? '#cca47c' : '#e7ffff';
    ctx.lineWidth=.045*(1-u)+.008;ctx.beginPath();
    ctx.moveTo(x-.55,y+.08);ctx.bezierCurveTo(x-.21,y+.09,x-.12,y-.52*(1-u),x+.07,y-.33*(1-u));
    ctx.quadraticCurveTo(x+.21,y-.20,x+.02,y-.16);ctx.stroke();
  }
}

function flyingFragments(t,ink,ice){
  for(let i=0;i<11;i++){
    const u=clamp((t-i%3*.045)*1.25,0,1),a=i*2.399;
    const speed=.26+.50*((i*7)%11)/11;
    const x=Math.cos(a)*speed*u,y=Math.sin(a)*speed*.38*u-(.45+speed)*4*u*(1-u);
    const length=(ice?.16:.095)*(1-.6*u), turn=a+u*(i%2?4:-3);
    const dx=Math.cos(turn)*length,dy=Math.sin(turn)*length;
    ctx.beginPath();ctx.moveTo(x+dx,y+dy);ctx.lineTo(x-dy*.44,y+dx*.44);
    ctx.lineTo(x-dx,y-dy);ctx.lineTo(x+dy*.27,y-dx*.27);ctx.closePath();
    ctx.fillStyle=i%3 ? ink : ice ? '#effcff' : '#b38f6d';ctx.fill();
  }
}

function vortexBands(t,ink,funnel){
  for(let i=0;i<3;i++){
    ctx.strokeStyle=i===1 ? '#e6fbff' : ink;ctx.lineWidth=i===1?.012:.027;
    ctx.beginPath();
    for(let j=0;j<=20;j++){
      const u=j/20,a=u*Math.PI*1.7+t*8+i*2.09;
      const r=funnel ? .14+u*.48 : (.12+u*.62)*(.65+t*.35);
      const x=r*Math.cos(a),y=r*.38*Math.sin(a)-(funnel ? u*.60 : .05);
      if(j) ctx.lineTo(x,y);else ctx.moveTo(x,y);
    }
    ctx.stroke();
  }
}

function groundFractures(t,ink){
  ctx.strokeStyle=ink;
  for(let i=0;i<6;i++){
    const a=i*2.4;ctx.lineWidth=.028*(1-t)+.006;ctx.beginPath();ctx.moveTo(0,0);
    for(let j=1;j<=5;j++){
      const r=Math.min(j/5,t*2.5)*.85;
      const turn=a+.17*Math.sin(j*4+i);ctx.lineTo(Math.cos(turn)*r,Math.sin(turn)*r*.48);
      if(t*2.5<j/5)break;
    }
    ctx.stroke();
  }
}

function branchingArc(t,ink){
  ctx.strokeStyle=ink;ctx.lineWidth=.024;ctx.beginPath();
  let x=0,y=-.88;ctx.moveTo(x,y);
  for(let i=1;i<=8;i++){
    x=Math.sin(i*12+t*28)*.105; y=-.88+i*.11;ctx.lineTo(x,y);
    if(i%3===0){ctx.lineTo(x+.19*Math.sin(i),y-.09);ctx.lineTo(x+.32*Math.sin(i),y+.04);ctx.moveTo(x,y);}
  }
  ctx.stroke();
}

function billowingCloud(t,ink){
  for(let i=0;i<6;i++){
    const u=(t*.96+i*.167)%1, x=Math.sin(i*2.4+u*2)*(.12+.42*u);
    const y=.13-.63*u,r=.04+.19*u;
    ctx.strokeStyle=ink;ctx.lineWidth=.019*(1-u)+.004;
    ctx.beginPath();ctx.arc(x,y,r,i+t,i+t+Math.PI*1.24);ctx.stroke();
  }
}

function drawMaterialMotion(m,t,reduced){
  if(reduced) return;
  switch(m.motion){
    case 'plume': flameJets(t,m.ink);break;
    case 'wave': liquidCrests(t,m.ink,m.tile===7);if(m.tile===7)flyingFragments(t,m.ink,false);break;
    case 'spires': groundFractures(t,m.ink);flyingFragments(t,m.ink,false);break;
    case 'vortex': vortexBands(t,m.ink,m.tile===6);if(m.tile===6)flameJets(t,'#ff883c');break;
    case 'cloud': billowingCloud(t,m.ink);break;
    case 'fissure': groundFractures(t,m.ink);flameJets(t*.49,'#e46a36');break;
    case 'waterspout': vortexBands(t,m.ink,true);branchingArc(t,'#badbff');break;
    case 'gust': flyingFragments(t,m.ink,false);vortexBands(t,m.ink,false);break;
    case 'eruption': billowingCloud(t,'#f3b48b');flyingFragments(t,m.ink,false);break;
    case 'burst': flyingFragments(t,m.ink,true);billowingCloud(t,'#aad7ed');break;
    case 'meteor': groundFractures(t,'#ffc47b');flyingFragments(t,'#ff9764',false);break;
    case 'whirlpool': vortexBands(t,m.ink,false);liquidCrests(t,'#bdebe4',false);break;
    case 'rift': vortexBands(t,'#c59bff',false);flyingFragments(t,'#f2d397',true);branchingArc(t,'#dda3ff');break;
  }
}

function materialImpact(m,x,y,r,t,reduced) {
  const k=1-Math.pow(1-t,3), life=Math.min(1,t*18,(1-t)*6);
  const size=r*(.55+1.18*k), phase=reduced ? 0 : t*7;
  ctx.save();
  ctx.globalCompositeOperation='source-over';
  ctx.globalAlpha*=life;
  ctx.translate(x,y);
  let w=size,h=size, lift=0,turn=0,shear=0;
  switch(m.motion){
    case 'plume': case 'cloud': case 'eruption':
      h*=.65+.65*k;lift=-h*(.20+.14*t);shear=size*.07;
      if(m.motion==='cloud') {w*=1+.4*t; lift-=r*.2*t;}
      if(m.motion==='eruption') materialStamp(5,0,r*.12,w,.32*h);
      break;
    case 'wave': case 'gust':
      w*=1+.36*k;h*=1-.3*t;shear=r*.20;lift=-.19*h;
      break;
    case 'spires': case 'burst':
      h*=.35+.85*Math.min(1,t*5);lift=-.24*h;break;
    case 'fissure':
      w*=1.15;h*=.60;turn=-.12;break;
    case 'vortex': case 'waterspout':
      h*=1.22;w*=.82;lift=-h*.26;shear=r*.15;
      if(m.motion==='waterspout') materialStamp(13,0,0,size,.36*size,0,r*.04,phase);
      break;
    case 'whirlpool': case 'rift':
      turn=(m.motion==='rift'?-1:1)*phase*.24;h*=.82;break;
    case 'meteor':
      lift=-r*.85*Math.pow(1-Math.min(1,t*4),2);break;
  }
  // A short contact pose separates the incoming stroke from the recoil.
  const accent=reduced ? 0 : Math.max(0,1-Math.abs(t-.19)/.09);
  materialStamp(m.tile,0,lift,w*(1+.12*accent),h*(1-.08*accent),turn,reduced?0:shear,phase,reduced ? .46 : t);
  ctx.save();
  ctx.scale(r,r);
  ctx.globalAlpha*=.58;
  drawMaterialMotion(m,t,reduced);
  ctx.restore();
  if(!reduced){
    const recoil=clamp((t-.15)/.85,0,1);
    for(let i=0;i<7;i++){
      const a=i*2.4+.37*m.tile,d=r*(.20+recoil*(.46+i%3*.16));
      const x=Math.round(Math.cos(a)*d/2)*2;
      const y=Math.round((Math.sin(a)*d*.5-r*.32*Math.sin(recoil*Math.PI))/2)*2;
      const size=recoil<.6?4:2;
      ctx.fillStyle=i%3===0?'#fff4d3':m.ink;
      ctx.fillRect(x,y,size,size);
      if (accent>.4) ctx.fillRect(x+2,y-2,2,6);
    }
  }
  ctx.restore();
}

const spellChoreography = {
  single:   {rays:1, spread:0,  radius:36, petals:5},
  pair:     {rays:2, spread:28, radius:58, petals:2},
  triple:   {rays:3, spread:54, radius:72, petals:3},
  straight: {rays:1, spread:0,  radius:66, petals:5},
  flush:    {rays:5, spread:42, radius:84, petals:5},
  house:    {rays:3, spread:44, radius:90, petals:2},
  four:     {rays:4, spread:62, radius:98, petals:4},
  royal:    {rays:5, spread:76, radius:112,petals:8},
};

function drawMagicStamp(element, phase, x, y, diameter, rotation) {
  atlasStamp(burstAtlas,element*4+phase,x,y,diameter,rotation);
}

const strikeAtlas = new Image();
strikeAtlas.src = 'assets/element-strikes.webp';
// Flight frames accelerate; the impact's silhouette holds before the residue fades.
const impactTimes = [0, .045, .115, .225, .365, .51];
const flightTimes = [.235, .27, .22, .24];
const elementArcs = [6, 18, 27, 13];

function strikeFrame(material, frame, x, y, size, angle, baseline=false) {
  const sheet=material.tile<4 ? strikeAtlas : materialFrames;
  if (!sheet.naturalWidth) {
    materialStamp(material.tile,x,y-(baseline ? size*.36 : 0),size*.74,size*(baseline?.75:.40),angle);
    return;
  }
  const cell = sheet.naturalWidth / 10;
  ctx.save();
  ctx.translate(x,y);
  ctx.rotate(angle);
  ctx.drawImage(sheet, cell*frame,cell*material.tile,cell,cell,
    -size/2,-size*(baseline ? 147/160 : .5),size,size);
  ctx.restore();
}

function spellAfterglow(element, x, y, radius, age) {
  const glow = ['255,135,53','98,193,255','234,176,91','118,246,184'][element];
  ctx.save();
  ctx.translate(x,y);
  ctx.scale(1,.36);
  const r = radius*(.56+.58*age);
  const g = ctx.createRadialGradient(0,0,0,0,0,r);
  g.addColorStop(0,'rgba('+glow+','+(.35*(1-age))+')');
  g.addColorStop(.4,'rgba('+glow+','+(.15*(1-age))+')');
  g.addColorStop(1,'rgba('+glow+',0)');
  ctx.fillStyle=g;ctx.fillRect(-r,-r,2*r,2*r);
  ctx.restore();
}

function spellFragments(element, x, y, diameter, time, color) {
  ctx.save();
  const count=[6,7,5,6][element], drift=[.42,.46,.33,.56][element];
  ctx.fillStyle=color;
  for (let i=0;i<count;i++) {
    const side=(i%2 ? 1 : -1), seed=(i*.618+.19)%1;
    const t=clamp((time-seed*.08)/(.43+seed*.17),0,1);
    if (!t || t===1) continue;
    const dx=side*diameter*(.12+seed*drift)*t;
    const dy=element===3 ? -diameter*(t*.55+Math.sin(t*Math.PI)*.07)
      : diameter*(-(.55+seed*.75)*t+(.45+seed*.58)*t*t);
    ctx.save();
    ctx.translate(x+dx+(element===3 ? Math.sin(t*5+i)*diameter*.07 : 0),y+dy);
    ctx.rotate(side*(t*4+seed));
    ctx.globalAlpha*=(1-t)*.86;
    ctx.beginPath();
    if(element===2){
      const r=(1.4+2.4*seed)*(1-t*.5);
      ctx.moveTo(0,-r*1.7);ctx.lineTo(r,0);ctx.lineTo(-r*.35,r);ctx.lineTo(-r,0);
      ctx.closePath();
    }else{
      ctx.ellipse(0,0,.65+seed,1.2+seed*(element===3?3.5:1.8),0,0,TAU);
    }
    ctx.fill();ctx.restore();
  }
  ctx.restore();
}

function drawElementStrike(f, style, age, reduced) {
  const element = f.element, local = Math.hypot(f.x-f.ox,f.y-f.oy)<3;
  const duration = local ? 0 : flightTimes[element];
  const originY=f.oy-18;
  const dx=f.x-f.ox,dy=f.y-originY,len=Math.hypot(dx,dy)||1;
  const radius=f.blastRadius || style.radius;
  const size=clamp(radius*1.85,58,168)*(f.echo ? .76 : 1);
  const material=spellMaterials[f.mask] || spellMaterials[1<<element];
  const ink=material.ink;
  ctx.save();
  ctx.imageSmoothingEnabled=true;
  ctx.globalAlpha*=f.echo ? .60 : 1;
  if(age<duration){
    const u=clamp(age/duration,0,1);
    const t=clamp((u-.11)/.89,0,1)**(element===2 ? 1.42 : 1.17);
    const frame=Math.min(3,Math.floor(u*4));
    const count=f.echo || reduced ? 1 : style.rays;
    for(let ray=0;ray<count;ray++){
      const lane=count>1 ? (ray/(count-1)-.5)*style.spread : 0;
      const arc=elementArcs[element]*Math.min(1,len/160);
      const lift=Math.sin(Math.PI*t);
      const x=f.ox+dx*t-dy/len*lane*lift;
      const y=originY+dy*t+(dx/len*lane-arc)*lift;
      const angle=Math.atan2(dy+(dx/len*lane-arc)*Math.PI*Math.cos(Math.PI*t),
                            dx-dy/len*lane*Math.PI*Math.cos(Math.PI*t));
      ctx.save();
      ctx.translate(x,y);ctx.rotate(angle);
      if(!reduced && t>0){
        const tail=Math.min(len*t,(30+44*t)*(f.echo?.65:1)),w=2.6+Math.sin(Math.PI*t)*2;
        const ribbon=ctx.createLinearGradient(-tail,0,0,0);
        ribbon.addColorStop(0,'transparent');ribbon.addColorStop(.7,ink);ribbon.addColorStop(1,'#fff6df');
        ctx.save();ctx.globalAlpha*=.65;ctx.fillStyle=ribbon;
        ctx.beginPath();ctx.moveTo(-tail,0);ctx.quadraticCurveTo(-tail*.28,-w,0,-w*.43);
        ctx.lineTo(0,w*.43);ctx.quadraticCurveTo(-tail*.42,w*.5,-tail,0);ctx.fill();ctx.restore();
      }
      strikeFrame(material,frame,0,0,(f.echo?44:63)*(count>2?.82:1),0);
      ctx.restore();
    }
  } else {
    const elapsed=age-duration, life=.65;
    if(elapsed<life){
      let frame=4;
      while(frame<9 && elapsed>=impactTimes[frame-3]) frame++;
      const t=elapsed/life;
      const x=f.x,y=f.y+4;
      if(!reduced) spellAfterglow(element,x,y,size*.72,t);
      ctx.globalAlpha*=clamp((life-elapsed)/.16,0,1)*(reduced?.76:1);
      // Interpolate the footprint within each exposure, retaining the painted silhouette.
      const stretch=1+.055*Math.sin(Math.PI*t);
      strikeFrame(material,frame,x,y,size*stretch,0,true);
      if(!reduced && !f.echo) {
        spellFragments(element,x,y-3,size,elapsed,ink);
        if(material.tile>=4){
          ctx.save();ctx.translate(x,y-3);ctx.scale(size*.46,size*.46);
          ctx.globalAlpha*=.42*Math.sin(Math.PI*t);
          drawMaterialMotion(material,t,false);ctx.restore();
        }
      }
    }
  }
  ctx.restore();
}

function queueBattleSpell(origin,point,type,element,mask,echo=false,blastRadius=0) {
  const events=game.siege.spellShows;
  const event={ox:origin.x,oy:origin.y,x:point.x,y:point.y,type,element,mask,echo,blastRadius,start:game.time};
  if(events.length>=16){
    const accent=events.findIndex(event=>event.echo);
    if (echo && accent<0) return event;
    events.splice(accent<0 ? 0 : accent,1);
  }
  events.push(event);
  return event;
}

function drawBattleSpell(f,time) {
  if(f.target){f.x=f.target.x;f.y=f.target.y;}
  let age=time-f.start;
  if (f.contributors) {
    const t=clamp(age/.18,0,1);
    if (t<1) {
      ctx.save();ctx.globalCompositeOperation='screen';
      for(const u of f.contributors) {
        const x=u.x+(f.ox-u.x)*t, y=u.y+(f.oy-u.y)*t-10*Math.sin(t*Math.PI);
        ctx.strokeStyle=spellMaterials[u.aspect].ink; ctx.lineWidth=2;
        ctx.beginPath();ctx.moveTo(u.x,u.y);ctx.quadraticCurveTo(x,y-5,x,y);ctx.stroke();
        materialStamp(spellMaterials[u.aspect].tile,x,y,16,17,t);
      }
      ctx.restore();
      return;
    }
    age-=.18;
  }
  drawElementStrike(f,spellChoreography[f.type],age,matchReducedMotion.matches);
}

function drawWeatherFront(field,time) {
  const age=time-field.start;
  const width=RIGHT-LEFT,height=WALL_TOP-24;
  const fade=Math.min(1,age*5,(field.end-time)*4);
  const count=matchReducedMotion.matches ? 3 : 8;
  ctx.save();
  ctx.beginPath();ctx.rect(LEFT,24,width,height);ctx.clip();
  ctx.globalCompositeOperation='screen';ctx.globalAlpha=.65*fade;
  for(let i=0;i<count;i++) {
    const progress=(age*(field.kind==='fire'?.95:.58)+i*.618)%1;
    const x=LEFT+width*((i*.379+.09)%1),y=24+height*((i*.417+.13)%1);
    switch(field.kind) {
      case 'fire': materialStamp(12,x+70*(1-progress),y-120*(1-progress),58,84,-.3,0,0,progress);break;
      case 'frost': materialStamp(15,x+55*Math.sin(progress*TAU),24+height*progress,64,74,progress*1.8,0,0,progress);break;
      case 'sand': materialStamp(9,LEFT+width*progress,y,150,70,0,7,progress*8,progress);break;
      case 'tide': materialStamp(1,x,WALL_TOP-height*Math.min(1,age),172,118,0,9,age*6,progress);break;
      case 'gale': materialStamp(3,x,WALL_TOP-height*progress,96,120,progress,0,0,progress);break;
      case 'quake': materialStamp(2,x,y,92,90*Math.sin(Math.PI*Math.min(1,age))+8,0,0,0,Math.min(1,age));break;
    }
  }
  if (!matchReducedMotion.matches) {
    for (let i=0;i<12;i++) {
      const t=(age*.85+i*.618)%1, lane=(i*.38197)%1;
      let x=LEFT+width*lane, y=24+height*((i*.721)%1);
      ctx.save();
      switch (field.kind) {
        case 'frost': case 'sand': {
          const snow=field.kind==='frost';
          x=LEFT+width*((lane+t*(snow?.25:1))%1);
          y=snow ? 24+height*t : y+9*Math.sin(6*t+i);
          ctx.translate(x,y);ctx.rotate(snow?t*2:-.18);ctx.strokeStyle=snow?'#d1efff':'#e2c18f';
          ctx.beginPath();
          if(snow) for(let j=0;j<3;j++){
            const a=j*Math.PI/3;ctx.moveTo(-4*Math.cos(a),-4*Math.sin(a));ctx.lineTo(4*Math.cos(a),4*Math.sin(a));
          } else {ctx.moveTo(-25,3);ctx.quadraticCurveTo(-5,-2,10,0);}
          ctx.stroke();break;
        }
        case 'fire':
          if(t>.68)materialImpact(spellMaterials[1],x,y,44,(t-.68)/.32,false);
          break;
        case 'tide':
          ctx.translate(x,WALL_TOP-height*Math.min(1,age));ctx.scale(62,39);
          liquidCrests((t+i*.1)%1,'#a7e2ff',false);break;
        case 'quake':
          ctx.translate(x,y);ctx.scale(63,63);groundFractures(Math.min(1,age*1.6),'#dda674');
          flyingFragments(t,'#c6a57e',false);break;
        case 'gale':
          ctx.translate(x,WALL_TOP-height*t);ctx.scale(39,33);
          vortexBands(t,'#c4eedb',false);break;
      }
      ctx.restore();
    }
  }
  ctx.restore();
}

function drawAcademyTechnique(time){
  const fx=game.techEffect;
  if(!fx)return;
  const t=(time-fx.start)/.65;
  if(t<0 || t>=1)return;
  ctx.save();
  ctx.globalCompositeOperation='screen';
  ctx.globalAlpha=Math.min(1,(1-t)*2);
  if(fx.kind==='surge'){
    const depth=fx.depth*(1-(1-t)**2);
    for(let i=0;i<3;i++){
      const y=fx.y-depth+i*6;
      const wave=ctx.createLinearGradient(fx.x-fx.width,0,fx.x+fx.width,0);
      wave.addColorStop(0,'#80edd600');wave.addColorStop(.25,'#a6f1d9');wave.addColorStop(.75,'#a6f1d9');wave.addColorStop(1,'#80edd600');
      ctx.strokeStyle=wave;ctx.lineWidth=4-i;ctx.beginPath();ctx.moveTo(fx.x-fx.width,y+6);
      ctx.bezierCurveTo(fx.x-95,y-12,fx.x+85,y-12,fx.x+fx.width,y+6);ctx.stroke();
    }
  } else {
    for(let j=1;j<fx.points.length;j++){
      if(t<(j-1)*.10)continue;
      const a=fx.points[j-1],b=fx.points[j],dx=b.x-a.x,dy=b.y-a.y,len=Math.hypot(dx,dy)||1;
      ctx.beginPath();ctx.moveTo(a.x,a.y);
      for(let k=1;k<=12;k++){
        const f=k/12,shift=matchReducedMotion.matches?0:Math.sin(f*Math.PI)*Math.sin(k*9+j+Math.floor(t*9))*8*(1-t);
        ctx.lineTo(a.x+dx*f-dy/len*shift,a.y+dy*f+dx/len*shift);
      }
      ctx.strokeStyle='#9161f3';ctx.lineWidth=5;ctx.stroke();ctx.strokeStyle='#fff3ff';ctx.lineWidth=1.5;ctx.stroke();
    }
  }
  ctx.restore();
}
