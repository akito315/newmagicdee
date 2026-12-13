// All measurements are in badge coordinates. The atlas contains ivory and gold
// inlays for the ten digits, the multiplication sign, decimal and HIT wordmark.
const comboHud = (() => {
  const badge = document.getElementById('combo');
  const ink = badge.querySelector('canvas').getContext('2d');
  const hitText = document.getElementById('hit');
  const multText = document.getElementById('mult');
  const letters = new Image();
  letters.src = 'assets/combo-letters.webp';
  const alphabet = '0123456789×.HIT';
  const crop = {'.':[21,24], I:[3,36], H:[0,63], T:[0,61]};
  const normal = [0,59];
  let run, hit, mult, lastTime, painted = false, moving = false, reduced;
  let milestoneAt=-10, bannerAt=-10, bannerValue=0;
  const banner=document.getElementById('combo-burst');
  const bannerInk=banner.getContext('2d');
  const halfBand=value=>Math.floor(Math.round(value*100)/50);
  function centerCue(time,quiet){
    const age=(time-bannerAt)/.72;
    if(age<0 || age>=1 || !letters.naturalWidth){
      if(!banner.hidden)banner.hidden=true;
      return;
    }
    if(banner.hidden || banner.dataset.value!==String(bannerValue)){
      banner.hidden=false;
      banner.dataset.value=String(bannerValue);
      bannerInk.clearRect(0,0,banner.width,banner.height);
      bannerInk.save();
      bannerInk.shadowColor='#170f08';bannerInk.shadowBlur=8;bannerInk.shadowOffsetY=5;
      lettering('×'+bannerValue.toFixed(1),banner.width/2,20,176,banner.width-40,true,bannerInk);
      bannerInk.restore();
    }
    const fade=Math.min(1,age*16,(1-age)*2.3);
    const scale=quiet?1:1-.37*Math.exp(-age*9)*Math.cos(19*age);
    banner.style.opacity=String(.30*fade);
    banner.style.transform='translate(-50%,-50%) scale('+scale+')';
  }
  let strikeAt = -10, tierAt = -10, tierDirection = 0, fading = false;

  function lettering(text, x, y, height, width, gold, target=ink) {
    let units = 0;
    for (const c of text) units += (crop[c] || normal)[1];
    const scale = Math.min(height/84, width/units);
    let left = x - units*scale/2;
    for (const c of text) {
      const [inset, advance] = crop[c] || normal;
      target.drawImage(letters, alphabet.indexOf(c)*144 + inset*2, gold ? 168 : 0,
        advance*2, 168, left, y+(height-84*scale)/2, advance*scale, 84*scale);
      left += advance*scale;
    }
  }

  function glint(x, y, size, color) {
    ink.fillStyle = color;
    ink.beginPath();
    ink.moveTo(x,y-size); ink.lineTo(x+size*.21,y-size*.18);
    ink.lineTo(x+size*.78,y); ink.lineTo(x+size*.21,y+size*.18);
    ink.lineTo(x,y+size); ink.lineTo(x-size*.21,y+size*.18);
    ink.lineTo(x-size*.78,y); ink.lineTo(x-size*.21,y-size*.18);
    ink.closePath();
    ink.fill();
  }

  return function draw(game, factor, quiet) {
    const count = Math.floor(game.hit + 1e-9);
    const fresh = run !== game.runId;
    const changed = fresh || hit !== count || mult !== factor;
    const time = game.time;
    if (changed) {
      if (fresh) {
        bannerAt=milestoneAt=strikeAt = tierAt = -10;
        tierDirection = 0;
        fading = false;
      } else {
        fading = count < hit;
        if(count>hit)strikeAt=time;
        // Compare the displayed bands. Crossing several in one update is one cue.
        const band=value=>Math.floor(Math.round(value*100)/100);
        const half=halfBand(factor), raised=half>halfBand(mult);
        if(raised){
          bannerAt=time;
          bannerValue=half/2;
        }else if(factor<bannerValue)bannerAt=-10;
        if(band(factor)<band(mult)){
          milestoneAt=-10;
          soundscape.alert('decline');
        }else if(count===0 && hit>0)soundscape.play('break');
        else if(band(factor)>band(mult)){
          milestoneAt=time;
          soundscape.play('milestone');
        }else if(raised)soundscape.alert('half');
        else if(factor>mult)soundscape.play('mult');
        else if(count>hit)soundscape.play('combo');
        if (factor !== mult) {
          tierAt = time;
          tierDirection = factor > mult ? 1 : -1;
        }
      }
      run = game.runId;
      hit = count;
      mult = factor;
      hitText.textContent = String(count);
      multText.textContent = '×' + factor.toFixed(2);
    }
    centerCue(time,quiet);
    if (!letters.naturalWidth || !letters.complete || !ink) return;
    const step = (time-tierAt)/.58;
    const flash = Math.max(0, 1-(time-strikeAt)/.16);
    const tierActive = step >= 0 && step < 1;
    const burst=Math.max(0,1-(time-milestoneAt)/.56);
    const active = tierActive || flash > 0 || burst>0;
    if (painted && !changed && reduced===quiet && (lastTime===time || (!active && !moving))) return;
    const crest = tierActive ? (quiet ? .65 : Math.sin(step*Math.PI)) : 0;
    const warmth = tierDirection > 0 ? '#ffe095' : '#da9ec1';
    ink.setTransform(2,0,0,2,0,0);
    ink.clearRect(0,0,320,164);

    // Garnet enamel lip carrying the raised three-letter title.
    ink.beginPath();
    ink.moveTo(151,24); ink.lineTo(166,28); ink.lineTo(172,12);
    ink.lineTo(231,12); ink.lineTo(239,28); ink.lineTo(254,24);
    ink.lineTo(244,40); ink.lineTo(224,45); ink.lineTo(180,45); ink.lineTo(161,40);
    ink.closePath(); ink.fillStyle='#331c29'; ink.fill();
    ink.lineWidth=1.8; ink.strokeStyle='#c08f4c'; ink.stroke();
    lettering('HIT',203,11,34,67,true);

    const lift = quiet || tierDirection<0 ? 0 : crest*3;
    const pop=quiet?0:Math.sin(flash*Math.PI)*12;
    lettering(hitText.textContent,202,49-pop*.6,50+pop,173+pop,false);
    if (flash>0 && (!tierActive || !quiet)) {
      // The bronze frame is a separate layer, so the sweep only catches the inlay.
      ink.save();
      ink.globalCompositeOperation='source-atop';
      if (quiet) ink.fillStyle='rgba(255,252,222,.35)';
      else {
        const x=201+(1-2*flash)*Math.min(80,hitText.textContent.length*17);
        const shine=ink.createLinearGradient(x-13,93,x+13,88);
        shine.addColorStop(0,'rgba(255,253,223,0)');
        shine.addColorStop(.5,'rgba(255,253,223,.96)');
        shine.addColorStop(1,'rgba(255,253,223,0)');
        ink.fillStyle=shine;
      }
      ink.fillRect(108,49,183,50);
      ink.restore();
    }
    const start=109, end=294, channel=100;
    ink.fillStyle='#17131c'; ink.fillRect(start,channel-1,end-start,5);
    ink.fillStyle=fading ? '#695765' : '#786140'; ink.fillRect(start,channel,end-start,1.8);
    ink.fillStyle=fading ? '#b992a2' : '#e7ad62';
    ink.fillRect(start,channel,(end-start)*(count%20)/20,2.2);
    glint(start,channel+1,3.2,'#f5c17b');
    glint(end,channel+1,3.2,'#f5c17b');
    const slam=quiet?0:Math.sin(Math.PI*Math.pow(burst,3));
    if(burst){
      ink.save();ink.globalAlpha=burst;ink.strokeStyle='#ffdc76';ink.lineWidth=3;
      ink.beginPath();ink.ellipse(202,116,quiet?86:35+78*(1-burst),quiet?20:10+39*(1-burst),0,0,Math.PI*2);ink.stroke();
      if(!quiet)for(let i=0;i<20;i++){
        const a=i*2.4,r=1-burst;
        glint(202+Math.cos(a)*(55+56*r),115+Math.sin(a)*(18+32*r),3+burst*6,'#ffdf7c');
      }
      ink.restore();
    }
    ink.save();ink.shadowBlur=burst*19;ink.shadowColor='#ff9129';
    lettering(multText.textContent,202,102-lift-11*slam,34+lift+22*slam,167+40*slam,true);ink.restore();

    if (tierActive) {
      const travel = tierDirection>0 ? step : 1-step;
      const x = quiet ? (tierDirection>0 ? end : start) : start+(end-start)*travel;
      ink.globalAlpha=crest;
      ink.fillStyle=warmth; ink.fillRect(start,channel-1,end-start,2.5);
      glint(x,channel,quiet ? 3 : 9,warmth);
      if (!quiet) {
        glint(63,114,7+crest*12,warmth);
        glint(77,101,4+crest*5,'#fff3cd');
        for (let i=0;i<5;i++) {
          const t=(step+i*.18)%1;
          const spread=tierDirection>0 ? t : 1-t;
          const side=i%2 ? -1 : 1;
          glint(202+side*(40+39*spread),119-15*Math.sin(t*Math.PI),
            1+2.6*Math.sin(t*Math.PI),warmth);
        }
      }
      ink.globalAlpha=1;
    } else if (flash>0) {
      ink.globalAlpha=quiet ? .55 : flash;
      glint(quiet ? 279 : 271+(1-flash)*14,73,quiet ? 3 : 6,'#ffebc2');
      ink.globalAlpha=1;
    }
    if (!painted) badge.classList.add('illuminated');
    painted=true; moving=active; lastTime=time; reduced=quiet;
  };
})();
