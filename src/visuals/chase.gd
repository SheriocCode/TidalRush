extends RefCounted

# Render-only state. No camera response feeds back into steering or scoring.
var surge=0.0
var load_in=0.0
var bend=0.0
var impact=0.0
var focus=Vector2(.5,.42)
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
		return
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
