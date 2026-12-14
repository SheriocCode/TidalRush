extends SceneTree
var game

class PulseProbe extends "res://src/gameplay/riding.gd":
	var pulses=[]
	func buzz(_game,ms):
		pulses.append(ms)

func _initialize():
	call_deferred("run")

func setup_rail(d):
	game.scenario(d,-1)
	game.grind=true
	game.height=2.8
	game.speed=45
	game.ride.centered_time=.22
	game.ride.rail_time=.5
	game.balance=0

func run():
	game=preload("res://tests/fixture.gd").new()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	setup_rail(265)
	assert(game.ride.vault_ready(game))
	game.press(2,1)
	game.release(1)
	assert(game.ride.vaults==1 and game.air>1.4 and game.boost>0 and not game.grind)
	game.action(2,1)
	assert(game.spinning and game.ride.vaults==1)
	setup_rail(265)
	game.balance=.42
	game.action(2,1)
	assert(game.ride.vaults==0 and game.air>0)
	setup_rail(280.2)
	game._physics_process(1.0/60)
	assert(game.ride.edge_time>0 and not game.grind)
	game.press(2,2)
	game.release(2)
	assert(game.ride.vaults==1 and not game.spinning)
	setup_rail(280.2)
	for i in 8: game._physics_process(1.0/60)
	assert(game.ride.edge_time==0 and not game.ride.vault(game))
	setup_rail(1288)
	game.wire=true
	game.lane=0
	game.side=0
	game.height=5.78
	assert(game.ride.vault_ready(game))
	game.press(2,1)
	game.release(1,true)
	assert(game.grind and game.ride.vaults==0)
	setup_rail(174)
	game.ride.rail_flick(game,1)
	game.ride.rail_flick(game,-1)
	assert(game.ride.queued_turn==0)
	for i in 18: game._physics_process(1.0/60)
	game.ride.rail_flick(game,-1)
	assert(game.ride.queued_turn==-1)
	for i in 7: game._physics_process(1.0/60)
	assert(game.ride.rail_pending and game.ride.rail_dir==-1 and game.ride.queued_turn==0)
	game.scenario(39)
	game.action(3,4)
	game.advance_to(76)
	game.s=78.0
	game.release(4)
	assert(game.ride.perfects==1 and game.ride.last_exit_ms<0)
	assert(game.ride.perfect_radius(game)<=7.14)
	setup_rail(1289)
	game.calm=false
	game.eco=false
	game.sweet=true
	game.update_view(1.0)
	for i in 18:
		game.s+=.4
		game.update_view(1.0/60)
	assert(game.trails.count==game.trails.COUNT and game.trails.visible)
	assert(game.trails.flecks==16)
	game.calm=true
	game.update_view(.016)
	assert(game.trails.flecks==0 and not game.trails.visible)
	game.calm=false
	game.update_view(.016)
	var lift=game.camera_lift
	game.action(2,1)
	game.update_view(1.0/60)
	assert(absf(game.camera_lift-lift)<.3)
	game.eco=true
	game.update_view(1.0/60)
	assert(not game.trails.visible and game.trails.count==0)
	game.eco=false
	game.calm=true
	game.update_view(1.0/60)
	assert(not game.trails.visible)
	assert(game.chunks[24].material_override==game.coast_paint)
	assert(game.elevated.size()==2)
	assert(game.cam.far>=1200 and game.world_groups.size()*game.Track.GROUP_SIZE==game.Track.CHUNKS)
	for mode in [false,true]:
		game.eco=mode
		for d in [0,227,648,1270,2176,2304,2550,2879,3312,3659,4216,4776,5183,5960,6850,7992,9280,10360]:
			game.scenario(d)
			game.update_view(1)
			for group in game.world_groups:
				assert(group.visible and group.mesh!=null and group.mesh.get_surface_count()==1)
			assert(game.branches[1].visible and not game.branches[2].visible)
			for offset in range(0,game.Track.detail_ahead(mode)+1,12):
				assert(game.chunks[floori((d+offset)/48.0)%game.Track.CHUNKS].visible)
			assert(not game.chunks[(floori(d/48.0)+15)%game.Track.CHUNKS].visible)
			game.sky_ready=true
			game.spring_key=true
			game.update_view(.016)
			for branch_id in range(1,game.Track.START.size()): assert(game.branches[branch_id].visible)
			for index in range(game.cursor,game.items.size()): assert(game.items[index][3].visible)
	game.eco=false
	print("HORIZON PASS")
	for d in [1126,1153,1181,1194,1230,1260,1303]:
		game.scenario(d)
		game.update_view(1)
		for rail in game.elevated:
			assert(rail.visible and rail.material_override==game.coast_paint)
		game.height=2.6
		game.side=4
		game.lane=1
		game.spin_duration=.42
		var normal=(game.Track.point(d+3,0)-game.Track.point(d-3,0)).cross(Vector3.UP).normalized()
		for j in 25:
			game.spin_left=.42*j/24.0
			game.update_view(1.0/60)
			var pivot=game.train.position+game.train.basis.y*1.52
			var wall=game.Track.point(d,0,5.9)
			assert((wall-pivot).dot(normal)>=game.cab_extent(normal)-.001)
			assert(game.side==4 and game.lane==1)
		game.spin_left=0
	game.scenario(1181,1)
	game.update_view(1)
	# Too late to cross the gap, even if the input lane matches.
	game.scenario(1181,0)
	game.air=.5
	game.height=5.8
	game.vy=-8
	assert(game.rail_contact_time()==INF)
	game.update_air(1.0/60)
	assert(not game.grind)
	for selected in [-1,0]:
		game.scenario(1140,selected)
		game.jump(1.0 if selected==0 else 0.0)
		var target=game.Track.HIGH_X if selected==0 else game.Track.LOW_X
		assert(is_equal_approx(game.landing_target().y,target))
		for i in 90:
			game._physics_process(1.0/60)
			if game.grind: break
		assert(game.grind and game.wire==(selected==0))
		game.update_view(1)
		var center=game.train.position+game.train.basis.y*1.52
		var delta=center-game.Track.point(game.s,0,target)
		assert(Vector2(delta.x,delta.z).length()<.02)
	for hz in [30,60]:
		game.scenario(1121)
		game.calm=false
		game.speed=56
		game.update_view(1)
		for i in 3*hz:
			game.s+=game.speed/hz
			game.side=4*sin(i*TAU/hz)
			game.update_view(1.0/hz)
			assert(game.cam.transform.is_finite())
			assert(absf(game.camera_side-game.side*.82)<.86)
			assert(absf(game.camera_bank)<=.075)
	for cancel in [0,1,2,3]:
		game.scenario(1150)
		game.jump(1)
		for i in 59: game._physics_process(1.0/60)
		assert(game.rail_contact_time()<=.20)
		game.ride.aerial(game,-1)
		assert(game.ride.approach_turn==-1)
		if cancel==1:
			game.pause_run()
			game.pause_run()
		elif cancel==2: game.action(4,7)
		elif cancel==3:
			game.action(1,7)
			assert(game.ride.approach_turn==0)
		for i in 12: game._physics_process(1.0/60)
		assert(game.ride.rail_pending==(cancel==0))
		if cancel==0: assert(game.wire and game.ride.rail_dir==-1)
		if cancel==3:
			for i in 8: game._physics_process(1.0/60)
		assert(game.ride.approach_turn==0)
	# Shorten a roll to complete before the pipe instead of snapping on impact.
	game.scenario(143,-1)
	game.jump()
	for i in 11: game._physics_process(1.0/60)
	game.ride.aerial(game,1)
	assert(game.spin_duration<.47 and game.spinning)
	for i in 25: game._physics_process(1.0/60)
	assert(game.grind and game.spins==1 and not game.spinning)
	for hz in [30,60,120]:
		game.scenario(0)
		game.ride=PulseProbe.new()
		game.press(2,7)
		for i in hz: game.advance_charge(1.0/hz)
		assert(game.ride.pulses==[12,21,36] and game.charge_level()==3)
		game.release(7,true)
		assert(game.charge_level()==0)
		game.press(2,8)
		game.advance_charge(.08)
		game.release(8)
		assert(game.ride.pulses.size()==3)
		game.scenario(0)
		game.ride=PulseProbe.new()
		game.press(2,9)
		game.advance_charge(.12)
		game.pause_run()
		game.advance_charge(.7)
		assert(game.ride.pulses==[12] and game.charge==0)
	for hz in [30,60,120]:
		var times=[]
		for axis in [-1,0,1]:
			game.scenario(480)
			game.stick.y=axis
			game.jump()
			var estimate=game.air
			for frame in 2*hz:
				game._physics_process(1.0/hz)
				if game.air<=0: break
			times.append(game.elapsed)
			assert(absf(estimate-game.elapsed)<.055)
			assert(game.ride.landing_grade=="normal")
		assert(times[0]>times[1] and times[1]>times[2])
		for kind in ["perfect","cancel","rough","early","slam"]:
			game.scenario(480)
			game.jump()
			for frame in 2*hz:
				if game.air<(.30 if kind=="early" else .105): break
				game._physics_process(1.0/hz)
			if kind=="rough": game.action(1,7)
			elif kind=="slam": game.action(4,7)
			else:
				game.press(3,7)
				game.release(7,kind=="cancel")
			for frame in hz:
				game._physics_process(1.0/hz)
				if game.air<=0: break
			var expected="normal" if kind in ["cancel","early"] else "" if kind=="slam" else kind
			assert(game.ride.landing_grade==expected,"%s at %d got %s"%[kind,hz,game.ride.landing_grade])
	setup_rail(1289)
	game.action(3,1)
	game.press(2,7)
	game.release(7)
	assert(game.ride.vaults==1 and game.lane==-1 and game.air>0)
	game.release(1)
	game.scenario(480)
	game.jump()
	for i in 46: game._physics_process(1.0/60)
	assert(game.ride.landing_prompt(game))
	game.press(3,7)
	game.pause_run()
	game.pause_run()
	assert(game.ride.landing_tap==0)
	print("LANDING PASS")
	check_style()
	check_camera()
	check_signs()
	check_footprint()
	check_harbour()
	check_weather()
	check_handling()
	check_links()
	check_windway()
	check_hud()
	check_highlands()
	check_phrases()
	check_expedition()
	check_fleet()
	check_world()
	check_events()
	print("FLOW PASS")
	quit()

