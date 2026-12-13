extends RefCounted

# Windows use course metres. Every drift window includes a main-line apex.
enum Move { EXIT, LAND, BALANCE }
enum State { SAFE, OPEN, WON, LOST }
const WINDOWS={7:[3110,3470],8:[4150,4550],9:[5460,5890],10:[6560,7040],11:[7470,7940],12:[8600,9000]}
const TASKS=["完美出弯","特技落地","居中滑行 24m"]
const RELICS=["潮汐电芯","浮空飞轮","终夜快门"]
const EFFECTS=["立即满电，后续各站满电出发","每次超频腾空可停表 1.2 秒","超频奖励再翻倍，可叠至四倍"]
var red=0
var move=0
var state=State.SAFE
var shield=false
var distance=0.0
var bank=0
var inventory=0
var freeze=0.0

func plan(number,leg):
	# Separate stream keeps the original ticket draft reproducible.
	var rng=RandomNumberGenerator.new()
	rng.seed=number*13+leg
	red=rng.randi_range(0,1)
	move=rng.randi_range(0,2)

func begin(side):
	inventory=bank
	state=State.OPEN if side==red else State.SAFE
	shield=state==State.SAFE
	distance=0
	freeze=0

func has_relic(i):
	return (inventory & (1<<i))!=0

func protect(g):
	if shield:
		shield=false
		g.boost=maxf(g.boost,.65)
		g.impact("守！","RESCUE")
		g.ride.buzz(g,24)
		return true
	if state==State.OPEN: state=State.LOST
	return false

func attempt(g,r,action,meters=0.0):
	if state!=State.OPEN or move!=action: return
	var zone=WINDOWS[g.practice]
	if g.s<zone[0] or g.s>zone[1] or g.stun>0: return
	if move==Move.BALANCE:
		distance+=minf(meters,g.s-zone[0])
		if distance<24: return
	state=State.WON
	inventory|=1<<r.leg
	if r.leg==0: r.add(g,2)
	if r.leg==1 and r.remaining>0: freeze=1.2
	g.impact("極！","RARE TICKET")
	g.play(6)
	g.ride.buzz(g,32)

func tick(g,r,dt):
	if state==State.OPEN:
		if g.s>WINDOWS[g.practice][1]: state=State.LOST
		elif (g.grind or g.manual) and absf(g.balance)<.31:
			attempt(g,r,Move.BALANCE,g.speed*dt)
	if r.remaining>0 and freeze>0 and g.air>0:
		var saved=minf(dt,freeze)
		freeze-=saved
		return dt-saved
	return dt

func close_leg(done):
	if state==State.OPEN: state=State.LOST
	bank=inventory
	if state==State.LOST: return 0
	return (5000 if done else 0)+(8000 if state==State.WON else 0)

func caption(g,r):
	match state:
		State.SAFE: return "稳行  /  保护 ×1" if shield else "稳行  /  保护已用"
		State.WON: return RELICS[r.leg]+"  +8000"
		State.LOST: return "失约  /  本站无奖金"
	var zone=WINDOWS[g.practice]
	var verb=TASKS[move] if move!=Move.BALANCE else "居中 %d/24m"%int(distance)
	return verb+("  前方 %dm"%ceili(zone[0]-g.s) if g.s<zone[0] else "  剩 %dm"%maxi(0,floori(zone[1]-g.s)))
