extends Node

# The synthesized stems are quiet relative to the full-scale driving samples.
# Keep a complete arrangement even when a combo ends.
const BED_DB=5.0
const DRUMS_DB=2.0
const LEAD_DB=4.0
const CUE_DB=-9.0

var danger=0.0
var rupture_player=AudioStreamPlayer.new()
var warning_player=AudioStreamPlayer.new()
var alarm=AudioStreamPlayer.new()
var motor=0
var horn=AudioStreamPlayer.new()
var cues=[]

func signature(index):
	if DisplayServer.get_name()=="headless": return
	horn.stream=cues[index]
	horn.play()

func build_cues():
	add_child(horn)
	horn.volume_db=CUE_DB
	if DisplayServer.get_name()=="headless": return
	for i in 4:
		var signal_wave=AudioStreamWAV.new()
		signal_wave.mix_rate=22050
		signal_wave.format=AudioStreamWAV.FORMAT_16_BITS
		var samples=PackedByteArray()
		samples.resize(13230)
		for n in 6615:
			var t=n/22050.0
			var phase=TAU*[440,220,740,110][i]*t
			var value=sin(phase)+.48*sin(phase*1.5)
			if i==1: value=sin(phase*(1+2*t))+.42*sin(phase*2)
			if i==2: value=sin(phase*(1+.55*t))+.3*sin(phase*2.01)
			if i==3: value=sin(phase*(1-.65*t))+.55*sin(phase*3)*exp(-20*t)
			samples.encode_s16(n*2,int(value*7100*exp(-10*t)*minf(1,t*320)*minf(1,(.3-t)*80)))
		signal_wave.data=samples
		cues.append(signal_wave)

var sounds=[]
var voices=[]
var music_player
var rhythm=AudioStreamPlayer.new()
var melody=AudioStreamPlayer.new()
var chimes=AudioStreamPlayer.new()
var wind=AudioStreamPlayer.new()
var skid=AudioStreamPlayer.new()
var whine=AudioStreamPlayer.new()

func _ready():
	for hz in [880,330,110,550,660,990,1320]:
		var wave=AudioStreamWAV.new()
		wave.mix_rate=22050
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		var data=PackedByteArray()
		data.resize(11024)
		for j in 5512:
			var a=j/22050.0
			data.encode_s16(j*2,int(8200*exp(-15*a)*sin(TAU*hz*a*(1+(.8*a if hz==330 else 0)))))
		wave.data=data
		sounds.append(wave)
		var player=AudioStreamPlayer.new()
		player.volume_db=CUE_DB
		add_child(player)
		voices.append(player)
	build_cues()
	music()
	setup_sound()
	add_child(chimes)
	chimes.volume_db=CUE_DB
	if DisplayServer.get_name()=="headless": return
	var bell=AudioStreamWAV.new()
	bell.mix_rate=22050
	bell.format=AudioStreamWAV.FORMAT_16_BITS
	var pcm=PackedByteArray()
	pcm.resize(44100)
	for j in 22050:
		var t=j/22050.0
		var a=TAU*440*t
		var partial=sin(a)+.45*sin(2.01*a)+.32*exp(-7*t)*sin(4.16*a)
		pcm.encode_s16(j*2,int(9400*partial*exp(-4*t)*minf(1,100*(1-t))))
	bell.data=pcm
	chimes.stream=bell

func toll(count):
	if chimes.stream==null: return
	chimes.pitch_scale=[1.0,1.25,1.5][count-1]
	chimes.play()

func play(i):
	var p=voices[i]
	if DisplayServer.get_name()=="headless": return
	if p.stream==null: p.stream=sounds[i]
	p.play()

# Aligned 150 BPM stems. Synthesis runs once. Never stream samples on a physics tick.
func install_loop(player,pcm,volume):
	var wave=AudioStreamWAV.new()
	wave.mix_rate=22050
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.data=pcm
	wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wave.loop_end=pcm.size()>>1
	player.stream=wave
	player.volume_db=volume

