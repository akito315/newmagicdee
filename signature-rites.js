'use strict';

const riteColors=['#ffae69','#ffd579','#be9aff','#71e5db'];
const riteDuration=1.02, riteImpact=.34;

function startSignatureRite(cast,type){
  const node=game.rites.get(type);
  if(!node)return;
  let point=cast.point;
  if(node.hero===3){
    const tower=nearest(point,game.siege.units,30);
    if(tower)point=nearest(tower,game.enemies,towerRange()) || point;
  }
  game.riteEffects.push({node,x:point.x,y:point.y,angle:cast.angle,start:game.time,
    radius:riteSizes[node.depth],power:ritePowers[node.depth]*game.power*cast.damageRate*multiplier(),
    weights:cast.weights,mask:cast.elementMask,color:elements[cast.element].light,hits:0});
}

function updateSignatureRites(){
  for(const rite of game.riteEffects){
    const age=game.time-rite.start, role=rite.node.hero;
    const pulses=role===0 && age>=riteImpact+.18 ? 2 : age>=riteImpact ? 1 : 0;
    while(rite.hits<pulses){
      const power=rite.power*(rite.hits===0 ? 1 : .5);
      rite.hits++;
      for(const enemy of game.enemies){
        if(enemy.hp<=0 || distance(rite,enemy)>rite.radius+enemy.radius)continue;
        strike(enemy,power*spellAffinity(rite.weights,enemy.element),rite.color,.35,rite.node.name);
        if(enemy.hp<=0)continue;
        if(role===1)enemy.rootUntil=Math.max(enemy.rootUntil || 0,game.time+.6);
        if(role===2){enemy.shot=Math.max(enemy.shot || 0,1.2);enemy.aimAngle=null;}
        if(role===3)enemy.y=Math.max(24,enemy.y-(enemy.boss ? 5 : 18));
      }
    }
  }
  game.riteEffects=game.riteEffects.filter(rite=>game.time-rite.start<riteDuration);
}

function drawSignatureRite(rite,time){
  const elapsed=time-rite.start;
  if(elapsed<0 || elapsed>=riteDuration)return;
  const frame=matchReducedMotion.matches ? 7 : celIndex(elapsed/riteDuration);
  const age=(frame+.5)*riteDuration/spellCelCount;
  const wind=clamp(age/riteImpact,0,1),release=clamp((age-riteImpact)/(riteDuration-riteImpact),0,1);
  const r=rite.radius,role=rite.node.hero,ink=riteColors[role];
  ctx.save();ctx.translate(rite.x,rite.y);ctx.rotate(rite.angle);
  ctx.globalAlpha*=Math.min(1,(1-release)*3);
  const lanes={single:1,pair:2,triple:3,straight:5,flush:5,house:3,four:4,royal:8}[rite.node.pattern];
  for(let i=0;i<lanes;i++){
    const angle=i*TAU/lanes;
    ctx.save();ctx.rotate(angle);
    switch(role){
      case 0:{
        const echo=Math.max(0,1-Math.abs(age-riteImpact-.18)/.12);
        spellBlade(r*(1-wind),-r*.18,r*(.26+.48*wind),r*.35,r*.14,r*.09,ink);
        if(echo>0)spellBlade(r*.81,r*.12,-r*.72*echo,-r*.29,-r*.19,r*.07,'#a5e4ff');
        break;
      }
      case 1:{
        const knot=r*(.85-.61*wind+.26*release);
        for(let j=-1;j<2;j++)spellCurve(r*.92,j*r*.32,knot,r*(1-wind)*.6,knot,-j*r*.19,ink,1.8);
        basalt(knot,0,3,8,1,'#ffeab3');break;
      }
      case 2:{
        const jaw=r*(.81-.54*wind+.31*release);
        basalt(jaw,r*.07,r*.16,r*.39,-r*.12,ink);
        if(release)spellBlade(jaw,0,-r*.46,r*.12,-r*.11,5,rite.color);
        break;
      }
      case 3:{
        const recoil=r*.12*Math.sin(release*Math.PI);
        for(const j of [-1,1])spellCurve(r*.92+recoil,j*6,r*.65,j*6,r*.52+recoil,j*6,ink,3);
        if(release)spellBlade(r*.52,0,-r*.54,0,0,6*(1-release),rite.color);
        break;
      }
    }
    ctx.restore();
  }
  ctx.restore();
  if(age>=riteImpact){
    // Show the hand's own motif inside the talent's independent circular hit area.
    const f={x:rite.x,y:rite.y,ox:rite.x,oy:rite.y,mask:rite.mask,type:rite.node.pattern,blastRadius:r};
    paintHandSpell(f,release*handLifetimes[f.type],matchReducedMotion.matches);
  }
}
