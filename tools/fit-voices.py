"""Offline build. Training files, timing guides and model parameters stay outside the game."""
import os, io, zipfile, subprocess, json, hashlib
from pathlib import Path
import numpy as np
import pyopenjtalk, pyworld as world, soundfile as sf
from scipy.signal import resample_poly, lfilter, iirpeak
from scipy.ndimage import gaussian_filter1d
from sklearn.cluster import KMeans

root=Path(os.environ['VOICE_CORPUS'])
sr=16000
extra=Path(os.environ['HERO_CORPUS'])
male=pyopenjtalk.HTSEngine(os.fsencode(extra/'nitech_jp_atr503_m001.htsvoice'))
male.set_speed(1.18)
actors=[
 ('h0', 'rally_en',133,1.015,'rms','Here we go!|Take that!|Cards ready!|Blaze forth!|Echoes with me!|Hold the gate!|We did it!|I can still fight!', '行くぞ！|そこだ！|俺の番だ！|弾けろ！|分身、一緒に行くぞ！|門を守れ！|やったぞ！|まだ、戦えるのに。'),
 ('h1','kathleen',236,1.03,'slt','Dance with me.|Go!|Weave the threads.|Let magic bloom!|Dance my puppets!|Stay with me!|A splendid finale.|My strings are cut.', 'さあ、踊りましょう。|行って！|糸を紡いで。|花開け！|踊れ、人形たち！|耐えて！|見事な幕切れね。|糸が、切れた。'),
 ('h2','kathleen',186,.94,'slt','Watch closely.|Now!|My move.|Shatter!|Trap set!|Stay sharp!|As planned.|Impossible.', 'よく見て。|今だ！|私の手だ。|砕けろ！|罠を仕掛ける。|油断するな！|計画通り。|まさか。'),
 ('h3','mike',136,.99,'rms','Easy work!|Catch!|Nice draw!|Light it up!|Tower online!|Hey watch it!|Told you so!|Just a scratch.', '余裕だね！|ほらよ！|いい札だ！|派手に行こう！|砲台、起動！|おい、危ないって！|楽勝だろ？|かすり傷さ。')]
enemy=[
 (0,'joe',178,'Get them!|Break in!|Ow!|Run!','やれ！|壊せ！|いてっ！|逃げろ！'),
 (1,'mike',117,'Loose!|Fire!|Cracked!|Dust.','放て！|撃て！|くっ！|灰に。'),
 (4,'mike',82,'Smash!|Crush the gate!|Gah!|No!|Make way!|My turn!','潰せ！|門を砕け！|ぐあっ！|無念。|道を開け！|ここからだ！'),
 (5,'joe',94,'Kneel!|Tear it down!|Fools!|Defeated!|The void calls!|Now face oblivion!','ひれ伏せ！|打ち砕け！|おのれ！|敗れたか。|虚空が呼ぶ！|消え去れ！'),
 (6,'joe',106,'Charge!|Breach!|My shield!|I fall.','突撃！|突破！|盾が！|倒れる。'),
 (7,'mike',143,'Incoming!|Flood them!|Hey!|Sinking.','投げるぞ！|流せ！|痛い！|沈む。'),
 (8,'kathleen',172,'Rise!|Rend the wall!|Curses!|Silence.','守りよ！|壁を裂け！|しまった！|静寂よ。'),
 (11,'kathleen',219,'Listen!|Drown!|Enough!|My song.','聴いて！|溺れろ！|やめて！|私の歌が。'),
 (12,'kathleen',157,'Gale!|Split the gate!|Impudent!|My wings!|The sky is mine!|Unleash the storm!','疾風！|切り裂け！|無礼な！|翼が！|空は我が物！|嵐よ、荒れ狂え！'),
 (13,'mike',76,'Fall!|Crush them!|Insects!|I crumble.|Mountains awaken!|The earth will split!','落ちろ！|踏み潰せ！|虫けら！|崩れる。|山よ、目覚めよ！|大地よ、割れろ！')]
