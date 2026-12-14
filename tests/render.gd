extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game=preload("res://tests/fixture.gd").new()
	var lib=load(game.Track.CACHE)
	assert(lib.get_item_name(1)==game.Track.CACHE_VERSION)
	for i in range(0,game.Track.CHUNKS,game.Track.GROUP_SIZE):
		var mesh=lib.get_item_mesh(game.Track.WORLD_BASE+floori(i/float(game.Track.GROUP_SIZE))+1)
		assert(mesh!=null and mesh.get_surface_count()==1)
		# Check both deck corners at every 4 m joint. The jump gap spans a batch seam.
		var first=i*game.Track.CHUNK_LENGTH
		var last=first+game.Track.GROUP_SIZE*game.Track.CHUNK_LENGTH
		var vertices=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for d in range(first,last+1,4):
			if d>1336 and d<1352: continue
			for edge in [-6.5,6.5]:
				var point=game.Track.point(d,0,edge,-.13)
				var found=false
				for vertex in vertices:
					if vertex.distance_squared_to(point)<.0001:
						found=true
						break
				assert(found,"Missing deck corner at %d m, side %s"%[d,edge])
	root.add_child(game)
	assert(game.train.mesh.get_surface_count()==1)
	assert(game.shadow.mesh.get_surface_count()==1)
	var triangles=game.train.mesh.surface_get_array_index_len(0)/3
	print("CAB TRIANGLES ",triangles)
	assert(triangles>0 and triangles<5000)
	for player in [game.audio.music_player,game.audio.rhythm,game.audio.melody]:
		assert(player.stream.loop_end==64*4410)
	game.audio.mix_track(.5,0.0,false,false,54,0,6,0,false)
	var high_rank=game.audio.melody.volume_db
	# Losing the combo should soften the arrangement, not mute it.
	game.audio.mix_track(2.0,0.0,false,false,54,0,0,0,true)
	assert(game.audio.melody.volume_db<high_rank and game.audio.melody.volume_db> -6)
	assert(game.audio.rhythm.volume_db> -6)
	game.audio.pause_motion(true)
	assert(game.audio.whine.stream_paused and not game.audio.melody.stream_paused)
	assert(game.audio.melody.volume_db> -6)
	game.audio.pause_all(true)
	assert(game.audio.melody.stream_paused)
	game.audio.pause_all(false)
	assert(not game.audio.melody.stream_paused)
	game.coast_life.sample_motion(1,true,false)
	assert(not game.coast_life.visible)
	game.coast_life.sample_motion(1,false,false)
	assert(game.coast_life.visible and game.coast_life.get_child_count()==2)
	game.weather.mode=0
	game.set_physics_process(false)
	game.set_process(false)
	for d in [-1,25,83,1150,158,1126,1181,1194,1230,1260,1201,2176,2250,2304,2550,77,498,3312,3400,3432,4312,4776,3324,461,2266,1130,492,84,486,2210,882,1610,2950,3204,4020,2404,2516,2616,174,175,860,-2,-3,-4,-5,2030,2170,5420,5924,6030,6520,6900,7810,7970,8760,9570,10280,5730,7250,9018,9626,9708,5302,6820,8322,4120,7568,6320,1948,6796,8126,8996,9822,-12,-11,-6,-7,-8,-9,-10]:
		if d>=0:
			if game.crisis.active: game.go_home()
			game.weather.mode=4 if d==461 else 0
			game.scenario(d)
			game.flight.visit(game)
			if d in [5302,6820,8322,4120]:
				game.route={5302:10,6820:11,8322:12,4120:7}[d]
				game.flight.advance(game,d-1)
			if d in [9626,9708]:
				game.route=game.Track.Layout.SKYLINE
				game.lane=1
				game.side=4
			if d in [2030,2170]:
				game.route=4
				game.spring_key=true
				game.onsen_done=true
				game.lane=1
				game.side=4
			if d==2404:
				game.ride.wind_pass=true
				game.height=5
				game.air=.64
				game.lane=1
				game.side=4
			if d in [2516,2616]:
				game.route=game.Track.Layout.WINDWAY
				game.wind_taken=true
				game.wind_flags=int(d==2616)
				game.lane=-1 if d==2516 else 0
				game.side=4*game.lane
			if d==3204:
				game.route=5
				game.spins=1
				game.side=4
				game.lane=1
			if d==84:
				game.speed=57
				game.boost=1.35
				game.ride.launch=.94
				game.drift=-.52
				game.ride.roll=-.16
			if d==486:
				game.height=4.6
				game.air=.55
				game.vy=4
				game.ride.aerial(game,3)
				game.ride.aerial(game,-1)
				game.spin_left=.15
			if d==2210:
				game.speed=60
				game.boost=.62
			if d==1130:
				game.grind=true
				game.height=2.8
				game.side=-4
				game.lane=-1
				game.stick.y=-1
				game.rail_shift=game.Track.rail_x(game.s,false)-game.side
			if d==492:
				game.scenario(465)
				game.jump()
				for i in 60:
					game._physics_process(1.0/60)
					if game.can_rejump(): break
				assert(game.can_rejump())
				game.press(2,7)
			if d==3324:
				game.tunnel_hits=1
				game.reward("THREAD",130)
			if d==461 or d==2266:
				for move in ["COUNTER EXIT","SWITCH","WIRE","RAIL CROSS","WALL RIDE","PERFECT LAND","SKIM","BACKFLIP"]:
					game.reward(move,600)
				game.ride.switch_stance=d==461
				game.burst_time=0
				game.boost=.34
				game.ride.style.pulse=.21
			if d==3400: game.route=5
			if d==3432: game.route=6
			if d==4312: game.route=7
			if d==77:
				game.scenario(39)
				game.action(3,1)
				game.stick.x=-1
				game.advance_to(73)
				game.stick.x=1
				game.advance_to(77)
				assert(game.ride.counter_ready)
			if d==498:
				game.scenario(475)
				game.jump()
				for i in 46: game._physics_process(1.0/60)
				assert(game.air>0 and game.air<=game.ride.TOUCHDOWN)
			if d==2250:
				game.side=-4
				game.lane=-1
				game.wall=true
				game.height=3.5
				game.ride.roll=-.98
				game.wall_bonus=.41
			if d==2304:
				game.grind=true
				game.wire=true
				game.height=5.78
			if d in [158,174,175]:
				game.lane=-1
				game.side=-4
				game.grind=true
				game.height=2.8
				game.sweet=d!=175
				game.balance=.55 if d==175 else .16
			game.calm=false
			if d==1126 or d==1194:
				game.height=2.94
				game.air=.46
				game.spin_duration=.42
				game.spin_left=.28
			if d in [1181,1194,1260]:
				game.side=4
				game.lane=1
			if d==1201:
				game.grind=true
				game.height=2.8
				game.side=-4
				game.lane=-1
			if d==1230:
				game.grind=true
				game.wire=true
				game.height=5.78
			if d==83:
				game.speed=55
				game.boost=1
				game.drift=-.55
				game.chain=6
				game.reward("PERFECT EXIT",640)
				game.burst_time=.38
				game.trick_time=1.11
			if d==1150:
				game.press(2,7)
				game.advance_charge(.6)
			if d in [4312,6030,7970,9570]:
				game.launch_event([4312,6030,7970,9570].find(d))
				game.s=d
				game.crisis.started=true
				game.crisis.clock=4
				game.crisis.frontier=d+(14 if d==9570 else -24)
				game.crisis.edge=.76
				game.crisis.gap=-14 if d==9570 else 24
				game.crisis.cursor={4312:1,6030:3,7970:2,9570:0}[d]
				game.crisis.age=2.5 if d!=9570 else 1.55
				game.sync_gate()
			game.hud.queue_redraw()
			game.update_view(1)
			if d==1150: assert(game.train.material_override.get_shader_parameter("charge_steps")==3.0)
			if d in [174,175,84,77]:
				game.eco=false
				game.trails.reset()
				for frame in 16:
					game.s=(174 if d==175 else d)-(15-frame)*game.speed/60.0
					game.elapsed=frame/60.0
					game.update_view(1.0/60)
				assert(game.trails.visible)
				if game.grind:
					assert(game.trails.flecks==(16 if game.sweet else 10))
					assert(game.trails.mesh.get_surface_count()==3)
			if d==860:
				game.coast_life.material.set_shader_parameter("cab",game.train.global_position)
			if d==461: assert(game.weather.current==Vector3.UP)
			if d==2266: assert(game.weather.current==Vector3.RIGHT)
			if d==1126: assert(game.weather.current==Vector3.BACK)
			if d==25: assert(game.weather.current==Vector3.ZERO)
			for material in game.weather.materials:
				assert(material.get_shader_parameter("weather")==game.weather.current)
			assert(game.train.material_override.get_shader_parameter("service")==game.route+1)
		elif d<-1:
			if d==-12:
				game.event_menu()
			elif d==-11:
				game.go_home()
				game.open_tour(263519)
				game.world_map()
			elif d==-6:
				game.go_home()
				game.open_tour(263519)
			elif d==-7:
				game.action(31+game.tour.contract.red,1)
			elif d<=-8:
				if d==-8:
					game.go_home()
					game.action(40,-1)
				game.action(34-d,-1)
				assert(game.preview==-d-7 and game.cam.fov>44)
				assert(game.train.mesh.get_surface_count()==1)
				assert(game.train.mesh.surface_get_array_index_len(0)/3<5000)
			elif d==-2:
				game.go_home()
				game.mode_select=true
			else:
				game.scenario(2616 if d==-3 else 2880 if d==-5 else game.END)
				game.update_view(1)
				game.ride.style.best_line=8
				game.trick_best=5
				game.score=1340975
				game.peak=24
				game.spins=15
				game.elapsed=83.7
				game.sea_done=true
				game.sky_done=true
				game.ride.style.peak=5
				game.new_record=d==-4
				if d==-5:
					game.practice=6
					game.wind_taken=true
					game.wind_flags=3
					game.ride.vaults=1
					game.ride.wall_catches=1
				game.state=game.State.PAUSED if d==-3 else game.State.FINISHED
			game.hud.queue_redraw()
		# Flush deferred HUD work before capturing the next completed draw.
		# Only the initial viewport needs a second frame to warm up.
		await process_frame
		await RenderingServer.frame_post_draw
		if d==-1: await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		assert(not shot.is_empty())
		var name={-1:"title",25:"bay",83:"exit",1150:"charge",158:"grind",1126:"under",1181:"right",1194:"spin",1230:"wire",1260:"exit-wall",1201:"low-rail",2176:"ridge",2250:"wall",2304:"sky-turn",2550:"summit",77:"counter",498:"landing",3312:"gallery",3400:"city",3432:"aurora",4312:"bridge",4776:"cliff",3324:"thread",461:"switch",2266:"style",1130:"cross-aim",492:"rebound",84:"surge",486:"half-turn",2210:"crest",882:"liner",1610:"pagoda",2950:"fork",3204:"aurora-entry",4020:"coast-choice",2404:"wind-fork",2516:"wind-flag",2616:"wind-cross",174:"sweet-sparks",175:"edge-sparks",860:"gulls",-2:"training",-3:"pause",-4:"finish",-5:"practice-finish",2030:"onsen",2170:"onsen-return",5420:"maple",5924:"portal",6030:"bore",6520:"jungle",6900:"forest-ramp",7810:"summit-snow",7970:"slalom",8760:"clock",9570:"towers",10280:"home",5730:"stamp",7250:"snowline",9018:"chime",9626:"skyline",9708:"neon",5302:"lantern",6820:"falls",8322:"glacier",4120:"swift",7568:"peak",6320:"exit-bore",1948:"river-town",6796:"market",8126:"cablecar",8996:"plaza",9822:"neon-harbour",-12:"disaster",-11:"world-railway",-6:"expedition",-7:"red-ticket",-8:"ember",-9:"plume",-10:"iron"}[d]
		var path=OS.get_environment("RUSH_FRAMES")
		if path!="":
			var err=shot.save_png(path.path_join(name+".png"))
			assert(err==OK)
	game.go_home()
	print("COURSE CAPTURES COMPLETE ",Engine.get_process_frames())
	# Look along the unplayable inner line. Only the express moves inside this crop.
	# Compare the train at the viewport centre. Window and render sizes can differ.
	game.hud.visible=false
	game.cam.fov=37
	var h=game.harbour
	# Instance readback is only available with a rendering backend.
	for car in h.CARS*h.FLEET:
		var actual=h.express.multimesh.get_instance_transform(car)
		assert(actual.origin.distance_to(h.car_pose(car).origin)<.002)
	var position=h.express.to_global(h.express.multimesh.get_instance_transform(1).origin)
	var outward=Vector3(position.x+game.Track.R,0,position.z).normalized()
	game.cam.position=position-outward*70+Vector3.UP*12
	game.cam.look_at(position+Vector3.UP*2)
	var prior
	for i in 2:
		h.sample_motion(.64,false,false)
		await process_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var view=root.get_texture().get_image()
		var size=view.get_size()
		var crop=view.get_region(Rect2i(int(size.x*.2),int(size.y*.43),int(size.x*.6),int(size.y*.14)))
		if i==1: assert(crop.get_data()!=prior)
		prior=crop.get_data()
		var path=OS.get_environment("RUSH_FRAMES")
		if path!="":
			var err=view.save_png(path.path_join("express-%d.png"%i))
			assert(err==OK)
	for node in [h.rotors,h.hoists]:
		var center=node.multimesh.get_instance_transform(0)
		game.cam.position=center*Vector3(-19,2,70)
		game.cam.look_at(center.origin-Vector3.UP*(5 if node==h.hoists else 0))
		await RenderingServer.frame_post_draw
		var detail=root.get_texture().get_image()
		var path=OS.get_environment("RUSH_FRAMES")
		var name="wind-farm.png" if node==h.rotors else "cargo.png"
		if path!="":
			var err=detail.save_png(path.path_join(name))
			assert(err==OK)
	# Release the scene while the dummy audio driver can still drain its mix queue.
	print("HARBOUR CAPTURES COMPLETE ",Engine.get_process_frames())
	game.queue_free()
	# Stay inside the capture runner's 90-frame budget even on fast software renderers.
	for i in 2: await process_frame
	OS.delay_msec(250)
	print("RENDER PASS")
	quit()
