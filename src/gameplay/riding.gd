extends RefCounted

# Signed release distances. Negative means a left turn. Calibrated from
# the change in horizontal track tangent over 22 m on each side of the apex.
const CORNERS=[
	preload("res://src/world/track.gd").CORNERS,
	[404,-523],[820,-948,1060],[1494,-1627],[-2028,2116],
	[3099,3212,-3403,3572,-3746,3832],[],
	[-4132,-4234,4320,4666,4792],[-2504,2792],[-9622,9750],[5344],[],[]]
const PERFECT=5.4
const GOOD=12.0
const LEAD=44.0
const GRACE=.72
var target=0
var distance=999.0
var direction=0
var consumed=0
var braking=false
var latched=false
var loaded=0.0
var torque=0.0
var bend_load=0.0
var exit_hold=0.0
var rail_distance=0.0
var contact_angle=0.0
var yaw=0.0
var yaw_v=0.0
var correction=0.0
var danger=0.0
var rail_time=0.0
var rail_turn=0.0
var rail_dir=1
var rail_rot=0.0
var rail_base=0.0
var rail_pending=false
var spinning_axis=0
var trick_queue=[]
var moves=[]
var feedback=""
var feedback_t=0.0
var perfects=0
var rail_total=0.0
var rail_gold=0.0
var best_line=0
var style=preload("res://src/gameplay/style_meter.gd").new()
var switch_stance=false
var nose=false
var pitch_load=0.0
var continuous_points=0.0
var cross_request=false
var compress=0.0
var contact_speed=0.0
var rebound=0.0
var last_speed=31.0
var roll=0.0
var camera_shift=0.0
var hop=0.0
var tap=0.0
var launch=0.0
var slide_v=0.0
var takeoffs=0
var pulse=false
var turn_in=false
var catch_time=0.0
var counter_ready=false
var counters=0
var air_trim=0.0
var landing_tap=0.0
var landing_grade=""
var clean_landings=0
var wall_return=false
var links=0
var takeoff_surface=""
const TOUCHDOWN=.18
const COUNTER_WINDOW=.55

func can_counter(g):
	return braking and turn_in and distance<g.speed*COUNTER_WINDOW and distance>0

func landing_prompt(g):
	return g.air>0 and g.vy<0 and not g.on_gap and not g.pounding and g.rail_contact_time()==INF
var manual_time=0.0
var exit_error=999.0
var touch_trick={}
var safe=false
# A balanced release near a rail end turns the stored momentum into a vault.
const VAULT_WINDOW=.48
const EDGE_GRACE=.10
var edge_time=0.0
var centered_time=0.0
var vaults=0
var tip_launches=0
var wind_pass=false
var wall_sling=false
var wall_catches=0
const TIP_WINDOW=.16
const TIP_BALANCE=.14
const QUEUE_CAP=2

func tip_ready(g):
	return vault_ready(g) and rail_eta(g)>=0 and rail_eta(g)<=TIP_WINDOW and centered_time>=.36 and absf(g.balance)<TIP_BALANCE

func wall_kick(g):
	if not g.wall or g.stun>0: return
	var away=-g.Track.flank(g.s)
	var on_beat=g.wall_bonus>0 and g.wall_time>.15
	g.jump(.82 if on_beat else .6,false,true)
	wall_return=false
	g.lane=away
	wall_sling=on_beat
	if on_beat:
		g.wall_bonus=0
		launch=.85
		message("踏点蹬墙")
	aerial(g,away)

var last_exit_ms=9999
var queued_turn=0
var queued_time=0.0
const APPROACH_WINDOW=.20
var approach_turn=0
var approach_left=0.0

func perfect_radius(g):
	# At high speed preserve at least 115 ms either side of the gate.
	return maxf(PERFECT,g.speed*.115)

func rail_eta(g):
	if not g.grind: return INF
	return (g.Track.pipe_end(g.s)-g.s)/maxf(g.speed,1.0)

func vault_ready(g):
	return g.grind and not rail_pending and centered_time>=.18 and absf(g.balance)<.31 and rail_eta(g)<=VAULT_WINDOW

func leave_edge(g):
	if vault_ready(g): edge_time=EDGE_GRACE

