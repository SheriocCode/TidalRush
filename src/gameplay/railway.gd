extends RefCounted

# Node keys are stable save IDs. The numeric handle only binds the shared
# Shio Bay simulation to a station, never to a position in the practice menu.
const COLUMNS=[[13,7,8],[14,9,10],[11,15,16]]
const NODES={
	13:{"id":"sakura","name":"樱湾","color":"ff92b0","track":[0,1088],"zone":[144,494],"job":"左轨进入跨海支线","pass":"海风帆","effect":"跨海入线补满能量","hint":"320 m 前切左，随后可跳上虹光线"},
	7:{"id":"port","name":"潮港","color":"ffb530","track":[2880,3952],"zone":[3110,3470],"job":"进入港城高架","pass":"吊臂弹射","effect":"进入高架推进 1.5 秒","hint":"3000 m 前靠左，特技落地解锁极光线"},
	8:{"id":"strait","name":"风见海峡","color":"43d5ff","track":[3952,5184],"zone":[4150,4550],"job":"登上跨海大桥","pass":"燕群领航","effect":"桥上每次追燕补 25 能量","hint":"4056 m 前靠右，跟上三只飞燕"},
	14:{"id":"onsen","name":"汤灯浦","color":"ff986d","track":[1640,2712],"zone":[1790,2170],"job":"砸机关后进温泉","pass":"暖汤回流","effect":"进温泉补满能量并推进","hint":"1800–1880 m 砸地，1920 m 前靠右"},
	9:{"id":"maple","name":"赤枫山","color":"ff6047","track":[5184,6336],"zone":[5460,5890],"job":"点亮灯廊或砸印","pass":"灯火长明","effect":"完成灯廊或砸印保连 6 秒","hint":"左进灯廊松漂移，或跳起砸红印"},
	10:{"id":"river","name":"翡翠河","color":"41edaa","track":[6336,7296],"zone":[6560,7040],"job":"踏水或双墙弹射","pass":"飞瀑回响","effect":"弹墙或踏水推进 2.4 秒","hint":"左上栈道平衡滑行，或连续蹬墙"},
	11:{"id":"alps","name":"白羽岭","color":"90e5ff","track":[7296,8448],"zone":[7470,7940],"job":"飞越断桥或穿三旗","pass":"冰川电容","effect":"每次穿旗或飞桥补 30 能量","hint":"右中左穿旗，或右进断桥再起跳","finale":"slalom"},
	15:{"id":"clock","name":"星钟旧都","color":"ffca55","track":[8448,9408],"zone":[8600,9000],"job":"敲响三座钟门","pass":"钟摆节拍","effect":"每次敲钟保连 4 秒","hint":"金环内贴地轻点漂移，共三次","finale":"chimes"},
	16:{"id":"arc","name":"弧光湾","color":"fe71bf","track":[9408,10368],"zone":[9548,9990],"job":"双塔光轨充能三次","pass":"霓虹脉冲","effect":"每次充能推进 1.6 秒","hint":"右跳入光轨，右地、中空转体、左地","finale":"voltage"}}

static func pair(number,leg,via):
	var pool=COLUMNS[leg]
	var offset=0 if leg==0 else COLUMNS[leg-1].find(via)+1
	var first=posmod(number%3+floori(number/float([1,3,9][leg]))+offset,3)
	return [pool[first],pool[(first+1)%3]]

static func finale_status(g):
	match NODES[g.practice].get("finale",""):
		"slalom": return "断桥已飞越" if g.flight.finished and g.route==g.Track.Layout.GLACIER else "穿旗 %d/3 或飞断桥"%g.snow_hits
		"chimes": return "钟门  %d / 3"%g.district.bells
		"voltage": return "双塔充能  %d / 3"%g.district.neon
	return ""

static func done(g):
	match g.practice:
		13: return g.sea_done
		7: return g.city_taken
		8: return g.bridge_taken
		14: return g.onsen_done
		9,10,11: return (g.flight.stamps & (1<<(g.practice-6))) != 0
		15: return g.district.bells==3
		16: return g.district.neon==3
	return false

# Apply after standard combo accounting. No nested rewards.
static func trigger(g,t):
	match g.practice:
		13:
			if t!="BAY LINK": return false
			g.power=100
		7:
			if t!="PORT LINK": return false
			g.boost=maxf(g.boost,1.5)
		8:
			if t not in ["SWIFT","SWIFT TRIO"]: return false
			g.power=minf(100,g.power+25)
		14:
			if t!="ONSEN": return false
			g.power=100
			g.boost=maxf(g.boost,1.8)
		9:
			if t not in ["LANTERN BLOOM","LANTERN EXIT","MAPLE SEAL"]: return false
			g.regional_hold=6.0
		10:
			if t not in ["VINE SLING","CANOPY DOUBLE","WATER SKIM"]: return false
			g.boost=maxf(g.boost,2.4)
		11:
			if t not in ["SLALOM","SNOW SWEEP","ICE FLIGHT"]: return false
			g.power=minf(100,g.power+30)
		15:
			if t not in ["CHIME","CLOCK CHORUS"]: return false
			g.regional_hold=4.0
		16:
			if t not in ["VOLT","LIGHT SPEED"]: return false
			g.boost=maxf(g.boost,1.6)
		_: return false
	return true
