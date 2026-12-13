extends RefCounted

# All distances are course metres. A retry resets the current encounter only.
const ORDER=[8,9,11,16]
const TITLES={8:"海上风暴",9:"熔岩列车",11:"雪崩逃亡",16:"午夜追逐"}
const BRIEF={8:"抢占背风侧，跃过塌陷段，三处至少通过两处",9:"避开熔岩，按左、右、中穿过三道冷却门，至少两道",11:"雪崩逼近，借出弯、穿旗或断桥加速逃离",16:"夺取光轨或在街道连招，抢在紫电号前抵达"}
const STORM=[[4240,-1],[4520,0],[4880,1]]
const VENTS=[[6056,-1],[6136,1],[6216,0]]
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
	lost=false
	result=""
	notice=""
	notice_time=0

func gates():
	return STORM if stage==8 else VENTS

func push(g):
	if stage!=8 or cursor>=3 or cursor==1 or g.air>0: return 0.0
	var gate=STORM[cursor]
	var d=gate[0]-g.s
	return -gate[1]*1.18*smoothstep(0,16,d)*(1-smoothstep(35,110,d))

func hazard(g,prev):
	var rows=gates()
	if cursor>=rows.size(): return
	var gate=rows[cursor]
	if prev>=gate[0] or g.s<gate[0]: return
	var jump=stage==8 and cursor==1
	var ok=(g.height>=1.1 and not g.pounding) if jump else absf(g.side-gate[1]*4)<1.8
	if not jump and stage==9: ok=ok and g.air<=0
	cursor+=1
	if ok:
		passed+=1
		g.boost=maxf(g.boost,.72)
		g.reward("STORM RUN" if stage==8 else "COOLANT",390)
		g.ride.buzz(g,18)
	else:
		g.stun=maxf(g.stun,.52)
		g.chain=0
		g.ride.buzz(g,36)
	notice="安全通过" if ok else "失去一道"
	notice_time=.58

func tick(g,dt,prev):
	if not active or lost: return
	clock+=dt
	notice_time=maxf(0,notice_time-dt)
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
			hazard(g,prev)
			edge=.28+.22*cursor
			if cursor-passed>=2:
				lost=true
				result="未通过两道安全区"
	if not lost and g.s>=g.arrival():
		result="领先 %d 米"%maxi(0,floori(gap)) if stage in [11,16] else "安全通过 %d / 3"%passed

func prompt(g):
	if stage==11:
		if not started: return "雪崩预警   /   %d m"%ceili(RELEASE-g.s)
		return "雪崩距离  %d m"%maxi(0,ceili(gap))
	if stage==16: return ("领先紫电号  " if gap>=0 else "落后紫电号  ")+"%d m"%ceili(absf(gap))
	if notice_time>0: return notice+"   %d / 3"%passed
	if cursor>=3: return "冲向出口    %d / 3"%passed
	var gate=gates()[cursor]
	var d=gate[0]-g.s
	var aim=["左","中","右"][gate[1]+1]
	var label="贴地穿"+aim+"门" if stage==9 else "背风侧 · "+aim+"轨"
	if stage==8 and cursor==1: label="现在跳！" if d<g.speed*.55 else "塌桥 · 起跳"
	return label+"  %d m"%maxi(0,ceili(d))
