extends Node3D

enum State { HOME, RUNNING, PAUSED, FINISHED, DRAFT, EVENTS }
var crisis=preload("res://src/gameplay/disaster.gd").new()
var debris=preload("res://src/visuals/disaster_view.gd").new()
const Expedition=preload("res://src/gameplay/expedition.gd")
const Rail=preload("res://src/gameplay/railway.gd")
var world_open=false
var focus_node=0
var direct=false
var stamps={}
var regional_hold=0.0
var regional_flash=0.0
var tour=null
var tour_best=0
const Track=preload("res://src/world/track.gd")
const Ride=preload("res://src/gameplay/riding.gd")
const END=Track.LENGTH
const STAGES=[0,250,600,1050,1730,0,2080,2880,3952,5184,6336,7296,8448]
const LIMITS=[END,610,1085,1380,2224,390,2880,3952,5184,6336,7296,8448,END]

# Scene and presentation
var cam=Camera3D.new()
var hud=preload("res://src/ui/hud.gd").new()
var audio=preload("res://src/audio/train_audio.gd").new()
var trails=preload("res://src/visuals/rail_trails.gd").new()
var coast_life=preload("res://src/visuals/coast_life.gd").new()
const Chase=preload("res://src/visuals/chase.gd")
var chase=Chase.new()
var camera_lift=0.0
var camera_side=0.0
var camera_bank=0.0
var camera_lead=Vector3.ZERO
var elevated=[]
const SHIFT_SPEED=28.0
var rail_shift=0.0
var harbour=preload("res://src/visuals/harbour.gd").new()
var water=ShaderMaterial.new()
var weather=preload("res://src/visuals/weather.gd").new()
var coast_paint=ShaderMaterial.new()
var shadow
var train
var fleet=preload("res://src/gameplay/fleet.gd").new()
var garage=false
var preview=0
var cars={}

func display_car(index):
	if not cars.has(index):
		var shell=preload("res://src/visuals/train.gd").new().train(index)
		cars[index]=shell.mesh
		shell.free()
	train.mesh=cars[index]
	preview=index

func garage_input(key):
	if key in [10,5]:
		display_car(fleet.model)
		garage=false
	elif key==2:
		fleet.model=preview
		audio.motor=preview
		garage=false
		persist()
	elif key in [0,1] or (key>=41 and key<=44):
		display_car((preview+(1 if key==1 else 3))%4 if key<2 else key-41)
		audio.signature(preview)
	if not garage: cam.fov=38.0
	hud.queue_redraw()
var chunks=[]
var world_groups=[]
var last_detail=-1
var last_eco=false
var branches=[null]
var items=[]
var bay=Node3D.new()
var bay_items
var station
var hurdles=Track.HURDLES
var cursor=0
var frame=0
var tick=0.0
var burst_time=0.0
var burst_word=""
var burst_title=""

# Run and practice selection
var updates=preload("res://src/services/updates.gd").new()
var state=State.HOME
var practice=0
var mode_select=false
var elapsed=0.0
var quiet=false
var calm=false
var eco=false
var best=0
var new_record=false

# Track position and branch objectives
var s=0.0
var speed=31.0
var lane=0
var side=0.0
var route=0
var wind_flags=0
var wind_taken=false
var city_spins=0
var aurora_taken=false
var rings_hit=0
var tunnel_hits=0
var tunnels_cleared=0
var bridge_taken=false
var city_taken=false
var upcoming=0.0
var sky_ready=false
var sky_done=false
var onsen_done=false
const Challenges=preload("res://src/gameplay/district_challenges.gd")
var district=Challenges.new()
const Flight=preload("res://src/gameplay/flight.gd")
const Places=preload("res://src/world/places.gd")
var flight=Flight.new()
var swift
var snow_hits=0
var spring_key=false
var sea_done=false
var on_gap=false
var gap_failed=false
var stars=0
var dropping=false
var from_line=0
var drop_at=0.0
var drop_x=0.0
var drop_y=0.0
var transfers=0

# Touch ownership and charge
var held={}
var touches={}
var origins={}
var follow_swipe={}
var pad_origin=Vector2.ZERO
var joystick=-9
var stick=Vector2.ZERO
var step_dir=0
var charge_id=-9
var charge=0.0

# Motion and contact
var ride=Ride.new()
var air=0.0
var height=0.0
var vy=0.0
var landing=0.0
var power=45.0
var boost=0.0
var drift=0.0
var drift_charge=0.0
var stun=0.0
var guard=0.0
var pounding=false
var smash=0.0
var wire=false
var grind=false
var wall=false
var wall_lock=0.0
var wall_hits=0
var wall_time=0.0
var wall_bonus=0.0
var manual=false
var balance=0.0
var sweet=false

# Tricks and scoring
var spin_left=0.0
var spin_duration=0.0
var spinning=false
var buffered=0.0
const REJUMP=.16
var landing_finger=-9
var precharge=0.0
var roll_sign=1
var spins=0
var peak=0
var hits=0
var perfect=0
var score=0
var chain=0
var combo_time=0.0
var cue=""
var flash=0.0
var trick_count=0
var trick_best=0
var last_trick=""
var last_points=0
var trick_time=0.0
var pickup_flash=0.0

func _ready():
	setup_environment()
	setup_course()
	add_child(updates)
	setup_interface()
	weather.materials=[weather.environment.sky.sky_material,coast_paint,water,train.material_override,harbour.moving,coast_life.material]
	add_child(audio)
	show_depot()

func setup_environment():
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=preload("res://src/visuals/sky.gd").new()
	# Keep distant scenery in its authored palette. Storms use local meshes.
	env.fog_enabled=false
	var world=WorldEnvironment.new()
	weather.environment=env
	world.environment=env
	add_child(world)
	cam.far=Track.FAR_PLANE
	add_child(cam)

func show_depot():
	# Use the actual train, bay and sky on the title screen.
	var saved=s
	s=650.0
	update_view(1)
	var forward=(Track.point(s+3,0)-Track.point(s-3,0)).normalized()
	var right=forward.cross(Vector3.UP).normalized()
	var center=Track.point(s,0,0,1.68)
	cam.fov=38.0
	cam.position=center-forward*8.8+right*6.8+Vector3.UP*2.3
	cam.look_at(center-right*3.6-forward*1.9+Vector3.UP*.25)
	cam.rotation.z=-.045
	s=saved

func setup_course():
	add_child(bay)
	coast_paint.shader=preload("res://assets/shaders/cel.gdshader")
	coast_paint.set_shader_parameter("lift_axis",Track.point(8186,0,1)-Track.point(8186,0))
	coast_paint.set_shader_parameter("wash_origin",Track.point(4520,0))
	coast_paint.set_shader_parameter("wash_forward",Vector3(-sin(4520.0/Track.R),0,-cos(4520.0/Track.R)))
	var c=preload("res://src/world/coast.gd").new()
	shadow=MeshInstance3D.new()
	var patch=PlaneMesh.new()
	patch.size=Vector2(13.8,13.8)
	shadow.mesh=patch
	var shadow_ink=ShaderMaterial.new()
	shadow_ink.shader=preload("res://assets/shaders/contact.gdshader")
	shadow.material_override=shadow_ink
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)
	train=preload("res://src/visuals/train.gd").new().train()
	cars[0]=train.mesh
	var cab_paint=ShaderMaterial.new()
	cab_paint.shader=preload("res://assets/shaders/cab.gdshader")
	train.material_override=cab_paint
	add_child(train)
	add_child(debris)
	add_child(trails)
	bay.add_child(coast_life)
	bay.add_child(harbour)
	c.box(-Track.R,-8.1,0,6100,.1,6100,"1fc4d9")
	var sea=c.finish()
	water.shader=preload("res://assets/shaders/water.gdshader")
	sea.material_override=water
	bay.add_child(sea)
	var cache=load(Track.CACHE) if not OS.get_cmdline_user_args().has("uncached") and ResourceLoader.exists(Track.CACHE) else null
	if cache and cache.get_item_name(1)!=Track.CACHE_VERSION: cache=null
	for upper in [false,true]:
		var rail=c.elevated_rail(upper)
		rail.material_override=coast_paint
		elevated.append(rail)
		bay.add_child(rail)
	for i in range(Track.CHUNKS):
		var m
		if cache:
			m=MeshInstance3D.new()
			m.mesh=cache.get_item_mesh(i+1)
		else:
			m=c.segment(i*Track.CHUNK_LENGTH)
		m.material_override=coast_paint
		m.visible=false
		chunks.append(m)
		bay.add_child(m)
		if (i+1)%Track.GROUP_SIZE==0:
			var group
			if cache:
				group=MeshInstance3D.new()
				group.mesh=cache.get_item_mesh(Track.WORLD_BASE+world_groups.size()+1)
			else: group=c.world_batch.finish()
			group.material_override=coast_paint
			world_groups.append(group)
			bay.add_child(group)
	# Attach the signs after loading so baked and procedural courses match.
	var signs=preload("res://src/world/coast.gd").new()
	for run in Track.RUNS:
		var end_m=run[1]
		bay.add_child(signs.launch_signs(end_m))
	for k in range(1,Track.START.size()):
		var bridge
		if cache:
			bridge=MeshInstance3D.new()
			bridge.mesh=cache.get_item_mesh(Track.BRANCH_BASE+k)
		else: bridge=c.branch(k)
		bridge.material_override=coast_paint
		bridge.visible=false
		bay.add_child(bridge)
		branches.append(bridge)
	# The open rail sections are trick surfaces. Hurdles use separate gameplay nodes.
	swift=c.swift()
	add_child(swift)
	var templates=[c.token(0),c.token(1)]
	for d in Track.HURDLES:
		for l in [-1,0,1]: place(templates,1,l,d)
	for entry in Track.PICKUPS:
		place(templates,0,entry[1],entry[0],entry[2])
	for m in templates: m.free()
	items.sort_custom(func(a,b): return a[0]<b[0])
	bay_items=items