func vault(g):
	if g.pounding or g.stun>0 or not (vault_ready(g) or edge_time>0): return false
	var tip=tip_ready(g)
	if g.route==0 and g.s>=2360 and g.s<=2400: wind_pass=true
	edge_time=0
	vaults+=1
	g.jump(1,true)
	g.speed=minf(62,g.speed+6)
	g.boost=maxf(g.boost,.52)
	if tip:
		tip_launches+=1
		g.boost=maxf(g.boost,.92)
		g.speed=minf(62,g.speed+3)
	g.reward("TIP LAUNCH" if tip else "RAIL LAUNCH",840 if tip else 520)
	launch=1.0 if tip else .85
	buzz(g,32 if tip else 24)
	message("极限弹射" if tip else "弹射离轨")
	return true

# Sample the actual branch at the release marker once per entry.
func corner_load(g):
	var d=absf(target)
	var mid=g.Track.point(d,g.route)
	var incoming=mid-g.Track.point(d-22,g.route)
	var outgoing=g.Track.point(d+22,g.route)-mid
	incoming.y=0
	outgoing.y=0
	return smoothstep(.035,.33,incoming.angle_to(outgoing))

func reset_inputs():
	exit_hold=0
	landing_tap=0
	wall_return=false
	approach_turn=0
	approach_left=0
	edge_time=0
	queued_turn=0
	queued_time=0
	trick_queue.clear()
	touch_trick.clear()
	clear_brake()

func scan(g):
	target=0
	distance=999
	direction=0
	for d in (g.Track.atlas.corners if g.Track.atlas else CORNERS[g.route]):
		var gap=absf(d)-g.s
		if gap < -GOOD or d==consumed: continue
		if gap<75:
			target=d
			direction=signi(d)
			distance=gap
		break

func buzz(g,ms):
	if OS.has_feature("mobile") and not g.calm: Input.vibrate_handheld(ms)

func message(t):
	feedback=t
	feedback_t=.74

func clear_brake():
	turn_in=false
	catch_time=0
	counter_ready=false
	braking=false
	loaded=0
	latched=false
	torque=0
	pulse=false

func release(g,cancel):
	if braking and not cancel and not latched and g.air<=0 and not g.grind:
		# Match the rendered position even when release falls between physics ticks.
		if target!=0: distance=absf(target)-g.s
		exit_error=-distance
		if g.practice!=5 or target==-83:
			last_exit_ms=roundi(exit_error*1000.0/maxf(1,g.speed))
		var delta=absf(distance)
		if loaded>=.22 and delta<=GOOD and target!=0:
			var gold=delta<=perfect_radius(g) and torque>=.29
			consumed=target
			if g.route==g.Track.Layout.MAPLE: g.flight.lantern(g,gold)
			var caught=gold and counter_ready
			if gold:
				perfects+=1
				g.district.carve(g)
				exit_hold=.034 if caught else .026
			if caught: counters+=1
			var impulse=(15.0 if gold else 7.0)+torque*7.0+(4 if caught else 0)
			g.speed=minf(62,g.speed+impulse)
			g.boost=maxf(g.boost,1.14+torque*.45+(.36 if caught else 0) if gold else .55)
			g.power=minf(100,g.power+(25 if gold else 10))
			g.reward("COUNTER EXIT" if caught else "PERFECT EXIT" if gold else "CLEAN EXIT",920 if caught else 640 if gold else 250)
			message("反打出弯" if caught else "完美出弯" if gold else "顺利出弯")
			launch=1.0 if gold else .5
			yaw_v=-yaw*(12 if caught else 9)
			buzz(g,32 if gold else 15)
		else: message("松早了" if distance>0 or loaded<.22 else "松晚了")
	clear_brake()

func steer(g):
	var axis=g.stick.x
	if Input.is_key_pressed(KEY_LEFT): axis=-1
	if Input.is_key_pressed(KEY_RIGHT): axis=1
	return axis

