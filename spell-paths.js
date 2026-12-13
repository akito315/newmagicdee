'use strict';

// Local coordinates are measured forward and sideways from the caster.
const sweepDistances = [300,350,400,450];
const lanes = [-.32,0,.32];
const snakeSteps = 32;
function pathBands(g) {
  if (g.bands) return g.bands;
  const {spell,reach,size}=g;
  const bands=[];
  if (spell===spells.four) {
    for(const [i,x] of sweepDistances.entries()) bands.push({x:x-24,y:0,angle:0,length:48,width:size*(2.1-.4*i)});
  } else if(spell===spells.triple) {
    for(const angle of lanes) bands.push({x:0,y:0,angle,length:reach,width:size});
  } else if(spell===spells.straight) {
    const bend=x=>Math.sin(TAU*x/reach)*65;
    for(let i=0;i<snakeSteps;i++){
      const x=i*reach/snakeSteps, dx=reach/snakeSteps;
      const y=bend(x),dy=bend(x+dx)-y;
      bands.push({x,y,angle:Math.atan2(dy,dx),length:Math.hypot(dx,dy),width:size});
    }
  } else bands.push({x:0,y:0,angle:0,length:reach,width:size});
  g.bands=bands;
  return bands;
}
function pathAngle(g){return g.spell===spells.four ? -Math.PI/2 : g.angle;}
function pathTouches(g,e,stage) {
  const a=pathAngle(g), dx=e.x-g.origin.x, dy=e.y-g.origin.y;
  const x=dx*Math.cos(a)+dy*Math.sin(a),y=dy*Math.cos(a)-dx*Math.sin(a);
  return pathBands(g).some((b,i)=>{
    if(stage!=null && i!==stage)return false;
    const cos=Math.cos(b.angle),sin=Math.sin(b.angle);
    const u=(x-b.x)*cos+(y-b.y)*sin,v=(y-b.y)*cos-(x-b.x)*sin;
    const end=g.spell===spells.straight ? b.width : 0;
    return Math.hypot(Math.max(0,-u,u-b.length),Math.max(0,Math.abs(v)-b.width)) <= (e.radius || 0) ||
      (end>0 && Math.hypot(Math.max(0,-u,u-b.length),v)<=end+(e.radius || 0));
  });
}
function traceBands(c,g) {
  for(const b of pathBands(g)){
    c.save();c.translate(b.x,b.y);c.rotate(b.angle);
    if(g.spell===spells.straight)c.roundRect(-b.width,-b.width,b.length+2*b.width,2*b.width,b.width);
    else c.rect(0,-b.width,b.length,b.width*2);
    c.restore();
  }
}
function snakeBounce(cast,e,damage){
  if(cast.spell!==spells.straight || cast.bounced)return;
  const other=nearest(e,game.enemies.filter(t=>t!==e && t.hp>0),115);
  if(!other)return;
  cast.bounced=true;
  game.siege.shots.push({from:{x:e.x,y:e.y},to:other,mask:cast.elementMask,art:cast.element,start:game.time,flight:.12,scale:.6});
  registerContact(other,cast.elementMask,true);
  strike(other,damage*.35,elements[cast.element].light,0,'蛇尾追擊');
}
function markImpact(e,mask){
  if(e.contact?.start!==game.time)soundscape.play('element'+mask);
  registerContact(e,mask);
}
function baseEffect(e,element,strength=1) {
  if(e.hp<=0)return;
  const t=game.time,control=controlScale(e)*(e.boss?.35:1);
  const boosted=elementResonance(element)>=2;
  markImpact(e,1<<element);
  if(element===0 && !e.ember)e.ember={at:t+.45,damage:(boosted?10:6)*strength*(1+affinityFor(0,e))};
  if(element===1 && !airborne(e)){
    e.chillUntil=t+1.4*control;
    e.chill=1-(boosted?.36:.25)*control;
  }
  if(element===2){e.crackUntil=t+1.8;e.fracture=boosted?1.22:1.14;}
  if(element===3)e.y=Math.max(24,e.y-(boosted?32:20)*control);
}
// Contact art outlives a defeated sprite. Successive damage pulses refresh the
// light, not the age of the material. A simultaneous fusion is its own strand.
function registerContact(target,mask,weak=false,weather=null){
  if(!spellMaterials[mask])return;
  const list=game.siege.contacts??=[];
  const time=game.time;
  const old=target.contact;
  if(old && old.mask===mask && old.weather===weather && time-old.start<.49){
    old.pulse=time;
    if(!weak)old.weak=false;
    return;
  }
  const contact={mask,target,weak,weather,start:time,pulse:time};
  target.contact=contact;
  list.push(contact);
}
// Build up the material behind a small immediate contact. Each profile
// sets the rise to full size, lift in body radii and lateral transfer.
// The unmodified hit clock still drives damage and the first spark.
const impactMotion=[
  null,
  [.38,.88,.17], // flame climbs
  [.22,.13,.82], // water spreads downstream
  [.46,1.16,.36], // steam billows
  [.31,.18,.15], // earth lifts
  [.48,.21,.37], // lava seeps
  [.36,.04,.7],  // mud slides
  [.34,1.08,.18],// volcanic column
  [.21,.42,.8],  // wind shears
  [.37,1.15,.35],// fire vortex
  [.41,.86,.16], // water spout
  [.28,.9,.48],  // steam storm
  [.34,.24,.92], // dust gust
  [.39,.7,.51],  // falling lava
  [.32,.18,.42], // undertow
  [.45,.59,.12]  // four elements converge
];
function impactArtAt(contact,time){
  const {target:e,mask,weak,weather}=contact;
  const elapsed=time-contact.start,flash=time-contact.pulse;
  if(elapsed<0||elapsed>=.8)return;
  const r=Math.min(32,(e.radius||13)*modelScale)*(weak?.59:1);
  const quiet=matchReducedMotion.matches;
  const [rise,lift,drift]=impactMotion[mask];
  const smooth=n=>{n=clamp(n,0,1);return n*n*(3-2*n);};
  const t=elapsed/.8;
  const fade=1-smooth((t-.62)/.38);
  const seed=e.phase||0;
  const angle=contact.dir??(-Math.PI/2+.36*Math.sin(seed));
  const push=quiet?0:drift*r*smooth(t*1.45);
  const cx=e.x,cy=(contact.mapOnly||weather?Math.min(MAP_FX_EDGE-2,e.y):e.y)-r*.60;
  const x=cx+Math.cos(angle)*push,y=cy+Math.sin(angle)*push*.58;
  const build=quiet?1:smooth(elapsed/rise);
  const tip=y-(quiet?0:r*lift*smooth(t*1.65));
  const core=r*(.16+.84*build);
  const busy=(game.siege.contacts?.length||0)>10;
  const close=!weak&&!quiet&&(!busy||e.boss||e.captain);
  // Only the glint restarts on a repeated pulse. Its footprint follows
  // existing growth, including the delayed ember on the same flame.
  const glint=1-smooth(flash/.19);
  ctx.save();
  ctx.globalAlpha*=fade;
  magicVolume.light(mask,cx,cy,r*(.79+1.65*build),(.3*build+.49*glint)*(quiet?.48:1));
  if(!quiet && glint>0)magicVolume.mist(mask,cx,cy,r*(.52+build*1.3)*glint,elapsed);
  if(!weak){
    crown(mask,cx,cy+r*.47,r*(.45+3.45*smooth(elapsed/(rise*.79))),elapsed,.78);
    if(close){
      afterglow(mask,x,y+r*.38,core*2.24,elapsed,seed);
      // Local trails come out of the hit. Fire forks into three tongues,
      // water curls outwards, stone breaks the surface, wind winds upwards.
      const stride=mask===1?3:2;
      for(let k=0;k<stride;k++){
        const v=clamp((elapsed-.054*k)/(.8-.054*k),0,1);
        if(v<=0)continue;
        const swell=Math.sin(Math.PI*smooth(v));
        const side=k%2?1:-1;
        const size=r*swell*(1-.13*k);
        if(mask===1){
          const lean=(k-1)*r*.57*build+Math.sin(seed+k+v*7)*size*.18;
          magicVolume.mist(1,cx+lean,cy-size*.33,size*2.44,v*.81+k*.12,size*(1.42-.31*k));
        }else if(mask===2){
          const arc=angle+side*(.46+v*.9);
          magicVolume.mist(2,x+Math.cos(arc)*r*build,y+Math.sin(arc)*r*build*.6,
             size*1.8,v*.85,size*.58);
        }else if(mask===4){
          magicVolume.crystal(4,cx+side*size*.64,cy+r*.38,0,size*.48,size*1.69,seed+side*v,side*size*.43);
        }else if(mask===8){
          const a=angle+Math.PI*k+v*6;
          magicVolume.mist(8,x+Math.cos(a)*size,tip+Math.sin(a)*size*.6,2.08*size,v*.83,size*.44);
        }
      }
      if(mask&(mask-1))magicVolume.aerial(mask,x,tip,core*.65*fade,elapsed,angle,seed);
    }
  }
  magicVolume.bloom(mask,x,tip+r*.32,r*(.56+3.87*build),elapsed,.94,seed%2>1?-1:1);
  // Rime grows from the impact, not a complete ice crown on the first frame.
  if(weather==='frost'&&!quiet){
    for(let i=-1;i<=1;i++){
      const u=clamp((t-.08*Math.abs(i))*1.25,0,1);
      const k=Math.sin(u*Math.PI);
      if(k>0)magicVolume.crystal(2,x+i*r*.61,y+r*.49,0,r*.24*k,r*(1.37-.5*Math.abs(i))*k,i*.9,i*r*k*.31);
    }
  }
  ctx.restore();
}