func _exit_tree():
	Track.atlas=null

func select_course(key):
	if key==(Track.atlas.key if Track.atlas else 0): return
	if station:
		station.free()
		station=null
	bay.visible=key==0
	weather.environment.sky.sky_material.set_shader_parameter("disaster",maxi(0,-key))
	last_detail=-1
	if key==0:
		Track.atlas=null
		items=bay_items
		hurdles=Track.HURDLES
		return
	Track.atlas=preload("res://src/world/atlas.gd").new(key,departure(),arrival())
	station=preload("res://src/world/station_course.gd").new().build()
	add_child(station)
	items=[]
	hurdles=Track.atlas.hurdles
	var c=preload("res://src/world/coast.gd").new()
	var templates=[c.token(0),c.token(1)]
	for d in hurdles:
		for l in [-1,0,1]: place(templates,1,l,d)
	for i in 5:
		var d=departure()+88+i*188
		if key<0:
			d=departure()+[76,376,684,864,936][i]
			if key in [-8,-9] and i>1: continue
		place(templates,0,[0,-1,1,0,-1][i],d)
	for m in templates: m.free()
	items.sort_custom(func(a,b): return a[0]<b[0])

func setup_interface():
	var layer=CanvasLayer.new()
	add_child(layer)
	hud.g=self
	layer.add_child(hud)
	var save=ConfigFile.new()
	save.load("user://record.cfg")
	fleet.model=clampi(int(save.get_value("game","car",0)),0,3)
	display_car(fleet.model)
	audio.motor=fleet.model
	best=save.get_value("game","best14",0)
	crisis.best=save.get_value("game","express_best",0)
	tour_best=save.get_value("game","tour3",0)
	var saved_stamps=save.get_value("game","destinations",{})
	if saved_stamps is Dictionary: stamps=saved_stamps
	quiet=save.get_value("game","quiet",false)
	calm=save.get_value("game","calm",false)
	eco=save.get_value("game","eco",false)
	weather.mode=clampi(int(save.get_value("game","weather",0)),0,weather.NAMES.size()-1)
	apply_settings()

func place(t,k,l,d,line=0):
	if d>=1336 and d<=1352: return
	var m=t[k].duplicate()
	(station if station else bay).add_child(m)
	m.position=Track.point(d,line,4*l)
	m.rotation.y=0 if station else d/Track.R
	m.visible=false
	items.append([d,l,k,m,false,line])

func play(i):
	audio.play(i)

func apply_settings():
	AudioServer.set_bus_mute(0,quiet)
	Engine.max_fps=30 if eco else 60
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if eco else Viewport.MSAA_2X

func persist():
	var save=ConfigFile.new()
	save.load("user://record.cfg")
	save.set_value("game","express_best",crisis.best)
	save.set_value("game","car",fleet.model)
	save.set_value("game","best14",best)
	save.set_value("game","tour3",tour_best)
	save.set_value("game","destinations",stamps)
	save.set_value("game","calm",calm)
	save.set_value("game","quiet",quiet)
	save.set_value("game","eco",eco)
	save.set_value("game","weather",weather.mode)
	save.save("user://record.cfg")

func start():
	debris.clear_view(self)
	audio.danger=0.0
	audio.rupture_player.stop()
	audio.warning_player.stop()
	regional_hold=0
	regional_flash=0
	fleet.reset()
	new_record=false
	burst_time=0
	trails.reset()
	chase=Chase.new()
	camera_lift=0.0
	camera_lead=Vector3.ZERO
	camera_bank=0.0
	camera_side=0.0
	ride=Ride.new()
	reset_motion()
	held.clear()
	touches.clear()
	origins.clear()
	follow_swipe.clear()
	cursor=0
	spin_left=0
	spinning=false
	buffered=0
	landing=0
	spins=0
	peak=0
	hits=0
	perfect=0
	elapsed=0
	upcoming=534
	get_viewport().disable_3d=false
	audio.pause_all(false)
	s=0
	speed=31
	lane=0
	side=0
	air=0
	power=45
	boost=0
	stun=0
	drift=0
	score=0
	chain=0
	flash=0
	state=State.RUNNING
	for a in items:
		a[4]=false
		a[3].visible=false
	play(3)

func clear_rejump():
	landing_finger=-9
	precharge=0.0
	buffered=0.0

func pause_run():
	clear_rejump()
	ride.reset_inputs()
	joystick=-9
	stick=Vector2.ZERO
	step_dir=0
	charge_id=-9
	charge=0
	state=State.PAUSED if state==State.RUNNING else State.RUNNING
	audio.pause_all(state==State.PAUSED)
	hud.queue_redraw()
	held.clear()
	touches.clear()
	origins.clear()
	follow_swipe.clear()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state==State.RUNNING: pause_run()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if garage: garage_input(10)
		elif state==State.DRAFT: action(5,-1)
		elif state==State.EVENTS: go_home()
		elif state in [State.RUNNING,State.PAUSED]: pause_run()
		elif state in [State.FINISHED,State.DRAFT] or mode_select: go_home()
		else: get_tree().quit()

func world_mode():
	return direct or tour!=null

func departure():
	if crisis.active: return crisis.SPANS[practice][0]
	return Rail.NODES[practice].track[0] if world_mode() else STAGES[practice]

func arrival():
	if crisis.active: return crisis.SPANS[practice][1]
	return Rail.NODES[practice].track[1] if world_mode() else LIMITS[practice]

func world_map():
	world_open=true
	focus_node=tour.stage()
	hud.queue_redraw()

func world_action(key):
	if key in [10,5]:
		if key==10 or tour.leg==0: go_home()
		else: world_open=false
	elif key>=50 and key<59:
		var index=key-50
		focus_node=Rail.COLUMNS[floori(index/3.0)][index%3]
		if focus_node in tour.routes: tour.side=tour.routes.find(focus_node)
	elif key in [0,1,31,32]:
		tour.side=int(key in [1,32])
		focus_node=tour.stage()
	elif key in [2,60] and focus_node in tour.routes:
		world_open=false
	elif key==64 and tour.leg==0 and focus_node in crisis.ORDER:
		launch_event(crisis.ORDER.find(focus_node))
	elif key==61 and tour.leg==0:
		tour=null
		world_open=false
		direct=true
		begin_stage(focus_node)
	elif key==62 and tour.leg==0:
		open_tour(randi_range(100000,999999))
		world_map()
	hud.queue_redraw()

func open_tour(number):
	direct=false
	world_open=false
	tour=Expedition.new(number)
	show_draft()

func show_draft():
	state=State.DRAFT
	get_viewport().disable_3d=true
	audio.pause_motion(true)
	hud.queue_redraw()

func event_menu():
	go_home()
	state=State.EVENTS
	get_viewport().disable_3d=true
	hud.queue_redraw()

func launch_event(i):
	crisis.active=true
	crisis.series=i==4
	crisis.index=0 if crisis.series else i
	crisis.total=0
	if crisis.series:
		open_tour(randi_range(100000,999999))
	else:
		tour=null
		world_open=false
		direct=true
		begin_stage(crisis.ORDER[i])

func next_event():
	if crisis.index>=3:
		event_menu()
		return
	crisis.index+=1
	if crisis.index<3:
		tour.results.append([crisis.stage,score])
		tour.leg=crisis.index
		tour.deal()
		show_draft()
	else:
		begin_stage(crisis.ORDER[3])

