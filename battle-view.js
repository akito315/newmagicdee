'use strict';

// The two inner inserts end at the playable flanks. Only the scenery outside
// the corner posts can grow when the camera is wider than this run's wall.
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
  const margin=offset-extra;
  if(margin>0){
    function sceneryEdges(tile){
      for(let dx=0,i=0;dx<margin;dx+=tile,i++){
        const flip=i%2===0;
        strip(0,tile,-extra-dx-tile,flip);
        strip(W-tile,tile,W+extra+dx,flip);
      }
    }
    ink.save();
    if(margin>48){
      // Use a broad slice for cliffs on a widened window. Fade to the narrow
      // outer wall before the first torch so no walkable tiles are reflected.
      sceneryEdges(210);
      const fade=ink.createLinearGradient(0,pixelY(365),0,pixelY(435));
      fade.addColorStop(0,'#fff');fade.addColorStop(1,'#fff0');
      ink.globalCompositeOperation='destination-in';
      ink.fillStyle=fade;
      ink.fillRect(0,0,pxWidth,pxHeight);
      ink.globalCompositeOperation='destination-over';
    }
    // Only these 48 units are closed masonry in all six maps.
    sceneryEdges(48);
    ink.restore();
    // Fall off into shadow beyond the parapet, away from the playable area.
    const edge=pixelX(-extra);
    if(edge>0){
      const shade=ink.createLinearGradient(0,0,edge,0);
      shade.addColorStop(0,'rgba(9,9,23,'+Math.min(.72,margin/460)+')');
      shade.addColorStop(1,'rgba(9,9,23,0)');
      ink.save();
      ink.fillStyle=shade;
      ink.fillRect(0,0,edge,pxHeight);
      ink.translate(pxWidth,0);ink.scale(-1,1);
      ink.fillRect(0,0,edge,pxHeight);
      ink.restore();
    }
  }
  // Only repeat unadorned masonry. Torches, gates and banners stay unique.
  const leftSeam=548,rightSeam=939;
  strip(0,leftSeam,-extra);
  extension(leftSeam,leftSeam-extra,-1,72);
  strip(leftSeam,rightSeam-leftSeam,leftSeam);
  extension(rightSeam,rightSeam,1,127);
  strip(rightSeam,W-rightSeam,rightSeam+extra);
  if(extra>0){
    // Draw the landscape once, sharing the landmark transform with the
    // navigation profiles. Blend into the existing wall below the open field.
    const scene=document.createElement('canvas');
    scene.width=pxWidth;scene.height=pixelY(452);
    const g=scene.getContext('2d');
    for(let i=1;i<vistaSlices.length;i++){
      const x=vistaSlices[i-1],end=vistaSlices[i];
      const left=pixelX(terrainX(x)),right=pixelX(terrainX(end));
      for(const [sy,ey,dy,by] of bands.slice(0,3)){
        g.drawImage(scenery,x*sourceScale,sy*sourceScale,(end-x)*sourceScale,(ey-sy)*sourceScale,
          left,pixelY(dy),right-left,pixelY(by)-pixelY(dy));
      }
    }
    const fade=g.createLinearGradient(0,pixelY(412),0,scene.height);
    fade.addColorStop(0,'#fff');fade.addColorStop(1,'#fff0');
    g.globalCompositeOperation='destination-in';g.fillStyle=fade;g.fillRect(0,0,pxWidth,scene.height);
    ink.drawImage(scene,0,0);
  }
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
function setBattleFlanks(extension){
  // Save files store the original camera extension, not the playable width.
  fieldExtension=clamp(extension,0,320);
  LEFT=W*.1-fieldExtension*.8;RIGHT=W-LEFT;
  walkableWall.left=LEFT+24;walkableWall.right=RIGHT-24;
}

function resizeBattlefield(newRun=false) {
  const {width,height}=stage.getBoundingClientRect();
  if(!width || !height)return;
  const visibleHeight=height>350 && height<=520 ? 675 : H;
  const preferredScale=Math.min(width*1.18/W,height/visibleHeight);
  // Choose the playable flanks once per run. Resizing must never move enemies,
  // towers or traps, and a smaller window must still show both active flanks.
  if(newRun===true || !game){
    setBattleFlanks((width/preferredScale-W)/2);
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
  const extra=W*.1-LEFT;
  if(!terrainLayout || terrainLayout.span!==viewSpan || terrainLayout.extra!==extra || terrainLayout.pxWidth!==pxWidth || terrainLayout.pxHeight!==pxHeight){
    terrainLayout={span:viewSpan,offset:-viewLeft,extra,pxWidth,pxHeight};
    drawTerrain();
  }
  sizeBattleLayer();
}
