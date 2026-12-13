'use strict';

// The two mirrored inserts extend open ground and masonry between the gate and
// the outer corners. Both ends of each insert meet the original artwork.
const chapterScenes=['ruined-pass','chapter-2','chapter-3','chapter-4','chapter-5','chapter-6'].map(loadModel);
let scenery=chapterScenes[0];
const terrain = document.getElementById('terrain');
let terrainLayout=null;
for(const image of chapterScenes)image.onload=()=>{if(terrainLayout && image===scenery)drawTerrain();};
function swapScene(index){
  if(scenery===chapterScenes[index])return;
  scenery=chapterScenes[index];
  drawTerrain();
}

function drawTerrain() {
  if(!scenery.naturalWidth || !terrainLayout)return;
  const {span,offset,extra,pxWidth,pxHeight}=terrainLayout;
  terrain.width=pxWidth;
  terrain.height=pxHeight;
  const ink=terrain.getContext('2d');
  const sourceScale=scenery.naturalWidth/W;
  const pixelX=x=>Math.round((x+offset)*pxWidth/span);
  const pixelY=y=>Math.round(y*pxHeight/H);
  const bands=[
    [0,140,0,140], [140,410,140,410+wallShift],
    [410,baseWallTop,410+wallShift,WALL_TOP],
    [baseWallTop,baseWallBottom,WALL_TOP,WALL_BOTTOM],
    [baseWallBottom,H,WALL_BOTTOM,WALL_BOTTOM+(H-baseWallBottom)*1.1]
  ];
  function strip(sx,width,dx,mirror=false) {
    const left=pixelX(dx),right=pixelX(dx+width);
    if(right<=left)return;
    ink.save();
    ink.translate(mirror?right:left,0);
    if(mirror)ink.scale(-1,1);
    // Adjacent strips share integer backing-store edges, even on a fractional DPR.
    for(const [sy,end,dy,bottom] of bands){
      const top=pixelY(dy);
      ink.drawImage(scenery,sx*sourceScale,sy*sourceScale,width*sourceScale,(end-sy)*sourceScale,
        0,top,right-left,pixelY(bottom)-top);
    }
    ink.restore();
  }
  function extension(seam,dx,direction,maxHalf) {
    if(extra<=0)return;
    const pairs=Math.ceil(extra/(2*maxHalf));
    const half=extra/(2*pairs);
    const sx=direction<0?seam-half:seam;
    for(let i=0;i<pairs;i++) {
      strip(sx,half,dx,direction<0);
      strip(sx,half,dx+half,direction>0);
      dx+=2*half;
    }
  }
  // Only repeat unadorned masonry. Torches, gates and banners stay unique.
  const leftSeam=548,rightSeam=939;
  strip(0,leftSeam,-extra);
  extension(leftSeam,leftSeam-extra,-1,72);
  strip(leftSeam,rightSeam-leftSeam,leftSeam);
  extension(rightSeam,rightSeam,1,127);
  strip(rightSeam,W-rightSeam,rightSeam+extra);
  reflectedLight.rebuild();
}

let viewSpan=1280, viewLeft=0, fieldExtension=0, modelScale=1;
// On sustained load adjust only the transparent combat buffer. HUD, cards,
// terrain, aim coordinates and physics all keep their original resolution.
let slowFrames=0,lastBusyFrame=0,lightBuffer=false;
function sizeBattleLayer(){
  const density=terrainLayout.pxHeight/H;
  const scale=lightBuffer?Math.min(density,Math.max(.68,Math.min(.88,density*.74))):density;
  const w=lightBuffer?Math.round(scale*viewSpan):terrainLayout.pxWidth;
  const h=lightBuffer?Math.round(scale*H):terrainLayout.pxHeight;
  if(canvas.width!==w || canvas.height!==h){canvas.width=w;canvas.height=h;}
  ctx.setTransform(w/viewSpan,0,0,h/H,-viewLeft*w/viewSpan,0);
}
function combatBudget(now,dt){
  const s=game.siege;
  const busy=s.spellShows.length>=4 || (s.contacts?.length||0)>=16 ||
    (s.fields.length && game.enemies.length>=24);
  if(busy)lastBusyFrame=now;
  slowFrames=busy && dt>.032?Math.min(5,slowFrames+1):Math.max(0,slowFrames-.45);
  if((!lightBuffer && slowFrames>=3) || (lightBuffer && now-lastBusyFrame>850)){
    lightBuffer=!lightBuffer;
    sizeBattleLayer();
  }
}
function resizeBattlefield(newRun=false) {
  const {width,height}=stage.getBoundingClientRect();
  if(!width || !height)return;
  const visibleHeight=height>350 && height<=520 ? 675 : H;
  const preferredScale=Math.min(width*1.18/W,height/visibleHeight);
  // Choose the playable flanks once per run. Resizing must never move enemies,
  // towers or traps, and a smaller window must still show both active flanks.
  if(newRun===true || !game){
    fieldExtension=clamp((width/preferredScale-W)/2,0,320);
    LEFT=W*.1-fieldExtension*.8;RIGHT=W*.9+fieldExtension*.8;
    walkableWall.left=LEFT+24;walkableWall.right=RIGHT-24;
  }
  const scale=Math.min(preferredScale,width/(RIGHT-LEFT+40));
  viewSpan=Math.max(W,width/scale);
  viewLeft=(W-viewSpan)/2;
  const displayWidth=viewSpan*scale,displayHeight=H*scale;
  stage.style.setProperty('--world-width',displayWidth+'px');
  stage.style.setProperty('--world-height',displayHeight+'px');
  stage.style.setProperty('--world-top',Math.max(0,(height-displayHeight)/2)+'px');
  modelScale=clamp(.89/scale,1.10,1.48);
  const density=Math.min(2,4608/viewSpan,Math.max(.65,scale*(window.devicePixelRatio||1)));
  const pxWidth=Math.round(viewSpan*density),pxHeight=Math.round(H*density);
  if(newRun===true){lightBuffer=false;slowFrames=0;}
  if(game)measureIngress();
  const extra=Math.max(fieldExtension,-viewLeft);
  if(!terrainLayout || terrainLayout.span!==viewSpan || terrainLayout.extra!==extra || terrainLayout.pxWidth!==pxWidth || terrainLayout.pxHeight!==pxHeight){
    terrainLayout={span:viewSpan,offset:-viewLeft,extra,pxWidth,pxHeight};
    drawTerrain();
  }
  sizeBattleLayer();
}