func action(key,id):
	if state==State.EVENTS:
		if key in [10,5]: go_home()
		elif key>=71 and key<=75: launch_event(key-71)
		return
	if state==State.HOME and key==70:
		event_menu()
		return
	if state==State.FINISHED and crisis.active:
		if key in [10,5]: event_menu()
		elif key==2:
			if crisis.lost: begin_stage(practice)
			elif crisis.series and crisis.index<3: next_event()
			elif crisis.series: launch_event(4)
			else: launch_event(crisis.index)
		elif key==21: event_menu()
		return
	if state==State.DRAFT and crisis.series:
		if key in [10,5]: event_menu()
		elif key in [33,34,35]:
			tour.choose(key-33)
			begin_stage(crisis.ORDER[crisis.index])
		return
	if state==State.HOME and garage:
		garage_input(key)
		return
	if state==State.HOME and not mode_select and key==40:
		garage=true
		cam.fov=46.0
		hud.queue_redraw()
		return
	if state==State.HOME and not mode_select and key==30:
		open_tour(randi_range(100000,999999))
		world_map()
		return
	if state==State.DRAFT:
		if world_open:
			world_action(key)
			return
		if key in [10,5]: world_map()
		elif key in [31,32,0,1]:
			tour.side=int(key in [32,1])
			hud.queue_redraw()
		elif key in [33,34,35]:
			tour.choose(key-33)
			begin_stage(tour.stage())
		return
	if state==State.FINISHED and tour!=null:
		if key in [10,5]: go_home()
		elif key==2: open_tour(randi_range(100000,999999))
		elif key==21: open_tour(tour.ticket)
		return
	if state==State.FINISHED and key==21:
		if direct:
			open_tour(randi_range(100000,999999))
			world_map()
			return
		var next=hud.next_practice()
		if next!=0: begin_stage(next)
		else:
			go_home()
			mode_select=true
			hud.queue_redraw()
		return
	if state==State.HOME and not mode_select and key==20:
		weather.mode=(weather.mode+1)%weather.NAMES.size()
		weather.sample_at(0)
		persist()
		hud.queue_redraw()
		return
	if state==State.HOME and key==17 and not mode_select:
		updates.activate()
		return
	if state!=State.RUNNING:
		if key==10:
			go_home()
			return
		if state==State.HOME and key==11:
			mode_select=true
			hud.queue_redraw()
			return
		if state==State.HOME and key>=12:
			begin_stage(key-11)
			return
		if state==State.PAUSED:
			match key:
				6: quiet=not quiet
				7: calm=not calm
				8: eco=not eco
				9: begin_stage(practice)
				_: pause_run()
			if key in [6,7,8]:
				apply_settings()
				persist()
				hud.queue_redraw()
		else: begin_stage(practice)
		return
	match key:
		0,1:
			var target=clampi(lane+key*2-1,-1,1)
			if key==(1 if route==7 else 0) and air>0 and can_drop():
				leave_bridge()
				return
			if target==lane: return
			if route!=0 and (air<=0 or route>=5) and (s-Track.START[route]<40 or Track.STOP[route]-s<52): return
			ride.approach_turn=0
			ride.wall_return=false
			lane=target
			ride.buzz(self,8 if air>0 else 11)
			play(3)
		2:
			if ride.vault(self): return
			if air<=0: jump()
			else: ride.aerial(self,0)
		3:
			if held.is_empty() and s>=9000 and s<=9220: district.chime(self)
			if held.is_empty() and ride.landing_prompt(self):
				ride.landing_tap=ride.TOUCHDOWN
			held[id]=true
		4:
			if air>0:
				if dropping and s-drop_at<14: return
				ride.edge_time=0
				ride.approach_turn=0
				clear_rejump()
				pounding=true
				ride.trick_queue.clear()
				follow_swipe.clear()
				spinning=false
				spin_left=0
				vy=-44
				play(2)
			elif tour!=null and tour.fire(self): return
			elif power>=35 and boost<=0:
				power-=35
				boost=1.65
				popup("FULL THROTTLE")
				play(5)
		5: pause_run()

func begin_stage(which):
	start()
	if tour!=null: tour.reset_leg()
	practice=which
	crisis.reset(which)
	select_course((-which if crisis.active else which) if world_mode() else 0)
	if crisis.series: tour.contract.shield=false
	s=float(departure())
	if which==2:
		sky_ready=true
		power=100
	while cursor<items.size() and items[cursor][0]<s: cursor+=1
	sync_gate()
	update_view(1)

func sync_gate():
	ride.scan(self)
	upcoming=999
	for d in hurdles:
		if d>s:
			upcoming=d-s
			break

func go_home():
	crisis.active=false
	crisis.series=false
	crisis.reset(0)
	direct=false
	world_open=false
	if garage: garage_input(10)
	tour=null
	select_course(0)
	start()
	state=State.HOME
	audio.pause_motion(true)
	show_depot()
	mode_select=false
	hud.queue_redraw()

func can_drop():
	if station: return false
	if route not in [1,2,3,5,7]: return false
	var mid=(Track.START[route]+Track.STOP[route])*.5
	return s>=mid+6 and s<=mid+57 and Track.offset(s,route).y>8

func leave_bridge():
	if not can_drop() or air<=0 or pounding: return
	var p=Track.offset(s,route)
	dropping=true
	from_line=route
	drop_at=s
	drop_x=p.x+side
	drop_y=p.y
	route=0
	side=drop_x
	lane=1 if from_line==7 else -1
	height+=p.y
	air=(vy+sqrt(vy*vy+62*height))/31
	sync_gate()
	combo_time=maxf(combo_time,2.5)
	popup("DIVE!")
	play(6)

# Reuse the same descending intersection for trick timing and the HUD.
func rail_contact_time():
	if air<=0 or pounding or route!=0 or lane*Track.flank(s)>0: return INF
	var rail=2.8 if lane!=0 else 5.78
	var t=ride.touchdown(self,rail)
	if t==INF or t<=0 or not Track.pipe(s+t*speed,lane==0): return INF
	# A last-tick lane change cannot catch a rail across the whole track.
	if absf(side-lane*4.0)>1.4+24*t: return INF
	if Track.pipe(s+t*speed,true):
		var shift=Track.rail_x(s+t*speed,lane==0)-lane*4.0
		if absf(shift-rail_shift)>1.5+SHIFT_SPEED*t: return INF
	return t

func landing_target():
	var t=ride.touchdown(self,0)
	var level=0.0
	var x=lane*4.0
	var contact=rail_contact_time()
	if contact<INF:
		level=2.8 if lane!=0 else 5.78
		t=contact
	var d=s+speed*t
	if level>0 and Track.pipe(d,true): x=Track.rail_x(d,lane==0)
	if route==0 and Track.deck(s)>=0:
		x=clampf(side+ride.slide_v*.075+ride.steer(self)*10*maxf(0,t-.075),-4.42,4.42)
		if Track.deck(d)<0: x=roundf(x/4.0)*4
	return Vector3(d,x,level)

func trick(name_text,base):
	if name_text!=last_trick and combo_time>0: trick_count=mini(5,trick_count+1)
	else: trick_count=1
	trick_best=maxi(trick_best,trick_count)
	last_trick=name_text
	var previous=ride.style.rank
	var value=ride.style.award(name_text,base)
	if ride.style.rank>previous: ride.buzz(self,12+ride.style.rank*2)
	last_points=int(value*(1+.25*(trick_count-1)))
	trick_time=1.18
	return last_points

func reset_flight():
	dropping=false
	practice=0
	transfers=0
	from_line=0
	trick_count=0
	trick_best=0
	last_trick=""
	trick_time=0
	pickup_flash=0
	guard=0
	mode_select=false


func reset_motion():
	clear_rejump()
	city_spins=0
	wind_flags=0
	wind_taken=false
	rings_hit=0
	tunnel_hits=0
	tunnels_cleared=0
	aurora_taken=false
	city_taken=false
	bridge_taken=false
	wall_lock=0
	wall_hits=0
	wall_time=0
	wall_bonus=0
	rail_shift=0.0
	reset_flight()
	route=0
	sky_ready=false
	sky_done=false
	sea_done=false
	spring_key=false
	onsen_done=false
	snow_hits=0
	district=Challenges.new()
	flight=Flight.new()
	charge_id=-9
	charge=0
	joystick=-9
	stick=Vector2.ZERO
	step_dir=0
	height=0
	vy=0
	pounding=false
	smash=0
	grind=false
	wire=false
	wall=false
	manual=false
	balance=0
	combo_time=0
	drift_charge=0
	on_gap=false
	gap_failed=false
	stars=0
	sweet=false
	

func cross_open():
	return grind and held.is_empty() and Track.pipe(s,true) and Track.pipe_end(s)-s>speed*1.5

func cross_aimed():
	return cross_open() and (stick.y<-.54 or Input.is_key_pressed(KEY_W))

func can_rejump():
	return air>0 and air<=REJUMP and vy<0 and not pounding and not dropping and not on_gap and stun<=0 and rail_contact_time()==INF

func jump(force=0.0,vaulting=false,wall_flick=false):
	clear_rejump()
	ride.landing_tap=0
	ride.wall_sling=false
	ride.takeoff_surface="wall" if wall else "wire" if grind and wire else "pipe" if grind else ""
	ride.wall_return=false
	ride.cross_request=false
	ride.edge_time=0
	ride.approach_turn=0
	ride.queued_turn=0
	if wall:
		wall_lock=.65
		var flank=Track.flank(s)
		var aim=ride.steer(self)*flank if not wall_flick else -1.0
		lane=-flank if aim<-.48 else 0
		if aim>.48 and not held.is_empty():
			# Rebound into the next wall band. A released DRIFT never reattaches.
			lane=flank
			ride.wall_return=true
			force=0.0
		else: force=maxf(force,.6)
		if wall_time>.15:
			var clean=wall_bonus>0
			reward("WALL LINK" if clean else "WALL KICK",480 if clean else 180)
			boost=maxf(boost,.65 if clean else .24)
			ride.launch=.55
			ride.buzz(self,22)
	elif grind and not vaulting and not held.is_empty() and Track.pipe(s,false):
		lane=Track.flank(s)
		wall_lock=.45
	elif not vaulting and cross_aimed():
		ride.cross_request=true
		lane=-Track.flank(s) if wire else 0
		force=maxf(.58,force)
	elif route==0 and Track.crest(s) and height<=0:
		force=1.0
		reward("RIDGE AIR",320)
		ride.launch=.62
		ride.buzz(self,19)
	vy=14.2+force*7.6
	air=ride.touchdown(self,0)
	if wall and wall_bonus>0 and not ride.wall_return: district.spring(self)
	grind=false
	wire=false
	wall=false
	manual=false
	pounding=false
	spinning=false
	spin_left=0
	buffered=0
	if stick.x*(1 if route==7 else -1)>.38 and can_drop(): leave_bridge()
	play(1)

