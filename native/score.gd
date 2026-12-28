extends Node
var bank:Dictionary
var clips={}
var later=[]
var last_boss=-10.
var muted=false
var voices={}
var pools=[[],[],[]]
var gains=[.38,.57,.67]
var language="ja"
var scene=-1
var beat=0
var delay=0.0
var voice_until=0
var clock=0.
var recent={}
var quiet=false
var position_bus=-1
var pan=AudioEffectPanner.new()
func _exit_tree():
	if position_bus>0 and position_bus<AudioServer.bus_count and AudioServer.get_bus_name(position_bus)=="Siege":
		AudioServer.remove_bus(position_bus)

# Short PCM slices share one immutable resource per cue and variant. No seek
# or codec work on the battle thread. Boundaries use the source sample rate.
func clip(data:PackedByteArray, hz:int, point:Array):
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=hz
	stream.data=data.slice(2*roundi(point[0]*hz),2*roundi((point[0]+point[1])*hz))
	return stream

func configure(path):
	position_bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(position_bus,"Siege")
	AudioServer.add_bus_effect(position_bus,pan)
	bank=JSON.parse_string(FileAccess.get_file_as_string(path+"audio.json"))
	var pcm=FileAccess.get_file_as_bytes(path+"score.pcm")
	for key in bank.cues:
		clips[key]=[]
		for cue in bank.cues[key]:clips[key].append(clip(pcm,24000,cue))
	for lang in ["en","ja"]:
		pcm=FileAccess.get_file_as_bytes(path+"voices-"+lang+".pcm")
		voices[lang]={}
		for key in bank.lines[lang]:
			voices[lang][key]=clip(pcm,16000,bank.lines[lang][key])
	for group in 3:
		for k in [10,20,1][group]:
			var player=AudioStreamPlayer.new()
			add_child(player)
			pools[group].append([player,-1.])

func sample(key,pitch=1.,gain=.23,group=1,spatial=false):
	if muted or gains[group]<=0:return
	var stream
	if group==2:
		stream=voices[language].get(key)
		if not stream:return
		if clock<voice_until and not key.ends_with(".win") and not key.ends_with(".lose"):return
		if recent.get(key,0.)>clock:return
		voice_until=clock+stream.get_length()
		recent[key]=clock+(6. if key.begins_with("h") else 9.)
	else:
		if not clips.has(key):return
		stream=clips[key].pick_random()
	var important=key in ["drum","warning","gate","milestone","chime","rift","break"]
	for i in pools[group].size():
		if group==1 and not important and i>=16:break
		var entry=pools[group][i]
		if entry[1]>clock and group!=2:continue
		var p=entry[0]
		p.bus="Siege" if spatial else "Master"
		p.stream=stream
		p.pitch_scale=pitch
		p.volume_db=linear_to_db(gains[group]*gain)
		p.play()
		entry[1]=clock+stream.get_length()/pitch
		break

func tail(key,after,pitch,gain):
	if not muted and gains[1]>0:later.append([clock+after,key,pitch,gain])

const WEATHER={"fire":["hiss",.78,"stone",1.19],"frost":["chime",1.43,"hiss",.84],"gale":["wing",.82,"hiss",1.18],"quake":["stone",.62,"stone",.89],"sand":["hiss",.57,"scurry",.72]}
func play_events(events):
	for ev in events:
		var k=ev[0]
		if k.begins_with("@"):
			sample(k.substr(1),1,.84,2)
		elif k.begins_with("beast"):
			if recent.get("mob",0.)<=clock:
				sample(k,1,.085)
				recent.mob=clock+.085
		elif k=="siege_lob":
			pan.pan=ev[1]*.7
			sample("warning",.71,.32,1,true)
			sample("stone",.74,.24,1,true)
		elif k=="restock":
			sample("chime",1.42,.16)
			tail("harp",.08,1.78,.14)
		elif k=="relic":
			sample(["stone","chime","phase","milestone"][ev[1]],1.06,.23)
			tail("chime",.09,1.18+ev[1]*.11,.11)
		elif k=="mask_open":
			sample("phase",.84,.28)
			tail("chime",.13,1.26,.21)
			if ev[1]==2:tail("milestone",.31,1.42,.32)
		elif k=="boss":
			last_boss=clock
			sample("drum",.68,.38)
			sample("warning",.88,.44)
			tail("warning",.245,1.18,.45)
			tail("gate",.49,.74,.22)
		elif k=="milestone":
			sample("milestone",.96,.48)
			sample("drum",.65,.5)
			tail("chime",.048,.72,.32)
			tail("chime",.122,1.08,.24)
		elif k=="half":
			sample("chime",1.21,.20)
			tail("chime",.078,1.62,.17)
		elif k=="decline":
			if clock-last_boss>.68:
				sample("break",.81,.21)
				sample("chime",1.02,.19)
				tail("chime",.073,.75,.21)
				tail("chime",.15,.51,.17)
		else:
			var rate=[1.,1.29,.76,1.54][int(ev[2])%4] if ev.size()>2 else 1.
			sample(k,rate*randf_range(.97,1.04),.095 if k in ["tread","step","scurry","hit","impact","enemy","charge","wing","bolt"] or k.begins_with("element") else .26)
			if k=="field" and ev.size()>3 and WEATHER.has(ev[3]):
				var w=WEATHER[ev[3]]
				tail(w[0],.025,w[1],.23)
				tail(w[2],.16,w[3],.13)
			if k in ["win","level","draw","wave"]:
				for j in 4:tail("harp",.082*j,[1.,1.25,1.5,2.][j],.13)

func advance(dt,state):
	clock+=dt
	for i in range(later.size()-1,-1,-1):
		var row=later[i]
		if row[0]<=clock:
			sample(row[1],row[2],row[3])
			later.remove_at(i)
	quiet=state.get("transition")!=null
	for group in pools:
		for e in group:
			if e[1]>=0 and clock>=e[1]:
				e[0].stop()
				e[1]=-1.
	var next=0
	if state.mode=="win":next=4
	elif state.mode=="lose":next=5
	elif state.has("player"):
		next=3 if int(state.wave)%10==0 or state.player[8]<28 or state.gate<32 else (2 if int(state.wave)%10>=6 else 1)
	if scene!=next:
		scene=next
		beat=0
		delay=0
	delay-=dt
	if delay>0.:return
	var note=bank.music[scene][beat%128]
	var root=[[45,43,41,40],[45,48,41,40],[45,45,41,40],[45,46,41,40],[45,43,48,45],[45,41,40,40]][scene][int(beat/8)%4]
	var level=.36 if quiet or state.mode in ["paused","shop","reward","equipment"] or clock<voice_until else 1.
	sample("pulse",pow(2.,(note+(12 if scene in [3,5] else 0)-69)/12.),level*.14,0)
	if beat%2==0 or scene==3:sample("triangle",pow(2.,(root-45)/12.),level*.19,0)
	if scene in [1,2,3]:sample("noise",1.35 if beat%4==2 else .7,level*.072,0)
	delay=30./[98,120,136,154,125,78][scene]+maxf(-.03,delay)
	beat+=1


func silence():
	for channel in pools:
		for e in channel:
			e[0].stop()
			e[0].stream=null