func check_events():
	var c=game.crisis
	var hud=game.hud
	game.go_home()
	game.action(hud.hit(hud.event_button().get_center()),1)
	assert(game.state==game.State.EVENTS)
	game.action(hud.hit(hud.event_rect(2).get_center()),1)
	assert(c.active and game.practice==11)
	game.advance_to(7480)
	assert(c.started)
	var gap=c.gap
	var front=c.center()
	game.pause_run()
	game._physics_process(1)
	assert(c.gap==gap and c.center()==front)
	game.pause_run()
	game.press(3,77)
	game.advance_to(game.arrival())
	print("SLOW SNOW ",c.lost," ",game.s," ",c.gap)
	assert(c.lost and game.state==game.State.FINISHED)
	game.action(2,1)
	assert(not c.started and not c.lost and c.age<0 and game.s==c.SPANS[11][0])
	# Same position and lane: an early arrival can beat the lava, lingering
	# lets the moving front catch up. Jumping clear cools the locomotive.
	game.launch_event(1)
	game.s=c.VENTS[0][0]
	c.tick(game,.1)
	assert(not c.submerged and c.load_level==0)
	for tick in 184: c.tick(game,1.0/60)
	assert(c.submerged and c.load_level>0 and not c.lost)
	var heat=c.load_level
	game.height=3
	game.air=.6
	c.tick(game,.1)
	assert(not c.submerged and c.load_level<heat)
	game.begin_stage(9)
	assert(c.load_level==0 and c.clock==0 and not c.fault)
	# A train reaching the viaduct early can stay grounded while the lower
	# footprint is already gone. Slowing down at the same spot loses the deck.
	game.launch_event(0)
	var calm=game.calm
	game.calm=false
	game.lane=1
	game.advance_to(4390)
	assert(game.route==game.Track.Layout.VIADUCT)
	game.action(4,100)
	game.advance_to(c.BRIDGE)
	assert(c.broken(game.s,0) and not c.broken(game.s,game.route))
	assert(game.height==0 and c.load_level==0 and c.focus_played and c.tempo()<1)
	game.update_view(1)
	var slabs=game.station.get_meta("slabs")
	assert(slabs[0][0].position.y<slabs[0][1].y and slabs[6][0].position==slabs[6][1])
	for tick in 100: c.tick(game,1.0/60)
	assert(c.broken(game.s,game.route) and c.load_level>.6)
	game.calm=true
	game.begin_stage(8)
	assert(not c.focus_played and c.tempo()==1 and slabs[0][0].position==slabs[0][1])
	game.lane=1
	game.advance_to(4390)
	game.action(4,100)
	game.advance_to(c.BRIDGE)
	assert(not c.focus_played and c.tempo()==1 and c.load_level==0)
	game.calm=calm
	game.event_menu()
	game.action(75,1)
	var sum=0
	for i in 4:
		if i<3: game.action(33,1)
		assert(game.practice==c.ORDER[i] and game.tour.cards.size()==mini(i+1,3))
		assert(game.Track.atlas.key==-game.practice and not game.bay.visible)
		if i==1:
			var tickets=game.tour.cards.duplicate(true)
			game.advance_to(game.arrival())
			assert(c.lost and c.load_level>=1 and c.passed==0 and c.total==sum)
			game.action(2,1)
			assert(not c.lost and c.cursor==0 and c.total==sum and c.index==1)
			assert(game.tour.cards==tickets and game.state==game.State.RUNNING)
			print("EVENT RETRY PASS")
		for step in 5000:
			if game.state!=game.State.RUNNING: break
			if i in [0,1] and not c.source().is_empty():
				game.lane=c.source()[1]
				if c.fissure() and game.air<=0 and c.source()[0]-game.s<=game.speed*.42 and game.s<c.source()[0]:
					game.jump()
			if i==0:
				if game.s>=4502 and game.s<4504 and game.air<=0: game.jump()
			if i==2:
				game.lane=1 if game.s>7950 and game.s<8000 else -1 if game.s>8080 else 0
			if i==3 and game.s<9600:
				game.lane=1
				if game.s>=9527 and game.s<9530 and game.air<=0: game.jump()
			if game.air<=0 and game.upcoming<18 and game.boost<=0: game.jump()
			if game.air<=0 and game.power>=35 and game.boost<=0: game.action(4,100)
			game._physics_process(1.0/60)
		if i==3: assert(game.district.skyline)
		print("EVENT RUN ",i," ",game.s," ",c.result," ",c.gap," ",game.elapsed)
		assert(game.state==game.State.FINISHED and not c.lost)
		sum+=game.score
		assert(c.total==sum)
		if i<3: game.action(2,1)
	assert(c.best>=sum)
	game.action(21,1)
	game.action(10,1)
	assert(not c.active and game.tour==null and not game.debris.visible)
	print("EVENT PASS")

