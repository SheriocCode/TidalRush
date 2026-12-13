extends RefCounted

enum Model { TIDE, EMBER, PLUME, IRON }
const NAMES=["潮风号","赤焰号","白羽号","铁鬼号"]
const TYPE=["均衡","漂移","空技","重装"]
const INK=["29ffda","ff6045","80dcff","ffcc39"]
const SKILLS=["潮汐接力","双段点火","乘风再跃","蓄势重落"]
const TIPS=[
	["8 秒内两次完美出弯或精准落地","自动推进 1.25 秒，补充 12 能量"],
	["弯道蓄力更快，反打出弯","半秒后再次点火，提速冲出弯道"],
	["空中下落时上推摇杆或按 W","每跳再升一次，空中切轨更快"],
	["破障蓄力，最多储存两格","跳起砸地释放冲击，惯性更大"]]
const BUILD=["弯心发电 + 余震","走钢丝 + 回生制动","空中接力 + 破障回收","连击电池 + 磁悬浮"]
var model=0
var relay=0.0
var ignition=0.0
var pressure=0
var used=false
var bursts=0

func reset():
	relay=0
	ignition=0
	pressure=0
	used=false
	bursts=0

func signal_driver(g,title):
	bursts+=1
	g.ride.message(title)
	g.ride.buzz(g,23)
	g.audio.signature(model)

func event(g,t):
	match model:
		Model.TIDE:
			if t not in ["PERFECT EXIT","COUNTER EXIT","PERFECT LAND"]: return
			if relay<=0:
				relay=8.0
				return
			relay=0
			g.power=minf(100,g.power+12)
			g.boost=maxf(g.boost,1.25)
			g.speed=minf(70,g.speed+4)
			signal_driver(g,SKILLS[0])
		Model.EMBER:
			if t=="COUNTER EXIT": ignition=.5
		Model.IRON:
			if t in ["BREAK!","LINK BREAK","SMASH!"]:
				pressure=mini(2,pressure+1)

func slam(g):
	if model!=Model.IRON: return
	g.smash=.6+.22*pressure
	g.boost=maxf(g.boost,.45+.64*pressure)
	g.speed=minf(70,g.speed+3+pressure*4)
	pressure=0
	signal_driver(g,SKILLS[3])

func tick(g,dt):
	if g.stun>0:
		ignition=0
		relay=0
		return
	if relay>0: relay=maxf(0,relay-dt)
	if ignition>0:
		ignition=maxf(0,ignition-dt)
		if ignition<=0:
			g.boost=maxf(g.boost,1.65)
			g.speed=minf(70,g.speed+9)
			g.ride.launch=1.0
			signal_driver(g,SKILLS[1])
	if model!=Model.PLUME or used or g.air<=0 or g.vy>0 or g.height<.8 or g.height>6.45: return
	if g.pounding or g.dropping or g.ride.wall_return or g.ride.cross_request: return
	if g.stick.y>-.65 and not Input.is_key_pressed(KEY_W): return
	used=true
	# Limit the second apex to the original charged-jump envelope.
	g.vy=minf(9.5,sqrt(maxf(0,62*(7.8-g.height))))
	g.air=g.ride.touchdown(g,0)
	signal_driver(g,SKILLS[2])

func status():
	match model:
		Model.TIDE: return "接力 1/2   %.1fs"%relay if relay>0 else "接力 0/2"
		Model.EMBER: return "二段点火  %.1f"%ignition if ignition>0 else "反打点火"
		Model.PLUME: return "再跃已用" if used else "下落上推"
		_: return "重落  %d/2"%pressure
