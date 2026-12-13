extends RefCounted

const L=preload("res://src/world/shio_bay.gd")
var stamp=false
var vines=0
var ice=0
var bells=0
var last_bell=-1
var neon=0
var skyline=false

# Each wall has one spring. Jumping between ordinary wall bands still works.
func spring(g):
	var bit=1 if g.s>=6500 and g.s<6704 else 2 if g.s>=7008 and g.s<7200 else 0
	if bit==0 or vines&bit or g.wall_time<.15: return
	vines|=bit
	g.vy=23.8
	g.air=g.ride.touchdown(g,0)
	g.boost=maxf(g.boost,1.48)
	g.ride.launch=.78
	g.ride.buzz(g,28)
	g.reward("CANOPY DOUBLE" if vines==3 else "VINE SLING",780)

func pound(g):
	if stamp or g.s<L.STAMP[0] or g.s>L.STAMP[1]: return false
	stamp=true
	g.reward("MAPLE SEAL",760)
	g.boost=maxf(g.boost,2.4)
	g.ride.buzz(g,32)
	return true

# Bank precise snow exits until the descent. Each successful flag cashes one.
func carve(g):
	if g.s>=7480 and g.s<7940: ice=mini(3,ice+1)

func chime(g):
	if g.air>0 or g.wall or g.grind or g.stun>0: return
	for d in L.BELLS:
		if d<=last_bell or absf(g.s-d)>L.BELL_RADIUS: continue
		last_bell=d
		bells+=1
		g.reward("CLOCK CHORUS" if bells==3 else "CHIME",1120 if bells==3 else 380)
		g.audio.toll(bells)
		g.ride.buzz(g,12+6*bells)
		if bells==3: g.boost=maxf(g.boost,2.35)
		return

func cross(g,prev):
	if g.route!=L.SKYLINE: return
	for gate in L.NEON:
		if prev<gate[0] and g.s>=gate[0] and absf(g.side-4*gate[1])<1.55:
			if gate[1]==0:
				if g.height<1.2 or g.pounding or (not g.spinning and g.ride.moves.is_empty()): continue
			elif g.air>0: continue
			neon+=1
			g.boost=maxf(g.boost,2.5 if neon==3 else 1.18)
			g.reward("LIGHT SPEED" if neon==3 else "VOLT",960 if neon==3 else 320)
			g.ride.buzz(g,20)

func hint(g):
	var s=g.s
	if s>=5660 and s<L.STAMP[1] and not stamp and not g.wall and not g.grind:
		if g.air>0: return "红印上方向下划砸地！" if s>=L.STAMP[0]-9 else "对准红印   /   准备砸地"
		return "红印   /   跳起下划砸地" if s>=5716 else "山口红印   /   准备跳起"
	if s>=6420 and s<7200:
		if g.wall and g.wall_bonus>0: return "藤蔓蓄满   /   点跳跃弹射！"
		if s>=6440 and s<6500: return "左轨起跳按漂移   /   贴藤墙"
		if s>=6940 and s<7008: return "右轨起跳按漂移   /   贴藤墙"
	if s>=7390 and s<7660 and g.air<=0: return "雪岭蓄速   /   完美出弯存冰晶"
	if s>=8958 and s<=L.BELLS[-1]+L.BELL_RADIUS:
		for d in L.BELLS:
			if d<=last_bell or d+L.BELL_RADIUS<s: continue
			if s>=d-L.BELL_RADIUS: return "敲钟！   /   点漂移"
			return "金环内轻点漂移   /   %d m"%ceili(d-s)
	if s>=9468 and s<L.START[L.SKYLINE]:
		return "靠右上跳台进双塔   /   左中走街道"
	if g.route==L.SKYLINE:
		for gate in L.NEON:
			if gate[0]>s and gate[1]==0:
				if g.air>0: return "空中再点跳跃   /   旋转穿环！" if not g.spinning and g.ride.moves.is_empty() else "保持中线   /   穿过电环"
				return "现在起跳！   /   空中再点跳跃" if gate[0]-s<g.speed*.64 else "中轨跳起再点跳跃   /   %d m"%ceili(gate[0]-s)
			if gate[0]>s: return "光轨充能   /   %s轨贴地  %d m"%[["左","中","右"][gate[1]+1],ceili(gate[0]-s)]
		return "双塔光轨   /   左侧回到海湾"
	return ""
