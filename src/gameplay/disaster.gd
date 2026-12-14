extends RefCounted

# All distances are course metres. A retry resets the current encounter only.
const ORDER=[8,9,11,16]
const TITLES={8:"海上风暴",9:"熔岩列车",11:"雪崩逃亡",16:"午夜追逐"}
const BRIEF={8:"右上高架抢在断桥前通过，或走海面线飞越断口",9:"跳过裂口或磨轨避火，趁熔岩漫顶前冲出峡谷",11:"切向雪流对岸，冲出滑坡，别让身后雪墙追上",16:"避开倒塌的电塔，抢占高架，赶在紫电号前到站"}
const SPANS={8:[3952,5136],9:[5184,6320],11:[7296,8464],16:[9408,10336]}
# Source position and escape side, not lane checks. Zero marks the broken span.
const STORM=[[4160,-1],[4344,1],[4520,0],[4752,-1],[4968,1]]
const VENTS=[[5392,-1],[5600,1],[5808,-1],[6016,1],[6208,-1]]
const BANKS=[[7560,1],[7792,-1],[8000,1],[8240,-1]]
const BLACKOUT=[[9648,-1],[9856,1],[10064,-1],[10256,1]]
const FIELDS={8:STORM,9:VENTS,11:BANKS,16:BLACKOUT}
const LEAD=144.0
const BRIDGE=4520
const HALF_GAP=8
const UPPER_LIMIT=3.18
const BRIDGE_INDEX=2
const FLOOD_TIME=25.5
const RELEASE=7420.0
var active=false
var series=false
var index=0
var total=0
var best=0
var stage=0
var rival_x=-4.0
var frontier=0.0
var started=false
var gap=0.0
var passed=0
var cursor=0
var clock=0.0
var lost=false
var result=""
var notice=""
var notice_time=0.0
var edge=0.0
var fault=false
var age=-1.0
var load_level=0.0
var impact=0.0
var pressure=0.0
var submerged=false
var blackout=-500.0
var releases=[]
var focus=0.0
var focus_side=0.0
var focus_played=false
var thunder=0.0

func reset(k):
	rival_x=-4.0
	stage=k if active else 0
	frontier=9422 if stage==16 else RELEASE-84
	started=stage==16
	gap=-14 if stage==16 else 84
	passed=0
	cursor=0
	clock=0
	edge=0
	fault=false
	age=-1
	load_level=0
	impact=0
	pressure=0
	submerged=false
	blackout=-500
	releases.clear()
	focus=0
	focus_side=0
	focus_played=false
	thunder=0
	lost=false
	result=""
	notice=""
	notice_time=0

func source():
	return FIELDS[stage][cursor] if cursor<FIELDS[stage].size() else []

func since(i):
	return clock-releases[i] if i<releases.size() else -1.0

static func slab_time(upper,slot):
	return UPPER_LIMIT+slot*.07 if upper else 1.05+slot*.17

func broken(d,route):
	if stage!=8 or d<BRIDGE-HALF_GAP or d>=BRIDGE+HALF_GAP: return false
	var slot=floori((d-BRIDGE+HALF_GAP)/4.0)
	return since(BRIDGE_INDEX)>=slab_time(route!=0,slot)

func focus_weight():
	return sin(PI*focus/.54) if focus>0 else 0.0

func tempo():
	return 1.0-.51*focus_weight()

# Trigger once per leg, after the player commits. Input remains live. The
# simulation clock drives both the train and the collapse, never Engine.time_scale.
func highlight(g):
	if g.calm or focus_played or fault or lost or age<0: return
	var close=absf(center()-g.s)<11
	match stage:
		8:
			if cursor!=BRIDGE_INDEX or not close: return
			if g.route==0 and g.height<.65: return
			focus_side=1 if g.route else -1
		9:
			if not fissure() or not close or g.height<1.25: return
			focus_side=source()[1]
		11:
			if not close or g.side*source()[1]<2.3 or cursor<1: return
			focus_side=source()[1]
		16:
			if not close or cursor<2 or (g.height<1 and g.side*source()[1]<2.4): return
			focus_side=source()[1]
	focus_played=true
	focus=.54

func flood_height():
	return clampf((clock-FLOOD_TIME)*.38,-3,3)