func step(g,dt):
	approach_left=maxf(0,approach_left-dt)
	if approach_left<=0: approach_turn=0
	edge_time=maxf(0,edge_time-dt)
	queued_time=maxf(0,queued_time-dt)
	if queued_time<=0: queued_turn=0
	feedback_t=maxf(0,feedback_t-dt)
	tap=maxf(0,tap-dt*6)
	launch=maxf(0,launch-dt*2.25)
	scan(g)
	var held=not g.held.is_empty()
	var grounded=g.air<=0 and not g.grind and not g.wall
	var axis=steer(g)
	var nose_input=g.stick.y<-.58 or Input.is_key_pressed(KEY_W)
	var manual_input=g.stick.y>.55 or Input.is_key_pressed(KEY_S) or (nose_input and absf(axis)<.46) or g.manual
	if not held or not grounded:
		clear_brake()
	elif braking and (distance>LEAD+1 or target==0):
		message("松晚了")
		exit_error=13
		clear_brake()
		latched=true
	elif not latched and target!=0 and distance<=LEAD and not manual_input:
		if not braking:
			bend_load=corner_load(g)
			buzz(g,12)
			g.play(3)
		braking=true
		loaded+=dt
		var trim=axis*direction
		if trim>.38 and loaded>=.14 and yaw*direction>.45: turn_in=true
		if can_counter(g) and trim<-.36:
			catch_time+=dt
			if catch_time>=.075 and not counter_ready:
				counter_ready=true
				buzz(g,10)
		elif not counter_ready: catch_time=0
		elif trim>.38:
			counter_ready=false
			catch_time=0
		torque=minf(1,torque+dt*(.88+.38*trim)*(1.24 if g.fleet.model==1 else 1.0))
		g.power=minf(100,g.power+dt*(12+7*trim))
		if absf(distance)<=perfect_radius(g) and not pulse and loaded>=.22 and torque>=.29:
			pulse=true
			buzz(g,19)
			g.play(5)
	var turn=0.0
	if braking:
		turn=direction*clampf(.51+torque*.4+axis*direction*.28,.26,1.13)
		turn*=.88+.23*bend_load
		if counter_ready: turn*=.55
	# Damped yaw response. On release the tail crosses center before settling.
	var drag=8.0 if braking else 6.0
	var freq=sqrt(142.0-drag*drag)
	var offset=yaw-turn
	var vel=(yaw_v+drag*offset)/freq
	var phase=freq*dt
	var attenuation=exp(-drag*dt)
	var residual=attenuation*(offset*cos(phase)+vel*sin(phase))
	yaw_v=attenuation*freq*(vel*cos(phase)-offset*sin(phase))-drag*residual
	yaw=clampf(turn+residual,-1.24,1.24)
	g.drift=yaw
	g.drift_charge=torque
	var manual_request=grounded and held and not braking and not latched and (manual_input or g.landing>0 or g.manual)
	if manual_request and not g.manual: nose=nose_input
	g.manual=manual_request
	if g.manual: manual_time+=dt
	else: manual_time=0
	if g.grind or g.manual: balance_step(g,dt,axis)
	else:
		g.balance=0
		correction=0
		danger=0
		rail_time=0
		rail_distance=0
		centered_time=0
		rail_rot=lerp_angle(rail_rot,0,1-exp(-dt*14))
		rail_base=rail_rot
		rail_turn=0
		rail_pending=false
		safe=false
	if braking or g.wall or g.grind or g.manual or g.spinning or g.dropping:
		g.combo_time=2.5
		continuous_points+=dt*(360 if g.grind and g.sweet else 120)*g.Track.multiplier(g.route)
		var gained=floori(continuous_points)
		continuous_points-=gained
		g.score+=gained
		if g.chain>0: style.account(gained)
	else:
		g.combo_time=maxf(0,g.combo_time-dt)
		if g.combo_time==0: g.chain=0
	# Integrate the cab load in physics time so display frame rate cannot change the ride.
	var acceleration=clampf((g.speed-last_speed)/maxf(dt,.001),-48,48)
	last_speed=g.speed
	var target_pitch=acceleration*.00086 if grounded else 0.0
	if g.manual: target_pitch+=(-.16 if nose else .16)
	pitch_load=lerpf(pitch_load,target_pitch,1-exp(-dt*13))
	# Exact damped spring (decay 10, angular frequency sqrt(135)).
	var omega=11.61895
	var a=compress
	var b=(rebound+10*a)/omega
	var c=cos(omega*dt)
	var sn=sin(omega*dt)
	var decay=exp(-10*dt)
	compress=decay*(a*c+b*sn)
	rebound=decay*omega*(b*c-a*sn)-10*compress
	var aim=0.0
	if g.grind: aim=g.balance*.34
	elif g.wall: aim=.98*g.Track.flank(g.s)
	elif g.manual: aim=g.balance*.18
	else: aim=yaw*(.18+.065*bend_load)-slide_v*.007
	roll=lerpf(roll,aim,1-exp(-dt*14))
	var bank=-yaw*1.95+slide_v*.035-clampf(yaw_v*.075,-.45,.45)
	camera_shift=lerpf(camera_shift,bank,1-exp(-dt*6))
	return braking

