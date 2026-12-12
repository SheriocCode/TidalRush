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
	print("MULTITOUCH TEST PASSED")
	quit()