func check_world():
	var net=game.Rail
	var hud=game.hud
	var seen={}
	var paths={}
	for n in range(210000,210081):
		var pair=net.pair(n,0,0)
		assert(pair[0]!=pair[1] and pair==net.pair(n%27,0,0))
		assert(net.pair(n,1,pair[0])!=net.pair(n,1,pair[1]))
		for a in pair:
			for b in net.pair(n,1,a):
				for c in net.pair(n,2,b):
					paths[Vector3i(a,b,c)]=true
	assert(paths.size()==27)
	game.go_home()
	game.action(30,1)
	var best=game.best
	var tour_best=game.tour_best
	for i in 9:
		assert(game.world_open and game.state==game.State.DRAFT)
		game.action(hud.hit(hud.stop_rect(i).get_center()),1)
		var k=game.focus_node
		var node=net.NODES[k]
		assert(not seen.has(node.id))
		seen[node.id]=true
		assert(node.zone[0]>node.track[0] and node.zone[1]<node.track[1])
		if k not in game.tour.routes:
			game.action(60,1)
			assert(game.world_open)
		game.action(hud.hit(hud.map_button(1).get_center()),1)
		assert(game.direct and game.tour==null and game.practice==k)
		assert(game.s==node.track[0] and game.arrival()==node.track[1])
		assert(not game.bay.visible and game.station.is_visible_in_tree())
		assert(game.Track.point(game.s,0).z==0 and game.Track.point(game.arrival(),0).z==game.s-game.arrival())
		for line in game.Track.atlas.lines:
			for d in [game.Track.START[line],game.Track.STOP[line]]:
				assert(game.Track.point(d,line).is_equal_approx(game.Track.point(d,5 if line==6 else 0)))
		game.pause_run()
		game.action(9,1)
		assert(game.s==node.track[0] and game.direct)
		if k==13:
			game.lane=-1
			game.advance_to(327)
			assert(game.sea_done and game.power==100 and game.regional_flash>0)
		game.advance_to(node.track[1])
		assert(game.state==game.State.FINISHED and game.best==best and game.tour_best==tour_best)
		assert(hud.practice_summary()!="")
		var events=["BAY LINK","PORT LINK","SWIFT","ONSEN","MAPLE SEAL","WATER SKIM","ICE FLIGHT","CHIME","VOLT"]
		assert(net.trigger(game,events[i]))
		assert(not net.trigger(game,events[(i+1)%9]))
		game.action(21,1)
	assert(game.stamps.has("sakura"))
	game.go_home()
	assert(game.bay.visible and game.Track.atlas==null and game.station==null)
	print("WORLD PASS ",paths.size()," paths, ",seen.size()," stops")

