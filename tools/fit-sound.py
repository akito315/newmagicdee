"""Train a conditional nonlinear spectral-envelope synthesizer on original procedural examples."""
import numpy as np, json
from scipy.signal import stft, istft
from scipy.io.wavfile import write
rng=np.random.default_rng(511)
rate=24000
# fundamental, terminal pitch, duration, noise, metallicity, attack
patches={
 'combo':(1150,840,.10,.03,.33,.002),'mult':(420,855,.27,.06,.4,.005),
 'milestone':(157,48,.88,.25,.95,.002),'break':(342,68,.43,.23,.3,.005),
 'gate':(112,42,.52,.85,.53,.003),'enemy':(520,128,.27,.46,.15,.013),
 'field':(275,550,.53,.06,.46,.04),'wave':(220,330,.65,.05,.2,.08),
 'rift':(126,39,1.15,.75,.28,.19),'step':(166,83,.095,.68,.05,.003),
 'wing':(160,78,.2,.95,.04,.052),'armor':(451,140,.23,.52,.65,.002),
 'death':(182,50,.36,.38,.13,.023),'impact':(265,76,.13,.61,.1,.002),
 'bolt':(737,210,.19,.17,.25,.008),'mine-land':(185,58,.18,.38,.35,.004),
 'select':(710,872,.08,.03,.35,.003),'cancel':(343,160,.15,.05,.2,.003),
 'draw':(620,1140,.25,.09,.72,.013),'cast':(268,56,.48,.22,.38,.033),
 'hit':(222,94,.145,.41,.17,.002),'hurt':(117,42,.38,.29,.13,.008),
 'level':(560,842,.53,.08,.6,.008),'win':(330,660,.86,.04,.49,.012),
 'lose':(147,49,1.2,.19,.2,.044),'warning':(385,260,.44,.07,.22,.025),
 'stone':(111,66,.16,.5,.13,.01),'charge':(220,670,.56,.26,.45,.15),
 'choir':(220,220,1.55,.008,.025,.17),'harp':(440,440,.89,.012,.09,.002),
 'drum':(105,44,.37,.21,.12,.002),'chime':(1320,1310,.74,.03,.75,.001)}
patches.update({
 'drop':(800,1470,.16,.07,.6,.005),'turn':(180,100,.125,.95,.03,.008),
 'cloth':(208,82,.25,.82,.1,.06),'collapse':(204,39,.59,.96,.46,.003),
 'release':(980,278,.32,.8,.05,.006),'tail':(623,244,.64,.29,.27,.06),
 'trigger':(191,74,.4,.58,.66,.004),'click':(624,379,.08,.13,.56,.002),
 'servo':(297,506,.18,.42,.64,.013),'summon':(352,704,.56,.26,.41,.062),
 'phase':(256,50,.85,.2,.36,.14),'block':(176,457,.25,.18,.93,.002),
 'splash':(536,34,.63,.83,.02,.009),'hiss':(1811,142,.35,1,.06,.038)
})
# Non-verbal creature timbres, indexed in bestiary order.
for i,profile in enumerate([
 (360,122,.29,.78,.14,.018),(795,174,.23,.28,.88,.006),
 (1680,530,.29,.26,.12,.01),(142,331,.62,.42,.04,.12),
 (144,51,.44,.76,.12,.04),(246,68,.75,.34,.46,.12),
 (109,38,.41,.87,.58,.009),(497,95,.28,.87,.01,.03),
 (494,740,.67,.19,.48,.15),(747,119,.37,.85,.75,.021),
 (580,341,.26,.42,.73,.004),(682,407,.73,.14,.04,.17),
 (870,180,.69,.41,.32,.071),(152,32,.96,.81,.57,.012)
]): patches['beast'+str(i)]=profile
patches.update({'pulse':(440,440,.31,.01,.01,.002),
                'square':(440,440,.23,.01,.01,.002),
                'triangle':(110,110,.45,.01,.01,.002),
                'noise':(160,45,.135,1,.01,.001)})
# Condition each material separately. Fused materials have their own transients.
for i,p in enumerate([
 (290,51,.25,.87,.2,.002),(530,163,.31,.28,.02,.012),(96,41,.24,.62,.41,.002),
 (148,73,.34,.66,.56,.003),(180,45,.31,.78,.09,.012),(365,125,.45,.29,.36,.042),
 (126,52,.44,.90,.36,.007),(1200,311,.21,.84,.01,.018),(672,142,.33,.57,.31,.021),
 (242,782,.34,.31,.17,.019),(995,167,.29,.56,.66,.005),(154,76,.31,.98,.43,.014),
 (240,58,.4,.74,.78,.009),(146,319,.41,.57,.06,.016),(550,1100,.39,.14,.57,.003)
],1): patches['element'+str(i)]=p
patches.update({'tread':(82,42,.14,.7,.21,.004),'scurry':(410,109,.072,.85,.08,.005),
 'flyby':(895,440,.19,.6,.16,.045),'shard':(1560,470,.18,.3,.6,.002),
 'flap':(97,55,.24,.86,.07,.038),'land':(104,37,.27,.9,.29,.005)})
