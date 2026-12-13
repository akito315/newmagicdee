'use strict';

// The map painter and the navigation profiles use the same reference canvas.
// Keep the throne, the eclipse and the gate centred. Only expand the open
// ground between landmarks, never duplicate a column or a ruined arch.
const vistaSlices=[0,280,540,740,1000,1280];
function terrainX(x,extra=terrainLayout?.extra||0){
  if(x<540)return x-extra*clamp((540-x)/260,0,1);
  if(x>740)return x+extra*clamp((x-740)/260,0,1);
  return x;
}

// [depth, left, right] along the inner shore/cliff, in the 1280x720 scene
// after the vertical wall shift. The first row is solid ground at the far rim.
// Bounds refer to the floor, not the top of a projected sprite.
const floorProfiles=[
  // Blackrock: ruined arch and its tree on the left, banner crag on the right.
  [[24,174,1032],[74,255,987],[120,304,1016],[200,330,1042],
   [250,273,1024],[304,198,969],[349,170,950],[410,146,986],[466,132,1092],[500,128,1152]],
  // Tidal pools: the steps, broken columns, pools and reefs are off the road.
  [[28,284,926],[94,371,888],[157,300,966],[211,243,1032],[278,208,967],
   [332,174,1001],[405,212,950],[462,152,1047],[500,128,1115]],
  // Cinder: the track between the two lava shelves, not the glowing banks.
  [[24,312,981],[81,286,946],[147,263,942],[218,198,1035],
   [280,168,1050],[348,198,1030],[415,246,966],[464,166,1080],[500,128,1152]],
  // Void: begin on the dais below the throne. The bridges are distant scenery.
  [[159,449,831],[181,310,965],[213,207,1060],[255,128,1152],
   [358,132,1148],[423,128,1152],[468,145,1135],[500,128,1152]],
  // Cavern: bells hang above the horizon. Route inside both refracting prisms.
  [[155,451,829],[178,304,976],[215,220,1060],[268,148,1132],
   [327,132,1148],[409,151,1129],[465,224,1056],[500,204,1076]],
  // Crown: the branches meet at a saddle under the eclipse. Avoid both trunks.
  [[137,496,784],[160,326,954],[201,179,1101],[256,131,1149],
   [327,156,1124],[384,165,1115],[444,152,1128],[500,138,1142]]
];

function mapChapter(){return Math.floor(game.wave/10);}
function terrainLane(chapter,y,pad){
  const rows=floorProfiles[chapter];
  let i=1;
  while(i<rows.length-1 && y>rows[i][0])i++;
  const [a,l,r]=rows[i-1], [b,L,R]=rows[i];
  const f=clamp((y-a)/(b-a),0,1);
  let lo=terrainX(l+(L-l)*f)+pad,hi=terrainX(r+(R-r)*f)-pad;
  if(chapter===4 && y<238){
    const crystal=Math.max(0,1-(y-196)/42)*(36+pad);
    lo=Math.max(lo,LEFT+100+crystal);
    hi=Math.min(hi,RIGHT-100-crystal);
  }
  return {lo,hi};
}
function footRadius(e){return Math.ceil(e.radius*enemyZoom(e)*1.18);}
function groundStart(e){
  const chapter=mapChapter();
  return floorProfiles[chapter][0][0]+(chapter<3?0:Math.ceil(footRadius(e)*.42));
}

// A low ridge breaks the open centre of the first approach. The widening
// shoulders guide units around it rather than teleporting through at its base.
function avoidRidge(e,x,lo,hi){
  if(mapChapter()!==0||e.y>172)return x;
  const pad=footRadius(e),centre=terrainX(767);
  const width=Math.min(1,(172-e.y)/31,(e.y+8)/81);
  const left=centre-(centre-terrainX(691)+pad)*width;
  const right=centre+(terrainX(837)-centre+pad)*width;
  if(x<=left||x>=right)return x;
  if(left<lo && right>hi)return lo;
  return right>hi || (left>=lo && x<centre)?left:right;
}

// Gate jambs in all six pictures are x=592 and x=688. The attack point is
// on the enemy side of the parapet at the same x as the portcullis below.
const gateHalfWidth=48;
function inGateMouth(x){return Math.abs(x-W/2)<=gateHalfWidth;}
function enemyFront(e){
  const fence=game.siege.fence>0 && !airborne(e);
  return WALL_TOP-(fence?47:21)-Math.ceil(.75*footRadius(e));
}
function contactFort(e){
  const s=game.siege;
  if(s.fence>0 && !airborne(e))return nearestFort(e,e.radius+30);
  if(!s.towers.length && !(s.role===3 && s.units.length))return null;
  // Compare the foot with the base of a tower on the outer face, even if
  // the graphic's pivot sits on top of the walkway.
  const foot=e.y+Math.ceil(.75*footRadius(e));
  const point={skin:e.skin,fallState:e.fallState,x:e.x,y:foot+12};
  return nearestFort(point,e.radius+30);
}
function marchToGate(e,dt,front,blocked){
  if(blocked || e.part || e.rootUntil>game.time || e.y<front-.01 ||
     e.fuse!=null || e.breachStart!=null || contactFort(e))return;
  // Fan out just inside the jambs rather than piling up at the exact edge.
  if(e.gateSlot==null){
    if(inGateMouth(e.x))return;
    e.gateSlot=W/2+Math.sign(e.x-W/2)*(21+17*Math.sin(e.phase));
  }
  const dx=clamp(e.gateSlot-e.x,-e.speed*dt,e.speed*dt);
  if(!dx)return;
  if(!inGateMouth(e.x)){
    e.siegeTime=null;
    e.siegingGate=false;
  }
  e.x+=dx;
  e.stride=(e.stride??e.phase)+Math.abs(dx)/(e.radius*2);
}

function drawGateImpact(t){
  const u=(t-game.gateHitAt)/.47;
  if(!(u>=0 && u<1))return;
  const x=W/2,y=WALL_BOTTOM+36;
  ctx.save();
  ctx.globalCompositeOperation='screen';
  ctx.globalAlpha=(1-u)**2*(matchReducedMotion.matches?.45:.93);
  const flare=ctx.createRadialGradient(x,y,4,x,y,84);
  flare.addColorStop(0,'#ffd082');flare.addColorStop(.55,'#fb572aa0');flare.addColorStop(1,'#b62f0000');
  ctx.fillStyle=flare;ctx.fillRect(x-84,y-84,168,168);
  if(!matchReducedMotion.matches){
    for(let i=-3;i<=3;i++){
      const a=i*.37;
      ellipse(x+Math.sin(a)*u*71,y+16-Math.cos(a)*u*85+u*u*48,1.2,3,'#ffcc72');
    }
  }
  ctx.restore();
}
