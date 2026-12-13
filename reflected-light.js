'use strict';
// Reflected light is composited above the original ground but below the
// telegraphs and actors. Rebuild the stone relief only when terrain changes.
const reflectedLight=(()=>{
  const surface=()=>document.createElement('canvas');
  const relief=surface(),paint=surface(),sprites=new Map();
  const map=relief.getContext('2d',{willReadFrequently:true});
  const brush=paint.getContext('2d');
  const weatherMasks={fire:1,sand:12,gale:8,quake:4,frost:2};
  let sx,sy;
  function rebuild(){
    const scale=Math.min(.48,760/viewSpan,terrain.width/viewSpan);
    paint.width=relief.width=Math.round(viewSpan*scale);
    paint.height=relief.height=Math.round(H*scale);
    sx=paint.width/viewSpan;sy=paint.height/H;
    map.drawImage(terrain,0,0,relief.width,relief.height);
    let image;
    try{image=map.getImageData(0,0,relief.width,relief.height);}
    catch(e){if(e.name==='SecurityError')return;throw e;}
    const pixels=image.data,w=relief.width,row=4*w;
    for(let i=0;i<pixels.length;i+=4){
      const y=Math.floor(i/row)/sy;
      const l=pixels[i+1];
      const edge=l-(pixels[i+row+1]??l);
      const wall=y>=WALL_TOP-36;
      // Chinks stay dark, raised stones and the forward parapet catch more light.
      const reliefGain=wall?1.45:1;
      pixels[i+3]=clamp((22+l*1.56+edge*2.7)*reliefGain,18,249);
    }
    map.putImageData(image,0,0);
  }
  function lamp(m){
    if(sprites.has(m))return sprites.get(m);
    const c=surface();c.width=c.height=128;
    const p=c.getContext('2d'),g=p.createRadialGradient(64,64,0,64,64,64);
    const tint=spellMaterials[m].ink;
    for(const [radius,alpha] of [[0,'ff'],[.18,'d8'],[.48,'77'],[.8,'16'],[1,'00']])g.addColorStop(radius,tint+alpha);
    p.fillStyle=g;p.fillRect(0,0,128,128);sprites.set(m,c);
    return c;
  }
  function draw(time){
    const {fields,spellShows,contacts=[]}=game.siege;
    if(!sx||(!fields.length&&!spellShows.length&&!contacts.length))return;
    const quiet=matchReducedMotion.matches;
    const mobile=canvas.height<=720||modelScale>1.25;
    const sources=[];
    function add(m,x,y,r,gain,aspect=.68,field=false){
      if(!spellMaterials[m]||gain<=.015||r<1)return;
      sources.push({m,x,y,r,gain,aspect,field,score:r*gain});
    }
    for(const f of spellShows){
      const age=time-f.start-(f.contributors?.18:0);
      const t=age/(handLifetimes[f.type]||.7);
      if(t<0||t>=1)continue;
      const g=f.geometry,m=f.mask||1<<f.element;
      const power=(f.echo?.34:.82)*Math.min(1,(1-t)*1.9);
      if(!g||g.spell.shape==='area'){
        add(m,f.target?.x??f.x,f.target?.y??f.y,Math.max(66,(g?.size||f.blastRadius||38)*(1.1+.74*Math.sin(t*Math.PI))),power);
        continue;
      }
      const o=g.origin;
      if(g.spell.shape!=='global')add(m,o.x,o.y,108,power*Math.max(0,1-t*3));
      if(g.spell.shape==='global'){
        for(let i=1;i<=3;i++)add(m,LEFT+(RIGHT-LEFT)*(i-.5)/3,MAP_FX_EDGE*.51,295,power*.64,.68,true);
      }else if(g.spell===spells.four){
        pathBands(g).forEach((b,i)=>{
          const onset=g.sweepTimes?g.sweepTimes[i]:.14*(i+1);
          if(onset==null)return;
          const u=(age-onset)/.31;
          if(u>=0&&u<1)add(m,o.x,o.y-b.x,b.width+75,power*(1-u),.36);
        });
      }else if(g.spell===spells.house){
        add(m,o.x+.52*g.reach*Math.cos(g.angle),o.y+.52*g.reach*Math.sin(g.angle),g.reach*.86,power);
      }else{
        const arc=f.type==='straight';
        const u=quiet?1:Math.min(1,.07+t*(arc?2.9:4.7));
        const side=arc?65*Math.sin(u*TAU):0;
        const c=Math.cos(g.angle),s=Math.sin(g.angle);
        add(m,o.x+c*u*g.reach-s*side,o.y+s*u*g.reach+c*side,104+g.size,power);
      }
    }
    for(const f of fields){
      const fade=clamp(Math.min((time-f.start)*6,(f.end-time)*3),0,1);
      for(const k of [.2,.5,.8]){
        const x=LEFT+k*(RIGHT-LEFT);
        const phase=quiet?0:Math.sin(time*3+x);
        add(weatherMasks[f.kind],x,MAP_FX_EDGE-76,300,.41*fade*(1+.25*phase),.65,true);
      }
    }
    for(const c of contacts){
      const age=time-c.start;
      if(age<0||age>=.8)continue;
      add(c.mask,c.target.x,c.target.y,66+(c.target.radius||13)*2,(c.weak?.26:.61)*(1-age/.8),.68,c.weather||c.mapOnly);
    }
    if(!sources.length)return;
    const budget=lightBuffer?5:mobile?7:12;
    if(sources.length>budget)sources.sort((a,b)=>b.score-a.score);
    const active=sources.slice(0,budget);
    let left=paint.width,top=paint.height,right=0,bottom=0;
    for(const {x,y,r,aspect} of active){
      left=Math.min(left,Math.floor((x-r-viewLeft)*sx));
      right=Math.max(right,Math.ceil((x+r-viewLeft)*sx));
      top=Math.min(top,Math.floor((y-r*aspect)*sy));
      bottom=Math.max(bottom,Math.ceil((y+r*aspect)*sy));
    }
    left=Math.max(0,left);top=Math.max(0,top);
    const w=Math.min(paint.width,right)-left,h=Math.min(paint.height,bottom)-top;
    if(w<=0||h<=0)return;
    brush.save();brush.beginPath();brush.rect(left,top,w,h);brush.clip();brush.clearRect(left,top,w,h);
    brush.globalCompositeOperation='source-over';
    for(const {m,x,y,r,gain,aspect,field} of active){
      if(field){
        brush.save();brush.beginPath();
        brush.rect(0,0,paint.width,Math.floor(MAP_FX_EDGE*sy)-1);brush.clip();
      }
      brush.globalAlpha=gain;
      brush.drawImage(lamp(m),(x-r-viewLeft)*sx,(y-r*aspect)*sy,2*r*sx,2*r*aspect*sy);
      if(field)brush.restore();
    }
    brush.globalAlpha=1;brush.globalCompositeOperation='destination-in';
    brush.drawImage(relief,left,top,w,h,left,top,w,h);brush.restore();
    ctx.save();
    // A thin band of moving hot air refracts the terrain, never the HUD,
    // targeting indicators or actors. No canvas readback during play.
    if(!quiet && !lightBuffer){
      const fire=active.find(p=>(p.m&1)&&p.m!==3&&p.m!==11&&p.m!==15&&p.gain>.15);
      if(fire){
        const r=Math.min(78,fire.r*.45),x=fire.x-r,y=fire.y-r*1.44;
        ctx.save();
        if(fire.field){ctx.beginPath();ctx.rect(viewLeft,0,viewSpan,MAP_FX_EDGE);ctx.clip();}
        ctx.globalAlpha=fire.gain*.43;
        for(let i=0;i<14;i++){
          const v=i/14,dy=y+r*v;
          const dx=3*Math.sin(v*Math.PI)*Math.sin(12*v+time*15);
          ctx.drawImage(terrain,(x-viewLeft)*terrain.width/viewSpan,dy*terrain.height/H,
             2*r*terrain.width/viewSpan,r*terrain.height/(14*H),x+dx,dy,2*r,r/14);
        }
        ctx.restore();
      }
    }
    ctx.globalAlpha=quiet?.25:.52;
    ctx.globalCompositeOperation='lighter';
    ctx.drawImage(paint,left,top,w,h,viewLeft+left/sx,top/sy,w/sx,h/sy);ctx.restore();
  }
  return {rebuild,draw};
})();