func check_fleet():
	game.go_home()
	var hud=game.hud
	var car=game.fleet
	var handling=[]
	var seen=[]
	var measured=[]
	for i in 4:
		game.action(hud.hit(hud.garage_button().get_center()),1)
		assert(game.garage)
		game.action(hud.hit(hud.car_row(i).get_center()),1)
		assert(game.preview==i)
		var mesh=game.train.mesh
		assert(not seen.has(mesh) and mesh.get_surface_count()==1)
		seen.append(mesh)
		print("FLEET MESH ",i," ",mesh.surface_get_array_index_len(0)/3)
		assert(mesh.surface_get_array_index_len(0)/3<5000)
		game.action(hud.hit(hud.confirm_car().get_center()),1)
		assert(not game.garage and car.model==i and game.audio.motor==i)
		game.scenario(20)
		game.lane=1
		for frame in 6: game.ride.shift(game,1.0/60)
		var ground=game.side
		game.scenario(20)
		game.jump()
		game.lane=1
		for frame in 6: game.ride.shift(game,1.0/60)
		handling.append([ground,game.side])
		game.scenario(20)
		game.jump()
		game.stick.y=-1
		for frame in 180:
			game._physics_process(1.0/60)
			if game.air<=0: break
		measured.append(game.elapsed)
		assert(car.bursts==(1 if i==2 else 0))
		game.scenario(20)
		match i:
			0:
				game.reward("PERFECT EXIT",300)
				assert(car.relay>0)
				game.reward("PERFECT LAND",300)
				assert(car.bursts==1 and game.boost>=1.25)
			1:
				game.scenario(39)
				game.press(3,98)
				game.stick.x=-1
				game.advance_to(73)
				game.stick.x=1
				game.advance_to(83)
				game.release(98)
				assert(game.ride.counters==1 and car.ignition>0)
				car.tick(game,.44)
				assert(car.bursts==0)
				car.tick(game,.07)
				assert(car.bursts==1 and game.boost>=1.6)
			2:
				game.jump()
				game.stick.y=-1
				game.advance_to(30)
				game.action(4,1)
				game.advance_to(45)
				assert(car.bursts==0)
			3:
				game.reward("BREAK!",300)
				game.reward("SMASH!",300)
				assert(car.pressure==2)
				game.jump()
				game.advance_to(30)
				game.action(4,1)
				game.advance_to(45)
				assert(car.pressure==0 and car.bursts==1 and game.boost>1)
		game.go_home()
		assert(car.model==i and car.bursts==0 and car.pressure==0)
		game.open_tour(556677)
		game.action(33,1)
		assert(game.train.mesh==mesh and car.model==i)
		game.go_home()
	assert(handling[3][0]<handling[0][0] and handling[2][1]>handling[0][1])
	assert(measured[2]>measured[0]+.2)
	game.action(40,1)
	game.action(41,1)
	game.action(10,1)
	assert(car.model==3 and game.train.mesh==seen[3])
	game.action(40,1)
	game.action(41,1)
	game.action(2,1)
	print("FLEET PASS ",handling," air ",measured)

func check_expedition():
	game.go_home()
	var best=game.best
	var hud=game.hud
	assert(hud.hit(hud.tour_button().get_center())==30)
	game.action(30,1)
	var number=game.tour.ticket
	var first=game.tour.offers.duplicate()
	var total=0
	for i in 3:
		assert(game.state==game.State.DRAFT)
		var r=game.tour
		assert(r.offers.size()==3 and r.leg==i)
		for c in r.offers: assert(c>=4*i and c<4*i+4 and r.offers.count(c)==1)
		assert(game.world_open)
		game.action(hud.hit(hud.map_button(0).get_center()),1)
		var selected=r.routes[i%2]
		game.action(hud.hit(hud.tour_route(i%2).get_center()),1)
		game.action(hud.hit(hud.tour_card(i).get_center()),1)
		assert(game.practice==selected and game.state==game.State.RUNNING)
		assert(r.cards.size()==i+1 and r.cells==0)
		r.add(game,2)
		var power=game.power
		game.action(4,2)
		assert(r.remaining>0 and game.power==power and r.spent==1)
		game.pause_run()
		game.action(9,2)
		assert(game.tour==r and r.cells==0 and r.remaining==0)
		if i==0:
			game.city_taken=true
			game.sea_done=true
			game.bridge_taken=true
		game.score=200+i
		total+=game.score+(5000 if i==0 and r.side!=r.contract.red else 0)
		game.s=game.arrival()-.01
		game.cursor=game.items.size()
		game._physics_process(1.0/60)
		assert(r.total==total)
	assert(game.state==game.State.FINISHED and game.best==best)
	game.action(21,1)
	assert(game.tour.ticket==number and game.tour.offers==first and game.tour.cards.is_empty())
	game.action(33,1)
	var t=game.tour
	t.cards=[0,4,9]
	game.reward("PERFECT EXIT",300)
	assert(t.ready() and t.fire(game))
	t.landed(game,1)
	assert(t.remaining>3 and t.score_event(game,"AIR CLEAR")==2)
	t.reset_leg()
	t.cards=[1,5,11]
	t.landed(game,1)
	assert(t.fire(game))
	game.manual=true
	t.tick(game,.65)
	assert(t.cells==1)
	t.reset_leg()
	t.cards=[2,6,10]
	t.tick(game,.65)
	t.tick(game,.65)
	assert(t.fire(game))
	t.score_event(game,"COUNTER EXIT")
	assert(t.cells==2)
	t.reset_leg()
	t.cards=[3,7,8]
	game.chain=6
	t.score_event(game,"AIR CLEAR")
	t.score_event(game,"AIR CLEAR")
	assert(t.fire(game))
	t.score_event(game,"BREAK!")
	assert(t.cells==2)
	game.go_home()
	assert(game.tour==null)
	for side in 2:
		game.open_tour(890300+side)
		for leg in 3:
			game.action(31+side,1)
			if game.world_open: game.action(60,1)
			game.action(33+leg,1)
			for frame_index in 6000:
				if game.state!=game.State.RUNNING: break
				game._physics_process(1.0/60)
			assert(game.tour.leg==leg+1)
		assert(game.state==game.State.FINISHED and game.tour.results.size()==3)
		game.go_home()
	for first_card in [0,2]:
		var check=game.Expedition.new(123)
		check.cards=[first_card]
		check.results=[[7]]
		check.leg=1
		check.deal()
		assert(not check.offers.has(6 if first_card==0 else 5))
	check_contracts()
	print("EXPEDITION PASS")

