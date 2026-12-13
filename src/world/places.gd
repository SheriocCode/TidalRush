extends RefCounted

# A place is a short journey: approach, local activity, and a last sight of
# the district before the next silhouette takes over. These distances also
# drive the travel journal and the developer atlas.
const STOPS=[
	[0,320,616,"樱湾","渡轮码头","ff91bf"],
	[1760,2052,2232,"汤灯浦","河畔汤屋","ff9067"],
	[2880,3216,3912,"潮港","集装箱港","ffc531"],
	[5136,5344,5952,"赤枫山","山寺灯会","ff6039"],
	[6280,6848,7200,"翡翠河","水上市集","4bf2b4"],
	[7264,8352,8632,"白羽岭","雪山缆车","86eaff"],
	[8632,9112,9408,"星钟旧都","钟楼广场","ffc764"],
	[9408,9760,10368,"弧光湾","霓虹总站","fe70bf"]]
const ORIGINS=["日本湘南海岸","日本银山温泉","荷兰鹿特丹","日本京都","泰国水上市集","瑞士阿尔卑斯山区","捷克布拉格","中国香港"]
const GOALS=["乘跨海支线","进入温泉秘境","上港城高架","灯廊出弯或砸印","踏水或双墙弹射","飞断桥或穿三旗","敲响三次钟","双塔充能三次"]

static func index_at(d):
	for i in range(STOPS.size()-1,-1,-1):
		if d>=STOPS[i][0] and d<STOPS[i][2]: return i
	return -1

const INK="172749"
const CREAM="fff1cb"
const RED="ec383f"
const GOLD="ffbf2d"
const T=preload("res://src/world/track.gd")

static func roof(m,x,y,d,w,depth,tint):
	for side in [-1,1]:
		m.box(x+side*w*.24,y,-d,w*.57,.62,depth,tint,-side*.44)

static func boat(m,x,y,d,tint):
	m.box(x,y,-d,2.75,.75,10,INK)
	m.box(x,y+.44,-d,2.88,.19,10,GOLD)
	for a in [-1,1]:
		m.box(x,y+.46,-d+a*5,2,.59,1.5,"aa4f31")
		for b in [-1,1]: m.box(x+a*1.1,y+1.6,-d+b*2,.09,2.5,.1,INK)
	m.box(x,y+2.9,-d,3.4,.33,5.8,tint)
	for j in 3: m.box(x,y+.92,-d+j*1.32-1.3,2.24,.44,1.05,[GOLD,"85cf42",RED][j])

static func inn(m,x,d):
	var level=3+int(d/16)%3
	m.box(x,level*1.55-2,-d,11,level*3.1+1,14,"8f4734")
	for j in level:
		m.box(x,j*3.1,-d,11.3,1.74,14.23,"ffbf5a")
		m.box(x,j*3.1+1.3,-d,12.4,.43,15.4,INK)
	for a in range(-3,4):
		m.box(x+1.68*a,level*1.55-2,-d+7.22,.22,level*3.1,.21,"723731")
		m.box(x-5.74,level*1.55-2,-d+a*2,.25,level*3.1,.22,"723731")
	roof(m,x,level*3.1,d,13,16,INK)
	m.box(x-6,4,-d+6,1.22,3.45,1.37,RED)
	for j in [-1,1]: m.box(x-6,4+j*1.42,-d+6,1.35,.15,1.45,CREAM)

static func village(m,x,d):
	var h=5+int(d/20)%4
	m.box(x,h*.5-2,-d,10,h,10,"953e31" if int(d/20)%2 else "ce6c40")
	m.box(x,h-3,-d,10.4,.55,10.4,CREAM)
	roof(m,x,h-1,d,12,12,INK)
	roof(m,x,h-.47,d,12,12,"efffff")
	m.box(x+2.2,h,-d-2,1.23,4.74,1.35,INK)
	for j in [-3,0,3]:
		m.box(x+j,h-4.3,-d+5.09,1.32,1.55,.22,GOLD)
		m.box(x+signf(-x)*5.1,h-4.3,-d+j,.23,1.55,1.3,GOLD)

