'use strict';

const soundscape=(()=>{
  let context,output,bank,loading,sceneId=-1,muted=false,soft=false,beat=0,nextBeat=0;
  const buses={},last=new Map();
  const volume={music:.46,effects:.7,voice:.8};
  const loud={tread:.075,scurry:.042,flap:.08,flyby:.052,shard:.08,land:.13,drop:.075,turn:.05,cloth:.08,servo:.06,trigger:.17,tail:.06,release:.075,click:.115,hiss:.075,splash:.14,milestone:.52,gate:.48,rift:.6,warning:.52,win:.4,lose:.4,combo:.055,step:.07,impact:.095,death:.11,wing:.05,bolt:.10,enemy:.12};
  const intervals={tread:.2,scurry:.17,flap:.32,flyby:.2,shard:.17,land:.2,drop:.09,turn:.2,servo:.18,hiss:.18,splash:.18,tail:.2,release:.16,trigger:.16,stone:.15,combo:.09,step:.13,wing:.28,impact:.06,enemy:.09,bolt:.06,death:.12,gate:.15,armor:.13,charge:.24};
  for(const name in volume){
    const slider=document.getElementById('volume-'+name);
    try{
      const stored=localStorage.getItem('newmagicdee.sound.'+name);
      if(stored!==null && Number(stored)>=0 && Number(stored)<=1)volume[name]=Number(stored);
    }catch{}
    slider.value=volume[name]*100;
    slider.oninput=()=>{
      volume[name]=Number(slider.value)/100;
      try{localStorage.setItem('newmagicdee.sound.'+name,volume[name]);}catch{}
      if(context)level(name);
    };
  }
  const selector=document.getElementById('speech-language');
  try{selector.value=localStorage.getItem('newmagicdee.speech')==='en'?'en':'ja';}catch{}
  const speech={},spoken=new Map();
  let pending=0,active=null,serial=0,duck=false;
  function loadSpeech(lang){
    return speech[lang]??=fetch('assets/voices-'+lang+'.mp3?v=0.5e')
      .then(r=>{if(!r.ok)throw Error('Voice HTTP '+r.status);return r.arrayBuffer();})
      .then(b=>context.decodeAudioData(b))
      .catch(error=>{delete speech[lang];console.warn('Missing speech',error);return null;});
  }
  function hush(reset=false){
    serial++;pending=0;
    if(active){active.source.stop();active=null;}
    if(reset)spoken.clear();
    duck=false;if(context)level('music');
  }
  async function say(actor,event,priority=1){
    const lang=selector.value,key=actor+'.'+event,entry=lines[lang][key];
    if(!entry || !context || muted || volume.voice===0)return;
    const now=context.currentTime;
    const mob=actor.startsWith('e');
    const cooldown=priority>=4?0:mob?8:event==='skill'?4:7;
    if(now-(spoken.get(key)??-100)<cooldown || (active && priority<=active.priority && priority<4))return;
    if(priority<3 && now-(spoken.get('any')??-100)<(mob?3.8:2.4))return;
    if(mob && priority<3 && now-(spoken.get('enemy')??-100)<6)return;
    if(pending>priority)return;
    pending=priority;
    const id=++serial,clip=await loadSpeech(lang);
    if(id===serial)pending=0;
    if(!clip || id!==serial || muted || context.currentTime-now>1.5)return;
    const source=context.createBufferSource(),amp=context.createGain();
    source.buffer=clip;source.connect(amp).connect(buses.voice);
    const at=context.currentTime;
    amp.gain.value=mob?.69:.94;
    if(active){
      active.amp.gain.setTargetAtTime(0,at,.009);
      active.source.stop(at+.035);
    }
    active={source,priority,amp};
    duck=true;level('music');
    spoken.set(key,at);spoken.set('any',at);if(mob)spoken.set('enemy',at);
    source.onended=()=>{if(active?.source===source){active=null;duck=false;level('music');}};
    source.start(at,entry[0],entry[1]);
  }
  function hero(event,priority=2){
    if(game)say('h'+game.siege.role,event,priority);
  }
  selector.onchange=async()=>{
    try{localStorage.setItem('newmagicdee.speech',selector.value);}catch{}
    hush(true);await start();say('h'+(game?.siege?.role??0),'intro',4);
  };
  function level(name){
    const scale=name==='music'?(soft?.32:duck?.44:1):1;
    buses[name].gain.setTargetAtTime(volume[name]*scale,context.currentTime,.08);
  }
  function sample(name,start,rate,gain,bus='effects'){
    if(!bank)return;
    const [offset,duration]=cues[name][Math.floor(Math.random()*3)];
    const player=context.createBufferSource(),amp=context.createGain();
    player.buffer=bank;player.playbackRate.value=rate;
    amp.gain.value=gain;
    player.connect(amp).connect(buses[bus]);
    player.start(start,offset,duration);
  }
  function schedule(){
    if(!bank || context.state!=='running')return;
    nextBeat=Math.max(nextBeat,context.currentTime+.015);
    const boss=game?.enemies.some(e=>e.boss);
    const scene=mode==='win'?4:mode==='lose'?5:mode==='title'||mode==='roster'?0:boss || game?.gate<32 || game?.player.hp<28 ? 3 : game?.wave%10>=5?2:1;
    if(sceneId!==scene){
      sceneId=scene;beat=0;
      nextBeat=Math.min(nextBeat,context.currentTime+.075);
    }
    while(nextBeat<context.currentTime+.14){
      const pitch=movements[scene][beat%128],step=beat%8;
      const root=[[45,43,41,40],[45,48,41,40],[45,45,41,40],[45,46,41,40],[45,43,48,45],[45,41,40,40]][scene][Math.floor(beat/8)%4];
      const brisk=scene>0 && scene<4;
      const eighth=30/[98,120,136,154,125,78][scene];
      const lead=2**((pitch+(scene===3||scene===5?12:0)-69)/12);
      sample('pulse',nextBeat,lead,step===0?.137:.105,'music');
      if(step%2===0 || scene===3)sample('triangle',nextBeat,2**((root-45+(step===4?7:0))/12),.205,'music');
      if(step%2===1 || scene===2)sample('square',nextBeat+eighth/2,2**((root+[24,31,36,31][beat%4]-69)/12),.067,'music');
      if(brisk)sample('noise',nextBeat,step%4===2?1.35:.7,step%2===0?.106:.038,'music');
      nextBeat+=eighth;
      beat++;
    }
  }
  async function start(){
    const AC=window.AudioContext||window.webkitAudioContext;
    if(!AC)return;
    if(!context){
      context=new AC();
      output=context.createGain();output.gain.value=muted?0:.84;
      for(const bus in volume){
        buses[bus]=context.createGain();buses[bus].connect(output);level(bus);
      }
      output.connect(context.createDynamicsCompressor()).connect(context.destination);
    }
    try{
      await context.resume();
      loadSpeech(selector.value);
      if(!loading)loading=fetch('assets/score.mp3?v=0.6a').then(r=>r.arrayBuffer()).then(data=>context.decodeAudioData(data)).then(decoded=>{
        bank=decoded;setInterval(schedule,55);schedule();
      });
      await loading;
    }catch(error){loading=null;console.warn('Audio unavailable',error);}
  }
  function toggle(){
    muted=!muted;if(muted)hush();
    if(output)output.gain.setTargetAtTime(muted?0:.84,context.currentTime,.014);
    return muted;
  }
  function quiet(on){soft=on;if(context)level('music');}
  const weatherCues={
    fire:['hiss',.78,'stone',1.19],frost:['chime',1.43,'hiss',.84],
    gale:['wing',.82,'hiss',1.18],
    quake:['stone',.62,'stone',.89],sand:['hiss',.57,'scurry',.72]
  };
  function play(name,element=0,weather=null){
    if(!bank || muted || context.state!=='running' || !cues[name])return;
    const now=context.currentTime;
    if(name.startsWith('element')){
      if(now-(last.get('material')??-100)<.115)return;
      last.set('material',now);
      sample(name,now,1,.095);return;
    }
    if(now-(last.get(name)??-100)<(intervals[name]??.045))return;
    last.set(name,now);
    const rate=[1,1.29,.76,1.54][element%4]||1;
    sample(name,now,rate*(.975+Math.random()*.05),loud[name]??.23);
    if(name==='field'&&weatherCues[weather]){
      const [attack,pitch,tail,decay]=weatherCues[weather];
      sample(attack,now+.025,pitch,.23);
      sample(tail,now+.16,decay,.13);
    }
    if(name==='milestone'){
      sample('drum',now,.65,.56);sample('chime',now+.048,.72,.36);sample('chime',now+.122,1.08,.24);
    }
    if(name==='win'||name==='level'||name==='draw'||name==='wave'){
      [1,1.25,1.5,2].forEach((ratio,i)=>sample('harp',now+i*.082,ratio,.15));
    }
    if(name==='cast')sample('charge',now,.65*rate,.11);
    if(name==='gate')sample('stone',now+.035,.72,.28);
  }
  // Short, separate contours on the effects bus. A wave warning replaces
  // the ordinary wave jingle and takes precedence over a falling multiplier.
  function alert(kind){
    if(!bank||muted||context.state!=='running')return;
    const now=context.currentTime;
    if(kind==='boss'){
      last.set('bossAlert',now);
      sample('drum',now,.68,.38);
      sample('warning',now,.88,.44);
      sample('warning',now+.245,1.18,.45);
      sample('gate',now+.49,.74,.22);
    }else if(kind==='half'){
      sample('chime',now,1.21,.20);
      sample('chime',now+.078,1.62,.17);
    }else if(kind==='decline' && now-(last.get('bossAlert')??-10)>.68){
      sample('break',now,.81,.21);
      sample('chime',now,1.02,.19);
      sample('chime',now+.073,.75,.21);
      sample('chime',now+.15,.51,.17);
    }
  }
  function creature(enemy,action){
    if(!bank || muted || context.state!=='running')return;
    const now=context.currentTime;
    const gap=enemy.boss?.22:action==='hurt'?.31:.16;
    const group=(enemy.boss?'boss':'mob')+action;
    if(now-(last.get(group)??-1)<gap)return;
    last.set(group,now);
    const major=action==='arrive'||action==='phase';
    if(enemy.skin<14 && (action!=='charge'||enemy.skin===8))say('e'+enemy.skin,action==='charge'?'attack':action,major?4:enemy.boss?2:1);
    const pitch={arrive:.82,phase:.7,charge:1.15,attack:1,siege:.92,hurt:1.34,death:.68}[action];
    sample('beast'+enemy.skin,now,pitch*(.96+Math.random()*.08),enemy.boss?.22:action==='hurt'?.038:.072);
  }
  return {start,toggle,quiet,alert,play,creature,hero,hush,say};
})();
window.addEventListener('pointerdown',soundscape.start,{once:true,capture:true});
window.addEventListener('keydown',soundscape.start,{once:true,capture:true});
document.addEventListener('click',ev=>{
  const button=ev.target.closest('button');
  if(button && !button.disabled && !button.closest('#hand, #action-rail'))soundscape.play('click');
},true);
