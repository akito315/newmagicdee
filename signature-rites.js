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
  game.riteEffects.push({node,mapOnly:cast.mapOnly,x:point.x,y:point.y,angle:cast.angle,start:game.time,
    radius:riteSizes[node.depth],power:rankedPower(cast,ritePowers[node.depth]*game.power*cast.damageRate*multiplier()),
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
        markImpact(enemy,rite.mask);
        if(rite.mapOnly && enemy.contact)enemy.contact.mapOnly=true;
        strike(enemy,power*spellAffinity(rite.weights,enemy),rite.color,.35,rite.node.name,rite.mapOnly);
        if(enemy.hp<=0)continue;
        if(role===1)enemy.rootUntil=Math.max(enemy.rootUntil || 0,game.time+.6*controlScale(enemy));
        if(role===2){enemy.shot=Math.max(enemy.shot || 0,1.2*controlScale(enemy));enemy.aimAngle=null;}
        if(role===3)enemy.y=Math.max(24,enemy.y-controlScale(enemy)*(enemy.boss ? 5 : 18));
      }
    }
  }
  game.riteEffects=game.riteEffects.filter(rite=>game.time-rite.start<riteDuration);
}

function drawSignatureRite(rite,time){
  const elapsed=time-rite.start;
  if(elapsed<0 || elapsed>=riteDuration)return;
  const {x,y,mask,radius,node}=rite;
  if(elapsed<riteImpact){
    magicVolume.mist(mask,x,y,radius*(.19+.46*elapsed/riteImpact),elapsed);
    return;
  }
  const age=magicVolume.tick(elapsed-riteImpact)/30;
  magicVolume.eruption(mask,x,y,radius,age/(riteDuration-riteImpact),rite.angle,7+node.hero,true);
  if(node.hero===0 && elapsed>=riteImpact+.18)
    magicVolume.eruption(mask,x,y,radius,(age-.18)/.5,rite.angle+1,4);
}
