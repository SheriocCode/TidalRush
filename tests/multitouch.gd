extends SceneTree
var g
func _initialize():
	call_deferred("check")
func touch(i,p,on):
	var e=InputEventScreenTouch.new()
	e.index=i
	e.position=p
	e.pressed=on
	g._input(e)
func check():
	g=preload("res://tests/fixture.gd").new()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var b=g.hud.buttons()
	touch(0,Vector2(640,360),true)
	touch(0,Vector2(640,360),false)
	touch(1,g.hud.pad()+Vector2(-75,0),true)
	touch(2,b[2],true)
	for i in 38: g._physics_process(1.0/60)
	assert(g.side==-4 and g.charge>.59)
	touch(2,b[2],false)
	touch(1,g.hud.pad(),false)
	touch(3,g.hud.pad()+Vector2(76,0),true)
	for i in 26: g._physics_process(1.0/60)
	assert(g.side==0 and g.height>6)
	touch(4,b[4],true)
	for i in 13: g._physics_process(1.0/60)
	assert(g.air==0 and g.smash>0)
	touch(3,g.hud.pad(),false)
	touch(4,b[4],false)
	touch(0,b[5],true)
	assert(g.state==g.State.PAUSED and g.joystick==-9)
	for hz in [30,60,120]: check_links(b[2],hz)
	print("MULTITOUCH TEST PASSED")
	quit()

func check_links(button,hz):
	var dt=1.0/hz
	for mode in ["tap","hold","pause","cancel","slam","swipe"]:
		g.scenario(460)
		g.jump()
		for i in hz:
			g._physics_process(dt)
			if g.can_rejump(): break
		assert(g.can_rejump())
		touch(7,button,true)
		assert(g.landing_finger==7)
		match mode:
			"tap": touch(7,button,false)
			"pause":
				touch(7,button,false)
				g.pause_run()
				g.pause_run()
			"cancel": g.release(7,true)
			"slam": g.action(4,8)
			"swipe":
				var drag=InputEventScreenDrag.new()
				drag.index=7
				drag.position=button+Vector2(75,0)
				g._input(drag)
				touch(7,drag.position,false)
		for i in int(hz*.25): g._physics_process(dt)
		assert(g.landing_finger==-9 and g.buffered==0)
		if mode=="hold":
			assert(g.charge_id==7 and g.charge>.20 and g.air==0)
			touch(7,button,false)
			assert(g.vy>15)
		elif mode=="tap": assert(g.air>0 and g.vy>0)
		else: assert(g.air==0 and g.charge_id==-9)
	# Reversal starts with the same momentum at all three simulation rates.
	for airborne in [false,true]:
		g.scenario(460)
		if airborne: g.jump()
		g.lane=1
		for i in int(hz/10): g.ride.shift(g,dt)
		assert(g.side>1 and g.ride.slide_v>0)
		g.lane=-1
		for i in int(hz/10): g.ride.shift(g,dt)
		var marker=g.side
		g.scenario(460)
		if airborne: g.jump()
		for target in [1,-1]:
			g.lane=target
			for i in 12: g.ride.shift(g,1.0/120)
		assert(absf(marker-g.side)<.001)
	var neutral=0.0
	for aiming in [false,true]:
		g.scenario(1130,-1)
		g.grind=true
		g.height=2.8
		g.stick.y=-1 if aiming else 0
		assert(g.cross_aimed()==aiming)
		for i in int(.3*hz): g.ride.balance_step(g,dt,0)
		if aiming: assert(absf(g.balance-neutral)<.001)
		else: neutral=g.balance