func press(k,id,origin=null):
	if origin!=null and state==State.RUNNING and k in [2,3]: origins[id]=origin
	if state==State.RUNNING and k==2: follow_swipe.clear()
	if state==State.RUNNING and k==2 and ride.edge_time>0 and ride.vault(self): return
	if state==State.RUNNING and k==2 and air>0:
		if landing_finger==-9 and can_rejump():
			landing_finger=id
			precharge=0.0
			buffered=0
		ride.touch_trick[id]=origins.get(id,hud.buttons()[2])
		return
	if state==State.RUNNING and k==2 and air<=0:
		if charge_id==-9:
			charge_id=id
			charge=0
	else: action(k,id)

func release(id,cancel=false):
	if id==joystick:
		joystick=-9
		stick=Vector2.ZERO
		step_dir=0
	if charge_id==id:
		charge_id=-9
		if state==State.RUNNING and not cancel and not ride.vault(self) and air<=0:
			if charge_level()==3: impact("バッ!","MAX JUMP")
			jump(clampf((charge-.1)/.5,0,1))
		charge=0
	if ride.touch_trick.has(id):
		if landing_finger==id:
			landing_finger=-9
			if not cancel and state==State.RUNNING and can_rejump(): buffered=REJUMP+.04
			else: precharge=0.0
		elif not cancel and state==State.RUNNING and air>0: ride.aerial(self,0)
		ride.touch_trick.erase(id)
	if held.has(id):
		if cancel: ride.landing_tap=0
		held.erase(id)
		if held.is_empty(): ride.release(self,cancel or state!=State.RUNNING)
	touches.erase(id)
	origins.erase(id)
	follow_swipe.erase(id)

func steer_to(p,id):
	var center=pad_origin if id==joystick else hud.pad()
	stick=((p-center)/89).limit_length()
	# Re-arm only after returning to center or reversing direction.
	var dir=step_dir
	if absf(stick.x)>.38: dir=1 if stick.x>0 else -1
	elif absf(stick.x)<.23 or stick.x*step_dir<0: dir=0
	if (route!=0 or Track.deck(s)<0) and not grind and not manual and (held.is_empty() or air>0) and dir!=0 and dir!=step_dir: action(1 if dir>0 else 0,id)
	step_dir=dir

# A straight swipe fires once. Track the furthest point so reversing direction
# needs the same travel on a large phone as on a short stroke.
func continue_swipe(id,p):
	if air<=0 or pounding: return
	var stroke=follow_swipe[id]
	var delta=p-stroke[0]
	var last_dir=stroke[1]
	if last_dir!=Vector2.ZERO and delta.dot(last_dir)>0:
		stroke[0]+=last_dir*delta.dot(last_dir)
		delta=p-stroke[0]
	if delta.length_squared()<62*62: return
	var axis=ride.gesture(delta)
	if axis==4 or delta.normalized().dot(last_dir)>.57: return
	ride.aerial(self,axis)
	follow_swipe[id]=[p,delta.normalized()]

func _input(e):
	if e is InputEventKey and not e.echo:
		if state==State.HOME and e.pressed and e.keycode==KEY_G and not mode_select:
			action(40,-1)
			return
		if state==State.DRAFT and e.pressed and e.keycode in [KEY_1,KEY_2,KEY_3]:
			action(33+[KEY_1,KEY_2,KEY_3].find(e.keycode),-1)
			return
		if state==State.RUNNING and e.pressed and e.keycode in [KEY_Q,KEY_E,KEY_F,KEY_R,KEY_B]:
			var x=-1 if e.keycode==KEY_Q else 1
			if grind: ride.rail_flick(self,x)
			else: ride.aerial(self,3 if e.keycode==KEY_R else -2 if e.keycode==KEY_B else 2 if e.keycode==KEY_F else x)
			return
		if state==State.RUNNING and e.pressed and e.keycode in [KEY_LEFT,KEY_RIGHT] and (grind or manual or ride.braking): return
		var k=[KEY_LEFT,KEY_RIGHT,KEY_SPACE,KEY_SHIFT,KEY_UP,KEY_ESCAPE,KEY_DOWN].find(e.keycode)
		if k>=0:
			if e.pressed: press(4 if k==6 else k,-20-k)
			else: release(-20-k)
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		var id=e.index if e is InputEventScreenTouch else -1
		var cancel=e is InputEventScreenTouch and e.canceled
		if e.pressed and not cancel:
			var k=hud.hit(e.position)
			if state==State.RUNNING and joystick==-9 and hud.in_pad(e.position):
				pad_origin=hud.pad() if e.position.distance_to(hud.pad())<146 else e.position
				joystick=id
				steer_to(e.position,id)
			elif k==-2: return
			elif k>=0 or state!=State.RUNNING: press(k,id,e.position)
			else: touches[id]=e.position
		else: release(id,cancel)
	if e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id=e.index if e is InputEventScreenDrag else -1
		if id==joystick:
			steer_to(e.position,id)
		elif follow_swipe.has(id):
			continue_swipe(id,e.position)
		elif ride.touch_trick.has(id):
			var v=e.position-ride.touch_trick[id]
			if v.length()>54:
				if id==landing_finger: clear_rejump()
				ride.touch_trick.erase(id)
				if grind and absf(v.x)>absf(v.y): ride.rail_flick(self,1 if v.x>0 else -1)
				elif air<=0: return
				else:
					var axis=ride.gesture(v)
					if axis==4: action(4,id)
					else:
						ride.aerial(self,axis)
						follow_swipe[id]=[e.position,v.normalized()]
		elif wall and held.has(id) and origins.has(id) and (origins[id].x-e.position.x)*Track.flank(s)>72 and absf(e.position.y-origins[id].y)<62:
			# Swipe away from either wall to roll across to the opposite pipe.
			var away=-Track.flank(s)
			release(id)
			ride.wall_kick(self)
			follow_swipe[id]=[e.position,Vector2(away,0)]
		elif held.has(id) and air<=0 and origins.has(id) and origins[id].y-e.position.y>72 and absf(e.position.x-origins[id].x)<origins[id].y-e.position.y:
			release(id)
			jump(.25)
			follow_swipe[id]=[e.position,Vector2.ZERO]
		elif id==charge_id and grind and origins.has(id) and absf(e.position.x-origins[id].x)>56 and absf(e.position.x-origins[id].x)>absf(e.position.y-origins[id].y):
			charge_id=-9
			charge=0
			ride.rail_flick(self,1 if e.position.x>origins[id].x else -1)
		elif touches.has(id):
			var v=e.position-touches[id]
			if v.length_squared()>34*34:
				if grind and absf(v.x)>absf(v.y): ride.rail_flick(self,signi(int(v.x)))
				elif air>0 and v.y< -absf(v.x): ride.aerial(self,2)
				elif air>0 and absf(v.x)>absf(v.y) and e.position.x>hud.w*.5: ride.aerial(self,signi(int(v.x)))
				else: action((1 if v.x>0 else 0) if abs(v.x)>abs(v.y) else (2 if v.y<0 else 4),id)
				touches.erase(id)

# One vibration per threshold crossing, independent of frame rate.
const CHARGE_STEPS=[.10,.35,.60]
const CHARGE_PULSES=[12,21,36]

func charge_level():
	for i in range(CHARGE_STEPS.size()-1,-1,-1):
		if charge+.00001>=CHARGE_STEPS[i]: return i+1
	return 0

func advance_charge(dt):
	if charge_id==-9 or air>0: return
	var previous=charge_level()
	charge=minf(.6,charge+dt)
	var level=charge_level()
	if level>previous: ride.buzz(self,CHARGE_PULSES[level-1])

func ride_wall(dt):
	wall_lock=maxf(0,wall_lock-dt)
	wall_bonus=maxf(0,wall_bonus-dt)
	if not wall: return
	var run=Track.section(s)
	if run.is_empty() or side*run[2]<2.6 or held.is_empty():
		wall=false
		wall_lock=.38
		air=sqrt(2*height/31.0)
		vy=0
		return
	wall_time+=dt
	var axis=-stick.y
	if Input.is_key_pressed(KEY_W): axis=1
	if Input.is_key_pressed(KEY_S): axis=-1
	if absf(axis)>.16: height=clampf(height+axis*dt*5.4,1.25,3.8)
	var d=s-run[0]
	var gate=floori(d/48)
	if d>=gate*48+36 and d-speed*dt<gate*48+36 and absf(height-Track.gate_height(gate))<=.58:
		wall_hits+=1
		wall_bonus=.52
		power=minf(100,power+9)
		reward("WALL BEAT",260)
		ride.buzz(self,14)

