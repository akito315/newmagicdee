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
  const {node,radius}=rite;
  // Talent damage resolves in a disk even when the triggering hand is directional.
  const type=spells[node.pattern].shape==='area' ? node.pattern : ['four','flush','pair','royal'][node.hero];
  const f={x:rite.x,y:rite.y,mask:rite.mask,type,blastRadius:radius};
  if(age<riteImpact){
    const diameter=radius*(.12+.33*age/riteImpact);
    drawCel(spellCels,spellMaterials[rite.mask].tile,frame,rite.x-diameter/2,rite.y-diameter/2,diameter,diameter);
    return;
  }
  const release=(age-riteImpact)/(riteDuration-riteImpact);
  paintHandSpell(f,release*handLifetimes[type],matchReducedMotion.matches);
  if(node.hero===0 && age>=riteImpact+.18){
    paintHandSpell({...f,type:'pair',echo:true},(age-riteImpact-.18)*1.2,matchReducedMotion.matches);
  }
}
