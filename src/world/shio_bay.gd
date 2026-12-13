extends RefCounted

# Shio Bay course distances (metres). Runs are [start, end, wall side].
const LENGTH=10368
const CHUNK_LENGTH=48
const HURDLES=[534,972,1708,2444,2736,3088,3532,4016,4344,4904,5384,6792,7616,8288,8816,9480,9848,10212]
const PICKUPS=[[296,-1,0],[655,-1,0],[1102,-1,0],[1379,-1,0],[1899,1,0],[2176,-1,0],[2476,1,0],[2780,0,0],[430,0,1],[843,0,2],[1535,0,3],[2960,-1,0],[3216,0,5],[3400,-1,6],[3584,1,6],[3732,0,5],[4008,1,0],[4296,1,7],[4744,-1,7],[5152,0,0],[5320,-1,0],[5636,0,0],[5940,1,0],[6368,1,0],[6744,-1,0],[7060,0,0],[7400,1,0],[7800,0,0],[8232,-1,0],[8576,0,0],[8912,1,0],[9356,0,0],[9660,-1,0],[10060,0,0],[10332,1,0]]
const DECKS=[344,748,1416,3104,4592,5264,6864,7456,8528,9488]
const RUNS=[[156,280,1],[1120,1304,1],[2216,2392,-1],[2536,2752,1],[3664,3840,-1],[4208,4400,1],[4984,5136,-1],[5504,5728,1],[6500,6704,-1],[7008,7200,1],[7700,7912,-1],[8752,8960,1],[9600,9808,-1],[10048,10240,1]]
const CRESTS=[2200,2520,3648,4192,4976,5488,6484,6992,7684,8736,9584,10032]
const CORNERS=[-83,207,-288,-494,624,-740,-918,1032,-1164,-1576,1704,-1818,-1999,2112,-2232,2368,-2488,2624,-2744,2840,-2932,3096,-3271,-3401,3575,-3748,3834,-4130,-4231,4317,-4488,4663,-4749,-4852,-4969,5138,-5250,-5802,5930,-6166,6294,6846,-6978,-7530,7658,-7894,8022,8574,-8706,-9258,9386,-9622,9750,10302]
const START=[0,320,680,1400,1920,3000,3260,4056,2420,9544,5224,6760,8216]
const STOP=[LENGTH,608,1080,1760,2192,3920,3660,4976,2852,10000,5464,6968,8480]

const CITY=5
const AURORA=6
const VIADUCT=7
const WINDWAY=8
const SKYLINE=9
const MAPLE=10
const FALLS=11
const GLACIER=12
const GAP_IN=8344
const GAP_OUT=8364
# Each flight is [route, [metres, lane, jump], ...]. Space the last landing
# clear of switches. The same samples drive the bird, track paint and scoring.
const FLIGHTS=[
	[7,[4160,0,false],[4240,1,true],[4320,1,false]],
	[0,[6852,1,false],[6936,1,true],[6992,0,false]]
]

# Start / release / breathing space / main memory. Distances stay locked
# to the world, independent of player speed, frame rate and practice starts.
const SCORE=[
	[0,288,552,"电街挑线"],
	[608,792,1036,"朱门破浪"],
	[1256,1336,1740,"断轨飞跃"],
	[1912,2000,2460,"汤灯回湾"],
	[2544,2652,3136,"风车弹射"],
	[3224,3352,3852,"极光立交"],
	[3952,4152,4408,"跨海追燕"],
	[4552,4768,5104,"崖廊冲出"],
	[5208,5336,5800,"千灯落印"],
	[5864,6056,6328,"穿山见绿"],
	[6500,6824,7204,"飞瀑踏水"],
	[7296,7684,7916,"雪岭俯冲"],
	[7980,8300,8480,"冰川断桥"],
	[8720,9024,9280,"古城三响"],
	[9472,9652,10240,"双塔归航"]
]

static func phrase(d):
	for i in range(SCORE.size()-1,-1,-1):
		if d>=SCORE[i][0]: return SCORE[i]
	return SCORE[0]

static func rest(d):
	var beat=phrase(d)
	return d>=beat[2]

static func accent(d):
	var beat=phrase(d)
	var t=d-beat[1]
	return smoothstep(-32,12,t)*(1.0-smoothstep(64,144,t))
const BELLS=[9024,9112,9200]
const BELL_RADIUS=10
const STAMP=[5748,5812]
const NEON=[[9652,1],[9760,0],[9868,-1]]
# Distance, lane, airborne. The middle flag is above the wire crossing.
const WIND_FLAGS=[[2544,-1,false],[2636,0,true],[2732,1,false]]
const ENTRY=[0,-1,-1,-1,1,-1,1,1,1,1,-1,-1,1]
const COLOURS=["46ffe8","46ffe8","ffdf46","ffdf46","ff819b","46ffe8","ff49ac","ffce39","9eff43","fa70ff","ff672a","52ffbc","8feaff"]
const DISTRICTS=[[0,"樱湾电街"],[608,"朱门海峡"],[1080,"双轨栈桥"],[1760,"汤灯浦"],[2112,"风车岭"],[2880,"货港立交"],[3920,"白浪崖"],[4880,"归潮坡"],[5184,"赤枫山口"],[5952,"青岚隧道"],[6336,"翡翠雨林"],[7296,"白羽雪岭"],[8448,"星钟旧都"],[9408,"弧光新城"]]

static func district_at(d):
	for i in range(DISTRICTS.size()-1,-1,-1):
		if d>=DISTRICTS[i][0]: return DISTRICTS[i][1]
	return DISTRICTS[0][1]

const TITLES=["海风环线","跨海支线","虹光线  x2","虹光线  x2","温泉秘境","港城高架","极光线  x3","跨海大桥","风切空廊","双塔光轨  x2","千灯回廊","飞瀑栈道","冰川飞断"]
# Gates are centred on the wheel path. A jump through all three earns a bonus.
const RINGS=[[3352,-1],[3456,0],[3560,1]]
const GALLERIES=[[3296,3392],[4752,4848],[5952,6336]]

# Ground route slalom in the two sea galleries. Distance, target lane.
const THREADS=[[3312,-1],[3344,0],[3376,1],[4768,1],[4800,0],[4832,-1],[6056,-1],[6136,1],[6216,0]]
const SNOW_GATES=[[7992,1],[8072,0],[8152,-1]]

static func covered(s):
	for span in GALLERIES:
		if s>=span[0] and s<span[1]: return true
	return false
