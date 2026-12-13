extends RefCounted

const RANKS=["D","C","B","A","S","SS","SSS"]
const STEPS=[0,11,24,39,56,76,98]
const FRESH=[100,70,45,30]
var recent=[]
var seen={}
var value=0
var rank=0
var peak=0
var pulse=0.0
var freshness=100
var best_line=0
var line_score=0

func clear_line():
	recent.clear()
	seen.clear()
	value=0
	rank=0
	freshness=100
	line_score=0
	pulse=0

func tick(dt,chain):
	pulse=maxf(0,pulse-dt)
	if chain==0 and not recent.is_empty(): clear_line()

func family(t):
	match t:
		"PERFECT EXIT","CLEAN EXIT","COUNTER EXIT": return "drift"
		"GRIND","SWEET  x3","WIRE","WIRE  x3","RAIL 180","RAIL LAUNCH": return "rail"
		"WALL KICK","WALL LINK","WALL RIDE","WALL BEAT": return "wall"
		"MANUAL","NOSE MANUAL","PERFECT LAND": return "balance"
		"SKY LINK","SURFACE LINK","RAIL CROSS": return "transfer"
		"THREAD","TUNNEL RUN","SKY RING","TRIPLE SKY","SKIM","AIR CLEAR","PERFECT!","BREAK!","LINK BREAK","SMASH!": return "precision"
	if t.contains("FLIP") or t.contains("ROLL") or t.contains("SPIN") or t.contains("SWITCH"): return "air"
	return "route"

func award(t,base):
	var category=family(t)
	var key=t
	if t in ["GRIND","SWEET  x3"]: key="PIPE"
	if t in ["WIRE","WIRE  x3"]: key="WIRE"
	var repeats=recent.count(key)
	freshness=FRESH[mini(3,repeats)]
	recent.push_back(key)
	if recent.size()>5: recent.pop_front()
	# Entry bonuses keep the chain alive, but do not fill the style ladder.
	if category!="route":
		var fresh=not seen.has(category)
		seen[category]=true
		var points=clampi(roundi(base/44.0),5,15)
		if repeats==0: value=mini(110,value+points+(4 if fresh else 0))
		elif repeats==1: value=mini(110,value+2)
		var previous=rank
		while rank<6 and value>=STEPS[rank+1] and seen.size()>=mini(4,rank+1):
			rank+=1
		if rank>previous: pulse=.42
		peak=maxi(peak,rank)
	return roundi(base*freshness*.01)

func progress():
	if rank==6: return 1.0
	return clampf((value-STEPS[rank])/float(STEPS[rank+1]-STEPS[rank]),0,1)

func account(points):
	line_score+=points
	best_line=maxi(best_line,line_score)
