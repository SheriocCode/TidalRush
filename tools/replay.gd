extends SceneTree
var g
var f=0
var flags={}
func _initialize():
	DirAccess.make_dir_recursive_absolute("res://.build")
	g=preload("res://tests/fixture.gd").new()
	root.add_child.call_deferred(g)
func once(n):
	if flags.has(n): return false
	flags[n]=true
	return true
func snap(n):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.build/action%d.png"%n)
func _process(_delta):
	f+=1
	if f==66: g.start()
	if g.state!=g.State.RUNNING: return f>1800
	var d=g.s
	if flags.has(99):
		if d>=344 and once(91): g.stick.x=.7
		if d>356: g.stick.x=0
		if d>=393 and once(92): g.ride.aerial(g,2)
		if d>=411 and once(93): g.ride.aerial(g,1)
		if d>=428 and once(94): g.ride.aerial(g,0)
		if d>=367 and once(95): snap(367)
		return d>483 or f>1800
	if d>=40 and once(1):
		g.action(3,7)
		g.stick.x=-.7
	if d>=82 and once(2):
		g.release(7)
		g.stick.x=0
	if d>=115 and once(3): g.action(0,1)
	if d>=140 and once(4): g.jump()
	if g.grind:
		g.stick.x=clampf(-g.balance*1.65-g.ride.correction*.45,-1,1)
		if d>=185 and once(5): g.ride.rail_flick(g,1)
		if d>=220 and once(6): g.ride.rail_flick(g,-1)
	if d>=248 and once(7):
		g.stick.x=0
		g.jump(.8)
	if d>=253 and once(8): g.ride.aerial(g,1)
	if d>=271 and once(9): g.ride.aerial(g,2)
	if d>=361 and once(10):
		g.action(3,1)
		g.stick.x=.8
	if d>=403 and once(11):
		g.stick.x=0
		g.release(1)
	if d>=477 and once(12):
		g.jump()
		g.action(0,0)
	if d>=486 and once(13): g.ride.aerial(g,0)
	if d>=508 and once(14): g.ride.aerial(g,-1)
	if OS.get_cmdline_user_args().has("inspect"):
		for n in [23,66,80,97,176,192,206,261,288,389,511,547]:
			if d>=n and once(n+100): snap(n)
	if d>=575 and once(99):
		print("Ride ",g.ride.perfects," grinds ",g.ride.rail_total," spins ",g.spins," transfers ",g.transfers," score ",g.score)
		print("Draw ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		g.scenario(320,0)
	return f>1800
