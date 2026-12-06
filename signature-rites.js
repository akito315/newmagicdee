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

function riteStroke(points,close=false){
  ctx.beginPath();ctx.moveTo(...points[0]);
  for(const point of points.slice(1))ctx.lineTo(...point);
  if(close)ctx.closePath();
  ctx.stroke();
}
function drawRitePattern(type,r,phase){
  // The outline reads as the played hand before the role-specific impact lands.
  if(type==='single' || type==='straight'){
    const count=type==='single' ? 1 : 5;
    for(let i=0;i<count;i++){
      const x=(i-(count-1)/2)*r*.32,y=count===1 ? 0 : Math.sin(i*1.24+phase)*r*.25;
      riteStroke([[x-r*.18,y],[x,y-r*.23],[x+r*.18,y],[x,y+r*.23]],true);
    }
  }else if(type==='pair' || type==='flush'){
    const n=type==='pair' ? 2 : 5;
    for(let i=0;i<n;i++){
      const a=i*TAU/n+phase;
      ctx.beginPath();ctx.arc(Math.cos(a)*r*.35,Math.sin(a)*r*.35,r*.38,a+.2,a+TAU-.18);ctx.stroke();
    }
  }else{
    const n={triple:3,house:5,four:4,royal:8}[type];
    const pts=[];
    for(let i=0;i<n*2;i++){
      const a=phase+i*Math.PI/n;
      const length=i%2 ? r*(type==='house' ? .64 : .38) : r*.92;
      pts.push([Math.cos(a)*length,Math.sin(a)*length]);
    }
    riteStroke(pts,true);
  }
}

function drawSignatureRite(rite,time){
  const age=time-rite.start;
  if(age<0 || age>=riteDuration)return;
  const {node,radius}=rite,wind=Math.min(1,age/riteImpact);
  const release=Math.max(0,(age-riteImpact)/(riteDuration-riteImpact));
  const r=radius*(.42+.58*wind);
  ctx.save();ctx.translate(rite.x,rite.y-5);ctx.rotate(rite.angle);
  ctx.globalCompositeOperation='lighter';
  ctx.globalAlpha=Math.min(1,.25+wind)*Math.pow(1-release,.8);
  // The painted material opens underneath the engraving on impact.
  if(release>0){
    ctx.save();ctx.globalAlpha*=.70;
    materialStamp(spellMaterials[rite.mask].tile,0,0,radius*(.55+release),
      radius*(.42+release*.64),0,0,0,release);
    ctx.restore();
  }
  const light=ctx.createRadialGradient(0,0,0,0,0,r);
  light.addColorStop(0,riteColors[node.hero]+'48');light.addColorStop(.65,riteColors[node.hero]+'16');light.addColorStop(1,riteColors[node.hero]+'00');
  ctx.fillStyle=light;ctx.fillRect(-r,-r,r*2,r*2);
  ctx.strokeStyle=riteColors[node.hero];ctx.lineWidth=2.4;
  drawRitePattern(node.pattern,r,matchReducedMotion.matches ? 0 : age*(node.hero%2 ? -2.2 : 2.2));
  ctx.strokeStyle=rite.color;ctx.lineWidth=1.6;
  const count=3+node.depth;
  for(let i=0;i<count;i++){
    ctx.save();ctx.rotate(i*TAU/count+age*.55);
    if(node.hero===0){
      // Glass blades converge and split again on the delayed echo.
      const reach=r*(1.18-.9*wind+.7*Math.abs(Math.sin(release*Math.PI*1.8)));
      riteStroke([[reach,-3],[reach+r*.45,-7],[reach+r*.24,2],[reach,3]],true);
    }else if(node.hero===1){
      // Silk slacks on the way in, then tightens into a woven cage.
      const knot=r*(1-.64*wind+.24*release);
      ctx.beginPath();ctx.moveTo(r*1.19,-r*.30);ctx.quadraticCurveTo(knot,-r*.55*(1-wind),knot,0);
      ctx.quadraticCurveTo(knot,r*.4*(1-wind),r*1.19,r*.30);ctx.stroke();
      ctx.fillStyle='#ffe3ae';ctx.fillRect(knot-2,-2,4,4);
    }else if(node.hero===2){
      // Wedges close on the sigil; the discharge fractures the outer ring.
      const k=r*(1.10-.52*wind+.6*release);
      riteStroke([[k+9,-7],[k,0],[k+9,7]]);
      ctx.beginPath();ctx.arc(0,0,k+14,-.24+release,.24+release);ctx.stroke();
    }else{
      // Alignment rails slide home before the muzzle ports kick out.
      const k=r*(1.32-.85*wind+.48*Math.sin(release*Math.PI));
      riteStroke([[k+13,-5],[k,-5],[k,5],[k+13,5]]);
      if(release>0)riteStroke([[k*.75,0],[k+r*.62*release,0]]);
    }
    ctx.restore();
  }
  if(release>0){
    ctx.strokeStyle='#fff3d0';ctx.lineWidth=2.6*(1-release)+.5;
    ctx.beginPath();ctx.ellipse(0,0,radius*(.16+release*1.08),radius*(.16+release*.84),0,0,TAU);ctx.stroke();
    for(let i=0;i<(matchReducedMotion.matches ? 3 : 8+node.depth);i++){
      const a=i*2.39996+rite.angle,k=radius*release*(.67+.11*(i%4));
      ctx.fillStyle=i%2 ? rite.color : riteColors[node.hero];
      ctx.fillRect(Math.cos(a)*k,Math.sin(a)*k-10*release,2,3);
    }
  }
  ctx.restore();
}
