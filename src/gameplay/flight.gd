extends RefCounted
const L=preload("res://src/world/shio_bay.gd")
var current=-1
var cursor=0
var step=1
var taken=0
var complete=0
var marks=0
var balance_m=0.0
var finished=false
var visits=0
var stamps=0
var place=-1
var stamped_at=-999.0

# A stamp records a local action, independent of the original three stars.
func visit(g):
	place=g.Places.index_at(g.s)
	if place<0 or stamps&(1<<place): return
	var earned=false
	match place:
		0: earned=g.sea_done
		1: earned=g.onsen_done
		2: earned=g.city_taken
		3: earned=g.district.stamp or (g.route==L.MAPLE and finished)
		4: earned=g.district.vines==3 or (g.route==L.FALLS and finished)
		5: earned=g.snow_hits==3 or (g.route==L.GLACIER and finished)
		6: earned=g.district.bells==3
		7: earned=g.district.neon==3
	if earned:
		stamps|=1<<place
		stamped_at=g.s

func stamp_count():
	var n=0
	for i in 8: n+=(stamps>>i)&1
	return n

func enter(g):
	visits+=1
	finished=false
	g.reward("LANTERN RUN" if g.route==L.MAPLE else "MIST RUN" if g.route==L.FALLS else "ICE RIDGE",230)

func lantern(g,gold):
	if finished: return
	finished=true
	visit(g)
	g.reward("LANTERN BLOOM" if gold else "LANTERN EXIT",1050 if gold else 480)
	g.ride.buzz(g,24)

func glide(g):
	finished=true
	g.boost=maxf(g.boost,1.65)
	g.reward("ICE FLIGHT",960)
	g.ride.buzz(g,26)

func advance(g,prev):
	if g.route==L.FALLS and not finished and g.manual and absf(g.balance)<.7 and g.s>6800 and g.s<6920:
		balance_m+=g.s-prev
		if balance_m>=32:
			finished=true
			g.boost=maxf(g.boost,1.85)
			g.reward("WATER SKIM",1040)
			g.ride.buzz(g,24)
	# Parallel lines can overlap. Cursor discards only fully passed flights.
	while cursor<L.FLIGHTS.size() and prev>=L.FLIGHTS[cursor][3][0]: cursor+=1
	var active=-1
	for i in range(cursor,L.FLIGHTS.size()):
		var row=L.FLIGHTS[i]
		if row[1][0]-g.s>70: break
		if row[0]==g.route and prev<row[3][0]:
			active=i
			break
	if current!=active:
		current=active
		step=1
		taken=0
	if current<0: return
	var row=L.FLIGHTS[current]
	while step<=3 and g.s>=row[step][0]:
		var point=row[step]
		var match_height=(g.height>=1.2 and not g.pounding) if point[2] else g.air<=0 and not g.grind and not g.wall
		if prev<point[0] and match_height and absf(g.side-4*point[1])<1.58 and g.stun<=0:
			marks+=1
			taken+=1
			if taken==3:
				complete+=1
				g.reward("SWIFT TRIO",710)
				g.boost=maxf(g.boost,1.12)
				g.ride.buzz(g,21)
			else:
				g.reward("SWIFT",140)
				g.ride.buzz(g,8)
		step+=1

func hint(g):
	if g.route==L.MAPLE:
		if finished: return "灯廊点亮   /   左轨回到山口"
		return "灯廊弯道   /   按漂移，青区松手" if g.s<5356 else "左轨回接   /   准备上右墙"
	if g.route==L.FALLS:
		if finished: return "踏水成功   /   左轨回接"
		if g.s>=6920: return "前方右墙   /   准备起跳"
		return "下拉摇杆按漂移   /   平衡滑行 %d / 32 m"%mini(32,int(balance_m))
	if g.route==L.GLACIER:
		var gap=L.GAP_IN-g.s
		if gap>0:
			if gap<=clampf(g.speed*.88-23,4,20) and g.air<=0: return "断桥！  现在起跳"
			return "断桥飞越   /   %d m"%ceili(gap)
		return "右轨回接   /   旧都入口"
	if current<0 or step>3 or g.wall or g.grind or g.on_gap or g.dropping: return ""
	var point=L.FLIGHTS[current][step]
	var gap=point[0]-g.s
	if gap>64 or gap<=0 or g.next_thread()>=0: return ""
	var task="贴地"
	if point[2]:
		task="现在跳！" if gap<=g.speed*.56 and g.air<=0 else "飞越"
	return "追燕 %d/3   /   %s轨%s   %d m"%[taken,["左","中","右"][point[1]+1],task,ceili(gap)]

func position_swift(g):
	g.swift.visible=current>=0 and step<=3 and g.state==g.State.RUNNING
	if not g.swift.visible: return
	var row=L.FLIGHTS[current]
	# Look ahead along the whole flight, even while the player is approaching a mark.
	var d=g.s+21
	var target=2 if d<=row[2][0] else 3
	var goal=row[target]
	var last=row[target-1]
	var u=smoothstep(last[0],goal[0],d)
	var x=4*lerpf(last[1],goal[1],u)
	var y=lerpf(5.2 if last[2] else 2.1,5.2 if goal[2] else 2.1,u)
	if not g.calm: y+=.19*sin(g.elapsed*6)
	var pos=g.Track.point(d,g.route,x,y)
	g.swift.position=pos
	g.swift.look_at(g.Track.point(d+3,g.route,x,y),Vector3.UP)
	if not g.calm: g.swift.rotate_object_local(Vector3.BACK,(last[1]-goal[1])*u*(1-u)*.66)