func balance_step(g,dt,axis):
	var start=rail_time==0
	rail_time+=dt
	if start:
		correction=0
		g.balance=clampf(g.balance,-.38,.38)
		buzz(g,14)
	var pressure=axis
	if absf(pressure)<.09 and g.grind:
		pressure=0.0 if g.cross_aimed() else g.stick.y
	if Input.is_key_pressed(KEY_W) and not g.cross_aimed(): pressure=-1
	if Input.is_key_pressed(KEY_S) and g.grind: pressure=1
	var disturbance=.85*sin(rail_time*4.2)+.9*g.curve()+.6*sin(rail_time*2.7)
	if rail_time<.28: disturbance*=.24
	correction+=(pressure*7.3+disturbance*2.55+g.balance*2.5-correction*4.6)*dt
	g.balance=clampf(g.balance+correction*dt,-1,1)
	if absf(g.balance)>.76: danger+=dt
	else: danger=maxf(0,danger-dt*4)
	var centered=absf(g.balance)<.31
	if g.grind:
		centered_time=(centered_time+dt) if centered and not rail_pending else 0.0
		g.sweet=centered
		rail_total+=dt
		if centered: rail_gold+=dt
		if centered and not safe and not start: g.play(4)
		# Tie texture to travel, without masking rail flicks or a danger pulse.
		rail_distance+=g.speed*dt
		if rail_distance>=10.0:
			rail_distance=fmod(rail_distance,10.0)
			if not rail_pending and danger<.6 and g.charge_id==-9 and not g.calm:
				buzz(g,7 if centered else 12)
		safe=centered
		g.power=minf(100,g.power+dt*(10 if centered else 2))
		if rail_turn>0:
			rail_turn=maxf(0,rail_turn-dt)
			rail_rot=rail_base+rail_dir*PI*smoothstep(0,1,1-rail_turn/.38)
			if rail_turn==0 and rail_pending:
				rail_pending=false
				g.reward("RAIL 180",390 if centered else 210)
				g.speed=minf(62,g.speed+3)
		else: rail_base=rail_rot
		if queued_turn!=0 and rail_turn<=0:
			var next=queued_turn
			queued_turn=0
			rail_flick(g,next)
	if danger>=GRACE or (g.manual and manual_time>2.1):
		if danger>=GRACE:
			g.chain=0
			message("失去平衡")
			g.speed=maxf(18,g.speed-7)
			buzz(g,40)
		else: g.reward("NOSE MANUAL" if nose else "MANUAL",175 if nose else 120)
		if g.grind:
			g.grind=false
			g.air=.4
			g.vy=-1.6
			g.height-=.06
		g.manual=false
		latched=true
		g.balance=0
		danger=0

func rail_flick(g,sign_x):
	if not g.grind: return
	if rail_turn>0:
		if rail_turn<=.13 and queued_turn==0:
			queued_turn=sign_x
			queued_time=.16
		return
	centered_time=0
	rail_dir=sign_x
	rail_turn=.38
	rail_pending=true
	g.balance=clampf(g.balance+.39*sign_x,-1,1)
	correction+=.48*sign_x
	g.play(6)
	buzz(g,11)

# Two diagonals leave the cardinal swipes and downward slam unchanged.
func gesture(v):
	if v.y<0 and absf(v.x)>.55*absf(v.y) and absf(v.x)<1.8*absf(v.y):
		return -2 if v.x<0 else 3
	if absf(v.x)>absf(v.y): return 1 if v.x>0 else -1
	return 2 if v.y<0 else 4

func aerial(g,axis,from_queue=false):
	if g.pounding or g.air<=0: return
	edge_time=0
	var contact=g.rail_contact_time()
	if contact<=APPROACH_WINDOW:
		if absi(axis)==1 and not from_queue and approach_turn==0:
			approach_turn=axis
			approach_left=APPROACH_WINDOW+.04
			buzz(g,9)
		return
	if g.spinning:
		# Reserve a physics tick per handoff and leave clearance for the receiver.
		var budget=minf(g.air,contact)-g.spin_left
		var needed=.375 if axis==3 else .405
		for queued in trick_queue:
			needed+=(.34 if queued==3 else .42 if queued==0 else .47)+.034
		if trick_queue.size()<QUEUE_CAP and budget>=needed:
			trick_queue.append(axis)
			buzz(g,7)
		return
	var remaining=minf(g.air,contact)
	if remaining<(.30 if axis==3 else .33):
		if g.air<.14 and axis==0 and not from_queue: g.buffered=.16
		return
	spinning_axis=axis
	g.spinning=true
	g.spin_duration=minf(.34 if axis==3 else .42 if axis==0 else .47,remaining-(.055 if contact<INF else .024))
	g.spin_left=g.spin_duration
	g.roll_sign=-1 if axis<0 or (axis==0 and g.lane<0) else 1
	g.play(6)