func check_contracts():
	game.open_tour(246810)
	var r=game.tour
	var c=r.contract
	for i in 3:
		assert(r.side!=c.red)
		game.action(31+c.red,1)
		if game.world_open: game.action(60,1)
		game.action(33,1)
		var z=game.Rail.NODES[game.practice].zone
		c.move=i
		game.s=z[0]-1
		c.attempt(game,r,i,50)
		assert(c.state==c.State.OPEN)
		game.s=z[0]+50
		if i==0:
			game.reward("PERFECT EXIT",300)
			assert(r.cells==2)
			game.pause_run()
			game.action(9,1)
			assert(c.inventory==0 and r.cells==0)
			game.s=z[0]+50
			game.reward("COUNTER EXIT",300)
		elif i==1:
			assert(r.cells==2)
			r.landed(game,1)
			assert(r.fire(game))
			var before=r.remaining
			game.air=1
			r.tick(game,.75)
			assert(r.remaining==before)
			r.tick(game,.75)
			assert(absf(r.remaining-before+.3)<.001)
			game.air=0
		else:
			game.manual=true
			game.speed=40
			r.tick(game,.4)
			assert(c.state==c.State.OPEN)
			r.tick(game,.21)
			game.manual=false
			r.cards[2]=9
			assert(r.fire(game))
			assert(r.score_event(game,"AIR CLEAR")==4)
		assert(c.state==c.State.WON)
		game.s=game.arrival()-.1
		game.cursor=game.items.size()
		game._physics_process(.016)
		assert(c.bank==(1<<(i+1))-1 and r.results[i][5]>=8000)
	game.go_home()
	game.open_tour(246810)
	r=game.tour
	c=r.contract
	game.action(33,1)
	assert(c.shield and c.protect(game) and not c.protect(game))
	c.begin(c.red)
	assert(not c.protect(game) and c.close_leg(true)==0)
	c.begin(c.red)
	game.s=game.Rail.NODES[game.practice].zone[1]+1
	r.tick(game,.01)
	assert(c.state==c.State.LOST)
	for second in [4,5,6,7]:
		r.cards=[r.PARTNER[second],second]
		r.reset_leg()
		r.cells=2
		assert(r.fire(game))
		r.link(game,second)
		var charge=r.cells
		var time=r.remaining
		r.link(game,second)
		assert(r.linked and r.cells==charge and r.remaining==time)
	game.go_home()
	# Exercise the real barrier scan and the actual ice gap on the safe line.
	game.open_tour(702002)
	r=game.tour
	r.contract.red=1
	r.side=0
	game.action(33,1)
	game.s=3530
	game.chain=5
	game.combo_time=2
	game.advance_to(3535)
	assert(game.hits==0 and game.chain==5 and not r.contract.shield)
	game.boost=0
	game.s=3530
	game.cursor=0
	for item in game.items: item[4]=false
	game.advance_to(3535)
	assert(game.hits==1 and game.chain==0)
	r.leg=2
	r.cards=[0,4,9]
	game.begin_stage(11)
	game.s=8336
	game.route=game.Track.Layout.GLACIER
	game.lane=1
	game.side=4
	game.advance_to(8374)
	assert(game.hits==0 and not r.contract.shield and not game.flight.finished and not game.on_gap)
	game.go_home()
	print("CONTRACT PASS")

func check_style():
	game.scenario(485)
	var style=game.ride.style
	for i in 10: game.reward("ROLL",250)
	assert(style.rank<=1 and style.freshness==30)
	game.chain=0
	game._physics_process(1.0/60)
	assert(style.rank==0 and style.recent.is_empty())
	for move in ["COUNTER EXIT","SWITCH","WIRE","RAIL CROSS","WALL RIDE","PERFECT LAND","SKIM","BACKFLIP"]:
		game.reward(move,600)
	assert(style.rank==6 and style.best_line>0)
	game.combo_time=.001
	for i in 2: game._physics_process(1.0/60)
	assert(style.peak==6 and style.rank==0 and game.chain==0)
	for hz in [30,60,120]:
		game.scenario(480)
		game.action(3,5)
		game.stick.y=-1
		for i in hz: game._physics_process(1.0/hz)
		assert(game.manual and game.ride.nose and abs(game.score-120)<=1)
		game.release(5)
	game.scenario(480)
	game.jump(1)
	game.ride.aerial(game,0)
	game.ride.aerial(game,0)
	game.advance_to(529)
	assert(game.spins==2 and game.last_trick=="SPIN 720")
	for upper in [false,true]:
		game.scenario(1130,0 if upper else -1)
		game.grind=true
		game.wire=upper
		game.height=5.78 if upper else 2.8
		game.rail_shift=game.Track.rail_x(game.s,upper)-game.side
		game.stick.y=-1
		game.jump()
		game.stick.y=0
		assert(game.ride.cross_request)
		for i in 120:
			game._physics_process(1.0/60)
			if game.grind: break
		assert(game.grind and game.wire!=upper and game.ride.links==1)
	for side in [-1,1]:
		var entry=3296 if side==-1 else 4752
		game.scenario(entry,side)
		game.advance_to(entry+20)
		game.action(1 if side==-1 else 0,8)
		game.advance_to(entry+52)
		game.action(1 if side==-1 else 0,8)
		game.advance_to(entry+82)
		assert(game.tunnel_hits==3 and game.tunnels_cleared==1 and game.boost>0)
	print("STYLE AND CROSSOVER PASS")

func check_camera():
	game.calm=false
	game.eco=false
	for reverse in [false,true]:
		game.scenario(480)
		game.height=4
		game.vy=11
		game.air=.85
		game.ride.roll=.21
		game.ride.switch_stance=reverse
		game.ride.aerial(game,3)
		game.spin_left=.00001
		game.update_view(1)
		var before=game.train.basis
		var view=game.cam.transform
		game.spin_left=0
		game.ride.tick_air(game)
		game.update_view(1)
		assert(game.ride.switch_stance!=reverse)
		assert(before.x.dot(game.train.basis.x)>.9999 and before.z.dot(game.train.basis.z)>.9999)
		assert(view.basis.z.dot(game.cam.basis.z)>.9999)
	var load_at_peak=0.0
	var length_at_speed=0.0
	for hz in [30,60,120]:
		game.scenario(460)
		game.ride.rebound=1.8
		for i in int(hz/10): game.ride.step(game,1.0/hz)
		if hz==30: load_at_peak=game.ride.compress
		assert(load_at_peak>.02 and absf(load_at_peak-game.ride.compress)<.0001)
		game.boost=1
		game.speed=55
		game.ride.launch=1
		game.update_view(1)
		for i in int(hz/2):
			game.s+=55.0/hz
			game.update_view(1.0/hz)
		assert(game.trails.count==game.trails.COUNT)
		var path=game.trails.left
		var index=game.trails.head
		var span=path[index].distance_to(path[(index+1)%path.size()])
		if hz==30: length_at_speed=span
		assert(span>7 and absf(span-length_at_speed)<.05)
		assert(game.chase.focus.x>=.34 and game.chase.focus.x<=.66)
		assert(game.cam.fov>58 and game.cam.fov<=68)
	game.calm=true
	game.update_view(1)
	assert(game.chase.surge==0 and game.chase.bend==0 and game.cam.fov<54.1)
	print("CHASE PASS")

