extends Node
var bank:Dictionary
var cues:AudioStreamMP3
var voices:Dictionary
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

func configure(path):
	bank=JSON.parse_string(FileAccess.get_file_as_string(path+"audio.json"))
	cues=AudioStreamMP3.load_from_file(path+"assets/score.mp3")
	for lang in ["en","ja"]:
		voices[lang]=AudioStreamMP3.load_from_file(path+"assets/voices-"+lang+".mp3")
	for group in 3:
		for k in [10,16,1][group]:
			var player=AudioStreamPlayer.new()
			player.stream=voices[language] if group==2 else cues
			add_child(player)
			pools[group].append([player,-1.])

func sample(name,pitch=1.,gain=.23,group=1):
	if gains[group]<=0:return
	var point=[]
	if group==2:
		if not bank.lines[language].has(name):return
		if clock<voice_until and not name.ends_with(".win") and not name.ends_with(".lose"):return
		if recent.get(name,0.)>clock:return
		point=bank.lines[language][name]
		voice_until=clock+point[1]
		recent[name]=clock+(6. if name.begins_with("h") else 9.)
	else:
		if not bank.cues.has(name):return
		point=bank.cues[name].pick_random()
	for entry in pools[group]:
		if entry[1]>clock and group!=2:continue
		var p=entry[0]
		if group==2:p.stream=voices[language]
		p.pitch_scale=pitch
		p.volume_db=linear_to_db(gains[group]*gain)
		p.play(point[0])
		entry[1]=clock+point[1]/pitch
		break

func play_events(events):
	for ev in events:
		var k=ev[0]
		if k.begins_with("@"):
			sample(k.substr(1),1,.84,2)
		elif k.begins_with("beast"):sample(k,1,.085)
		elif k=="boss":
			sample("drum",.6,.74)
			sample("warning",.88,.68)
			sample("choir",.8,.5)
		elif k=="milestone" or k=="half":
			sample("milestone",1.25 if k=="half" else .96,.57)
			sample("chime",1.18,.41)
		elif k=="decline":sample("break",.71,.53)
		else:sample(k,randf_range(.97,1.04),.11 if k in ["tread","step","scurry","hit","impact","enemy","charge","wing","bolt"] else .32)

func advance(dt,state):
	clock+=dt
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
	var level=.36 if state.mode in ["paused","shop","reward","equipment"] or clock<voice_until else 1.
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