def source(p):
 f,g,length,noise,metal,attack=p
 t=np.arange(round(rate*length))/rate
 u=t/length
 if name in ('pulse','square','triangle','noise'):
  phase=(f*t)%1
  if name=='noise':
   seq=rng.choice([-1.,1.],len(t))
   y=.65*seq+.6*np.sign(np.sin(2*np.pi*t*(f-62*u)))
   return y*np.exp(-u*6)
  y=4*abs(phase-.5)-1 if name=='triangle' else np.where(phase<(.245 if name=='pulse' else .5),1.,-1.)
  y-=y.mean()
  return y*np.maximum(.20,1-np.floor(u*8)/8)*np.minimum(1,t/.003)*np.minimum(1,(1-u)*18)
 phase=np.cumsum((g+(f-g)*(1-u)**3)*np.pi*2/rate)
 y=sum(np.sin(phase*(n+(n-1)**1.3*metal*.21)+rng.uniform(-.2,.2))/n**1.36 for n in range(1,9))
 y+=noise*rng.standard_normal(len(y))*.46
 y+=metal*.32*np.sin(np.pi*2*t*(3.95*f+680))*np.exp(-2*u)
 env=(1-np.exp(-t/attack))*np.exp(-u*4)*np.minimum(1,(1-u)*14)
 return y*env
def spectrum(p):
 return stft(source(p),rate,nperseg=768,noverlap=672)[2]
# Echo cavern and eclipse canopy. Profiles follow the bestiary IDs.
for i,profile in enumerate([
 (194,74,.28,.53,.81,.003),(1365,762,.24,.51,.32,.04),
 (820,1110,.45,.20,.61,.07),(186,460,.38,.83,.32,.016),
 (655,287,.36,.71,.76,.054),(148,92,.31,.9,.48,.004),
 (1186,395,.56,.23,.21,.031),(357,49,.42,.93,.29,.047),
 (316,912,.67,.44,.73,.115),(504,129,.53,.50,.89,.018),
 (228,113,.81,.22,.98,.006),(102,38,1.14,.57,.15,.13),
 (247,115,.22,.74,.12,.002),(725,1312,.28,.54,.01,.012),
 (440,197,.45,.34,.29,.06),(1820,830,.35,.19,.14,.022),
 (181,66,.49,.84,.12,.057),(1127,173,.24,.64,.76,.005),
 (660,1177,.52,.26,.63,.062),(263,85,.46,.77,.26,.027),
 (157,45,.64,.71,.09,.038),(922,312,.69,.74,.29,.104),
 (268,604,.81,.44,.77,.093),(587,108,1.08,.39,.65,.12)
],start=14): patches['beast'+str(i)]=profile
# Train a single hidden layer random feature network per timbre. Learn the
# frame-by-frame spectral magnitudes with regularized least squares.
clips=[];meta={};offset=0
for name,p in patches.items():
 training=np.stack([np.abs(spectrum(np.array(p)*[rng.uniform(.97,1.03),rng.uniform(.97,1.03),1,rng.uniform(.83,1.18),rng.uniform(.88,1.12),rng.uniform(.75,1.3)])) for i in range(12)])
 target=np.log1p(training*800).mean(axis=0).T
 def features(t):
  return np.column_stack([np.ones(len(t)),np.exp(-((t[:,None]-centers)/width)**2)])
 centers=np.r_[np.linspace(0,.09,14),rng.uniform(.09,1,50)]
 width=np.where(centers<.09,.014,.062)
 X=features(np.linspace(0,1,len(target)))
 weights=np.linalg.solve(X.T@X+.001*np.eye(X.shape[1]),X.T@target)
 variants=[]
 for i in range(3):
  z=spectrum(np.array(p)*[rng.uniform(.99,1.01),1,1,1,1,1])
  times=np.linspace(0,1,z.shape[1])**rng.uniform(.92,1.08)
  mag=np.maximum(0,np.expm1(features(times)@weights)).T/800
  pred=mag*np.exp(1j*np.angle(z))
  y=istft(pred,rate,nperseg=768,noverlap=672)[1]
  y=y/max(.001,np.max(np.abs(y)))*.78
  variants.append([round(offset/rate,5),round(len(y)/rate,5)])
  clip=np.r_[y,np.zeros(640)];clips.append(clip);offset+=len(clip)
 meta[name]=variants
write('/tmp/cue05.wav',rate,(np.concatenate(clips)*32767).astype('int16'))
# Estimate a second order melody transition model, separately for each scene.
scores=['69 72 76 79 76 72 71 69 64 67 71 74 71 67 64 62 65 69 72 76 72 69 67 64 64 68 71 76 74 71 68 64',
'57 64 69 72 69 64 67 64 60 67 72 76 74 72 67 64 53 60 65 69 72 69 65 60 52 59 64 68 71 68 64 59',
'57 57 64 69 72 71 69 64 57 64 69 71 72 76 74 72 53 60 65 69 72 76 77 76 52 59 64 68 71 74 76 68',
'45 52 57 60 64 60 57 52 46 53 58 62 65 62 58 53 41 48 53 60 65 60 53 48 40 47 52 56 59 62 64 68']
scores.extend([
 '57 60 64 69 72 76 81 76 74 72 69 64 67 72 76 79 81 79 76 72 69 72 76 79 81 76 72 69 64 60 57 64',
 '57 56 53 52 48 52 53 52 45 48 52 48 47 45 44 40 45 52 57 56 53 52 48 45 41 45 48 47 44 40 41 44'])
music=[]
for seq in scores:
 notes=list(map(int,seq.split()))
 generated=notes[:2]
 for i in range(126):
  choices=[notes[(j+2)%len(notes)] for j in range(len(notes)-1) if notes[j:j+2]==generated[-2:]]
  if not choices or rng.random()<.17:choices=[notes[(j+1)%len(notes)] for j,n in enumerate(notes) if n==generated[-1]]
  generated.append(int(rng.choice(choices)))
 music.append(generated)
open('sound-bank.js','w').write('const cues = '+json.dumps(meta,indent=1)+';\nconst movements = '+json.dumps(music)+';\n')
print(len(meta),offset/rate)