func check_signs():
	for k in range(1,game.Track.START.size()):
		var d=game.Track.START[k]
		game.scenario(d-47,game.Track.Layout.ENTRY[k])
		if k in [2,3]:
			assert(game.next_exit()==0)
			game.sky_ready=true
		if k==4:
			assert(game.next_exit()==0)
			game.spring_key=true
		if k==game.Track.Layout.WINDWAY:
			assert(game.next_exit()==0)
			game.ride.wind_pass=true
		if k==6:
			game.route=5
			assert(game.next_exit()==0)
			game.spins=1
		assert(game.next_exit()==k)
		game.height=2
		game.s=d+.1
		game.junctions(d-.1)
		assert(game.route==k)
	game.scenario(1310)
	game.sky_ready=true
	game.speed=62
	assert(game.next_exit()==0)
	game.scenario(2890)
	assert(game.next_exit()==0)
	game.speed=62
	assert(game.next_exit()==5)
	for i in game.Track.Layout.THREADS.size():
		var d=game.Track.Layout.THREADS[i][0]
		game.scenario(d-10)
		assert(game.next_thread()==i)
		game.route=5
		assert(game.next_thread()==-1)
		for obstacle in game.Track.HURDLES: assert(absf(obstacle-d)>=70)
	print("SIGNAGE PASS")

func check_footprint():
	for axis in [Vector3.UP,Vector3.RIGHT,Vector3.FORWARD]:
		for i in 73:
			var frame=Basis(axis,i*TAU/72)
			var edges=game.footprint(frame,Vector3.RIGHT,Vector3.FORWARD)
			assert(edges.is_finite())
			for corner in [Vector3(1.49,1.38,3.53),Vector3(-1.49,1.38,3.53),Vector3(1.49,-1.38,3.53),Vector3(1.49,1.38,-3.53)]:
				var p=frame*corner
				var test=(edges*Vector3(p.x,p.z,0)).abs()
				assert(maxf(test.x,maxf(test.y,test.z))<=1.0001)
			var out_point=edges*Vector3(5,0,0)
			assert(out_point.length()>1)
	var sideways=game.footprint(Basis(Vector3.UP,PI*.5),Vector3.RIGHT,Vector3.FORWARD)
	assert((sideways*Vector3(3,0,0)).length()<1)
	assert((sideways*Vector3(0,3,0)).length()>1)
	print("PROJECTION PASS")

func check_harbour():
	game.scenario(460)
	game.eco=false
	game.calm=false
	var h=game.harbour
	assert(h.get_child_count()==3)
	assert(h.rotors.multimesh.instance_count==6)
	assert(h.hoists.multimesh.instance_count==9)
	assert(h.express.multimesh.instance_count==20)
	for node in h.get_children(): assert(node.multimesh.mesh.get_surface_count()==1)
	for i in h.express.multimesh.instance_count:
		var p=h.car_pose(i).origin
		assert(absf(Vector2(p.x,p.z).length()-h.RADIUS)<.002)
		assert(absf(p.y-h.Land.DECK)<.001)
	for i in range(0,game.Track.LENGTH,8):
		for route in game.Track.START.size():
			if i<game.Track.START[route] or i>game.Track.STOP[route]: continue
			assert(game.Track.road(i)+game.Track.offset(i,route).x-h.Land.INNER>60)
	var angle=h.express.rotation.y
	game._process(.25)
	assert(absf(angle_difference(h.express.rotation.y,angle)-.25*h.SPEED/h.RADIUS)<.0001)
	var t=h.clock
	var water_time=game.water.get_shader_parameter("clock")
	game.pause_run()
	game._process(.5)
	assert(h.clock==t and game.water.get_shader_parameter("clock")==water_time)
	game.pause_run()
	game.calm=true
	game._process(.25)
	assert(h.clock==t and h.express.visible)
	game.calm=false
	game.eco=true
	game._process(.25)
	assert(h.clock==t and not h.express.visible and h.rotors.visible and h.hoists.visible)
	game.eco=false
	game._process(.25)
	assert(h.express.visible and is_equal_approx(h.clock,t+.25))
	print("HARBOUR PASS")

func check_weather():
	game.go_home()
	var w=game.weather
	w.mode=0
	var button=game.hud.hit(Vector2(game.hud.w-162,game.hud.h-78))
	assert(button==20)
	for i in range(1,6):
		game.action(button,1)
		assert(game.state==game.State.HOME and w.mode==i%5)
		assert(w.current==w.FIXED[i%5])
		if i<5: assert(w.palette(3100)==w.current)
	var previous=Vector3.ZERO
	for d in range(game.Track.LENGTH+1):
		var tint=w.palette(d)
		assert(tint.x+tint.y+tint.z<1.0001 and previous.distance_to(tint)<.01)
		previous=tint
	assert(previous==Vector3.ZERO)
	for d in [25,1100,2300,3200]:
		game.scenario(d)
		game.update_view(1)
		assert(w.current==w.FIXED[[25,1100,2300,3200].find(d)+1])
		game.pause_run()
		var held=w.current
		game._process(1)
		assert(w.current==held)
		game.pause_run()
	print("WEATHER PASS")