func update_air(dt):
	advance_charge(dt)
	if landing_finger!=-9: precharge=minf(REJUMP,precharge+dt)
	smash=maxf(0,smash-dt)
	if grind and (not Track.pipe(s,wire) or (absf(side)>1.4 if wire else side*Track.flank(s)>-2.6)):
		if not Track.pipe(s,wire): ride.leave_edge(self)
		ride.rail_pending=false
		ride.queued_turn=0
		grind=false
		wire=false
		air=.44
		vy=0
	ride_wall(dt)
	if air<=0: return
	var prev=height
	var gravity=ride.gravity(self)
	ride.air_trim=lerpf(ride.air_trim,(gravity-31)/11.0 if vy<=0 else 0.0,1-exp(-dt*10))
	vy-=(gravity if vy<=0 else 31.0)*dt
	height+=vy*dt
	air=maxf(.001,ride.touchdown(self,0))
	if route==0 and Track.pipe(s,false) and not pounding:
		if Track.pipe(s,true) and prev>=5.78 and height<=5.78 and absf(side)<1.5 and absf(side+rail_shift-Track.rail_x(s,true))<1.6:
			grind=true
			wire=true
			height=5.78
			sweet=absf(side)<.42 and absf(vy)<11
			reward("WIRE  x3" if sweet else "WIRE",450 if sweet else 150)
		elif prev>=2.8 and height<=2.8 and side*Track.flank(s)<-2.6 and (not Track.pipe(s,true) or absf(side+rail_shift-Track.rail_x(s,false))<1.6):
			wire=false
			grind=true
			height=2.8
			sweet=absf(absf(side)-4)<.42 and absf(vy)<8
			reward("SWEET  x3" if sweet else "GRIND",300 if sweet else 100)
		if route==0 and wall_lock<=0 and side*Track.flank(s)>2.6 and height>=2.35 and height<=3.85 and not held.is_empty():
			wall_time=0
			wall_bonus=0
			ride.buzz(self,16)
			wall=true
			height=2.6
			reward("WALL RIDE",250)
	if height<=0 or grind or wall:
		if dropping:
			dropping=false
			transfers+=1
			guard=.44
			reward("SKY LINK",650)
		if not grind and not wall: height=0
		ride.contact_speed=maxf(0,-vy)
		air=0
		vy=0
		landing=.22
		if pounding:
			smash=.35
			if not on_gap: fleet.slam(self)
			if s>=1800 and s<=1880:
				spring_key=true
				reward("ONSEN KEY",600)
			elif not district.pound(self): popup("SMASH")
		fleet.used=false
		ride.land(self)
		pounding=false
		spinning=false
		spin_left=0
		play(2)
		follow_swipe.clear()
		# Only the original, still-held finger may become a ground charge.
		if not grind and not wall and not on_gap and stun<=0 and charge_id==-9:
			if landing_finger!=-9 and ride.touch_trick.has(landing_finger):
				charge_id=landing_finger
				ride.touch_trick.erase(charge_id)
				charge=precharge
				if charge_level()>0: ride.buzz(self,CHARGE_PULSES[0])
			elif buffered>0: jump(clampf((precharge-.1)/.5,0,1))
		clear_rejump()

func wind_entry():
	return route==0 and ride.wind_pass and s<Track.START[Track.Layout.WINDWAY]

func junctions(prev):
	var plaza=Track.deck(prev)
	if route==0 and plaza>=0 and prev<plaza+47 and s>=plaza+47 and air<=0 and absf(side-Track.kicker(plaza))<1.6:
		jump(1)
		ride.takeoffs+=1
		vy=24.5
		air=vy*2/31
		ride.launch=.54
		reward("KICKER",180)
	if power>=99.99 and not dropping: sky_ready=true
	if route!=0 and s-Track.START[route]<40 and (air<=0 or route>=5):
		lane=Track.Layout.ENTRY[route]
	if route!=0 and Track.STOP[route]-s<52:
		lane=Track.merge_lane(route)
	if route!=0 and s>=Track.STOP[route]:
		route=5 if route==6 else 0
		popup("REJOIN")
	for k in range(1,Track.START.size()):
		if station and k not in Track.atlas.lines: continue
		var d=Track.START[k]
		if prev>=d or s<d: continue
		if k>=Track.Layout.MAPLE and route==0 and not dropping and side*Track.Layout.ENTRY[k]>2.0:
			lane=Track.Layout.ENTRY[k]
			route=k
			flight.enter(self)
		elif k==1 and side<-2:
			lane=-1
			sea_done=true
			route=1
			reward("BAY LINK",300)
		elif k in [2,3] and sky_ready and side<-2 and height>1.0:
			route=k
			lane=-1
			sky_ready=false
			sky_done=true
			power=0
			reward("PRISM  x2",500)
		elif k==4 and spring_key and side>2:
			lane=1
			route=4
			onsen_done=true
			reward("ONSEN",1200)
		elif k==5 and route==0 and side< -2:
			route=5
			lane=-1
			city_taken=true
			city_spins=spins
			reward("PORT LINK",350)
		elif k==6 and route==5 and spins>city_spins and side>2 and height>1.0 and not pounding:
			route=6
			lane=1
			aurora_taken=true
			reward("AURORA",460)
		elif k==7 and route==0 and side>2:
			route=7
			lane=1
			bridge_taken=true
			reward("OCEAN EXPRESS",420)
		elif k==Track.Layout.SKYLINE and route==0 and side>2 and height>1 and not pounding:
			route=k
			lane=1
			district.skyline=true
			reward("TWIN SPIRES",630)
		elif k==Track.Layout.WINDWAY and route==0 and ride.wind_pass and side>2 and height>1 and not pounding:
			route=k
			lane=1
			wind_taken=true
			reward("WIND LINK",540)
	if route==Track.Layout.WINDWAY:
		for gate in Track.Layout.WIND_FLAGS:
			if prev>=gate[0] or s<gate[0] or absf(side-4*gate[1])>1.45: continue
			var matched=(height>1.25 and not pounding) if gate[2] else air<=0
			if matched:
				wind_flags+=1
				reward("WIND SWEEP" if wind_flags==3 else "WIND FLAG",900 if wind_flags==3 else 240)
				boost=maxf(boost,1.25 if wind_flags==3 else .38)
				ride.buzz(self,25 if wind_flags==3 else 10)
	if route==6:
		for gate in Track.Layout.RINGS:
			if prev<gate[0] and s>=gate[0] and absf(side-gate[1]*4)<1.55 and height>1.25 and not pounding:
				rings_hit+=1
				ride.buzz(self,19)
				boost=maxf(boost,.55)
				reward("TRIPLE SKY" if rings_hit==3 else "SKY RING",800 if rings_hit==3 else 260)
	if not station and route==0 and s>=3296 and s<6336:
		for span in Track.Layout.GALLERIES:
			if prev<span[0] and s>=span[0]: tunnel_hits=0
		for gate in Track.Layout.THREADS:
			if prev<gate[0] and s>=gate[0] and air<=0 and absf(side-4*gate[1])<1.32:
				tunnel_hits+=1
				if tunnel_hits==3:
					tunnels_cleared+=1
					boost=maxf(boost,.88)
					ride.buzz(self,22)
					reward("TUNNEL RUN",640)
				else:
					ride.buzz(self,9)
					reward("THREAD",130)
	if not crisis.active: flight.advance(self,prev)
	var ice_gap=route==Track.Layout.GLACIER and s>=Track.Layout.GAP_IN and s<Track.Layout.GAP_OUT
	if ice_gap or (s>=1336 and s<1352):
		if not on_gap: gap_failed=false
		on_gap=true
		if height<.1 and not gap_failed:
			gap_failed=true
			if tour!=null and tour.contract.protect(self):
				height=1.5
				air=.65
				vy=10
				return
			hits+=1
			chain=0
			stun=.9
			popup("RECOVERY")
	elif on_gap:
		on_gap=false
		if not gap_failed:
			if route==Track.Layout.GLACIER: flight.glide(self)
			else: reward("GAP CLEAR",350)
	if route==0 and s>=7992 and prev<=8152:
		for gate in Track.Layout.SNOW_GATES:
			if prev<gate[0] and s>=gate[0] and air<=0 and absf(side-4*gate[1])<1.45:
				snow_hits+=1
				boost=maxf(boost,1.25 if snow_hits==3 else .38)
				reward("SNOW SWEEP" if snow_hits==3 else "SLALOM",900 if snow_hits==3 else 200)
				if district.ice>0:
					district.ice-=1
					speed=62
					boost=maxf(boost,1.4)
					reward("ICE BURST",400)
				ride.buzz(self,24 if snow_hits==3 else 11)
	if s>=9544: district.cross(self,prev)
	flight.visit(self)
	stars=int(sea_done)+int(sky_done)+int(onsen_done or (rings_hit==3 and bridge_taken))

# Distance scales with pace. The HUD never advertises a locked or unreachable exit.
func next_exit():
	if dropping or wall or on_gap: return 0
	var limit=clampf(speed*2.35,78,145)
	for k in range(1,Track.START.size()):
		if station and k not in Track.atlas.lines: continue
		var d=Track.START[k]
		if s>=d or d>arrival() or d-s>limit: continue
		if k==6:
			if route!=5 or spins<=city_spins: continue
		elif route!=0: continue
		if k in [2,3] and not sky_ready: continue
		if k==3 and s<1352: continue
		if k==4 and not spring_key: continue
		if k==Track.Layout.WINDWAY and not wind_entry(): continue
		return k
	return 0

func next_thread():
	if station: return -1
	if route!=0 or dropping: return -1
	var gates=Track.Layout.THREADS
	for i in gates.size():
		var gap=gates[i][0]-s
		if gap<=0: continue
		if gap>clampf(speed*1.65,56,98): return -1
		return i
	return -1

