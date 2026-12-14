extends RefCounted

# Render-only state. No camera response feeds back into steering or scoring.
var surge=0.0
var load_in=0.0
var bend=0.0
var impact=0.0
var focus=Vector2(.5,.42)
var flight=0.0
var corridor=0.0
var fork=0.0
var pace=0.0

func sample(g,dt,tangent,right,road):
	var snap=dt>=.5
	pace=smoothstep(32.0,58.0,g.speed)
	var push=maxf(g.ride.launch,.42 if g.boost>0 else 0.0)
	var preload_turn=g.ride.torque if g.ride.braking else 0.0
	var lateral=clampf(road.dot(right)*3.5,-1,1)
	var compression=maxf(0,g.ride.compress)
	if g.calm:
		surge=0
		load_in=0
		bend=0
		impact=0
		flight=0
		corridor=0
		fork=0
		return
	var open_air=smoothstep(.25,5.2,g.height) if g.air>0 and not g.dropping else 0.0
	var confined=0.0
	if g.route==0 and not g.Track.atlas:
		for span in g.Track.Layout.GALLERIES:
			var enter=smoothstep(span[0]-g.speed*.75,span[0],g.s)
			confined=maxf(confined,enter*(1.0-smoothstep(span[1],span[1]+22,g.s)))
	var branch=g.next_exit()
	var bias=0.0
	if branch!=0:
		var side=g.Track.Layout.ENTRY[branch]
		var approach=1.0-smoothstep(0,1.55,(g.Track.START[branch]-g.s)/maxf(1,g.speed))
		bias=side*approach*clampf(.38+g.side*side*.155,0,1)
	var follow=1.0 if snap else 1-exp(-dt*7)
	flight=lerpf(flight,open_air,follow)
	corridor=lerpf(corridor,confined,follow)
	fork=lerpf(fork,bias,follow)
	# Build tension during braking, release the lens before the boom catches up.
	surge=lerpf(surge,push,1.0 if snap else 1-exp(-dt*(23 if push>surge else 7)))
	load_in=lerpf(load_in,preload_turn,1.0 if snap else 1-exp(-dt*9))
	bend=lerpf(bend,lateral if road.dot(tangent)>.5 else 0.0,1.0 if snap else 1-exp(-dt*6))
	impact=lerpf(impact,compression,1.0 if snap else 1-exp(-dt*18))

func project_road(cam,point,dt):
	var size=cam.get_viewport().get_visible_rect().size
	if size.x<=0 or size.y<=0 or cam.is_position_behind(point): return
	var aim=cam.unproject_position(point)/size
	aim.x=clampf(aim.x,.34,.66)
	aim.y=clampf(aim.y,.28,.52)
	focus=focus.lerp(aim,1.0 if dt>=.5 else 1-exp(-dt*9))