func fissure():
	return stage==9 and cursor in [1,3]

# A surge moves against the train, a landslide runs downhill, and a lava
# fissure spreads along the track. Rendering and contact sample the same lip.
func center():
	var d=source()[0]
	if stage==8 and d!=BRIDGE: return d+38-minf(86,age*12)
	if stage==11: return d-28+minf(age*10,74)
	return d

func reach():
	match stage:
		9: return 9.0 if fissure() else 7+16*smoothstep(.6,3.8,age)
		11: return 34.0
		16: return 6.0
	return 42.0

func lip(u):
	# Signed lateral coordinate in the direction of flow. Negative is offshore.
	var ripple=sin(9*u+age*3)*.55+sin(18*u-age*4)*.32
	match stage:
		8: return -23+25*smoothstep(0,2.85,age)-9*u*u+ripple
		9:
			if fissure(): return -14+22*smoothstep(.35,2.52,age)-u*u+ripple
			return -14+16*smoothstep(.4,2.84,age)+minf(1.2,maxf(0,age-3))-u*u*7+ripple
		11: return -26+28*smoothstep(.15,2.95,age)-10*u*u+ripple
		16: return -14+16*sin(tower_angle())
	return -30.0

func tower_angle():
	return PI*.5*smoothstep(.45,2.2,age)

func depth(behind):
	if behind<=0: return 0.0
	match stage:
		8: return minf(1,behind*.6)*(.95+minf(behind*.58,9))
		9: return .2+minf(.85 if fissure() else 1.4,behind*.27)
		11: return minf(8.5,behind*.85)
	return 1.9

func push(g):
	if stage!=8 or age<0 or g.air>0: return 0.0
	return source()[1]*pressure*1.35

func contact(g,dt,amount):
	submerged=true
	if not fault:
		fault=true
		impact=1
		g.chain=0
		g.boost=0
		g.ride.buzz(g,36)
		if broken(g.s,g.route): load_level+=.62
		if stage==16:
			g.power=maxf(0,g.power-24)
			g.stun=.65
	var drag=clampf(amount,.25,1)
	match stage:
		8:
			if not broken(g.s,g.route): load_level+=dt*.68*drag
			g.speed=maxf(18,g.speed-dt*32*drag)
		9: load_level+=dt*(.48+.54*drag)
		11: g.speed=maxf(14,g.speed-dt*52*drag)
	if load_level>=1:
		lost=true
		result="列车被海浪吞没" if stage==8 else "车体过热停驶"

func advance_front(g,dt):
	submerged=false
	pressure=0
	var row=source()
	if row.is_empty() or row[0]-g.s>LEAD: return
	if age<0:
		age=0
		releases.append(clock-dt)
		g.audio.rupture(stage,true)
		g.ride.buzz(g,18)
	var strike={8:1.05 if row[1]==0 else 1.87,9:1.34,11:1.52,16:2.1}[stage]
	if age<strike and age+dt>=strike:
		thunder=1
		g.audio.rupture(stage,false)
		g.ride.buzz(g,30)
	age+=dt
	if stage==16: blackout=maxf(blackout,row[0]-g.departure()+minf(age*64-142,80))
	var delta=g.s-center()
	var span=reach()
	pressure=smoothstep(0,.7,age)*(1-smoothstep(12,LEAD,absf(delta)))
	if stage==8 and row[1]==0:
		if broken(g.s,g.route) and g.height<.1: contact(g,dt,1)
		span=HALF_GAP
	elif absf(delta)<span and g.route==0:
		var behind=lip(delta/span)-g.side*row[1]
		var height=depth(behind)
		if stage==16 and age<2.2: height=0
		if height>g.height: contact(g,dt,height-g.height)
	if delta<=span+14: return
	if not fault:
		passed+=1
		g.boost=maxf(g.boost,.65)
		g.reward({8:"BREAKWATER",9:"LAVA ESCAPE",11:"SNOW SURF",16:"BLACKOUT"}[stage],390)
	notice=({8:"海水灌入",9:"车体灼伤",11:"陷入深雪",16:"牵引断电"}[stage] if fault else "脱险")
	notice_time=.75
	cursor+=1
	fault=false
	age=-1
	pressure=0