func interchange_hint():
	if route==0:
		if station: return ""
		var target_gate=next_thread()
		if target_gate>=0:
			var gate=Track.Layout.THREADS[target_gate]
			return "穿隧    /    %s轨    %d m"%[["左","中","右"][gate[1]+1],ceili(gate[0]-s)]
		if s>=2880 and s<3000: return "直行进隧道" if next_exit()==5 else "前方立交   /   高架或穿廊"
		if s>=3980 and s<4056: return "直行走崖岸" if next_exit()==7 else "前方立交   /   大桥或崖岸"
		if Track.crest(s) and air<=0: return "中线起跳接粉轨"
		if Track.pipe(s,true) and not grind: return ("左墙" if Track.flank(s)<0 else "右墙")+"   /   跳起按住漂移"
	elif route==5 and s<3260:
		if spins<=city_spins: return "跳起做特技并落地   /   解锁极光线"
		if next_exit()==6:
			if 3260-s<speed*.55 and air<=0: return "右轨现在起跳！"
			return "直行留在高架"
		return "极光线已解锁   /   右轨起跳    %d m"%ceili(3260-s)
	elif route==6:
		for gate in Track.Layout.RINGS:
			var gap=gate[0]-s
			if gap<=0: continue
			var dir=["左","中","右"][gate[1]+1]
			return "%s轨起跳！"%dir if gap<speed*.56 and air<=0 else "%s轨跳环  %d m    /    %d OF 3"%[dir,ceili(gap),rings_hit]
		return "极光线   /   命中 %d OF 3   /   回到高架"%rings_hit
	elif route in [5,7]:
		if station: return ""
		var mid=(Track.START[route]+Track.STOP[route])*.5
		if mid-60<s and s<=mid+57: return ("向左" if route==5 else "向右")+"起跳回主线   /   直行留在桥上" if can_drop() else "前方立交   /   准备跳回主线"
	return ""

func route_hint():
	if crisis.active:
		if crisis.stage in [8,9]: return ""
		if crisis.age>=0 or crisis.notice_time>0: return crisis.warning(self)
	var flight_hint=flight.hint(self)
	if flight_hint!="": return flight_hint
	if s>=5184:
		var task=district.hint(self)
		if task!="": return task
	if route==4: return "温泉星标已收集   /   右轨汇入风车岭"
	if s>=7908 and s<8152 and not wall and not grind:
		for gate in Track.Layout.SNOW_GATES:
			if gate[0]>s: return "雪旗   /   %s轨贴地  %d m   /   %d OF 3"%[["左","中","右"][gate[1]+1],ceili(gate[0]-s),snow_hits]
	if s>=5184 and Track.deck(s)>=0 and s<Track.deck(s)+47 and air<=0:
		return "跳台   /   靠右起跳"
	if not station and s>=5890 and s<5952: return "入山隧道   /   左、右、中连续切轨"
	if route==Track.Layout.WINDWAY:
		for gate in Track.Layout.WIND_FLAGS:
			var gap=gate[0]-s
			if gap<=0: continue
			var task="中轨起跳" if gate[2] else "左轨贴地" if gate[1]<0 else "右轨贴地"
			if gate[2] and gap<speed*.56 and air<=0: task="中轨现在跳！"
			return "%s   /   %d m    /    风旗 %d OF 3"%[task,ceili(gap),wind_flags]
		return "风旗 %d OF 3    /    右弯后汇入主线"%wind_flags
	if route==0 and not wall and s>=2216 and s<2420:
		if grind: return "轨尾弹射   /   空中靠右进风切空廊"
		if wind_entry(): return "右轨腾空进空廊   /   中左轨留主线"
		if s<2370: return "磨轨至轨尾弹射   /   解锁风切空廊"
	if s>=2880 and not wall and not dropping and not grind:
		var guidance=interchange_hint()
		if guidance!="": return guidance
	if wall:
		var run=Track.section(s)
		if run.is_empty(): return ""
		var d=s-run[0]
		var step=maxi(0,ceili((d-36)/48.0))
		var next=step*48+36
		if next>=run[1]-run[0] or wall_bonus>0:
			return "漂移上划接粉轨   /   向场内划接青轨" if s>1120 else "漂移向左划接青轨"
		return ("摇杆上推" if step%2==0 else "摇杆下拉")+"   /   绿区 %d m   /   跳跃蹬墙"%ceili(next-d)
	if air>0 and not pounding and not dropping and air>.42 and ride.takeoff_surface=="" and Track.deck(s)<0 and not Track.pipe(s,false) and not on_gap and not sky_ready and upcoming>speed*1.2:
		if absf(ride.air_trim)>.2: return "延长滑翔" if ride.air_trim<0 else "加速下降"
		if practice==5 or practice==6: return "上推延长腾空   /   下拉提前着地"
	if s>=2120 and s<2752 and not grind:
		if Track.crest(s) and air<=0: return "坡顶起跳！   /   中线直上粉轨"
		if s<2216 or (s>2448 and s<2536): return "坡顶跳跃   /   "+("左侧" if s<2216 else "右侧")+"跳起按漂移贴墙"
		if Track.pipe(s,true): return "跳起按漂移贴"+("左墙" if s<2400 else "右墙")+"   /   上下拨动控高"
	var deck=Track.deck(s)
	if route==0 and deck>=0 and not dropping:
		if s<deck+47 and air==0: return "自由滑行   /   "+("向右对准跳台  >>" if Track.kicker(deck)>0 else "<<  向左对准跳台")
		if air>0: return "横滑侧翻    /    上滑空翻"
	if dropping: return "空中切轨    /    瞄准落点"
	if can_drop(): return "跳起向右拨回主线" if route==7 else "跳起向左拨回主线"
	if route in [1,2,3]:
		var mid=(Track.START[route]+Track.STOP[route])*.5
		if mid-42<s and s<mid+6: return "前方交叉    /    准备跳回主线"
	if s>99 and s<162 and not grind and air==0:
		if side> -2: return "拨向左轨    /    准备磨轨"
		return "轻点跳跃    /    上蓝轨" if s>=156-speed*.51 else "对准蓝轨"
	if ride.edge_time>0: return "点跳跃  /  弹射离轨"
	if s>263 and s<320: return "直行留在主线"
	for d in [680,1400]:
		if sky_ready and d-s>0 and d-s<85 and not (s>=1270 and s<1352):
			return "左轨现在起跳！" if d-s<speed*.55 and air<=0 else "直行留在主线"
	if grind and s<1270: return ""
	if s>1050 and s<1160: return "左跳青轨   /   中蓄粉轨   /   右跳按漂移贴墙"
	if s>=165 and s<252 and not grind: return "右轨跳起按漂移贴墙   /   上下控高"
	if s>=1270 and s<1336 and air<=0:
		if 5<1336-s and 1336-s<speed*.76-16: return "现在起跳！"
		return "断轨   /   跳跃    %d m"%int(1336-s)
	if s>=1756 and s<1880 and not spring_key: return "橙色机关   /   跳起后下滑砸地"
	if spring_key and s>=1800 and s<1920: return "右轨   /   温泉出口"
	return ""


func impact(word,title):
	burst_word=word
	burst_title=title
	burst_time=.48

func popup(t):
	match t:
		"COUNTER EXIT": impact("ズバッ!",t)
		"PERFECT EXIT": impact("ギュン!",t)
		"WALL CATCH": impact("ガチッ!",t)
		"TIP LAUNCH","RAIL LAUNCH": impact("ビュン!",t)
		"IMPACT": impact("ガン!",t)
		"SMASH!","BREAK!","MAPLE SEAL": impact("ドン!",t)
		"VINE SLING","CANOPY DOUBLE": impact("ピョン!",t)
		"ICE BURST": impact("シュッ!",t)
		"CLOCK CHORUS": impact("カーン!",t)
		"LIGHT SPEED": impact("キラッ!",t)
	cue=t
	flash=.74

func reward(t,points):
	if t=="":
		pickup_flash=.19
		power=minf(100,power+15)
		play(4)
		return
	if chain==0: ride.style.clear_line()
	points=trick(t,points)
	fleet.event(self,t)
	chain+=1
	peak=maxi(peak,chain)
	combo_time=2.5
	var earned=points*mini(chain,10)*Track.multiplier(route)
	if tour!=null: earned*=tour.score_event(self,t)
	score+=earned
	ride.style.account(earned)
	last_points=earned
	power=minf(100,power+4)
	if world_mode() and Rail.trigger(self,t): regional_flash=1.5
	popup(t)
	play([0,4,5,6][chain%4])

func curve():
	return clampf((Track.road(s+15)+Track.road(s-15)-2*Track.road(s))*.32,-1,1)

