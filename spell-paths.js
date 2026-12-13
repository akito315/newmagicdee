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
function drawDirected(f,age,frame) {
  const g=f.geometry, bands=pathBands(g), tile=spellMaterials[f.mask || 1<<f.element].tile;
  const sheet=footprintSheet('single',f.mask || 1<<f.element);
  const cell=sheet.naturalWidth/15;
  ctx.save();
  ctx.translate(g.origin.x,g.origin.y);ctx.rotate(pathAngle(g));
  ctx.globalAlpha*=f.echo ? .62 : .95;
  const drawStrip=(at,span,length,width,cel)=>{
    if (cell) ctx.drawImage(sheet,(cel+at)*cell,0,span*cell,sheet.height,0,-width,length,2*width);
    else drawCel(spellCels,tile,cel,0,-width,length,width*2);
  };
  if(g.spell===spells.four && age<.14){
    drawStrip(0,1,300,13,celIndex(age/.14));
  }
  for(const [i,b] of bands.entries()){
    ctx.save();ctx.translate(b.x,b.y);ctx.rotate(b.angle);
    if(g.spell===spells.four){
      const u=(age-.14-i*.14)/.31;
      if(u>=0 && u<1){
        ctx.translate(24,0);ctx.rotate(Math.PI/2);
        for(let j=0;j<2;j++){
          drawStrip(0,1,b.width,24,celIndex(u));
          ctx.rotate(Math.PI);
        }
      }
    }else if(g.spell===spells.straight){
      drawStrip(i/bands.length,1/bands.length,b.length+1.2,b.width,frame);
    }else drawStrip(0,1,b.length,b.width,frame);
    ctx.restore();
  }
  ctx.restore();
}
function snakeBounce(cast,e,damage){
  if(cast.spell!==spells.straight || cast.bounced)return;
  const other=nearest(e,game.enemies.filter(t=>t!==e && t.hp>0),115);
  if(!other)return;
  cast.bounced=true;
  game.siege.shots.push({from:{x:e.x,y:e.y},to:other,art:cast.element,start:game.time,flight:.12,scale:.6});
  strike(other,damage*.35,elements[cast.element].light,0,'蛇尾追擊');
}
function markImpact(e,mask){
  e.contact={mask,start:game.time};
}
function baseEffect(e,element,strength=1) {
  if(e.hp<=0)return;
  const t=game.time,control=e.boss?.35:1;
  const boosted=elementResonance(element)>=2;
  markImpact(e,1<<element);
  if(element===0 && !e.ember)e.ember={at:t+.45,damage:(boosted?10:6)*strength*(1+affinityFor(0,e.element))};
  if(element===1){
    e.chillUntil=t+1.4*control;
    e.chill=1-(boosted?.36:.25)*control;
  }
  if(element===2){e.crackUntil=t+1.8;e.fracture=boosted?1.22:1.14;}
  if(element===3)e.y=Math.max(24,e.y-(boosted?32:20)*control);
}
function impactArtAt(e,time){
  if(!e.contact)return;
  const age=time-e.contact.start;
  if(age>=.39)return;
  const material=spellMaterials[e.contact.mask],r=e.radius*modelScale;
  ctx.save();ctx.globalCompositeOperation='screen';
  const light=ctx.createRadialGradient(e.x,e.y,0,e.x,e.y,r*3);
  light.addColorStop(0,material.ink+'8a');light.addColorStop(1,material.ink+'00');
  ctx.globalAlpha=1-age/.39;ellipse(e.x,e.y,r*3,r*2,light);
  drawCel(spellCels,material.tile,celIndex(age/.39),e.x-r*2,e.y-r*3,r*4,r*4);
  ctx.restore();
}