func tick(g,dt):
	if not active or lost: return
	clock+=dt
	focus=maxf(0,focus-dt)
	thunder=maxf(0,thunder-dt*2.1)
	notice_time=maxf(0,notice_time-dt)
	impact=maxf(0,impact-dt*2.4)
	advance_front(g,dt)
	highlight(g)
	if stage==9 and not submerged and flood_height()>g.height:
		# The whole basin has overtopped the rails, even between eruptions.
		submerged=true
		load_level+=dt*.52
		if load_level>=1:
			lost=true
			result="熔岩淹没峡谷"
	match stage:
		11:
			if not started and g.s>=RELEASE:
				started=true
				g.ride.buzz(g,38)
				g.play(2)
			if started:
				frontier+=dt*(46.0+smoothstep(7600,8190,frontier)*7.5)
				gap=g.s-frontier
				edge=clampf(1-gap/105.0,0,1)
				if gap<=0:
					lost=true
					result="雪崩追上列车"
		16:
			# Change sides with enough room to complete a crossing before passing.
			if absf(gap)>12 and absf(g.side)>1.5:
				rival_x=move_toward(rival_x,4.0 if g.side<0 else -4.0,dt*18)
			else:
				rival_x=move_toward(rival_x,4.0 if rival_x>0 else -4.0,dt*18)
			frontier+=dt*(45.0+2.6*sin(clock*1.3)+smoothstep(9900,10250,frontier)*3.0)
			gap=g.s-frontier
			edge=clampf((40-gap)/80.0,0,1)
			if frontier>=g.arrival() and frontier>g.s:
				lost=true
				result="紫电号先到站"
		8,9:
			if not submerged:
				var cooling=.016 if stage==8 else (.26 if g.air>0 else .026)
				load_level=maxf(0,load_level-dt*cooling)
			edge=minf(1,load_level)
	if not lost and g.s>=g.arrival():
		result="领先 %d 米"%maxi(0,floori(gap)) if stage in [11,16] else "无伤脱险 %d / %d"%[passed,FIELDS[stage].size()]

func prompt(g):
	if stage==11:
		if not started: return "雪崩预警   /   %d m"%ceili(RELEASE-g.s)
		return "雪崩距离  %d m"%maxi(0,ceili(gap))
	if stage==16: return ("领先紫电号  " if gap>=0 else "落后紫电号  ")+"%d m"%ceili(absf(gap))
	if stage==9 and clock>FLOOD_TIME and g.air<=0: return "全线淹没！跳跃散热"
	var status="进水" if stage==8 else "热量"
	return "%s   %d%%   /   %s"%[status,roundi(edge*100),warning(g)]

func warning(g):
	if stage==8 and g.s<g.Track.START[g.Track.Layout.VIADUCT]: return "右上高架 / 直走海面"
	if notice_time>0 and age<0: return notice
	var row=source()
	if row.is_empty(): return "冲向出口"
	if age<0: return "前方 %d m"%ceili(row[0]-g.s)
	if stage==8 and g.route!=0:
		if cursor!=BRIDGE_INDEX: return "高架避浪"
		if g.s>=BRIDGE+HALF_GAP: return "冲出断桥"
		var left=UPPER_LIMIT-age
		if BRIDGE+HALF_GAP-g.s<g.speed*left: return "抢过高架 %.1f s"%left
		if left>0 and BRIDGE-HALF_GAP-g.s>g.speed*.36: return "高架将断 · 加速！"
	if stage==11 and g.route!=0: return "冰川线避险"
	if g.s>center()+reach(): return "驶离险区"
	if stage==9 and g.grind: return "磨轨避火"
	if stage==16 and g.route!=0: return "高架避险"
	if row[1]==0 or fissure():
		var gap=row[0]-(HALF_GAP if stage==8 else reach())-g.s
		if gap<0: return "保持腾空" if g.air>0 else "紧急脱离"
		if gap<g.speed*.36: return "现在跳！"
		return ("桥面坍塌 " if stage==8 else "飞越裂口 ")+"%d m"%ceili(gap)
	var action={8:"巨浪",9:"熔岩",11:"滑坡",16:"倒塔"}[stage]
	return action+(" → 右避" if row[1]>0 else " ← 左避")