func check_handling():
	game.calm=false
	game.practice=0
	var response=0.0
	for hz in [30,60,120]:
		var dt=1.0/hz
		game.scenario(480)
		game.jump()
		game.stick.x=.31
		for i in int(hz*.3): game._physics_process(dt)
		assert(game.side>.65 and game.lane==0)
		game.update_view(1)
		assert(game.chase.flight>.4)
		for i in hz:
			game._physics_process(dt)
			if game.air<=0: break
		assert(absf(game.side)<.05 and game.ride.landing_grade=="normal")
		game.stick=Vector2.ZERO
		game.scenario(39)
		game.action(3,1)
		for i in int(hz*.5): game.ride.step(game,dt)
		assert(game.ride.braking and game.ride.bend_load>0)
		if hz==30: response=game.drift
		assert(absf(response-game.drift)<.025)
		game.s=83
		game.release(1)
		assert(game.ride.exit_hold>0 and game.ride.perfects==1)
		var position=game.s
		game._physics_process(dt)
		assert(game.s>position)
		for i in hz: game.ride.step(game,dt)
		assert(absf(game.drift)<.01)
		setup_rail(174)
		game.ride=PulseProbe.new()
		for i in int(hz*.5): game.ride.balance_step(game,dt,0)
		assert(game.ride.pulses.size()==3)
	game.scenario(4048,1)
	game.update_view(1)
	assert(game.chase.fork>.85)
	game.scenario(674,-1)
	game.update_view(1)
	assert(game.chase.fork==0)
	game.sky_ready=true
	game.update_view(1)
	assert(game.chase.fork<-.85)
	game.scenario(3324)
	game.update_view(1)
	assert(game.chase.corridor==1)
	game.calm=true
	game.update_view(1)
	assert(game.chase.corridor==0 and game.chase.flight==0 and game.chase.fork==0)
	print("HANDLING PASS")

func swipe_to(point):
	var drag=InputEventScreenDrag.new()
	drag.index=7
	drag.position=point
	game._input(drag)

func check_links():
	game.calm=false
	for hz in [30,60,120]:
		game.scenario(480)
		game.jump(1)
		var pad=game.hud.buttons()[2]
		game.press(2,7,pad)
		swipe_to(pad+Vector2(-70,0))
		swipe_to(pad+Vector2(-145,0))
		assert(game.spinning and game.ride.trick_queue.is_empty())
		swipe_to(pad+Vector2(-145,-80))
		swipe_to(pad+Vector2(-65,-80))
		assert(game.ride.trick_queue==[2,1])
		game.release(7)
		assert(game.follow_swipe.is_empty())
		for i in hz*2:
			game._physics_process(1.0/hz)
			if game.air<=0: break
		assert(game.spins==3 and game.ride.best_line==3)
		game.scenario(480)
		game.jump()
		game.ride.aerial(game,1)
		game.ride.aerial(game,2)
		game.ride.aerial(game,3)
		assert(game.ride.trick_queue.size()==1)
		game.action(4,7)
		assert(game.ride.trick_queue.is_empty())
		for entry in [1120,2216]:
			var flank=game.Track.flank(entry)
			game.scenario(entry+36,flank)
			game.wall=true
			game.wall_time=.4
			game.height=3.55
			var brake=game.hud.buttons()[3]
			game.press(3,7,brake)
			game._physics_process(1.0/hz)
			assert(game.wall_bonus>0)
			swipe_to(brake-Vector2(90*flank,0))
			game.release(7)
			assert(game.ride.wall_sling and game.spinning and game.lane==-flank)
			for i in 2*hz:
				game._physics_process(1.0/hz)
				if game.grind: break
			assert(game.grind and game.ride.wall_catches==1 and not game.ride.wall_sling)
	for d in [268,275]:
		setup_rail(d)
		game.ride.centered_time=.45
		game.press(2,7)
		game.release(7)
		assert(game.ride.vaults==1 and game.ride.tip_launches==int(d==275))
	setup_rail(275)
	game.ride.centered_time=.5
	game.balance=.21
	assert(game.ride.vault_ready(game) and not game.ride.tip_ready(game))
	print("LINKS PASS")

func check_windway():
	var t=game.Track
	var k=t.Layout.WINDWAY
	for d in range(t.START[k],t.STOP[k]+1):
		var p=t.offset(d,k)
		if d==t.START[k] or d==t.STOP[k]: assert(p.length()<.001)
		if d>=2536 and d<=2752 and absf(p.x)<21: assert(p.y>20)
		if d in t.HURDLES: assert(absf(p.x)>9)
	for hz in [30,60,120]:
		game.scenario(2419,1)
		game.jump(1)
		game.advance_to(2422)
		assert(game.route==0)
		setup_rail(2381)
		game.lane=1
		game.side=4
		game.rail_shift=t.rail_x(game.s,false)-game.side
		game.press(2,7)
		game.release(7)
		assert(game.ride.wind_pass and game.next_exit()==k)
		for i in hz*15:
			if game.s>=2860: break
			if game.route==k:
				if game.s>2462 and game.s<2530 and game.lane> -1: game.action(0,8)
				if game.s>2550 and game.s<2600 and game.lane<0: game.action(1,8)
				if game.s>2619 and game.s<2636 and game.air<=0: game.jump()
				if game.s>2660 and game.s<2710 and game.lane<1: game.action(1,8)
			game._physics_process(1.0/hz)
		assert(game.wind_flags==3 and game.wind_taken and game.route==0 and game.s>=2860)
		assert(game.hits==0 and game.lane==-1)
	game.scenario(2421)
	assert(not game.ride.wind_pass and not game.wind_taken and game.wind_flags==0)
	print("WINDWAY PASS")

func check_hud():
	var ui=game.hud
	var original=Vector2(ui.w,ui.h)
	for size in [Vector2(1280,720),Vector2(1600,720),Vector2(1280,960)]:
		ui.w=size.x
		ui.h=size.y
		game.go_home()
		game.action(ui.hit(Vector2(180+(ui.w-1280)*.22,605+(ui.h-720)*.5)),1)
		assert(game.mode_select)
		for i in ui.PRACTICE_ORDER.size():
			var card=ui.practice_card(i)
			assert(card.end.x<ui.w and card.end.y<ui.h)
			assert(ui.hit(card.get_center())==11+ui.PRACTICE_ORDER[i])
		game.action(ui.hit(ui.practice_card(0).get_center()),1)
		assert(game.practice==5 and game.state==game.State.RUNNING)
		for id in [2,3,4,5]: assert(ui.hit(ui.buttons()[id])==id)
		game.state=game.State.FINISHED
		assert(ui.hit(size*.5)==-2)
		assert(ui.hit(ui.result_button(true).get_center())==2)
		game.action(ui.hit(ui.result_button(false).get_center()),1)
		assert(game.practice==1 and game.state==game.State.RUNNING)
		game.practice=6
		game.s=2880.4
		assert(ui.result_distance()==800)
		game.practice=12
		game.state=game.State.FINISHED
		game.action(ui.hit(ui.result_button(false).get_center()),1)
		assert(game.state==game.State.HOME and game.mode_select)
	ui.w=original.x
	ui.h=original.y
	game.begin_stage(0)
	game.best=1
	game.score=10000
	game.s=game.END-.1
	game._physics_process(1.0/60)
	assert(game.new_record and game.state==game.State.FINISHED)
	game.action(ui.hit(ui.result_button(true).get_center()),1)
	assert(game.state==game.State.RUNNING and not game.new_record)
	print("HUD PASS")