func _physics_process(dt):
	if state!=State.RUNNING: return
	if crisis.active and not calm: dt*=crisis.tempo()
	elapsed+=dt
	regional_flash=maxf(0,regional_flash-dt)
	if chain<=0: regional_hold=0
	if regional_hold>0:
		regional_hold=maxf(0,regional_hold-dt)
		combo_time=maxf(combo_time,regional_hold)
	ride.style.tick(dt,chain)
	guard=maxf(0,guard-dt)
	trick_time=maxf(0,trick_time-dt)
	pickup_flash=maxf(0,pickup_flash-dt)
	if chain==0:
		trick_count=0
		last_trick=""
		trick_time=0
	buffered=maxf(0,buffered-dt)
	spin_left=maxf(0,spin_left-dt)
	ride.tick_air(self)
	boost=maxf(0,boost-dt)
	stun=maxf(0,stun-dt)
	landing=maxf(0,landing-dt)
	fleet.tick(self,dt)
	update_air(dt)
	ride.landing_tap=maxf(0,ride.landing_tap-dt)
	rail_shift=move_toward(rail_shift,rail_destination(),dt*SHIFT_SPEED)
	flash=maxf(0,flash-dt)
	if dropping:
		var u=smoothstep(0,27,s-drop_at)
		side=lerpf(drop_x,float(lane*4),u)
	else: ride.shift(self,dt)
	ride.step(self,dt)
	if tour!=null: tour.tick(self,dt)
	ride.propulsion(self,dt)
	var prev=s
	s+=speed*dt
	junctions(prev)
	# Keep the HUD and the next touch on the same sample.
	if ride.braking and ride.target!=0: ride.distance=absf(ride.target)-s
	upcoming=999
	for barrier in hurdles:
		if route==0 and barrier>s:
			upcoming=barrier-s
			break
	var obstacle_resolved=false
	while cursor<items.size() and items[cursor][0]<=s:
		var a=items[cursor]
		cursor+=1
		if not a[4]:
			a[4]=true
			a[3].visible=false
			if a[5]!=route: continue
			if absf(side-a[1]*4)<(2.1 if a[2] else 1.8):
				if a[2]==0:
					if height<2.4 or grind or wall: reward("",0)
				elif obstacle_resolved: continue
				elif guard>0: reward("LINK BREAK",450)
				elif smash>0 or pounding: reward("SMASH!",400)
				elif boost>0: reward("BREAK!",300)
				elif absf(vy)<3.3 and height>2:
					perfect+=1
					reward("PERFECT!",500)
				elif height>1.15 and height<1.72:
					reward("SKIM",540)
					ride.message("贴顶飞跃")
					ride.buzz(self,22)
					boost=maxf(boost,.36)
				elif height>1.15: reward("AIR CLEAR",250)
				elif stun<=0 and tour!=null and tour.contract.protect(self):
					pass
				elif stun<=0:
					hits+=1
					stun=.86
					chain=0
					popup("IMPACT")
					play(2)
					if not calm and OS.has_feature("mobile"): Input.vibrate_handheld(45)
				if a[2]==1: obstacle_resolved=true
	if crisis.active: crisis.tick(self,dt)
	if s>=arrival() or crisis.lost:
		state=State.FINISHED
		audio.pause_motion(true)
		held.clear()
		if crisis.active:
			audio.danger=0
			if not crisis.lost:
				crisis.total+=score
				if crisis.series and crisis.index==3:
					crisis.best=maxi(crisis.best,crisis.total)
					persist()
			play(2 if crisis.lost else 6)
			hud.queue_redraw()
			return
		if world_mode() and Rail.done(self):
			var key=Rail.NODES[practice].id
			if not stamps.has(key):
				stamps[key]=true
				persist()
		if tour!=null:
			tour.settle(self)
			if tour.leg<Rail.COLUMNS.size():
				show_draft()
				world_map()
				return
			new_record=tour.total>tour_best
			tour_best=maxi(tour_best,tour.total)
			persist()
		elif practice==0:
			new_record=score>best
			best=maxi(score,best)
			persist()
		play(6)

# Project the rotating cab's half-extents onto the track normal.
func cab_extent(axis):
	var b=train.basis
	return absf(axis.dot(b.x))*1.65+absf(axis.dot(b.y))*1.61+absf(axis.dot(b.z))*3.92

# The lane selects the destination. Travel sideways only while clear of
# the lower guardrail or wall, then return along the exit's open runout.
func rail_destination():
	if route!=0 or s<1020: return 0.0
	if grind and Track.pipe(s,true):
		return Track.rail_x(s,wire)-side
	if air<=0: return 0.0
	var eta=rail_contact_time()
	if eta==INF or not Track.pipe(s+eta*speed,true): return 0.0
	if lane==0:
		return Track.rail_x(maxf(s,Track.section(s+eta*speed)[0]),true)*smoothstep(2.2,5.78,height)
	return (Track.rail_x(s+eta*speed,false)-lane*4)*smoothstep(1.0,2.8,height)

# Orthographic projection of a box is a hexagon. Test the three pairs of
# parallel edges in the receiver shader. A vertical edge adds no constraint.
func edge_test(edge,a,b):
	var n=Vector2(-edge.y,edge.x)
	if n.length_squared()<.000001: return Vector3.ZERO
	var span=absf(n.dot(a))+absf(n.dot(b))
	return Vector3(n.x,n.y,0)/maxf(span,.00001)

func footprint(frame,right,tangent):
	var a=Vector2(right.dot(frame.x),-tangent.dot(frame.x))*1.49
	var b=Vector2(right.dot(frame.y),-tangent.dot(frame.y))*1.38
	var c=Vector2(right.dot(frame.z),-tangent.dot(frame.z))*3.53
	return Basis(edge_test(a,b,c),edge_test(b,a,c),edge_test(c,a,b)).transposed()

func update_shadow(center,tangent,right,yaw,cover):
	# Clip to the current deck, including the narrow throat of each branch.
	var width=6.05
	var track_x=0.0
	if route!=0:
		var departing=s-Track.START[route]<40
		var merging=Track.STOP[route]-s<=40
		if departing or merging:
			width=1.78
			track_x=4*(Track.Layout.ENTRY[route] if departing else Track.merge_lane(route))
		else: width=5.78
	var offset=(Track.point(s,route,track_x)-center).dot(right)
	shadow.visible=not on_gap and not dropping and absf(offset)<width+1.0 and not crisis.broken(s,route)
	if not shadow.visible: return
	shadow.position=center+Vector3.UP*.154
	shadow.rotation=Vector3(asin(tangent.y),yaw,0)
	var sun=Vector3(.46,0,1).normalized()
	var tail=Vector2(right.dot(sun),-tangent.dot(sun))
	var paint=shadow.material_override
	paint.set_shader_parameter("footprint",footprint(train.basis,right,tangent))
	paint.set_shader_parameter("cast_to",tail*minf(2.48,1.36+height*.38))
	paint.set_shader_parameter("bounds",Vector2(offset-width,offset+width))
	paint.set_shader_parameter("contact",1.0-smoothstep(.1,2.4,height))
	paint.set_shader_parameter("daylight",(1.0-.73*cover)*(1.-.64*weather.current.y-.4*weather.current.z))

