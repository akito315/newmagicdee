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
function impactArtAt(contact,time){
  const {target:e,mask,weak,weather}=contact;
  const elapsed=time-contact.start,flash=time-contact.pulse;
  if(elapsed<0||elapsed>=.8)return;
  const r=Math.min(32,(e.radius||13)*modelScale)*(weak?.59:1);
  const x=e.x,y=e.y-r*.60;
  const quiet=matchReducedMotion.matches;
  const f=clamp(1-flash/.26,0,1);
  const t=clamp(elapsed/.8,0,1);
  ctx.save();
  if(f>0){
    ctx.globalCompositeOperation='screen';
    magicVolume.light(mask,x,y,r*3,f*(quiet?.31:.7));
    ctx.globalAlpha*=f;
    magicVolume.mist(mask,x,y,r*(2.8+elapsed*2),elapsed);
    ctx.globalAlpha=1;
    ctx.globalCompositeOperation='source-over';
  }
  if(!weak){
    crown(mask,x,y+r*.46,r*4.1,elapsed,.74);
    const busy=game.siege.contacts.length>10;
    if(!busy||e.boss||e.captain)afterglow(mask,x,y+r*.55,r*2.4,elapsed,e.phase||0,busy);
    if(mask===1 && elapsed>.42 && flash<.19)crown(1,x,y+r*.41,r*3.1,flash+.05,.61);
  }
  magicVolume.bloom(mask,x,y+r*.27,r*4.5,elapsed,.94,e.phase%2>1?-1:1);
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