actors += [('e'+str(i),v,f, .83+f/1000,'slt' if v=='kathleen' else 'rms',en,ja) for i,v,f,en,ja in enemy]

def read(raw):
    if raw[:4]==bytes.fromhex('1a45dfa3'):
        return np.frombuffer(subprocess.check_output(['ffmpeg','-loglevel','error','-i','-','-ar',str(sr),'-ac','1','-f','f64le','-'],input=raw),dtype='<f8')
    data,r=sf.read(io.BytesIO(raw))
    return resample_poly(data if data.ndim==1 else data.mean(1),sr,r)

def analyze(x):
    x=np.ascontiguousarray(x,dtype=float)
    f,t=world.dio(x,sr,f0_floor=58)
    f=world.stonemask(x,f,t,sr)
    spec=world.cheaptrick(x,f,t,sr,fft_size=1024)
    ap=world.d4c(x,f,t,sr,fft_size=1024)
    energy=spec.sum(1,keepdims=True)
    log=np.log(1e-10+spec/(energy+1e-14))
    return f,log,ap,energy

# Model the conditional spectral envelope for each voiced and unvoiced cluster.
# Fit ridge regression in a radial basis centred on acoustic prototypes.
def features(log):
    return gaussian_filter1d(log,4,axis=1)[:,2:425:12]
def basis(z,c):
    d=((z[:,None,:]-c)**2).mean(2)
    return np.exp(-d/4.5)
def train(name):
    if name=='rally_ja':
        samples=[(p.name,p.read_bytes()) for p in sorted(extra.glob('EMOTION_*.wav'))]
        assert len(samples)==12
    elif name=='hadou':
        samples=[(p.name,p.read_bytes()) for p in sorted(root.glob('h*.wav'))]
    else:
        speaker='joe' if name=='rally_en' else name
        with zipfile.ZipFile(root/(speaker+'.zip')) as z:
            files=sorted(p for p in z.namelist() if p.endswith(('.wav','.flac','.webm')))
            samples=[(p,z.read(p)) for p in (files[20:52] if name=='rally_en' else files[:20])]
    assert len(samples)>=8
    x=np.concatenate([read(b) for _,b in samples])
    f,log,_,energy=analyze(x)
    models=[]
    for voiced in [False,True]:
        y=log[((f>0)==voiced)&(energy[:,0]>energy.max()*.00035)]
        z=features(y)
        c=KMeans(n_clusters=44,random_state=62,n_init=2).fit(z).cluster_centers_
        a=basis(z,c)
        mu=y.mean(0)
        w=np.linalg.solve(a.T@a+.025*np.eye(len(c)),a.T@(y-mu))
        models.append((mu,c,w))
    print(name,len(samples),round(len(x)/sr,2),len(f),flush=True)
    manifest[name]={p:hashlib.sha256(b).hexdigest() for p,b in samples}
    return models
manifest={}
models={n:train(n) for n in ['rally_ja','rally_en','mike','joe','kathleen','hadou']}
Path('design/voice-source-hashes.json').write_text(json.dumps(manifest,indent=1))

def guide(text,lang,voice,hero):
    if lang=='ja' and hero:
        x=male.synthesize(pyopenjtalk.extract_fullcontext(text))
        x=resample_poly(x,sr,male.get_sampling_frequency())
    elif lang=='ja':
        x,r=pyopenjtalk.tts(text,speed=1.23)
        x=resample_poly(x,sr,r)
    else:
        data=subprocess.check_output(['ffmpeg','-loglevel','error','-f','lavfi','-i',
          'flite=text='+text+':voice='+voice,'-ar',str(sr),'-f','f64le','-'])
        x=np.frombuffer(data,dtype='<f8')
    lo,hi=np.flatnonzero(abs(x)>abs(x).max()*.012)[[0,-1]]
    return x[max(0,lo-500):hi+1100]/abs(x).max()

def normalize(x):
    return x*.13/(1e-6+np.mean(x*x)**.5)
