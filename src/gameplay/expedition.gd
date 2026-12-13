extends RefCounted

# Reuse practice geometry only. A ticket owns its own RNG, progress and scoring.
const LEGS=[[7,8],[9,10],[11,12]]
const JOBS={7:"进入港城高架",8:"登上跨海大桥",9:"点亮灯廊或砸印",10:"踏水或双墙弹射",11:"飞越断桥或穿三旗",12:"旧都三响或双塔充能"}
const CARDS=[
	["弯心发电","完美 / 反打出弯","一次充满两格"],
	["空中接力","腾空做特技后落地","每招充一格"],
	["走钢丝","居中磨轨或平衡滑行","每累计 18 米充一格"],
	["连击电池","连续得分不断链","每三次得分充一格"],
	["余震","超频中完成特技落地","延长 1 秒，最多两次"],
	["磁悬浮","超频中居中滑行","每 18 米返还一格"],
	["回生制动","超频中完美出弯","立即充满下一次"],
	["破障回收","超频中冲破路障","返还两格电量"],
	["红线","超频最高时速 252","持续时间缩短 0.5 秒"],
	["双倍曝光","超频中得分翻倍","任务奖励不翻倍"],
	["长途列车","超频延长 1.5 秒","超频期间保留连击"],
	["闪电起跑","每次超频只需一格","每次持续 1.6 秒"]]
# Pairs are optional. Each uses one discharge at most once.
const LINKS={4:"弯心＋余震 · 落地返一格",7:"空中＋破障 · 破障续一秒",6:"钢丝＋回生 · 出弯续一秒",5:"连击＋磁悬 · 居中补满电"}
const PARTNER={4:0,7:1,6:2,5:3}
var linked=false
var contract=preload("res://src/gameplay/contract.gd").new()
var rng=RandomNumberGenerator.new()
var ticket=0
var leg=0
var side=0
var offers=[]
var cards=[]
var results=[]
var total=0
var cells=0
var remaining=0.0
var extensions=0
var meters=0.0
var spent=0

func _init(number):
	ticket=number
	rng.seed=number
	deal()

func deal():
	var pool=range(leg*4,leg*4+4)
	if leg==1:
		if cards[0]==0: pool.erase(6)
		if cards[0]==2: pool.erase(5)
	offers.clear()
	for i in 3: offers.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	contract.plan(ticket,leg)
	side=1-contract.red

func stage():
	return LEGS[leg][side]

func choose(i):
	cards.append(offers[i])
	offers.clear()

func reset_leg():
	contract.begin(side)
	cells=2 if contract.has_relic(0) else 0
	remaining=0
	meters=0
	spent=0

func accomplished(g):
	match g.practice:
		7: return g.city_taken
		8: return g.bridge_taken
		9,10,11: return (g.flight.stamps & (1<<(g.practice-6))) != 0
		12: return g.district.bells==3 or g.district.neon==3
	return false

func settle(g):
	var done=accomplished(g)
	var bonus=contract.close_leg(done)
	var value=g.score+bonus
	results.append([stage(),value,done,spent,contract.state,bonus])
	total+=value
	leg+=1
	if leg<LEGS.size(): deal()

func ready():
	return cells>=(1 if 11 in cards else 2) and remaining<=0

func add(g,n):
	var was=ready()
	cells=mini(2,cells+n)
	if not was and ready(): g.ride.buzz(g,16)

func paired(id):
	return cards.size()>=2 and cards[0]==PARTNER[id] and cards[1]==id

func link(g,id):
	if remaining<=0 or linked or not paired(id): return
	linked=true
	if id in [6,7]: remaining+=1
	else: add(g,1)
	g.ride.message("联动  "+CARDS[id][0])
	g.ride.buzz(g,17)

func fire(g):
	if not ready() or g.air>0 or g.stun>0: return false
	cells-=1 if 11 in cards else 2
	remaining=1.6 if 11 in cards else 3.9 if 10 in cards else 1.9 if 8 in cards else 2.4
	extensions=0
	contract.freeze=1.2 if contract.has_relic(1) else 0.0
	linked=false
	spent+=1
	g.boost=maxf(g.boost,remaining)
	g.impact("轟!!","OVERDRIVE")
	g.ride.buzz(g,32)
	g.play(5)
	return true

func score_event(g,t):
	if t in ["PERFECT EXIT","COUNTER EXIT"]: contract.attempt(g,self,contract.Move.EXIT)
	if cards[0]==3 and g.chain%3==0: add(g,1)
	if t in ["PERFECT EXIT","COUNTER EXIT"] and (cards[0]==0 or (remaining>0 and 6 in cards)): add(g,2)
	if remaining>0 and 7 in cards and t in ["BREAK!","LINK BREAK","SMASH!"]:
		add(g,2)
		link(g,7)
	if t in ["PERFECT EXIT","COUNTER EXIT"]: link(g,6)
	if remaining<=0: return 1
	return (2 if 9 in cards else 1)*(2 if contract.has_relic(2) else 1)

func landed(g,n):
	contract.attempt(g,self,contract.Move.LAND)
	if cards[0]==1: add(g,n)
	if remaining>0 and 4 in cards and extensions<2:
		remaining+=1
		extensions+=1
		link(g,4)

func tick(g,dt):
	var used=contract.tick(g,self,dt)
	if remaining>0:
		remaining=maxf(0,remaining-used)
		g.boost=maxf(g.boost,remaining)
		if 10 in cards and g.chain>0: g.combo_time=maxf(g.combo_time,.2)
	if (g.grind or g.manual) and absf(g.balance)<.31 and (cards[0]==2 or (remaining>0 and 5 in cards)):
		meters+=g.speed*dt
		if meters>=18:
			meters-=18
			add(g,1)
			link(g,5)
