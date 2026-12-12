extends Node

var sounds=[]
var voices=[]
var music_player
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
		add_child(player)
		voices.append(player)
	music()
	setup_sound()

func play(i):
	var p=voices[i]
	if DisplayServer.get_name()=="headless": return
	if p.stream==null: p.stream=sounds[i]
	p.play()

func music():
	var sample=AudioStreamWAV.new()
	sample.mix_rate=22050
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	var pcm=PackedByteArray()
	var count=32*4410
	pcm.resize(count*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=86
	for i in count:
		var beat=int(i/4410.0)
		var t=(i%4410)/22050.0
		var freq=110*pow(2.0,[0,3,8,5][beat>>3]/12.0)
		var f=freq*[2,3,4,6,5,4,3,6][beat%8]
		var note=sin(TAU*f*t)*exp(-t*15)*.32
		note+=sin(TAU*freq*t)*exp(-t*9)*.38
		if beat%2==0: note+=sin(TAU*(100-210*t)*t)*exp(-t*21)*.82
		else: note+=rng.randf_range(-.32,.32)*exp(-t*46)
		pcm.encode_s16(i*2,int(note*3600))
	sample.data=pcm
	sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sample.loop_end=count
	var player=AudioStreamPlayer.new()
	add_child(player)
	music_player=player
	if DisplayServer.get_name()=="headless": return
	player.stream=sample
	player.play()

func setup_sound():
	add_child(skid)
	add_child(whine)
	if DisplayServer.get_name()=="headless": return
	var random=RandomNumberGenerator.new()
	random.seed=1453
	for player in [skid,whine]:
		var sample=AudioStreamWAV.new()
		sample.format=AudioStreamWAV.FORMAT_16_BITS
		sample.mix_rate=22050
		sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
		sample.loop_end=22050
		var pcm=PackedByteArray()
		pcm.resize(44100)
		var last=0.0
		for i in 22050:
			var t=i/22050.0
			var noise=random.randf_range(-1,1)
			var val=(noise-last)*.22+.13*sin(TAU*760*t+3*sin(57*TAU*t))+.08*sin(TAU*1183*t)
			if player==whine:
				val=.22*sin(TAU*111*t)+.13*sin(TAU*222*t)+.22*sin(TAU*55*t)+noise*.30*exp(-fmod(t,.25)*75)
			pcm.encode_s16(i*2,int(21500*val))
			last=noise
		sample.data=pcm
		player.stream=sample
		player.volume_db=-70
		player.play()

func mix_track(dt, drift, grind, wall, speed, air):
	if DisplayServer.get_name()=="headless": return
	var wet=maxf(absf(drift),1.0 if grind or wall else 0.0)
	skid.volume_db=move_toward(skid.volume_db,linear_to_db(maxf(.0003,wet*.32)),dt*340)
	skid.pitch_scale=clampf(speed/38.0,.62,1.6)*(.85 if grind else 1.12)
	whine.volume_db=move_toward(whine.volume_db,-29 if air>0 else -17,dt*92)
	whine.pitch_scale=.35+speed*.019


func pause_motion(paused):
	skid.stream_paused=paused
	whine.stream_paused=paused

func pause_all(paused):
	music_player.stream_paused=paused
	pause_motion(paused)
