/* Independent effects anchored in the original 1881 x 836 illustration. */
(() => {
  const overlay=byId('overlay'), switcher=byId('scene-toggle');
  const canvas=byId('court').querySelector('canvas'), c=canvas.getContext('2d');
  const tau=Math.PI*2, key='castleMagic.titleScene';
  let request=0, last=0;
  const runes=Array.from({length:12},(_,i)=>i*tau/12);
  const sparks=Array.from({length:54},(_,i)=>({
    x:(i*751)%1881, y:470+i*161%410, drift:19+i%9*4, speed:.12+(i%5)*.021
  }));
  function halo(x,y,r,rgb,power) {
    const g=c.createRadialGradient(x,y,0,x,y,r);
    g.addColorStop(0,'rgba('+rgb+','+power+')');
    g.addColorStop(.28,'rgba('+rgb+','+power*.46+')');
    g.addColorStop(1,'rgba('+rgb+',0)');
    c.fillStyle=g;c.fillRect(x-r,y-r,2*r,2*r);
  }
  const amber='255,141,36', blue='40,175,255';
  function astrolabe(x,y,angle,flatten,r,phase,color) {
    c.save();c.translate(x,y);c.rotate(angle);c.scale(1,flatten);c.rotate(phase);
    c.strokeStyle=color;c.lineWidth=2;
    for(const a of runes) {
      c.beginPath();c.arc(0,0,r,a+.05,a+.44);c.stroke();
      c.save();c.rotate(a);
      c.beginPath();c.moveTo(r-8,0);c.lineTo(r,4);c.lineTo(r+8,0);c.lineTo(r,-4);
      c.closePath();c.stroke();c.restore();
    }
    c.restore();
  }
  function blink(x,y,w,tilt,v,skin) {
    if(v>=.18)return;
    const depth=Math.sin(Math.PI*v/.18);
    c.save();c.translate(x,y);c.rotate(tilt);c.scale(w,w);
    c.fillStyle=skin;c.strokeStyle='#451e20';c.lineWidth=.095;
    c.beginPath();c.moveTo(-.5,0);c.quadraticCurveTo(0,-.52,.53,-.04);
    c.quadraticCurveTo(.02,-.52+.98*depth,-.5,0);c.fill();
    c.beginPath();c.moveTo(.53,-.04);c.quadraticCurveTo(.02,-.52+.98*depth,-.5,0);c.stroke();c.restore();
  }
  function paint(t) {
    const pulse=(Math.sin(t*3)+1)*.5;
    c.clearRect(0,0,1881,836);
    c.globalCompositeOperation='source-over';
    blink(1383,341,30,-.44,t%4.76,'#e7a582');
    blink(1335,369,19,-.59,t%4.76,'#e7a582');
    blink(1665,118,22,-.47,(t+1.7)%5.2,'#cc866d');
    blink(1641,135,11,-.61,(t+1.7)%5.2,'#cc866d');
    blink(1178,157,19,-.36,(t+3.3)%4.47,'#e7ac9e');
    blink(780,448,14,-.56,(t+2.8)%6.1,'#b78266');
    c.globalCompositeOperation='lighter';
    // The rotating seal, two firing rings and four tightening strings have separate clocks.
    astrolabe(937,190,-.24,.49,183,t*.28,'#79d8ff99');
    halo(941,186,121,blue,.28+.28*pulse);
    astrolabe(985,390,1.04,.66,62,-t*1.1,'#fff0a891');
    astrolabe(657,478,-1.19,.5,75,t*.88,'#ffad4d9c');
    halo(657,478,61,amber,.2+.65*Math.pow(pulse,4));
    halo(985,390,130,amber,.25+.34*pulse);
    for(let i=0;i<4;i++){
      const f=(t*.68+i*.27)%1, x=1512+i*20, y=68-i*5;
      const u=x+( [1489,1543,1582,1662][i]-x)*f, v=y+([230,267,255,284][i]-y)*f;
      halo(u,v,18,amber,.79);halo(u,v,5,'255,225,156',1);
    }
    halo(1570,256,28,amber,.44+.38*Math.cos(t*4));
    // Three differently tilted fire trails pass behind the summoning card.
    for(let i=0;i<3;i++){
      c.save();c.translate(985,392);c.rotate(.34+i*.4);
      for(let j=1;j<=18;j++){
        const a=t*(1.9+i*.25)+i*2.1+j*.025;
        const x=Math.cos(a)*(188-19*i),y=Math.sin(a)*89;
        halo(x,y,j*.5,amber,j*.022);
        if(j===18)halo(x,y,16,'255,215,100',1);
      }
      c.restore();
    }
    for(const p of sparks){
      const f=(t*p.speed+p.x*.741)%1;
      const x=p.x+Math.sin(f*5+p.x)*p.drift,y=p.y-f*233;
      c.fillStyle='rgba(255,164,79,'+Math.sin(f*Math.PI)*.86+')';
      c.beginPath();c.ellipse(x,y,1,3,-2.05,0,tau);c.fill();
    }
    for(let i=0;i<4;i++) {
      c.save();c.translate(150+260*Math.sin(t*.17+i),680+60*i+Math.sin(t*.33+i)*16);
      c.scale(1,.26);halo(0,0,465,blue,.11);c.restore();
    }
  }
  function frame(now) {
    if(now-last>=1000/30-1) {paint(now/1000);last=now;}
    request=requestAnimationFrame(frame);
  }
  function sync() {
    cancelAnimationFrame(request);
    const active=overlay.classList.contains('title-screen')&&!document.hidden&&overlay.dataset.scene!=='classic';
    if(active&&!matchReducedMotion.matches)request=requestAnimationFrame(frame);
    else c.clearRect(0,0,1881,836);
  }
  function select(classic) {
    overlay.dataset.scene=classic?'classic':'court';
    switcher.setAttribute('aria-pressed',String(classic));
    syncTitleFilm();sync();
  }
  switcher.onclick=()=>{
    select(overlay.dataset.scene!=='classic');
    try {localStorage.setItem(key,overlay.dataset.scene);} catch {}
  };
  let initial=false;
  try {initial=localStorage.getItem(key)==='classic';} catch {}
  select(initial);
  new MutationObserver(sync).observe(overlay,{attributes:true,attributeFilter:['class']});
  document.addEventListener('visibilitychange',sync);
  matchReducedMotion.addEventListener('change',sync);
})();
