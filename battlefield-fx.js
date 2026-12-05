'use strict';

const burstAtlas = new Image();
burstAtlas.src = 'assets/element-bursts.webp';

const spellChoreography = {
  single:   {rays:1, spread:0,  radius:36, petals:5},
  pair:     {rays:2, spread:28, radius:58, petals:2},
  triple:   {rays:3, spread:54, radius:72, petals:3},
  straight: {rays:1, spread:0,  radius:66, petals:5},
  flush:    {rays:5, spread:42, radius:84, petals:5},
  house:    {rays:3, spread:44, radius:90, petals:2},
  four:     {rays:4, spread:62, radius:98, petals:4},
  royal:    {rays:5, spread:76, radius:112,petals:8},
};

function drawMagicStamp(element, phase, x, y, diameter, rotation) {
  atlasStamp(burstAtlas,element*4+phase,x,y,diameter,rotation);
}

function queueBattleSpell(origin,point,type,element,mask,echo=false,blastRadius=0) {
  const events=game.siege.spellShows;
  if(events.length>=16) events.shift();
  events.push({ox:origin.x,oy:origin.y,x:point.x,y:point.y,type,element,mask,echo,blastRadius,start:game.time});
}

function drawBattleSpell(f,time) {
  const age=time-f.start;
  const style=spellChoreography[f.type];
  const reduced=matchReducedMotion.matches;
  const colors=elements[f.element];
  const dx=f.x-f.ox,dy=f.y-f.oy;
  const length=Math.hypot(dx,dy)||1;
  const nx=-dy/length,ny=dx/length;
  const travel=Math.min(1,age/.24);
  ctx.save();
  ctx.globalCompositeOperation='lighter';
  ctx.globalAlpha=(f.echo ? .48 : .88)*(reduced ? .58 : 1);
  if(age<.36) {
    const launch=1-Math.min(1,age/.36);
    ctx.strokeStyle=colors.light;
    ctx.lineWidth=2;
    ctx.beginPath();ctx.ellipse(f.ox,f.oy,14+age*65,7+age*32,age,0,TAU);ctx.stroke();
    drawMagicStamp(f.element,0,f.ox,f.oy,26+launch*24,-age);
    for(let i=0;i<style.rays;i++) {
      const lane=i-(style.rays-1)/2;
      const bend=lane*style.spread/Math.max(1,style.rays-1);
      ctx.beginPath();
      for(let k=0;k<=8;k++){
        const t=Math.max(0,travel-(8-k)*.055);
        const wave=Math.sin(t*Math.PI)*bend+(f.type==='straight'?Math.sin(t*TAU*2)*Math.sin(t*Math.PI)*16:0);
        const x=f.ox+dx*t+nx*wave,y=f.oy+dy*t+ny*wave;
        if(k===0)ctx.moveTo(x,y);else ctx.lineTo(x,y);
      }
      ctx.strokeStyle=colors.light;ctx.lineWidth=5;ctx.stroke();
      ctx.strokeStyle='#fff3cf';ctx.lineWidth=1.6;ctx.stroke();
    }
  }
  if(age>=.12) {
    const t=Math.min(1,(age-.12)/.84);
    const radius=f.blastRadius || style.radius*(f.echo ? .7 : 1);
    const fade=Math.sin(Math.PI*Math.pow(t,.55));
    ctx.globalAlpha*=fade;
    const phase=Math.min(3,1+Math.floor(t*3));
    drawMagicStamp(f.element,phase,f.x,f.y,radius*(.9+1.65*t),t*.65);
    const secondary=elements.findIndex((_,i)=>i!==f.element && (f.mask & (1<<i)));
    if(secondary>=0)drawMagicStamp(secondary,2,f.x,f.y,radius*(.55+t),-.8*t);
    ctx.lineWidth=2.5*(1-t)+.5;ctx.strokeStyle=colors.light;
    ctx.beginPath();
    if (f.blastRadius) ctx.arc(f.x,f.y,radius*Math.min(1,.24+t*2.8),0,TAU);
    else ctx.ellipse(f.x,f.y+3,radius*(.28+t),radius*(.18+t*.56),0,0,TAU);
    ctx.stroke();
    if(!reduced)for(let i=0;i<style.petals;i++){
      const a=TAU*i/style.petals+.28;
      const r=radius*(.18+t*.86);
      drawMagicStamp(f.element,3,f.x+Math.cos(a)*r,f.y+Math.sin(a)*r*.7,18+(1-t)*23,a+t);
    }
  }
  ctx.restore();
}

function drawWeatherFront(field,time) {
  const age=time-field.start;
  const width=RIGHT-LEFT,height=WALL_TOP-24;
  const fade=Math.min(1,age*5,(field.end-time)*4);
  const count=matchReducedMotion.matches ? 4 : 10;
  ctx.save();
  ctx.beginPath();ctx.rect(LEFT,24,width,height);ctx.clip();
  ctx.globalCompositeOperation='lighter';ctx.globalAlpha=.6*fade;
  for(let i=0;i<count;i++) {
    const progress=(age*(field.kind==='fire'?.95:.58)+i*.618)%1;
    const x=LEFT+width*((i*.379+.09)%1),y=24+height*((i*.417+.13)%1);
    switch(field.kind) {
      case 'fire': drawMagicStamp(0,progress<.8?1:2,x+70*(1-progress),y-160*(1-progress),38+progress*40,2.1);break;
      case 'frost': drawMagicStamp(1,3,x+80*Math.sin(progress*TAU),24+height*progress,42+i*4,-progress*3);break;
      case 'sand': drawMagicStamp(i%2?2:3,2,LEFT+width*progress,y,95+i*5,progress*4);break;
      case 'tide': drawMagicStamp(1,2,x,WALL_TOP-height*Math.min(1,age)+14*Math.sin(i),145,0);break;
      case 'gale': drawMagicStamp(3,2,x,WALL_TOP-height*progress,80+i*6,-progress*4);break;
      case 'quake': drawMagicStamp(2,2,x,y,120*Math.sin(Math.PI*Math.min(1,age)) + 8,0);break;
    }
  }
  ctx.restore();
}