func update_view(dt):
	weather.sample_at(0 if state==State.HOME else s,crisis.stage)
	var y=height
	if crisis.broken(s,route) and crisis.fault:
		y-=2.6*sin(PI*(s-4512)/16)
	if on_gap and gap_failed and stun>0:
		y=-2.6*sin(PI*((s-Track.Layout.GAP_IN)/20 if route==Track.Layout.GLACIER else (s-1336)/16))
	var x=Track.point(s,route,side)
	var tangent=(Track.point(s+3,route)-Track.point(s-3,route)).normalized()
	if grind and wire and s>2160:
		tangent=(Track.point(s+2,0,Track.rail_x(s+2,true))-Track.point(s-2,0,Track.rail_x(s-2,true))).normalized()
	var yaw=atan2(-tangent.x,-tangent.z)
	var blend=1.0
	if dropping:
		blend=smoothstep(0,21,s-drop_at)
		var initial=(Track.point(drop_at+3,from_line)-Track.point(drop_at-3,from_line)).normalized()
		tangent=initial.lerp(tangent,blend).normalized()
		yaw=atan2(-tangent.x,-tangent.z)
	
	var yaw_offset=-drift*.94-ride.slide_v*.008
	var jump_squat=charge*.27
	var settle=ride.compress if not calm else 0.0
	var hop=.16*sin(ride.hop*PI/.12)
	var bank=ride.roll
	var tilt=asin(tangent.y)-ride.air_trim*.14+clampf(vy*.011,-.21,.22)+ride.pitch_load
	var turn=ride.rail_rot
	var half_turn=0.0
	if spin_left>0:
		var p=1-spin_left/spin_duration
		var angle=TAU*(p-sin(TAU*p)*.095)*roll_sign
		match absi(ride.spinning_axis):
			0: turn+=angle
			1: bank+=angle
			2: tilt+=angle
			3: half_turn=angle*.5
	var suspension=absf(ride.roll)*.22+hop-jump_squat-settle
	if manual: suspension+=absf(ride.pitch_load)*2.76
	var pivot=Vector3.UP*1.52
	train.rotation=Vector3(tilt,yaw+yaw_offset+turn,bank)
	# Fold the final half turn into the stance in exactly the same local frame.
	if ride.switch_stance or half_turn!=0:
		train.rotate_object_local(Vector3.UP,half_turn+(PI if ride.switch_stance else 0.0))
	var right=tangent.cross(Vector3.UP).normalized()
	var transfer=rail_destination() if grind else rail_shift
	var extent=cab_extent(right)
	# Reserve one uninterrupted sweep through a spin, including the half-turn
	# where the car is narrow again for only a few frames.
	if spin_left>0 and ride.spinning_axis in [0,3]:
		var phase=spin_left/spin_duration
		var envelope=smoothstep(0,.20,minf(phase,1.0-phase))
		extent=maxf(extent,lerpf(1.65,4.37,envelope))
	var run=Track.section(s,12)
	if route==0 and not run.is_empty() and height<5.5 and transfer*run[2]<=0:
		# Shift the model inwards as it turns broadside, without changing lane input.
		var proximity=smoothstep(run[0]-12,run[0]-5,s)*(1.0-smoothstep(run[1]+5,run[1]+12,s))
		var spacing=right.dot(Track.point(s,0,1)-Track.point(s,0))
		var limit=5.9-(extent+.12)/maxf(.7,spacing)
		var inset=maxf(0,side*run[2]-limit)*proximity*run[2]
		x-=right*inset*spacing
	if transfer!=0:
		var displacement=Track.point(s,route,side+transfer)-Track.point(s,route,side)
		x+=displacement
	train.position=x+Vector3.UP*(y+.042+suspension)+pivot-train.basis*pivot
	var cover=0.0
	if route==0 and not station:
		for span in Track.Layout.GALLERIES:
			cover=maxf(cover,smoothstep(span[0]-4,span[0]+3,s)*(1-smoothstep(span[1]-3,span[1]+4,s)))
	update_shadow(x,tangent,right,yaw,cover)
	var fan_angle=0.0 if calm or eco else tick*2.7
	train.material_override.set_shader_parameter("fan",Vector2.from_angle(fan_angle))
	train.material_override.set_shader_parameter("service",route+1)
	train.material_override.set_shader_parameter("cover",cover)
	train.material_override.set_shader_parameter("charge_steps",float(charge_level()))
	train.material_override.set_shader_parameter("brake",1.0 if ride.braking else 0.0)
	train.material_override.set_shader_parameter("thrust",1.0 if boost>0 else 0.0)
	trails.follow(self,dt)
	var shake=0.0 if calm else sin(tick*74)*stun*.115
	if crisis.active and not calm:
		shake+=sin(crisis.clock*37)*(.035*crisis.pressure+.14*crisis.impact+.075*crisis.thunder)
	var support=.74 if grind or wall else .42
	if air>0 and vy<0:
		var contact=rail_contact_time()
		if contact<.26: support=lerpf(.74,.42,smoothstep(0,.26,contact))
	var follow=y*support
	var pitch=-5.84+y*.07-clampf(tangent.y*4.0,0,1.9)
	if dropping:
		follow=y-minf(1.8,maxf(0,y-drop_y)*.38)
		pitch=-5.84-minf(height*.19,4.2)*blend
	# Dampen the height change as a pipe, wire or wall lets go.
	camera_lift=lerpf(camera_lift,follow,1-exp(-dt*(9 if calm else 15)))
	var road_target=Track.point(s+clampf(speed*.79,26,47),route)
	var road=(road_target-Track.point(s,route)).normalized()
	chase.sample(self,dt,tangent,right,road)
	var pace=chase.pace
	var target_side=(side+transfer)*(1.0 if dropping else .82)
	camera_side=lerpf(camera_side,target_side,1-exp(-dt*(24 if calm else 13)))
	camera_side=clampf(camera_side,target_side-.85,target_side+.85)
	var eye=Track.point(s,route,camera_side+shake,7.05+camera_lift-chase.impact*1.75)
	var angle=absf(drift)
	var lookahead=18.0+pace*11.0
	if not calm: lookahead+=minf(9,height*.85)+angle*4
	var lead=(Track.point(s+lookahead,route)-Track.point(s,route)).normalized()
	if dropping: lead=tangent
	elif not calm:
		# Look through the corner and over crests, without following trick rotation.
		var horizon=Track.point(s+lookahead*1.65,route)-Track.point(s,route)
		lead=lead.lerp(horizon.normalized(),.24*pace+.15*angle).normalized()
	if camera_lead==Vector3.ZERO or dt>=.5: camera_lead=lead
	camera_lead=camera_lead.lerp(lead,1-exp(-dt*12)).normalized()
	var kick=chase.surge
	var arm=13.65+chase.flight*1.45-chase.corridor*.95+angle*1.15+kick*.84-chase.load_in*.34
	if not calm: arm+=minf(1.7,height*.15)
	if not calm: arm-=pace*.64
	cam.position=eye-tangent*arm+right*(.28 if calm else 1.0)*ride.camera_shift
	cam.position.y-=angle*.64+kick*.34+chase.corridor*.65-chase.flight*.54
	cam.position-=right*chase.bend*.46
	if not calm: cam.position.y-=pace*.32
	var preview=5.0 if calm else 6.5+pace*2.0
	var look=eye+camera_lead*preview+tangent*(14.0-preview)+Vector3.UP*(pitch-angle*.55)-right*((side+transfer)*.27+ride.camera_shift*.28)
	look+=right*(chase.bend*.88+chase.fork*1.45)-Vector3.UP*chase.flight*.58
	var hero=crisis.focus_weight() if crisis.active and not calm else 0.0
	if hero>0:
		# Arc around the cab while keeping the landing in view.
		var clearance=1-.57*smoothstep(0,3.5,crisis.focus_side*camera_side)
		var arc=right*crisis.focus_side*hero*clearance
		cam.position+=arc*4.6+Vector3.UP*hero*1.3-tangent*hero*2.5
		look-=arc*3.4+Vector3.UP*hero*.75
	if burst_time>.31 and not calm and burst_title in ["IMPACT","SMASH!","BREAK!"]:
		var t=.48-burst_time
		cam.position+=right*sin(t*112.0)*.15*(1.0-t/.17)
	cam.look_at(look)
	var bank_goal=clampf(drift*.059+ride.slide_v*.00065+clampf(ride.yaw_v*.002,-.014,.014),-.075,.075)
	camera_bank=lerpf(camera_bank,bank_goal,1-exp(-dt*11))
	if not calm: cam.rotation.z+=camera_bank+shake*.16
	var view_run=Track.section(s,55)
	var wide=0.0 if view_run.is_empty() else smoothstep(view_run[0]-55,view_run[0],s)*(1.0-smoothstep(view_run[1],view_run[1]+40,s))
	var lens=51.0+chase.corridor*3.2+chase.flight*1.6+wide*4.0+clampf((speed-33)*.29,-2,7)+angle*2+kick*5.4-chase.load_in*2.2
	if crisis.active and not calm:
		lens+=crisis.pressure*4+hero*7
	elif not calm:
		var phrase=Track.Layout.phrase(s)
		var approach=smoothstep(phrase[0],phrase[1],s)*(1-smoothstep(phrase[1]-28,phrase[1]+10,s))
		lens+=3.4*Track.Layout.accent(s)-1.8*approach
	if dropping: lens=maxf(lens,59)
	var lens_goal=clampf(lens,50,54) if calm else clampf(lens,48,68)
	cam.fov=lerpf(cam.fov,lens_goal,1-exp(-dt*(13 if kick>.45 else 8)))
	if not calm: chase.project_road(cam,road_target,dt)
	# Only sub-pixel detail is culled by race distance. Let the frustum handle
	# road, wall, buildings, landmarks and every available branch.
	if crisis.active: debris.sample(self,crisis)
	flight.position_swift(self)
	var cell=floori(s/Track.CHUNK_LENGTH)
	if not station and (cell!=last_detail or eco!=last_eco):
		last_detail=cell
		last_eco=eco
		for i in chunks.size():
			var show=Track.detail_visible(cell*Track.CHUNK_LENGTH,i,eco)
			if chunks[i].visible!=show: chunks[i].visible=show
	for k in range(1,Track.START.size()):
		var enabled=k>=Track.Layout.MAPLE or (dropping and k==from_line) or k in [1,5,6,7,Track.Layout.WINDWAY,Track.Layout.SKYLINE] or route==k or (sky_ready and k in [2,3]) or (k==4 and spring_key)
		branches[k].visible=enabled
	for i in range(cursor,items.size()):
		var a=items[i]
		var show=a[5]==0 or branches[a[5]].visible
		a[3].visible=show
		if show and a[2]==0 and a[0]-s<400: a[3].rotation.y=(0 if station else a[0]/Track.R)+sin(tick*4+a[0]*.03)*.73

func _process(dt):
	frame+=1
	if state in [State.PAUSED,State.DRAFT,State.EVENTS]: return
	if crisis.active and not calm: dt*=crisis.tempo()
	tick+=dt
	harbour.sample_motion(dt,eco,calm)
	coast_life.sample_motion(harbour.clock,eco,calm)
	if not eco and not calm:
		coast_life.material.set_shader_parameter("cab",train.global_position if state==State.RUNNING else Vector3(0,-500,0))
	water.set_shader_parameter("clock",harbour.clock)
	coast_paint.set_shader_parameter("local_time",0.0 if calm or eco else fmod(harbour.clock,240.0))
	water.set_shader_parameter("economy",eco)
	if state==State.HOME:
		if frame%3==0: hud.queue_redraw()
		return
	if crisis.active and state==State.RUNNING:
		audio.danger=.2+.8*maxf(crisis.edge,crisis.pressure)
	if state==State.RUNNING: audio.mix_track(dt, drift, grind, wall, speed, air, ride.style.rank, boost, not station and route==0 and Track.Layout.covered(s), balance, ride.bend_load, ride.counter_ready)
	# Hold just the rendered scene for the contact frame. Physics and input stay live.
	var hold=ride.exit_hold>0 or (burst_time>.446 and burst_title=="IMPACT")
	if calm or not hold or state!=State.RUNNING or dt>=.033: update_view(dt)
	ride.exit_hold=maxf(0,ride.exit_hold-dt)
	burst_time=maxf(0,burst_time-dt)
	hud.queue_redraw()