func danger_loop():
	var noise=RandomNumberGenerator.new()
	noise.seed=7510
	var pcm=PackedByteArray()
	pcm.resize(70560)
	var low=0.0
	for n in 35280:
		var t=n/22050.0
		var beat=fmod(t,.2)
		var hz=[55,55,82,65,55,110,98,82][mini(7,int(t*5))]
		low+=.045*(noise.randf_range(-1,1)-low)
		var bass=sin(TAU*(hz*beat+2.7*(1-exp(-beat*36))))*exp(-beat*12)
		var stabs=sin(TAU*hz*4*beat)*exp(-beat*23)
		pcm.encode_s16(n*2,int(clampf(bass*.45+low*1.25+stabs*.21,-.95,.95)*18000*minf(1,beat*600)*minf(1,(.2-beat)*160)))
	install_loop(alarm,pcm,-72)
	alarm.play()
	# A non-looping break followed by a low rolling roar. Generate once.
	pcm=PackedByteArray()
	pcm.resize(22050*6)
	var rumble=0.0
	for n in 66150:
		var t=n/22050.0
		var white=noise.randf_range(-1,1)
		low+=.18*(white-low)
		rumble+=.017*(low-rumble)
		var crack=white*exp(-t*13)+sin(TAU*(49*t+1.4*sin(t*5)))*exp(-t*3.5)
		var roar=(rumble*4+low*.4)*(.8+.2*sin(t*14))
		pcm.encode_s16(n*2,int(24000*clampf(crack+roar,-1,1)*(1-smoothstep(1.7,3,t))))
	install_loop(rupture_player,pcm,-13)
	rupture_player.stream.loop_mode=AudioStreamWAV.LOOP_DISABLED
	warning_player.stream=rupture_player.stream
	warning_player.volume_db=-18

func rupture(stage,warning):
	if not rupture_player.stream: return
	var player=warning_player if warning else rupture_player
	player.pitch_scale={8:.96,9:.82,11:.72,16:1.28}[stage]*(.78 if warning else 1.0)
	player.play(.62 if warning else 0.0)