func check_highlands():
	for stage in range(9,13):
		game.begin_stage(stage)
		game.advance_to(game.LIMITS[stage])
		assert(game.state==game.State.FINISHED)
	game.scenario(5950)
	for gate in game.Track.Layout.THREADS.slice(6):
		game.lane=gate[1]
		game.advance_to(gate[0]+2)
	assert(game.tunnels_cleared==1)
	game.scenario(7940)
	for gate in game.Track.Layout.SNOW_GATES:
		game.lane=gate[1]
		game.advance_to(gate[0]+2)
	assert(game.snow_hits==3 and game.boost>0)
	for d in range(5184,game.END):
		assert(game.Track.point(d,0).distance_to(game.Track.point(d+1,0))<1.45)
	game.scenario(5760)
	game.jump()
	game.action(4,42)
	game.advance_to(5772)
	assert(game.district.stamp and game.boost>0)
	game.scenario(6540,-1)
	game.wall=true
	game.wall_time=.35
	game.wall_bonus=.3
	game.height=3.4
	game.jump()
	assert(game.district.vines==1 and game.vy>23)
	game.scenario(7980,1)
	game.district.ice=1
	game.advance_to(7993)
	assert(game.speed>60 and game.district.ice==0)
	game.scenario(8976)
	for d in game.Track.Layout.BELLS:
		game.advance_to(d)
		game.press(3,88)
		game.release(88)
		game.press(3,88)
		game.release(88)
	assert(game.district.bells==3 and game.boost>0)
	game.scenario(9480,1)
	game.advance_to(9552)
	assert(game.route==game.Track.Layout.SKYLINE)
	for gate in game.Track.Layout.NEON:
		game.lane=gate[1]
		if gate[1]==0:
			game.advance_to(gate[0]-28)
			game.press(2,71)
			game.release(71)
			game.advance_to(gate[0]-21)
			game.press(2,72)
			game.release(72)
		game.advance_to(gate[0]+1)
	assert(game.district.neon==3)
	game.advance_to(10008)
	assert(game.route==0)
	game.scenario(9730)
	game.route=game.Track.Layout.SKYLINE
	game.advance_to(9763)
	assert(game.district.neon==0)
	game.scenario(9480,-1)
	game.advance_to(9560)
	assert(game.route==0 and game.district.neon==0)
	print("DISTRICT PASS")
	print("HIGHLANDS PASS")

func check_phrases():
	var t=game.Track
	var l=t.Layout
	assert(game.ride.CORNERS.size()==t.START.size())
	game.scenario(0)
	var times=[]
	for i in l.SCORE.size():
		var row=l.SCORE[i]
		var end=l.SCORE[i+1][0] if i+1<l.SCORE.size() else t.LENGTH
		assert(row[0]<row[1] and row[1]<row[2] and row[2]<end)
		for d in t.HURDLES: assert(d<row[2] or d>=end)
		var mark=game.elapsed
		while game.s<end and game.state==game.State.RUNNING:
			if game.air<=0 and (game.upcoming<game.speed*.39 or (game.s>1318 and game.s<1330)): game.jump()
			game._physics_process(1.0/60)
		times.append(snappedf(game.elapsed-mark,.01))
	print("PHRASE TIMES ",times)
	for seconds in times: assert(seconds>=15 and seconds<=20,"Pacing drift %s"%seconds)
	# At the initial 31 m/s, 92 m is just under three seconds. Use actual
	# longitudinal samples, including the ring's curvature and vertical bends.
	var least=INF
	var at=0
	for d in range(0,t.LENGTH-91,4):
		var a=t.point(d,0)
		var b=t.point(d+92,0)
		var bend=0.0
		for j in range(4,92,4):
			bend=maxf(bend,t.point(d+j,0).distance_to(a.lerp(b,j/92.0)))
		if bend<least:
			least=bend
			at=d
	print("PHRASE SHAPE ",least," at ",at)
	assert(least>.52)
	for k in [l.MAPLE,l.FALLS,l.GLACIER]:
		for d in [t.START[k],t.STOP[k]]:
			assert(t.offset(d,k).length()<.001)
		for d in range(t.START[k],t.STOP[k]):
			assert(t.point(d,k).distance_to(t.point(d+1,k))<1.65)
		game.scenario(t.START[k]-12,l.ENTRY[k])
		game.advance_to(t.START[k]+8)
		assert(game.route==k and game.flight.visits==1)
		if k==l.MAPLE:
			game.advance_to(5314)
			game.press(3,51)
			game.advance_to(5344)
			game.release(51)
		elif k==l.FALLS:
			game.advance_to(6804)
			game.stick.y=1
			game.press(3,51)
			game.advance_to(6858)
			game.release(51)
			game.stick.y=0
		else:
			game.advance_to(8334)
			game.jump()
			game.advance_to(8366)
		assert(game.flight.finished,"Missing detour action %s"%k)
		assert(game.flight.stamp_count()==1)
		game.advance_to(t.STOP[k]+3)
		assert(game.route==0 and game.lane==l.ENTRY[k])
		game.scenario(t.START[k]-8,0)
		game.advance_to(t.START[k]+3)
		assert(game.route==0)
	game.scenario(8336,1)
	game.route=l.GLACIER
	game.advance_to(8374)
	assert(game.hits==1 and not game.on_gap and not game.flight.finished)
	game.scenario(4120)
	game.route=7
	game.advance_to(4170)
	game.lane=1
	game.advance_to(4226)
	game.jump()
	game.advance_to(4330)
	assert(game.flight.complete==1)
	game.scenario(0)
	assert(game.flight.stamp_count()==0)
	print("PHRASE PASS")