static func build(m,d):
	var z=-d
	if d==146:
		# An open-sided ferry pier precedes the first split.
		m.box(-27,-5,z,18,6,84,"425888")
		for j in range(-3,4):
			for x in [-33,-21]: m.box(x,1,z+j*11,.63,8,.7,CREAM)
			m.box(-27,5,z+j*11,15,.52,10.85,"25c8c9" if j%2 else CREAM)
		for j in [-1,1]: boat(m,-40,-7.44,d+j*17,CREAM)
	if d>=1858 and d<2194:
		if d>=1910 and d<=2166:
			var x=T.offset(d,4).x
			m.box(x,-4,z,32,1,4,"24bfc0")
		if d in [1890,1910,2162,2182]: inn(m,34 if d>=2162 else 28,d)
		if d in [1942,1978,2014,2090,2126]:
			inn(m,-21,d)
			m.box(-13,1.2,z,.42,6,.48,INK)
			m.box(-13,4.2,z,1.36,2.4,1.34,RED)
		if d in [1962,1994,2042,2066,2114]:
			for j in 4:
				m.box(-10-j*.7,1.4+j*1.5,z+j*1.4,1.7+.37*j,1.64,2.84,"fff2d2",j*.74,.80)
		if d==2050:
			m.box(-24,-2.7,z,32,.6,60,"4fcada")
			for j in 5: m.box(-20-2*j,-1.85+j*.45,z+9,2.2,1.84,8,"637988")
	if d in [2922,2954,2986,3642,3674]:
		# Freight stacks on the wharf frame the working cranes beyond.
		for i in 3:
			var x=23+i*5
			for j in range(1+(int(d/16)+i)%4):
				var y=-2.3+j*4
				m.box(x,y,z,4.8,3.95,26,[RED,"1486b8","f6a835","27a999"][(int(d/8)+i+j)%4])
				m.box(x,y,z+13.1,.19,3.84,.2,INK)
				m.box(x-2.44,y+.8,z+6,.1,.62,5,CREAM)
	if d in [5266,5298,5394,5426]:
		m.box(23,2.7,z,11,10,17,"fff5d6")
		for j in 3: roof(m,23,8+j*2.5,d,16-3*j,20-j*3,INK)
		for j in range(-2,3):
			m.box(17.4,4.2,z+j*3,.47,7,.4,RED)
			m.box(16.6,5.4,z+j*3,.86,1.43,.87,GOLD)
	if d>=6656 and d<7024:
		# Market on the right bank, waterfall on the opposite bank.
		m.box(29,-2.57,z,36,.66,4,"12b4af")
		if d in [6682,6718,6802,6838,6874,6910,6958,6994]:
			var tint=[GOLD,"e54664","5de2e9"][int(d/32)%3]
			boat(m,16,-1.96,d,tint)
			m.box(28,.16,z,11,.55,17,"a14d32")
			for i in [-1,1]:
				for j in [-1,1]: m.box(28+i*4,1.7,z+j*6,.42,10,.45,INK)
			roof(m,28,7.4,d,13,18,tint)
			for j in 5: m.box(23.4,1,z+5-j*2,1.6,1.24,1.74,[GOLD,RED,"a7ea34"][j%3])
	if d in [8010,8042,8082,8250,8282,8314,8394,8426,8458,8490,8522,8554]:
		village(m,-18,d)
		if d<8180 or d>8490: village(m,19,d+8)
	if d==8186:
		for x in [-37,37]:
			m.box(x,16,z,1.5,38,1.5,INK)
			m.box(x,34,z,5,1.5,4,RED)
		for k in [-1,1]:
			m.box(0,34,z+k*2,76,.18,.17,INK)
			for j in [-1,1]:
				var x=j*16+k*4
				var tag=.86 if k==1 else .92
				m.box(x,32,z+k*2,.25,4,.33,INK,0,tag)
				m.box(x,28.5,z+k*2,5,3.43,3,RED,0,tag)
				m.box(x,29,z+k*2,5.08,1.44,3.1,"9ce6ff",0,tag)
				m.box(x,30.42,z+k*2,5.31,.5,3.42,CREAM,0,tag)
	if d>=8976 and d<9228:
		m.box(-20,-2.2,z,26,.82,4,"dd9864")
		if d in [8986,9058,9146,9190]:
			m.box(-14,.03,z,5,1.72,8,"954332")
			for j in 5: m.box(-14,3.73,z+j*1.7-3.4,6,.47,1.7,CREAM if j%2 else RED)
			for j in [-1,1]: m.box(-16,2,z+j*3,.22,4,.19,INK)
	if d in [9490,9530,9610,9770,9826,9890,10062,10158]:
		var side=1 if d<9544 or d>9730 else -1
		var x=side*(27 if d<10000 else 21)
		var tint=["ff307d","33ecf9",GOLD][int(d/32)%3]
		m.box(x,12,z,2.6,17,2.3,INK)
		m.box(x,12,z+1.2,2.13,16,.26,tint)
		for j in 5:
			m.box(x,6+j*3,z+1.4,1.49,1.49,.26,INK,.785)
			m.box(x,6+j*3,z+1.6,.72,.72,.22,CREAM)