func music():
	music_player=AudioStreamPlayer.new()
	add_child(alarm)
	add_child(rupture_player)
	add_child(warning_player)
	for player in [music_player,rhythm,melody]: add_child(player)
	if DisplayServer.get_name()=="headless": return
	danger_loop()
	var bed=PackedByteArray()
	var drums=PackedByteArray()
	var lead=PackedByteArray()
	const STEP=4410
	const COUNT=64*STEP
	bed.resize(COUNT*2)
	drums.resize(COUNT*2)
	lead.resize(COUNT*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=86
	var bass=[110.0,87.307,130.813,97.999,110.0,87.307,146.832,97.999]
	var riff=[659.25,0,783.99,880.0,0,523.25,587.33,659.25,698.46,0,659.25,523.25,0,440.0,523.25,587.33]
	for step in 64:
		var root=bass[step>>3]
		var hz=riff[(step+(4 if step>=32 else 0))%16]
		var arp=root*[2,3,4,6,5,4,3,6][step%8]
		for j in STEP:
			var t=j/22050.0
			var i=(step*STEP+j)*2
			var env=minf(1,j/54.0)*minf(1,(STEP-j)/220.0)
			var noise=rng.randf_range(-1,1)
			var note=sin(TAU*arp*t)*exp(-t*15)*.25+sin(TAU*root*t)*exp(-t*9)*.44
			var kick=sin(TAU*(103-215*t)*t)*exp(-t*22)
			note+=kick*.74 if step%2==0 else noise*.18*exp(-t*46)
			var hit=noise*exp(-t*78)*(.52 if step%2 else .17)
			if step%4==2: hit+=(noise*.58+.29*sin(TAU*182*t))*exp(-t*20)
			if step%8==7: hit+=noise*.28*exp(-absf(t-.108)*50)
			var phrase=(sin(TAU*hz*t)+.29*sin(TAU*hz*2*t))*exp(-8*t)
			bed.encode_s16(i,int(note*env*3700))
			drums.encode_s16(i,int(hit*env*3300))
			lead.encode_s16(i,int(phrase*env*2300))
	install_loop(music_player,bed,BED_DB)
	install_loop(rhythm,drums,DRUMS_DB)
	install_loop(melody,lead,LEAD_DB)
	for player in [music_player,rhythm,melody]: player.play()

func setup_sound():
	add_child(skid)
	add_child(whine)
	add_child(wind)
	if DisplayServer.get_name()=="headless": return
	var random=RandomNumberGenerator.new()
	random.seed=1453
	for player in [skid,whine,wind]:
		var sample=AudioStreamWAV.new()
		sample.format=AudioStreamWAV.FORMAT_16_BITS
		sample.mix_rate=22050
		sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
		sample.loop_end=22050
		var pcm=PackedByteArray()
		pcm.resize(44100)
		var last=0.0
		var low=0.0
		for i in 22050:
			var t=i/22050.0
			var noise=random.randf_range(-1,1)
			var val=(noise-last)*.22+.13*sin(TAU*760*t+3*sin(57*TAU*t))+.08*sin(TAU*1183*t)
			if player==wind:
				low+=.065*(noise-low)
				val=low*(.76+.17*sin(TAU*3*t)+.06*sin(TAU*7*t))
			if player==whine:
				val=.22*sin(TAU*111*t)+.13*sin(TAU*222*t)+.22*sin(TAU*55*t)+noise*.34*(exp(-fmod(t,.5)*74)+.74*exp(-fmod(t+.41,.5)*86))
			pcm.encode_s16(i*2,int(21500*val))
			last=noise
		sample.data=pcm
		player.stream=sample
		player.volume_db=-70
		player.play()

func mix_track(dt, drift, grind, wall, speed, air, rank, boost, covered, balance=0.0, bend=0.0, counter=false):
	if DisplayServer.get_name()=="headless": return
	var airborne=air>0
	var drive=clampf((speed-29)/30.0,0,1)
	var gain=1-exp(-dt*4.5)
	alarm.volume_db=lerpf(alarm.volume_db,-72.0 if danger==0 else -21.0+8*danger,gain)
	rhythm.volume_db=lerpf(rhythm.volume_db,DRUMS_DB+(4.0 if rank>=2 or boost>0 else 0.0),gain)
	melody.volume_db=lerpf(melody.volume_db,LEAD_DB+(3.0 if rank>=5 else 1.5 if rank>=3 else 0.0),gain)
	wind.volume_db=lerpf(wind.volume_db,-40+drive*15+(5 if airborne else 0)-(8 if covered else 0),gain)
	wind.pitch_scale=.82+drive*.56
	var wet=maxf(absf(drift),1.0 if grind or wall else 0.0)
	var friction=.82+.3*bend if not grind else .74+.5*absf(balance)
	if counter: friction*=.68
	wet*=friction
	skid.volume_db=move_toward(skid.volume_db,linear_to_db(maxf(.0003,wet*.14)),dt*340)
	skid.pitch_scale=clampf(speed/38.0,.62,1.6)*(.78+.24*absf(balance) if grind else 1.24 if counter else 1.02+.13*bend)
	whine.volume_db=move_toward(whine.volume_db,-34 if air>0 else -21 if covered else -24,dt*92)
	whine.pitch_scale=(.35+speed*.019)*[1.0,1.17,1.32,.74][motor]


func pause_motion(paused):
	if paused:
		alarm.volume_db=-72
		rhythm.volume_db=DRUMS_DB
		melody.volume_db=LEAD_DB
	chimes.stream_paused=paused
	rupture_player.stream_paused=paused
	warning_player.stream_paused=paused
	skid.stream_paused=paused
	whine.stream_paused=paused
	wind.stream_paused=paused

func pause_all(paused):
	for player in [music_player,rhythm,melody]: player.stream_paused=paused
	pause_motion(paused)

func _exit_tree():
	for player in get_children():
		if player is AudioStreamPlayer:
			player.stop()
			player.stream=null