func tick_air(g):
	if not g.spinning or g.spin_left>0: return
	g.spinning=false
	if spinning_axis==3: switch_stance=not switch_stance
	moves.append("BACKFLIP" if spinning_axis==-2 else ["SPIN","ROLL","FLIP","SWITCH"][absi(spinning_axis)])
	g.play(4)
	if not trick_queue.is_empty():
		aerial(g,trick_queue.pop_front(),true)
		if not g.spinning: trick_queue.clear()

# The ascent stays ballistic. The stick trims only the descending arc.
func gravity(g):
	if g.pounding or g.dropping or wall_return: return 31.0
	var axis=g.stick.y
	if Input.is_key_pressed(KEY_W): axis=-1
	if Input.is_key_pressed(KEY_S): axis=1
	if absf(axis)<.18: return 31.0
	return 31.0+axis*(11.0 if axis>0 else 8.0)

func touchdown(g,level):
	var up=maxf(g.vy,0)
	var apex=g.height+up*up/62.0
	if apex<level: return INF
	var v=minf(g.vy,0)
	var acc=gravity(g)
	return up/31.0+(v+sqrt(v*v+2*acc*(apex-level)))/acc

func land(g):
	rebound=2.35 if g.pounding else clampf(contact_speed*.091,.45,1.88)
	if g.grind or g.wall: rebound*=.60
	var surface="wall" if g.wall else "wire" if g.grind and g.wire else "pipe" if g.grind else "road"
	var linked=takeoff_surface!="" and surface!="road" and (takeoff_surface!=surface or wall_return)
	takeoff_surface=""
	wall_return=false
	var tapped=landing_tap>0
	landing_tap=0
	landing_grade=""
	if not g.pounding and g.stun<=0:
		if linked:
			links+=1
			g.reward("RAIL CROSS" if cross_request and g.grind else "SURFACE LINK",540 if cross_request and g.grind else 360)
			g.speed=minf(62,g.speed+2)
		if surface=="road" and not g.on_gap:
			var error=absf(g.side-g.lane*4)
			var deck=g.route==0 and g.Track.deck(g.s)>=0
			contact_angle=absf(atan2(slide_v,maxf(1,g.speed)))
			var unstable=(g.spinning and g.spin_left>.085) or (not deck and error>1.35 and (absf(slide_v)>9 or contact_angle>.32))
			if unstable:
				landing_grade="rough"
				g.speed=maxf(18,g.speed-5)
				g.boost=minf(g.boost,.10)
				message("落地失衡")
				buzz(g,28)
			elif tapped and (deck or error<.55) and absf(slide_v)<6 and contact_angle<.155:
				landing_grade="perfect"
				clean_landings+=1
				rebound*=.58
				g.reward("PERFECT LAND",340)
				g.speed=minf(62,g.speed+3)
				g.boost=maxf(g.boost,.32)
				message("精准落地")
				buzz(g,17)
			else:
				landing_grade="normal"
				buzz(g,clampi(roundi(contact_speed*.72),8,16))
		if linked: message("换轨连击  +1")
		if wall_sling and linked and g.grind and absf(g.side-g.lane*4)<.42 and not moves.is_empty():
			wall_catches+=1
			if g.s>=2216 and g.s<2392: wind_pass=true
			g.reward("WALL CATCH",580)
			g.boost=maxf(g.boost,.58)
			message("踏点接轨")
			buzz(g,26)
	wall_sling=false
	cross_request=false
	air_trim=0
	if moves.size()>0 and g.stun<=0:
		g.spins+=moves.size()
		if g.tour!=null: g.tour.landed(g,moves.size())
		var unique={}
		for m in moves: unique[m]=true
		best_line=maxi(best_line,moves.size())
		var name_text=" + ".join(moves)
		var base=160*moves.size()+120*(unique.size()-1)
		if unique.size()==1 and moves[0]=="SPIN" and moves.size()>=2:
			name_text="SPIN %d"%(360*moves.size())
			base+=120
		elif moves.size()>3: name_text="%s + %d MORE"%[moves[0],moves.size()-1]
		g.reward(name_text,base)
		g.speed=minf(62,g.speed+1.8*moves.size())
		buzz(g,15)
	if g.grind and approach_turn!=0 and g.stun<=0:
		rail_flick(g,approach_turn)
	approach_turn=0
	approach_left=0
	moves.clear()
	trick_queue.clear()
	g.spinning=false
	g.spin_left=0

