extends RefCounted

# Shio Bay course distances (metres). Runs are [start, end, wall side].
const LENGTH=5184
const CHUNK_LENGTH=48
const HURDLES=[534,972,1708,2444,2816,3200,3532,3976,4460,4904]
const PICKUPS=[[296,-1,0],[655,-1,0],[1102,-1,0],[1379,-1,0],[1899,1,0],[2176,-1,0],[2476,1,0],[2780,0,0],[430,0,1],[843,0,2],[1535,0,3],[2960,-1,0],[3216,0,5],[3400,-1,6],[3584,1,6],[3732,0,5],[4008,1,0],[4296,1,7],[4744,-1,7],[5152,0,0]]
const DECKS=[344,748,1416,3104,4592]
const RUNS=[[156,280,1],[1120,1304,1],[2216,2392,-1],[2536,2752,1],[3664,3840,-1],[4208,4400,1],[4984,5136,-1]]
const CRESTS=[2200,2520,3648,4192,4976]
const CORNERS=[-83,207,-288,-494,624,-740,-918,1032,-1164,-1576,1704,-1818,-1999,2112,-2232,2368,-2488,2624,-2744,2840,-2932,3096,-3271,-3401,3575,-3748,3834,-4130,-4231,4317,-4488,4663,-4749,-4852,-4969,5138]
const START=[0,320,680,1400,1920,3000,3260,4056,2420]
const STOP=[LENGTH,608,1080,1760,2140,3920,3660,4976,2852]

const CITY=5
const AURORA=6
const VIADUCT=7
const WINDWAY=8
# Distance, lane, airborne. The middle flag is above the wire crossing.
const WIND_FLAGS=[[2544,-1,false],[2636,0,true],[2732,1,false]]
const ENTRY=[0,-1,-1,-1,1,-1,1,1,1]
const COLOURS=["46ffe8","46ffe8","ffdf46","ffdf46","ff819b","46ffe8","ff49ac","ffce39","9eff43"]
const DISTRICTS=[[0,"樱湾电街"],[608,"朱门海峡"],[1080,"双轨栈桥"],[1760,"汤灯浦"],[2112,"风车岭"],[2880,"货港立交"],[3920,"白浪崖"],[4880,"归潮坡"]]

static func district_at(d):
	for i in range(DISTRICTS.size()-1,-1,-1):
		if d>=DISTRICTS[i][0]: return DISTRICTS[i][1]
	return DISTRICTS[0][1]

const TITLES=["海风环线","跨海支线","虹光线  x2","虹光线  x2","温泉秘境","港城高架","极光线  x3","跨海大桥","风切空廊"]
# Gates are centred on the wheel path. A jump through all three earns a bonus.
const RINGS=[[3352,-1],[3456,0],[3560,1]]
const GALLERIES=[[3296,3392],[4752,4848]]

# Ground route slalom in the two sea galleries. Distance, target lane.
const THREADS=[[3312,-1],[3344,0],[3376,1],[4768,1],[4800,0],[4832,-1]]

static func covered(s):
	for span in GALLERIES:
		if s>=span[0] and s<span[1]: return true
	return false
