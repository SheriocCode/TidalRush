extends SceneTree
var g
func _initialize(): call_deferred("check")
func touch(i,p,on):
	var e=InputEventScreenTouch.new()
	e.index=i
	e.position=p
	e.pressed=on
	g._input(e)
func drag(i,p):
	var e=InputEventScreenDrag.new()
	e.index=i
	e.position=p
	g._input(e)
func tap(i,p):
	touch(i,p,true)
	touch(i,p,false)
func check():
	g=preload("res://tests/fixture.gd").new()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	var b=g.hud.buttons()
	tap(1,Vector2(191,606))
	assert(g.mode_select)
	tap(1,Vector2(285,170))
	assert(g.practice==5 and g.state==g.State.RUNNING)
	g.advance_to(42)
	touch(2,b[3],true)
	touch(1,g.hud.pad()-Vector2(70,0),true)
	g.advance_to(83)
	assert(g.lane==0 and g.drift<-.7)
	touch(2,b[3],false)
	assert(g.ride.perfects==1 and g.boost>0)
	touch(1,g.hud.pad(),false)
	g.advance_to(115)
	tap(1,g.hud.pad()-Vector2(80,0))
	g.advance_to(140)
	tap(2,b[2])
	g.advance_to(182)
	assert(g.grind and g.sweet)
	touch(2,b[2],true)
	drag(2,b[2]-Vector2(90,0))
	touch(2,b[2],false)
	assert(g.ride.rail_pending and g.charge_id==-9)
	touch(1,g.hud.pad(),true)
	while g.s<211:
		drag(1,g.hud.pad()+Vector2(clampf(-g.balance*1.6-g.ride.correction*.4,-1,1)*85,0))
		g._physics_process(1.0/60)
	assert(g.grind and g.lane==-1 and not g.ride.rail_pending)
	touch(1,g.hud.pad(),false)
	tap(2,b[2])
	touch(2,b[2],true)
	drag(2,b[2]-Vector2(0,95))
	touch(2,b[2],false)
	assert(g.spinning and g.ride.spinning_axis==2)
	g.advance_to(395)
	assert(g.state==g.State.FINISHED and g.spins>0)
	tap(1,Vector2(120,78))
	assert(g.state==g.State.HOME)
	print("TOUCH DRIFT / GRIND / FLICK / PRACTICE PASS")
	quit()