func shift(g,dt):
	if g.route==0 and g.Track.deck(g.s)>=0 and not g.dropping:
		var force=steer(g)
		if absf(force)<.1: force=0
		slide_v=lerpf(slide_v,force*(12.5 if g.air<=0 else 10.0),1-exp(-dt*10))
		g.side=clampf(g.side+slide_v*dt,-4.42,4.42)
		if absf(g.side)>=4.42: slide_v=0
		g.lane=clampi(roundi(g.side/4.0),-1,1)
		return
	var goal=float(g.lane*4)
	if wall_return and g.air>0:
		# Peak displacement at the apex, back against the wall on descent.
		goal*=1.0-.64*(1-smoothstep(0,12,absf(g.vy)))
	elif g.air>0 and not g.pounding and not cross_request:
		# Sub-threshold stick travel trims the arc. Settle before rail capture.
		var axis=g.stick.x
		if absf(axis)<.38 and absf(axis)>.08:
			var free=smoothstep(.16,.40,g.air)
			if g.route==0 and not g.Track.section(g.s,26).is_empty(): free=0.0
			goal=clampf(goal+axis*2.6*free,-4,4)
	if g.crisis.active: goal=clampf(goal+g.crisis.push(g),-4.0,4.0)
	var before=g.side
	# Match the same spring response at 30, 60 and 120 Hz, including reversals.
	var slices=clampi(ceili(dt*120-.00001),1,8)
	var step_dt=dt/slices
	var stiffness=370.0 if g.air>0 else 535.0
	var damping=31.0 if g.air>0 else 38.0
	if g.fleet.model==2 and g.air>0:
		stiffness=540.0
		damping=37.0
	elif g.fleet.model==3 and g.air<=0:
		stiffness=410.0
		damping=35.0
	for i in slices:
		slide_v+=((goal-g.side)*stiffness-slide_v*damping)*step_dt
		slide_v=clampf(slide_v,-24,24)
		g.side=clampf(g.side+slide_v*step_dt,-4,4)
		if absf(g.side)>=4 and g.side*slide_v>0: slide_v=0
	if absf(goal-g.side)<.014 and absf(slide_v)<.6:
		g.side=goal
		slide_v=0
	if absf(goal-before)>.15 and absf(goal-g.side)<=.15 and g.air<=0: hop=.12
	hop=maxf(0,hop-dt)

func propulsion(g,dt):
	var base=34+minf(g.s,3200)*.003
	if g.route==g.Track.Layout.SKYLINE: base=54
	if g.route in [5,6,7]: base+=6 if g.route==6 else 4
	if g.s>=2112 and g.route==0:
		var slope=(g.Track.elevation(g.s+2)-g.Track.elevation(g.s-2))*.25
		base+=clampf(-slope*48,-5,9)
	if g.stun>0: g.speed=move_toward(g.speed,16,dt*52)
	elif g.tour!=null and g.tour.remaining>0: g.speed=move_toward(g.speed,70 if 8 in g.tour.cards else 64,dt*64)
	elif g.boost>0: g.speed=move_toward(g.speed,56+launch*4,dt*48)
	elif g.grind or g.wall: g.speed=move_toward(g.speed,45 if g.sweet or g.wall else 36,dt*8)
	elif braking:
		var target_speed=base-5.5-3.0*bend_load+4*steer(g)*direction
		g.speed=move_toward(g.speed,target_speed,dt*16)
	elif g.air>0: g.speed=move_toward(g.speed,base,dt*3)
	elif not g.held.is_empty() and not g.manual: g.speed=move_toward(g.speed,21,dt*18)
	elif g.fleet.model==3: g.speed=move_toward(g.speed,base,dt*(5.5 if g.speed>base else 12))
	else: g.speed=move_toward(g.speed,base,dt*(10 if g.speed>base else 15))