def electronics(x,i,k):
    freq=[2250,3200,1320,1790][i%4]
    b,a=iirpeak(freq,2.2,sr)
    tone=lfilter(b,a,x)
    taps=[(18,37),(32,61),(24,48),(11,29)][i%4]
    wet=.12+k*.018
    y=x+tone*wet*1.5
    t=np.arange(len(y))/sr
    for j,d in enumerate(taps):
        delay=int(sr*d/1000)
        y[delay:]+=wet/(1+j)*x[:-delay]*(1+.32*np.sin(2*np.pi*(9+i)*t[delay:]))*(-1 if i%4==2 else 1)
    return normalize(y)
def line(text,lang,v,pitch,warp,voice,event,i):
    x=guide(text,lang,voice,i==0)
    f,log,ap,energy=analyze(x)
    voiced=f>0
    assert voiced.any(),text
    target=models['rally_ja' if i==0 and lang=='ja' else 'hadou' if lang=='ja' and i==3 else v]
    for flag,(mu,c,w) in enumerate(target):
        take=(voiced==flag)
        if not take.any():continue
        z=log[take]
        prediction=mu+basis(features(z),c)@w
        # Preserve the consonant edges of the timing guide.
        blend=(.57 if i==0 else .42) if flag else .21
        log[take]=z+blend*np.clip(prediction-z,-4,4)
    if i and lang=='ja' and voice=='rms':warp*=.86
    bins=np.arange(log.shape[1])
    spec=np.exp(np.array([np.interp(bins/warp,bins,row) for row in log]))
    spec*=energy/spec.sum(axis=1,keepdims=True)
    t=np.linspace(0,1,len(f))
    low=event in ['lose','death']
    contour=1.12-.32*t if low else 1+.14*np.sin(t*np.pi)+(.09 if event in ['warning','skill','phase'] else 0)
    f[voiced]=pitch*contour[voiced]*np.clip(f[voiced]/np.median(f[voiced]),.68,1.44)
    if i==0:
        # A firm onset and a stress peak followed by a decisive falling cadence.
        accent=dict(intro=.29,attack=.34,draw=.45,cast=.34,skill=.54,warning=.33,win=.41,lose=.18)[event]
        stress=np.exp(-((t-accent)/.16)**2)
        curve=.99+.19*stress+.065*np.sin(t*3.14)-.17*np.maximum(0,(t-.66)/.34)
        if low:curve=1.03-.23*t
        if event in ['cast','attack','warning','win']:curve+=.04
        source=f[voiced]/(pitch*contour[voiced])
        f[voiced]=pitch*curve[voiced]*np.clip(source**.52,.83,1.19)
        spec*=(.85+.51*stress[:,None])
        print(lang,event,'median Hz',round(np.median(f[voiced])),flush=True)
    y=world.synthesize(f,spec,ap,sr,frame_period=5.15 if low else 4.62)
    y=normalize(np.pad(y,(0,1600)))
    candidates=[electronics(y,i,k) for k in range(12)]
    score=lambda a:abs(np.corrcoef(a,y)[0,1]-(.946 if i<4 else .923))+.025*np.mean(abs(a)>.8)
    output=min(candidates,key=score)
    assert np.isfinite(output).all()
    return .93*np.tanh(output*1.32)

banks={}
for lang in ['ja','en']:
    bank={};clips=[];n=0
    for i,(key,v,pitch,warp,voice,en,ja) in enumerate(actors):
        events='intro attack draw cast skill warning win lose' if i<4 else 'attack siege hurt death arrive phase'
        for event,text in zip(events.split(),(ja if lang=='ja' else en).split('|')):
            y=line(text,lang,v,pitch,warp,voice,event,i)
            bank[key+'.'+event]=[round(n/sr,5),round(len(y)/sr,5),text]
            clip=np.r_[y,np.zeros(1280)];clips.append(clip);n+=len(clip)
        print(lang,key,len(bank),flush=True)
    banks[lang]=bank
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(sr),'-i','-','-b:a','64k','assets/voices-'+lang+'.mp3'],input=np.concatenate(clips).astype('<f4').tobytes(),check=True)
Path('lines.js').write_text('const lines = '+json.dumps(banks,indent=1,ensure_ascii=False)+';\n')
