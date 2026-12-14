extends Node2D
var g
var font=SystemFont.new()
var navy=Color("080916")
var lemon=Color("fff000")
var mint=Color("29ffda")
var pink=Color("ff4089")
var w=1280.0
var h=720.0

func _ready():
	font.font_names=["Arial","Roboto","Microsoft YaHei","Noto Sans CJK SC"]
	font.font_weight=900

func label(x,y,t,sz,c=Color.WHITE,center=false,stroke=0):
	var pos=Vector2(x,y)
	if center: pos.x-=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x/2
	draw_set_transform_matrix(Transform2D(0,Vector2.ONE,.14,pos))
	if stroke: draw_string_outline(font,Vector2.ZERO,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,stroke,navy)
	draw_string(font,Vector2.ZERO,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
	draw_set_transform(Vector2.ZERO)

func slab(x,y,b,a,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x+12,y),Vector2(x+b+12,y),Vector2(x+b,y+a),Vector2(x,y+a)]),c)

func pad():
	return Vector2(181,h-147)

func in_pad(p):
	return p.distance_to(pad())<146 or (p.x<minf(w*.32,460) and p.y>h*.57)

func route_map():
	var origin=Vector2(142,236)
	draw_circle(origin,84,Color("101633d9"))
	if g.Track.atlas:
		var map=g.Track.atlas
		for k in [0]+map.lines:
			var pts=PackedVector2Array()
			var start=map.origin if k==0 else g.Track.START[k]
			var end=map.end if k==0 else g.Track.STOP[k]
			for i in 65:
				var d=lerpf(start,end,i/64.0)
				pts.append(origin+map_dot(d,k))
			draw_polyline(pts,mint if k==0 else Color(g.Track.Layout.COLOURS[k]),3,true)
		if g.crisis.active:
			for row in g.crisis.FIELDS[g.practice]:
				draw_circle(origin+map_dot(row[0],0),4,pink)
		draw_circle(origin+map_dot(g.s,g.route),7,navy)
		draw_circle(origin+map_dot(g.s,g.route),5,Color.WHITE)
		return
	draw_arc(origin,60,0,TAU,60,Color("8193bd"),5,true)
	draw_arc(origin,60,-PI/2,-PI/2+TAU*minf(1,g.s/g.END),60,mint,5,true)
	for k in range(1,g.Track.START.size()):
		if k in [2,3] and not (g.sky_ready or g.route==k): continue
		if k==4 and not g.spring_key: continue
		var pts=PackedVector2Array()
		for i in 25:
			var d=lerpf(g.Track.START[k],g.Track.STOP[k],i/24.0)
			pts.append(origin+Vector2.from_angle(TAU*d/g.END-PI/2)*(60+g.Track.offset(d,k).x*.46))
		draw_polyline(pts,Color(g.Track.Layout.COLOURS[k]),4,true)
	var player=origin+Vector2.from_angle(TAU*g.s/g.END-PI/2)*(60+g.Track.offset(g.s,g.route).x*.46)
	draw_circle(player,9,navy)
	draw_circle(player,6,Color.WHITE)
	label(origin.x,origin.y+4,"%d / 3"%g.stars,20,lemon,true)
	label(origin.x,origin.y+26,"路线",14,Color.WHITE,true)

func map_dot(d,k):
	var point=g.Track.point(d,k)
	return Vector2(point.x*.52,62+124*point.z/(g.arrival()-g.departure()))

func controls():
	var p=g.pad_origin if g.joystick!=-9 else pad()
	var r=g.ride
	var active=g.joystick!=-9
	var balancing=g.grind or g.manual
	var line=mint if balancing or r.braking else Color("ffffffbb")
	draw_circle(p,96,Color("081d3c74"))
	draw_arc(p,96,0,TAU,56,navy,6,true)
	draw_arc(p,94,0,TAU,50,line,2,true)
	for d in [-1,1]:
		var center=p+Vector2(74*d,0)
		draw_polyline(PackedVector2Array([center+Vector2(-d*10,-13),center,center+Vector2(-d*10,13)]),line,6,true)
	var knob=p+g.stick*68
	if active:
		draw_line(p,knob,Color("47ffdb72"),16,true)
		if balancing:
			draw_arc(p,101,-PI*.5-1.25,-PI*.5+1.25,24,navy,9,true)
			var mark=-PI*.5+clampf(g.balance,-1,1)*1.25
			draw_arc(p,101,-PI*.5-.38,-PI*.5+.38,14,mint,6,true)
			draw_circle(p+Vector2.from_angle(mark)*101,7,lemon)
	draw_circle(knob,43,Color("07142ac9"))
	draw_circle(knob,40,line)
	draw_circle(knob,34,mint if active else Color("fff4d9"))
	draw_line(knob-Vector2(12,0),knob+Vector2(12,0),navy,4,true)
	var b=buttons()
	var j=b[2]
	var air=g.air>0
	var linked=not g.follow_swipe.is_empty()
	var rebound=g.can_rejump()
	var near_rail=air and g.rail_contact_time()<=r.APPROACH_WINDOW
	var jp=not r.touch_trick.is_empty() or g.charge_id!=-9 or linked
	var radius=69 if jp else 77
	var charged=r.vault_ready(g) or r.edge_time>0
	var color=mint if air or charged else lemon
	var tip=r.tip_ready(g)
	if charged: draw_circle(j,radius+12,pink if tip else lemon,false,7 if tip else 5,true)
	draw_circle(j+Vector2(1,6),radius+5,navy)
	draw_circle(j,radius+4,navy)
	draw_circle(j,radius,color)
	draw_arc(j,radius-5,.23,PI-.23,28,Color("00bfba") if color==mint else Color("ff9229"),9,true)
	draw_arc(j,radius-7,3.8,4.72,14,Color.WHITE,4,true)
	for i in [-1,0,1]:
		var a=i*.89-PI*.5
		var n=Vector2.from_angle(a)
		var f=n.orthogonal()
		var c=j+n*(radius+13)
		draw_polyline(PackedVector2Array([c-f*9,c+n*7,c+f*9]),color,4,true)
	label(j.x,j.y+4,"LAUNCH" if charged else "180°" if near_rail else "LINK" if rebound else "TRICK" if air else "JUMP",24 if charged else 28,navy,true)
	label(j.x,j.y+30,"极限弹射" if tip else "弹射离轨" if charged else "已预输入" if r.approach_turn!=0 else "横划接轨" if near_rail else "已接跳" if g.buffered>0 or g.landing_finger!=-9 else "按住接跳" if rebound else "转向连招" if linked and air else "滑动特技" if air else "横滑转体" if g.grind else "蹬墙跳" if g.wall else "蓄力跳",17,navy,true)
	if air and g.spinning and not near_rail and not rebound:
		var count=r.trick_queue.size()+1
		var moves={-2:"BACK",-1:"ROLL",0:"SPIN",1:"ROLL",2:"FLIP",3:"180"}
		for i in count:
			var x=w*.5+(i-(count-1)*.5)*88
			var axis=r.spinning_axis if i==0 else r.trick_queue[i-1]
			slab(x-40,h-62,80,35,navy)
			slab(x-37,h-59,74,29,lemon if i==0 else mint)
			label(x,h-37,moves[axis],19,navy,true)
	if g.charge>0:
		var level=g.charge_level()
		draw_arc(j,radius+5,0,TAU,56,navy,11,true)
		draw_arc(j,radius+5,-PI*.5,TAU*g.charge/.6-PI*.5,56,mint if level<3 else lemon,6,true)
		# Place a second readout outside the thumb's footprint.
		var x=w*.5
		var y=h-43
		for i in 3:
			slab(x-76+i*49,y,46,18,navy)
			slab(x-73+i*49,y+3,40,12,([mint,lemon,pink][i] if level>i else Color("364370")))
		if level==3: label(x,y-9,"满蓄力",22,lemon,true,6)
	var brake=b[3]
	var down=not g.held.is_empty()
	if linked:
		draw_arc(brake,72,PI*1.14,PI*1.86,24,mint,5,true)
	var release_now=r.braking and absf(r.distance)<=r.perfect_radius(g) and r.torque>=.29 and r.loaded>=.22
	var land_now=g.air<=r.TOUCHDOWN and r.landing_prompt(g)
	var by=brake.y-37+(5 if down else 0)
	if release_now or land_now: slab(brake.x-99,by-6,187,94,lemon)
	slab(brake.x-98,by-5,185,95,navy)
	slab(brake.x-93,by,175,80,lemon if down else mint)
	slab(brake.x-94,by,5,80,pink if down else mint)
	if down and r.braking: slab(brake.x-86,by+72,161*clampf(r.torque,0,1),5,navy)
	label(brake.x,by+36,"LAND" if land_now else "松手!" if release_now else "↑ FLIP" if linked else "DRIFT",29,navy,true)
	label(brake.x,by+62,"点按落地" if land_now else "完美出弯" if release_now else "横划滚转" if linked else "上滑起跳" if down else "刹车漂移",16,navy,true)
	var z=b[4]
	var running=g.boost>0 and not air
	var over_ready=g.tour!=null and g.tour.ready() and not air and g.stun<=0
	var ready=not g.pounding and (air or over_ready or (g.power>=35 and not running))
	var fill=mint if running else pink if ready else Color("a3b1cf")
	var rad=47 if g.pounding else 52
	draw_circle(z+Vector2(1,5),63,navy)
	draw_circle(z,63,navy)
	draw_circle(z,rad,fill)
	draw_arc(z,57,-PI*.5,TAU*g.power/100-PI*.5,52,mint if ready else Color.WHITE,5,true)
	if not air:
		var threshold=Vector2.from_angle(TAU*.35-PI*.5)
		draw_line(z+threshold*52,z+threshold*62,lemon,4)
	var mode="SLAM" if air else "RUSH" if running else "BOOST"
	var detail="砸地" if air else "%.1f s"%g.boost if running else "%d%%"%int(g.power)
	if g.tour!=null:
		var tour=g.tour
		slab(z.x-66,z.y-106,127,31,navy)
		label(z.x,z.y-84,tour.CARDS[tour.cards[0]][0],17,mint,true)
		for cell in (1 if 11 in tour.cards else 2):
			slab(z.x-54+cell*55,z.y-74,104 if 11 in tour.cards else 49,7,lemon if cell<tour.cells else navy)
		if over_ready:
			draw_circle(z,rad,lemon)
			mode="超频"
			detail="点按释放"
		elif tour.remaining>0 and not air:
			mode="MAX"
			detail="%.1f s"%tour.remaining
	label(z.x,z.y+4,mode,22,navy,true)
	label(z.x,z.y+27,detail,17,navy,true)
	draw_circle(b[5],34,navy)
	draw_circle(b[5],29,Color.WHITE,false,3,true)
	for i in [-1,1]: draw_line(b[5]+Vector2(i*6,-10),b[5]+Vector2(i*6,10),Color.WHITE,6,true)

func drift_marker(v):
	var m=absf(v)
	if m<=12: return v/29.0
	return signf(v)*lerpf(12.0/29.0,1,clampf((m-12)/32.0,0,1))

func wall_meter():
	var run=g.Track.section(g.s)
	if run.is_empty(): return
	var dist=g.s-run[0]
	var step=maxi(0,ceili((dist-36)/48.0))
	var x=w*.5+run[2]*204
	var y=h*.52
	var goal=g.Track.gate_height(step)
	var marker=y+(2.5-g.height)*53
	slab(x-19,y-90,38,180,navy)
	draw_line(Vector2(x,y-76),Vector2(x,y+76),Color("484470"),12)
	if 36+step*48<run[1]-run[0]:
		var zone=y+(2.5-goal)*53
		draw_line(Vector2(x,zone-30),Vector2(x,zone+30),mint,19)
	draw_line(Vector2(x-28,marker),Vector2(x+28,marker),navy,13)
	draw_line(Vector2(x-26,marker),Vector2(x+26,marker),lemon,6)
	label(x,y+116,"HIT %02d"%g.wall_hits,20,mint,true,5)
	if g.wall_bonus>0:
		slab(x-49,y-129,98,30,navy)
		slab(x-46,y-126,92*g.wall_bonus/.52,24,lemon)
		label(x,y+146,"漂移键左划" if run[2]>0 else "漂移键右划",19,lemon,true,5)

func meter():
	if g.wall: wall_meter()
	var r=g.ride
	var balancing=g.manual or g.grind
	var x=w*.5
	var y=minf(h*.28,222.0)
	var upcoming=g.crisis.age<0 and not g.Track.Layout.rest(g.s) and r.target!=0 and r.distance>=0 and g.air<=0 and not g.wall and not r.latched
	if r.braking or balancing:
		var pos=g.balance if balancing else drift_marker(-r.distance)
		var center=.31 if balancing else r.perfect_radius(g)/29.0
		var amber=.76 if balancing else r.GOOD/29.0
		var success=absf(pos)<=center and (balancing or (r.loaded>=.22 and r.torque>=.29))
		var span=179.0
		slab(x-206,y-19,400,39,Color("081430de"))
		for e in [[1.0,pink],[amber,lemon],[center,mint]]:
			draw_line(Vector2(x-span*e[0],y),Vector2(x+span*e[0],y),e[1],12,true)
		# Small hollow diamond predicts inertia after releasing the stick.
		if balancing:
			var future=clampf(pos+r.correction*.16,-1,1)
			var q=Vector2(x+future*span,y)
			if absf(future-pos)>.055:
				draw_line(Vector2(x+pos*span,y),q,navy,3,true)
				draw_polyline(PackedVector2Array([q+Vector2(0,-8),q+Vector2(7,0),q+Vector2(0,8),q-Vector2(7,0),q+Vector2(0,-8)]),navy,3,true)
		var px=x+pos*span
		draw_line(Vector2(px,y-18),Vector2(px,y+18),navy,11,true)
		draw_line(Vector2(px,y-18),Vector2(px,y+18),Color.WHITE,5,true)
		var caption=""
		if balancing:
			caption=("车头平衡" if r.nose else "车尾平衡") if g.manual else ("甜点区  x3" if success else "向左修正" if pos>0 else "向右修正")
			if g.grind and r.rail_eta(g)<1.2:
				var ready=r.vault_ready(g)
				var remaining=clampf(r.rail_eta(g)/1.2,0,1)
				draw_line(Vector2(x-132,y+28),Vector2(x+132,y+28),navy,8)
				draw_line(Vector2(x-132,y+28),Vector2(x-132+264*remaining,y+28),mint if ready else lemon,5)
				draw_line(Vector2(x-132,y+28),Vector2(x-132+264*r.TIP_WINDOW/1.2,y+28),pink,6)
				caption="极限弹射！" if r.tip_ready(g) else "点跳跃  /  弹射" if ready else caption
				label(x,y+61,"保持居中    /    轨尾 %.2f s"%maxf(0,r.rail_eta(g)),19,lemon,true,5)
			elif r.queued_turn!=0:
				label(x,y+53,"已衔接下一次转体",19,mint,true,5)
			elif g.cross_aimed():
				var destination="磨轨" if g.wire else "悬线"
				var prompt="松开跳跃" if g.charge_id!=-9 else "点跳跃"
				label(x,y+53,prompt+"  /  转入"+destination,19,mint,true,5)
			elif g.cross_open() and r.rail_time<2:
				label(x,y+53,"上推跳跃换轨   /   按漂移跳向墙面",19,Color.WHITE,true,6)
			elif g.grind and g.s<280 and r.rail_time<2:
				label(x,y+53,"横滑跳跃键   /   转体 180°",19,Color.WHITE,true,6)
			if r.danger>0:
				draw_line(Vector2(x-100,y+19),Vector2(x-100+200*r.danger/r.GRACE,y+19),pink,6)
		else:
			caption="松手！" if success else ("压左弯" if r.direction<0 else "压右弯") if r.distance>0 else "出弯"
			var fill=minf(1.0,minf(r.torque/.29,r.loaded/.22))
			if fill<1:
				draw_line(Vector2(x-90,y+23),Vector2(x+90,y+23),navy,6)
				draw_line(Vector2(x-90,y+23),Vector2(x-90+180*fill,y+23),lemon,4)
			if r.counter_ready:
				caption="反打！松手" if success else "反打就绪"
			elif r.can_counter(g):
				label(x,y+54,"向右反打  >>" if r.direction<0 else "<<  向左反打",22,lemon,true,5)
			elif r.distance>r.perfect_radius(g):
				label(x,y+54,"%.2f s   /   青区松手"%(r.distance/maxf(1,g.speed)),19,Color.WHITE,true,5)
		label(x,y-35,caption,32 if success else 25,mint if success else Color.WHITE,true,7)
	elif r.feedback_t>.08 and (g.burst_time<=0 or g.calm) and not (g.s>106 and g.s<162):
		label(x,y-26,r.feedback,35,lemon,true,8)
	else:
		var hint=g.route_hint()
		if hint=="" and g.route==0 and g.upcoming<g.speed*1.2 and g.boost<=0 and g.air<=0:
			hint="起跳     %02d m"%int(g.upcoming)
		if g.s>99 and g.s<162 and hint!="": upcoming=false
		if hint=="" and upcoming:
			if r.distance>r.LEAD: hint=("左弯" if r.direction<0 else "右弯")+"   /   准备刹车"
			else: hint=("<<  左弯" if r.direction<0 else "右弯  >>")+"    按住漂移"
		if hint=="" and g.wall: hint="WALL RIDE"
		if hint=="" and g.air>0 and r.moves.size()>0: hint=" + ".join(r.moves)
		if hint=="" and g.air>.6 and g.practice and not g.spinning:
			hint="跳跃键   /   左上后翻   ·   右上换向"
		if hint=="" and g.flash>0 and (g.calm or g.burst_time<=0 or g.cue!=g.burst_title): hint=g.cue
		if hint!="":
			var size_px=21 if hint.length()>19 else 25
			var width=font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x+36
			slab(x-width*.5-6,y-66,width,42,navy)
			slab(x-width*.5-6,y-66,5,42,lemon if upcoming else mint)
			label(x,y-36,hint,size_px,lemon if upcoming else Color.WHITE,true)

func streaks():
	if g.calm: return
	var r=g.ride
	var rush=maxf(g.chase.surge,g.chase.pace*.66)
	var punch=smoothstep(.58,1.0,g.ride.launch)
	var accent=pink if g.ride.style.rank>=5 else mint if g.boost>0 else lemon
	if g.stun>0 or g.burst_time>.15: rush=1.0
	if rush>.14:
		var center=g.chase.focus*Vector2(w,h)
		var total=roundi(lerpf(9,36,rush))
		for i in (ceili(total*.5) if g.eco else total):
			var v=Vector2.from_angle(i*2.39996)
			var extent=minf((w-center.x if v.x>0 else center.x)/maxf(.001,absf(v.x)),(h-center.y if v.y>0 else center.y)/maxf(.001,absf(v.y)))
			var root=center+v*(extent+5)
			var offset=v.orthogonal()*(3+i%6+punch*4.0)
			var phase=fmod(i*.73+g.elapsed*1.86,1.0)
			var tip=center+v*extent*(.98-(.10+.26*rush)*(1-phase))
			draw_colored_polygon(PackedVector2Array([root-offset,tip,root+offset]),navy)
			if punch>.1 and i%4==1 and not g.eco:
				var edge=root+offset*1.42
				draw_colored_polygon(PackedVector2Array([edge,tip.lerp(edge,.34),edge+offset*.48]),accent)
			if i%3==0:
				draw_colored_polygon(PackedVector2Array([root-offset*.65,tip.lerp(root,.19),root+offset*.65]),Color.WHITE)
	# Grinding uses world-space sparks. Keep a small fallback on budget devices.
	if g.grind and not g.eco: return
	if g.spinning or (g.air>0 and not g.wall): return
	if g.landing>0 or absf(g.drift)>.25 or g.grind or g.wall or g.boost>0:
		for i in [-1,1]:
			var anchor=g.train.to_global(Vector3(i*.96,.32,-2.85 if r.switch_stance else 2.85))
			var p=g.cam.unproject_position(anchor)
			for k in (5 if g.eco else 10):
				var t=fmod(k*.17+g.tick*3.2,1)
				var v=Vector2(i*(50+k*12)+g.drift*107,65+sin(k*37)*66)
				var col=mint if g.boost>0 or g.grind and g.sweet else (Color.WHITE if k%3==0 else Color("ffbc36"))
				draw_line(p+v*t,p+v*(t+.13),col,4*(1-t)+.4,true)

func burst():
	if g.burst_time<=0 or g.calm: return
	var age=.48-g.burst_time
	var size=minf(1.0,g.burst_time*12.0)*(1.0+.19*sin(age*33.0)*exp(-age*12.0))
	var origin=Vector2(w*.73,h*.398)
	if age<.066:
		for i in 4:
			var x=(w if i%2 else 0.0)
			var y=(h if i>=2 else 0.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x,lerpf(y,h*.5,.77)),Vector2(lerpf(x,w*.5,.72),y)]),Color("fffbea"))
	var points=PackedVector2Array()
	for i in 26:
		var v=Vector2.from_angle(TAU*i/26-.24)
		var length=(1.2 if i%4==0 else 1.0) if i%2==0 else .68
		points.append(origin+Vector2(v.x*124,v.y*65-v.x*19)*length*size)
	draw_colored_polygon(points,lemon if g.burst_title!="IMPACT" else pink)
	points.append(points[0])
	draw_polyline(points,navy,6,true)
	if size<.5: return
	label(origin.x,origin.y+12,g.burst_word,roundi(38*size),navy,true,2)
	slab(origin.x-86,origin.y+32,165,32,navy)
	label(origin.x,origin.y+55,g.burst_title,18,Color.WHITE,true)

func style_plate(x):
	var style=g.ride.style
	var level=style.rank
	var tone=[Color.WHITE,mint,mint,lemon,lemon,pink,pink][level]
	var pop=0.0 if g.calm else sin((.42-style.pulse)*20)*style.pulse*12
	var y=69-pop
	slab(x-55,y-32,98,70,navy)
	slab(x-52,y-35,91,62,tone)
	slab(x-48,y-31,83,53,navy)
	label(x,y+12,style.RANKS[level],36 if level<5 else 29,tone,true)
	var span=roundi(7*style.progress())
	for i in 7:
		var dx=x-39+i*11
		draw_line(Vector2(dx,y+34),Vector2(dx+3,y+27),tone if i<span else Color("48506b"),7)
	if level<6 and style.value>=style.STEPS[level+1]:
		label(x,y+61,"换招升阶",16,lemon,true,5)
	if g.ride.switch_stance:
		label(x,y+86 if level<6 and style.value>=style.STEPS[level+1] else y+61,"SWITCH",16,mint,true,5)

func route_cue():
	var layout=g.Track.Layout
	var gate=g.next_thread()
	if gate>=0:
		var first=gate-gate%3
		for i in 3:
			var x=56+i*55
			var current=first+i==gate
			var tint=mint if current else Color("8696ba") if first+i<gate else Color.WHITE
			slab(x-6,183,49,37,navy)
			if current: slab(x-3,186,43,31,tint)
			label(x+18,210,["左","中","右"][layout.THREADS[first+i][1]+1],22,navy if current else tint,true,0)
		return
	var k=g.next_exit()
	if k==0: return
	var dir=layout.ENTRY[k]
	var distance=g.Track.START[k]-g.s
	var aligned=g.side*dir>2
	var jump=k in [2,3,6,layout.WINDWAY,layout.SKYLINE]
	var action="向左切轨" if dir<0 else "向右切轨"
	if aligned:
		action="保持线路"
		if jump: action="准备起跳" if distance>g.speed*.55 else "现在跳！" if g.air<=0 else "保持腾空"
	var tint=Color(layout.COLOURS[k])
	slab(44,180,225,71,navy)
	slab(48,184,55,63,tint)
	var p=Vector2(75,215)
	draw_polyline(PackedVector2Array([p+Vector2(-dir*10,-17),p+Vector2(dir*9,0),p+Vector2(-dir*10,17)]),navy,8,true)
	var title=layout.TITLES[k]
	if g.crisis.stage==8: title="高架抢渡"
	if g.crisis.stage==11: title="冰川避险"
	if g.crisis.stage==16: title="楼顶绕行"
	label(114,207,title,19,tint,false,0)
	label(113,234,"%s  %d m"%[action,ceili(distance)],17,Color.WHITE,false,0)
	slab(45,250,221*clampf(distance/clampf(g.speed*2.35,78,145),0,1),4,tint)

func district_hud():
	var d=g.district
	var caption=""
	var tint=mint
	if g.route==g.Track.Layout.FALLS:
		caption="踏水   %d / 32 m"%mini(32,int(g.flight.balance_m))
	elif g.route==g.Track.Layout.GLACIER:
		caption="冰川断桥   "+("已飞越" if g.flight.finished else "20 m")
	elif g.s>=5620 and g.s<5952:
		caption="赤枫印   "+("已激活" if d.stamp else "砸地")
		tint=lemon
	elif g.s>=6336 and g.s<7296:
		caption="藤墙弹射   %d / 2"%int((d.vines&1)+(d.vines>>1))
	elif g.s>=7296 and g.s<8280:
		caption="冰晶 ×%d    雪旗 %d/3"%[d.ice,g.snow_hits]
	elif g.s>=8958 and g.s<9320:
		caption="星钟三响   %d / 3"%d.bells
		tint=lemon
		for bell in g.Track.Layout.BELLS:
			var gap=bell-g.s
			if gap< -10 or gap>80 or bell<=d.last_bell: continue
			slab(50,225,176,9,navy)
			slab(50,225,40,9,lemon)
			slab(50+2*(gap+10),220,5,19,Color.WHITE)
			break
	elif g.route==g.Track.Layout.SKYLINE:
		caption="双塔充能   %d / 3"%d.neon
		tint=pink
	if caption!="" and g.next_exit()==0:
		slab(44,180,208,36,navy)
		label(59,205,caption,19,tint,false,0)

func journal():
	var i=g.flight.place
	if i<0 or g.practice!=0: return
	var p=g.Places.STOPS[i]
	var tint=Color(p[5])
	var received=(g.flight.stamps&(1<<i))!=0
	var text=p[3]+"  ·  "+p[4]
	if received and g.s-g.flight.stamped_at<82: text="入印   /   "+p[3]+"   %d / 8"%g.flight.stamp_count()
	elif p[2]-g.s<48: text=p[3]+("   /   已集印" if received else "   /   离站")
	elif g.s-p[0]>86:
		if received or g.s>p[1]+80: return
		text=g.Places.GOALS[i]
	slab(42,146,210,27,navy)
	slab(42,146,5,27,tint)
	label(59,166,text,16,tint,false,0)

func race_hud():
	var x=w*.5
	var r=g.ride
	streaks()
	landing_guide()
	burst()
	controls()
	var speed=int(g.speed*3.6)
	slab(36,33,219,85,lemon)
	slab(32,27,219,85,navy)
	for row in 3:
		for col in 5-row:
			draw_circle(Vector2(246-9*col,35+row*9),3-row*.6,lemon)
	label(55,89,"%03d"%speed,62,Color.WHITE,false,9)
	label(191,85,"KM/H",18,lemon,false,5)
	for i in 10:
		var active=speed>i*22
		slab(53+i*18,101,11,7,(pink if i>=8 else mint) if active else Color("34425d"))
	var car=g.fleet
	var tint_car=Color(car.INK[car.model])
	slab(261,37,127,62,navy)
	label(330,62,car.NAMES[car.model],19,tint_car,true)
	label(330,86,car.status(),15,Color.WHITE,true)
	var section_name=g.Track.Layout.district_at(g.s) if g.route==0 else g.Track.Layout.TITLES[g.route]
	if g.crisis.active: section_name=g.crisis.TITLES[g.practice]
	elif g.world_mode() and g.route==0: section_name=g.Rail.NODES[g.practice].name
	label(52,137,section_name+("   /   "+str(g.stars)+" OF 3" if not g.world_mode() else ""),18,Color.WHITE,false,5)
	if g.world_mode():
		var dest=g.Rail.NODES[g.practice]
		var progress=g.Rail.finale_status(g)
		var caption="沿线任务完成" if g.Rail.done(g) else dest.job if progress=="" else progress
		var prefix="灾变 " if g.crisis.active else "直达 " if g.direct else "%d/3  "%(g.tour.leg+1)
		if g.crisis.active:
			caption={8:"逆风过桥",9:"熔岩漫顶",11:"冲出雪谷",16:"超越紫电号"}[g.practice]
			if g.practice==9: caption+="  %.1f s"%maxf(0,g.crisis.FLOOD_TIME-g.crisis.clock)
		label(52,168,prefix+caption,17,mint,false,5)
		if g.regional_flash>0:
			label(330,121,dest.pass+" !",20,Color(dest.color),true,5)
	elif g.practice>0: label(52,168,"练习   "+NAMES[g.practice],18,mint,false,5)
	journal()
	route_cue()
	if g.s>=5184 and g.crisis.stage!=9: district_hud()
	if not g.world_mode() and g.route==0 and g.Track.Layout.covered(g.s):
		for i in 3: slab(52+i*43,228,34,9,mint if i<g.tunnel_hits else navy)
	if g.route==g.Track.Layout.WINDWAY:
		for i in 3:
			slab(55+i*52,187,44,12,Color("9eff43") if i<g.wind_flags else navy)
		label(52,226,"风旗 %d / 3    ×2"%g.wind_flags,18,lemon,false,5)
	if g.s>=3000 and g.s<3920 and g.route in [5,6]:
		if g.route==6 or g.aurora_taken:
			for i in 3:
				slab(55+i*52,187,44,12,lemon if i<g.rings_hit else navy)
			label(52,226,"极光跳环    %d / 3"%g.rings_hit,18,lemon,false,5)
		elif g.s<3260 and g.next_exit()==0:
			label(52,201,"极光线已解锁" if g.spins>g.city_spins else "极光线   /   特技落地解锁",18,lemon,false,5)
	if g.sky_ready and g.s<1400 and g.next_exit()==0: label(52,201,"虹光线已开启",18,lemon,false,5)
	var end=g.arrival()
	var start=g.departure()
	var prog=clampf((g.s-start)/(end-start),0,1)
	var a=x-181
	slab(a-4,43,340,12,navy)
	slab(a,46,332,6,Color.WHITE)
	slab(a,46,maxf(1,332*prog),6,mint)
	var markers=[320,680,1120,1400,1920,2420,3000,3260,4056,5184,5952,6336,7296,8448,9408]
	if g.crisis.active:
		markers=[]
		for field in g.crisis.FIELDS[g.practice]: markers.append(field[0])
	elif g.Track.atlas:
		markers=[]
		for k in g.Track.atlas.lines: markers.append(g.Track.START[k])
		if g.practice==15: markers=g.Track.Layout.BELLS
	for d in markers:
		if d<start or d>end: continue
		var center=Vector2(a+6+(d-start)*332.0/(end-start),49)
		for radius in [12,7]:
			var v=Vector2(radius,0)
			var u=v.orthogonal()
			draw_colored_polygon(PackedVector2Array([center+u,center+v,center-u,center-v]),navy if radius==12 else lemon if g.s>=d else Color.WHITE)
	if g.crisis.active:
		event_gauge()
	elif g.tour!=null:
		var event=g.tour.contract
		var tint=[mint,pink,lemon,Color("c0c8d7")][event.state]
		if event.state==event.State.OPEN:
			var zone=g.Rail.NODES[g.practice].zone
			slab(a+332.0*(zone[0]-start)/(end-start),31,332.0*(zone[1]-zone[0])/(end-start),7,pink)
		slab(x-147,88,252,30,navy)
		label(x-15,110,event.caption(g,g.tour),18,tint,true)
	var marker=Vector2(a+6+332*prog,49)
	draw_circle(marker,10,navy)
	draw_circle(marker,7,pink)
	var origin=start if g.world_mode() else 0
	label(x-15,81,"%04d   /   %d M"%[mini(int(g.s),end)-origin,end-origin],17,Color.WHITE,true,5)
	var right=w-255
	if g.chain>0 or r.switch_stance: style_plate(right-172)
	var age=1.18-g.trick_time
	var bounce=0.0 if g.calm or g.trick_time<=0 else sin(age*30)*exp(-age*9)
	slab(right-115,35,226,68,lemon)
	slab(right-119,29,226,68,navy)
	slab(right+103,29,8,68,mint)
	var digits="%07d"%g.score
	var score_size=46 if digits.length()<=7 else 40 if digits.length()==8 else 34
	label(right,80-bounce*5,digits,roundi(score_size+4*bounce),Color.WHITE,true,5)
	if g.chain>0:
		var remaining=clampf(g.combo_time/2.5,0,1)
		var ink=pink if remaining<.25 else lemon if g.chain<10 else mint
		slab(right-114,93,223,48,navy)
		slab(right-110,95,80,39,ink)
		label(right-65,125-bounce*4,"%02d"%g.chain,roundi((29 if g.chain<100 else 24)+5*bounce),navy,true)
		label(right+40,124,"COMBO",23,ink,true)
		slab(right-110,135,213,5,Color("404961"))
		slab(right-110,135,maxf(1,213*remaining),5,ink)
	if g.trick_time>0 and (g.burst_time<=0 or g.calm):
		var font_size=16 if g.last_trick.length()>16 else 21
		var tw=font.get_string_size(g.last_trick,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		if tw>340: font_size=maxi(12,floori(font_size*340/tw))
		label(right,175,g.last_trick,font_size,Color.WHITE,true,6)
		var repeat=r.style.freshness<100
		var sub="重复 %d%%   +%d"%[r.style.freshness,g.last_points] if repeat else "LINK  %d   +%d"%[g.trick_count,g.last_points]
		label(right,201,sub,18,lemon if repeat else mint,true,5)
	meter()


func buttons():
	return [Vector2(117,h-116),Vector2(267,h-116),Vector2(w-133,h-137),Vector2(w-336,h-120),Vector2(w-253,h-288),Vector2(w-79,62)]

const PRACTICE_ORDER=[5,1,2,3,4,6,7,8,9,10,11,12]

func next_practice():
	var i=PRACTICE_ORDER.find(g.practice)
	return PRACTICE_ORDER[i+1] if i>=0 and i+1<PRACTICE_ORDER.size() else 0

func practice_card(i):
	return Rect2(w*.5-588+396*floori(i/4.0),(h-720)*.5+130+127*(i%4),377,113)

func result_button(retry):
	return Rect2(w*.5+(12 if retry else -412),(h-720)*.5+559,400,88)

func hit(p):
	if g.state==g.State.EVENTS:
		if p.x<226 and p.y<128: return 10
		for i in 5:
			if event_rect(i).has_point(p): return 71+i
		return -2
	if g.state==g.State.HOME and not g.mode_select and not g.garage and event_button().has_point(p): return 70
	if g.garage:
		if p.x<210 and p.y<112: return 10
		for i in 4:
			if car_row(i).has_point(p): return 41+i
		if confirm_car().has_point(p): return 2
		return -2
	if g.state==g.State.HOME and not g.mode_select and garage_button().has_point(p): return 40
	if g.state==g.State.DRAFT:
		if g.world_open: return map_hit(p)
		if p.x<235 and p.y<140: return 10
		for i in 2:
			if tour_route(i).has_point(p): return 31+i
		for i in 3:
			if tour_card(i).has_point(p): return 33+i
		return -2
	if g.state==g.State.HOME:
		var dx=maxf(0,w-1280)*.22+72
		if g.mode_select:
			if Rect2(w*.5-586,(h-720)*.5+25,195,90).has_point(p): return 10
			for i in PRACTICE_ORDER.size():
				if practice_card(i).has_point(p): return 11+PRACTICE_ORDER[i]
			return -2
		if Rect2(w-358,25,326,92).has_point(p): return 17
		if Rect2(w-342,h-131,318,111).has_point(p): return 20
		if tour_button().has_point(p): return 30
		if Rect2(dx-36,565+(h-720)*.5,362,92).has_point(p): return 11
		if Rect2(dx-36,453+(h-720)*.5,372,112).has_point(p) or p.x>dx+360: return 2
		return -2
	if g.state in [g.State.PAUSED,g.State.FINISHED] and p.x<235 and p.y<140: return 10
	if g.state==g.State.FINISHED:
		if result_button(true).has_point(p): return 2
		if result_button(false).has_point(p): return 21
		return -2
	if g.state==g.State.PAUSED:
		for i in 4:
			if Rect2(w*.5-434+i*220,397,214,104).has_point(p): return i+6
		if absf(p.x-w*.5)<215 and absf(p.y-(h-145))<62: return 5
		return -2
	var b=buttons()
	if Rect2(b[3]-Vector2(106,69),Vector2(212,138)).has_point(p): return 3
	for i in [2,4,5]:
		if b[i].distance_to(p)<[76,76,97,78,86,54][i]: return i
	return -1

func practice_summary():
	if g.direct:
		var dest=g.Rail.NODES[g.practice]
		return ("到站印章已收录   /   "+dest.name) if g.Rail.done(g) else dest.hint
	var tip=TIPS[g.practice]
	if g.practice in [7,8] and g.tunnels_cleared>0: tip="隧道连续切轨完成    /    3 OF 3"
	elif g.practice==7: tip="港城高架 %s    /    极光线 %s    /    跳环 %d OF 3"%["已达" if g.city_taken else "—","已达" if g.aurora_taken else "—",g.rings_hit]
	elif g.practice==8: tip="跨海大桥 %s    /    飞跃回主线 %d"%["已达" if g.bridge_taken else "—",g.transfers]
	if g.practice==6: tip="墙面命中 %d   /   换轨连击 %d   /   精准落地 %d"%[g.wall_hits,g.ride.links,g.ride.clean_landings]
	if g.practice==6 and g.wind_taken: tip="风切空廊   /   风旗 %d OF 3   /   弹射 %d   /   蹬墙接轨 %d"%[g.wind_flags,g.ride.vaults,g.ride.wall_catches]
	if g.practice==4: tip="温泉星标已收集   /   已回到风车岭" if g.onsen_done else TIPS[4]
	if g.practice==9: tip="赤枫印 %s    /    穿隧 %d OF 3"%["已激活" if g.district.stamp else "未触发",g.tunnel_hits]
	if g.practice==10: tip="藤墙弹射    /    %d OF 2"%((g.district.vines&1)+(g.district.vines>>1))
	if g.practice==12: tip="敲钟 %d OF 3    /    双塔充能 %d OF 3"%[g.district.bells,g.district.neon]
	if g.practice==11: tip="雪岭下坡   /   雪旗 %d OF 3"%g.snow_hits
	if g.practice==5:
		var e=g.ride.exit_error
		var timing="未完成出弯" if absf(e)>80 or g.ride.last_exit_ms==9999 else "出弯 %+d ms"%g.ride.last_exit_ms
		if g.ride.counters>0: timing="反打  "+timing
		tip=timing+"   /   磨轨 %.2f s   /   居中 %d%%   /   弹射 %d"%[g.ride.rail_total,roundi(g.ride.rail_gold/maxf(.001,g.ride.rail_total)*100),g.ride.vaults]
	return tip

func back_tab():
	slab(49,43,158,57,navy)
	label(132,81,"<   主界面",22,mint,true)

func result_distance():
	var end=g.arrival()
	return maxi(0,mini(int(g.s),end)-g.departure())

func finish_panel():
	if g.crisis.active:
		event_result()
		return
	if g.tour!=null:
		tour_result()
		return
	var x=w*.5
	var y=(h-720)*.5
	var grade=g.ride.style
	var accent=mint if g.practice else lemon
	draw_rect(Rect2(0,0,w,h),Color("09122abf"))
	back_tab()
	var title="练习完成   /   "+NAMES[g.practice] if g.practice and not g.direct else "海风环线"
	if g.direct: title="直达   /   "+g.Rail.NODES[g.practice].name
	label(x,y+78,title,32,Color.WHITE,true,7)
	slab(x-503,y+123,1006,385,pink)
	slab(x-511,y+114,1006,385,navy)
	slab(x-501,y+123,695,203,accent)
	slab(x+204,y+123,281,203,Color("192449"))
	checker(x-449,y+150,8,12,navy)
	label(x-330,y+173,"FINISH    /    %d M"%result_distance(),22,navy)
	label(x-455,y+270,"%07d"%g.score,105 if g.score<10000000 else 86,navy)
	var record="最佳连招   ×%d"%g.trick_best if g.practice else "NEW RECORD !" if g.new_record else "BEST   %07d"%g.best
	label(x-442,y+308,record,22,navy)
	label(x+54,y+308,"到站  %d / 9"%g.stamps.size() if g.direct else "旅印  %d / 8"%g.flight.stamp_count(),21,navy,true)
	label(x+352,y+166,"BEST STYLE",21,mint,true)
	label(x+352,y+264,grade.RANKS[grade.peak],80 if grade.peak>=5 else 96,lemon,true,8)
	label(x+352,y+305,"连段   %d"%grade.best_line,20,Color.WHITE,true)
	var stats=["%.2f s"%g.elapsed,str(g.peak),str(g.spins),str(g.ride.perfects),str(g.hits)]
	for i in 5:
		var cx=x-391+i*194
		if i>0: slab(cx-101,y+351,2,54,Color("344773"))
		label(cx,y+379,stats[i],30,pink if i==4 and g.hits else Color.WHITE,true)
		label(cx,y+410,["用时","最高连击","转体","完美出弯","碰撞"][i],18,mint,true)
	draw_dashed_line(Vector2(x-480,y+430),Vector2(x+477,y+430),Color("485679"),2,10)
	if g.practice:
		label(x,y+473,practice_summary(),21,Color.WHITE,true)
	else:
		for i in 3:
			var done=[g.sea_done,g.sky_done,g.onsen_done or (g.rings_hit==3 and g.bridge_taken)][i]
			var name_text=["跨海支线","虹光线","温泉秘境" if g.onsen_done else "三环过桥"][i]
			label(x-301+i*301,y+473,name_text+("   GET" if done else "   --"),22,mint if done else Color("bbc4d9"),true)
	for retry in [false,true]:
		var button=result_button(retry)
		var p=button.position
		slab(p.x+4,p.y+6,384,79,navy)
		slab(p.x,p.y,384,79,lemon if retry else mint)
		var text="再来一趟    >>" if retry else "下一段    "+NAMES[next_practice()] if next_practice()!=0 else "分段练习    >"
		if g.direct and not retry: text="返回世界铁路"
		label(button.get_center().x,p.y+51,text,30 if retry else 24,navy,true)

func pause_panel():
	draw_rect(Rect2(0,0,w,h),Color("080e27ad"))
	var x=w*.5
	back_tab()
	route_map()
	if g.world_mode():
		var dest=g.Rail.NODES[g.practice]
		slab(x-439,357,868,32,navy)
		var message=dest.pass+"  /  "+dest.effect+"     ·     "+dest.hint
		if g.crisis.active: message=g.crisis.prompt(g)
		label(x,380,message,18,Color(dest.color),true)
	else:
		for i in g.Places.STOPS.size():
			var stop=g.Places.STOPS[i]
			var obtained=(g.flight.stamps&(1<<i))!=0
			var sx=x-364+104*i
			slab(sx-52,357,94,30,Color(stop[5]) if obtained else navy)
			label(sx,379,stop[3],17,navy if obtained else Color("aabacd"),true,0)
	var title=g.Rail.NODES[g.practice].name if g.world_mode() else NAMES[g.practice]
	if g.crisis.active: title=g.crisis.TITLES[g.practice]
	label(x,131,"暂停   /   "+title,26,mint,true,6)
	label(x-4,265,"PAUSED",121,pink,true,15)
	label(x,257,"PAUSED",121,Color.WHITE,true,12)
	slab(x-235,296,470,59,navy)
	label(x,335,"%04d M      /      %07d PTS"%[int(g.s)-(g.departure() if g.world_mode() else 0),g.score],26,lemon,true)
	for i in 4:
		var cx=x-330+220*i
		var on=[g.quiet,g.calm,g.eco,false][i]
		slab(cx-102,400,195,92,mint if on else navy)
		label(cx,438,["静音","减弱动效","省电模式","重新发车"][i],25,navy if on else Color.WHITE,true)
		label(cx,475,("30 FPS" if on else "60 FPS") if i==2 else ("RESTART" if i==3 else ("ON" if on else "OFF")),20,navy if on else lemon,true)
	slab(x-178,h-179,364,84,navy)
	slab(x-185,h-187,364,84,lemon)
	label(x,h-132,"继续行驶   >>",34,navy,true)
	if g.crisis.active:
		label(x,h-45,g.crisis.BRIEF[g.practice],21,lemon,true,6)
		return
	if g.tour!=null:
		var info=loadout()
		var r=g.tour
		if r.cards.size()>1 and r.paired(r.cards[1]): info+="    /    "+r.LINKS[r.cards[1]]
		for i in 3:
			if r.contract.has_relic(i): info+="    "+r.contract.RELICS[i]
		label(x,h-45,info,19,lemon,true,6)
		return
	label(x,h-45,"青区松漂移    /    磨轨左右调平衡    /    滑动跳跃键做特技",22,Color.WHITE,true,7)

func _draw():
	w=get_viewport_rect().size.x
	h=get_viewport_rect().size.y
	match g.state:
		g.State.EVENTS: event_panel()
		g.State.HOME: front()
		g.State.DRAFT:
			if g.world_open: railway_map()
			else: draft()
		g.State.PAUSED: pause_panel()
		g.State.FINISHED: finish_panel()
		g.State.RUNNING: race_hud()

const NAMES=["海风环线","跨海飞跃","虹光空轨","高架特技","温泉秘境","漂移接磨轨","山脊蹬墙","港城三层立交","跨海大桥","赤枫山隧道","翡翠雨林","白羽雪岭","双城夜行"]
const TIPS=["","左轨进桥，交叉处跳起向左拨","满能开局，入口前左轨起跳","左磨轨、中蓄力、右跳贴墙","砸地触发橙色机关，再走右轨","入弯压左，出弯反打，青区松手","贴墙上下控高，命中绿区蹬墙接粉轨","左轨上高架，特技落地后右跳","右轨上桥，交叉处向右跳回主线","砸红印冲刺，入隧左、右、中","贴墙命中绿区后点跳跃弹射","完美出弯存冰晶，穿旗释放","轻点漂移敲钟，右跳进双塔"]

func weather_switch():
	var mode=g.weather.mode
	var x=w-323
	var y=h-113
	var tint=[mint,lemon,Color("71dcff"),Color("ff9456"),Color("ed94ff")][mode]
	slab(x+3,y+6,274,76,tint)
	slab(x,y,274,76,navy)
	var center=Vector2(x+43,y+35)
	if mode==4:
		draw_circle(center,19,tint)
		draw_circle(center+Vector2(8,-6),16,navy)
	elif mode==2:
		draw_circle(center+Vector2(-11,1),10,tint)
		draw_circle(center+Vector2(1,-5),14,tint)
		draw_circle(center+Vector2(12,1),10,tint)
		for i in [-1,0,1]: draw_line(center+Vector2(i*11,14),center+Vector2(i*11-3,20),tint,3)
	else:
		draw_circle(center,13,tint)
		for j in 8:
			var ray=Vector2.from_angle(j*PI/4)
			draw_line(center+ray*17,center+ray*23,tint,3)
		if mode!=1:
			draw_rect(Rect2(center.x-26,center.y+4,52,23),navy)
			for i in 3: draw_line(center+Vector2(-22+i*5,9+i*6),center+Vector2(22-i*5,9+i*6),tint,3)
	label(x+82,y+36,g.weather.NAMES[mode],25,Color.WHITE)
	for i in 5: slab(x+79+i*25,y+49,19,6,tint if i==mode else Color("40485e"))
	label(x+236,y+49,">",32,tint,true)

func checker(x,y,n,size_px,tint):
	for i in n:
		draw_rect(Rect2(x+i*size_px,y+(i%2)*size_px,size_px,size_px),tint)

func practice_menu():
	draw_rect(Rect2(0,0,w,h),Color("070c21df"))
	var x=w*.5-557
	var y=(h-720)*.5
	slab(x,y+44,143,56,mint)
	label(x+75,y+81,"<   返回",23,navy,true)
	label(x+185,y+89,"分段练习",43,Color.WHITE)
	label(x+403,y+86,"TRAINING   /   %02d"%PRACTICE_ORDER.size(),20,lemon)
	checker(x+980,y+55,10,13,mint)
	for j in PRACTICE_ORDER.size():
		var i=PRACTICE_ORDER[j]
		var p=practice_card(j).position
		var tone=mint if j<4 else lemon if j<8 else Color("ff91bc")
		slab(p.x+4,p.y+7,362,101,tone)
		slab(p.x,p.y,362,101,navy)
		slab(p.x+5,p.y+5,65,91,tone)
		label(p.x+43,p.y+63,"%02d"%(j+1),31,navy,true)
		label(p.x+89,p.y+43,NAMES[i],23,Color.WHITE)
		label(p.x+89,p.y+77,TIPS[i],16,tone)
		label(p.x+322,p.y+40,"%d M"%(g.LIMITS[i]-g.STAGES[i]),14,Color("b4c6e6"),true)
	label(w*.5,y+684,"练习成绩不计入环线纪录",21,Color.WHITE,true,5)

func front():
	if g.garage:
		garage_panel()
		return
	if g.mode_select:
		practice_menu()
		return
	var dx=maxf(0,w-1280)*.22+72
	var edge=dx+397
	for trim in [[24,navy],[18,lemon],[9,pink],[0,navy]]:
		var x=edge+trim[0]
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(x+98,0),Vector2(x-65,h),Vector2(0,h)]),trim[1])
	weather_switch()
	var alarm=event_button().position
	slab(alarm.x+4,alarm.y+5,172,73,navy)
	slab(alarm.x,alarm.y,172,73,pink)
	label(alarm.x+91,alarm.y+46,"灾变列车",26,navy,true)
	var tab=tour_button().position
	var depot=garage_button().position
	var car=g.fleet.model
	slab(depot.x,depot.y,264,73,navy)
	slab(depot.x,depot.y,9,73,Color(g.fleet.INK[car]))
	label(depot.x+24,depot.y+46,"车库   /   "+g.fleet.NAMES[car],25,Color.WHITE)
	slab(tab.x+6,tab.y+6,264,73,navy)
	slab(tab.x,tab.y,264,73,mint)
	label(tab.x+25,tab.y+46,"世界铁路  /  远征",26,navy)
	var u=g.updates
	slab(w-351,38,299,64,lemon if u.available else navy)
	label(w-195,79,u.caption(),22,navy if u.available else mint,true)
	if u.available:
		slab(w-351,105,299,43,navy)
		label(w-195,134,"Android  /  %.1f MB"%(u.apk_bytes/1048576.0),18,Color.WHITE,true)
	var dy=(h-720)*.5
	checker(dx+3,dy+47,8,12,mint)
	label(dx+122,dy+68,"SHIO BAY    /    10.368 KM",19,Color.WHITE)
	for i in 2:
		var x=dx+25*i
		var y=dy+206+110*i
		var word=["TIDAL","RUSH"][i]
		label(x-4,y+10,word,139,pink,false,8)
		label(x,y,word,139,Color.WHITE if i==0 else lemon,false,7)
	slab(dx+14,dy+350,247,51,mint)
	label(dx+142,dy+386,"潮  汐  快  线",31,navy,true)
	for i in 4: slab(dx+271+i*17,dy+350,8,51,pink if i==3 else mint)
	label(dx+8,dy+445,"BEST   /   %07d"%g.best,22,Color.WHITE)
	slab(dx-7,dy+478,340,83,pink)
	slab(dx-14,dy+470,340,83,lemon)
	label(dx+20,dy+524,"环线发车",33,navy)
	var nudge=0 if g.calm else sin(g.tick*5)*5
	label(dx+278+nudge,dy+524,">>",32,navy,true)
	slab(dx-14,dy+575,340,73,Color("172445"))
	slab(dx-14,dy+575,7,73,mint)
	label(dx+17,dy+622,"分段练习",27,Color.WHITE)
	label(dx+269,dy+620,"%02d  >"%PRACTICE_ORDER.size(),24,mint,true)

func landing_guide():
	if g.air<=0 or g.state!=g.State.RUNNING: return
	var contact=g.rail_contact_time()
	if contact<.48:
		rail_approach(contact)
		return
	if g.air<=.40 and g.ride.landing_prompt(g):
		var x=w*.5
		var y=h*.415
		var radius=87.0
		var ready=g.air<=g.ride.TOUCHDOWN
		var color=mint if ready else lemon
		var caption="落地已输入" if g.ride.landing_tap>0 else "点按漂移" if ready else "准备落地"
		slab(x-105,y-12,209,24,navy)
		var window=radius*g.ride.TOUCHDOWN/.40
		slab(x-window,y-7,window*2,14,mint)
		for side in [-1,1]:
			var px=x+side*radius*g.air/.40
			draw_line(Vector2(px,y-13),Vector2(px,y+13),navy,10)
			draw_line(Vector2(px,y-11),Vector2(px,y+11),Color.WHITE,5)
		label(x,y-22,caption,21,color,true,5)
		return
	if g.air<=.22: return
	var aim=g.landing_target()
	if aim.x>g.arrival(): return
	var point=g.Track.point(aim.x,g.route,aim.y,aim.z+.23)
	if g.cam.is_position_behind(point): return
	var p=g.cam.unproject_position(point)
	var tint=pink if aim.x>1336 and aim.x<1352 else mint
	if aim.z>0: tint=lemon
	var radius=clampf(540.0/g.cam.global_position.distance_to(point),11,28)
	for i in 4:
		var a=i*PI/2+.13
		draw_arc(p,radius,a,a+1.26,9,navy,6,true)
		draw_arc(p,radius,a,a+1.26,9,tint,3,true)
	draw_circle(p,4,tint)
	if (g.dropping or aim.z>0) and g.air>.32:
		label(p.x,p.y-radius-10,("悬线" if aim.z>4 else "磨轨") if aim.z>0 else "主线",17,tint,true,5)



func rail_approach(seconds):
	# Keep the last part of the approach readable above the cab.
	var ready=seconds<=g.ride.APPROACH_WINDOW
	var dir=g.ride.approach_turn
	var tint=mint if ready else lemon
	var mid=Vector2(w*.5,h*.42)
	var width=98.0
	var dx=width*clampf(seconds/.48,0,1)
	draw_line(mid-Vector2(width,0),mid+Vector2(width,0),navy,9,true)
	draw_line(mid-Vector2(dx,0),mid+Vector2(dx,0),tint,5,true)
	for side in [-1,1]:
		var p=mid+Vector2(side*(dx+13),0)
		if dir!=0 and dir!=side: continue
		var arrow=PackedVector2Array([p+Vector2(side*9,-8),p,p+Vector2(side*9,8)])
		draw_polyline(arrow,navy,9,true)
		draw_polyline(arrow,tint,4,true)
	var caption="左转 180°" if dir<0 else "右转 180°" if dir>0 else "横划接转体" if ready else "准备接轨"
	label(mid.x,mid.y-16,caption,20,tint,true,5)

func garage_button():
	return Rect2(tour_button().position-Vector2(0,98),Vector2(276,75))

func car_row(i):
	return Rect2(55,(h-720)*.5+139+91*i,401,80)

func confirm_car():
	return Rect2(w-374,(h-720)*.5+584,314,86)

func garage_panel():
	var car=g.fleet
	var index=g.preview
	var y=(h-720)*.5
	var accent=Color(car.INK[index])
	for layer in [12,0]:
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(555+layer,0),Vector2(493+layer,h),Vector2(0,h)]),accent if layer else navy)
	back_tab()
	label(231,81,"车辆基地  /  04",26,Color.WHITE)
	for i in 4:
		var p=car_row(i).position
		var chosen=i==index
		var tint=Color(car.INK[i])
		var ink=navy if chosen else Color.WHITE
		slab(p.x,p.y,389,77,tint if chosen else Color("202b4b"))
		slab(p.x,p.y,7,77,tint)
		label(p.x+27,p.y+49,"0%d"%(i+1),21,ink)
		label(p.x+82,p.y+51,car.NAMES[i],32,ink)
		label(p.x+255,p.y+47,car.TYPE[i],19,ink,true)
		if i==car.model: label(p.x+347,p.y+47,"现役",17,ink,true)
	label(65,y+546,car.SKILLS[index],33,accent)
	for line in 2: label(65,y+586+line*33,car.TIPS[index][line],22,Color.WHITE)
	label(65,y+664,"推荐   /   "+car.BUILD[index],18,accent)
	var b=confirm_car().position
	slab(b.x+6,b.y+7,301,82,navy)
	slab(b.x,b.y,301,82,accent)
	label(b.x+155,b.y+53,"选用"+car.NAMES[index]+"  >>",27,navy,true)

func tour_button():
	return Rect2(maxf(0,w-1280)*.22+450,(h-720)*.5+575,276,75)

func tour_route(i):
	return Rect2(w*.5-530+i*540,(h-720)*.5+153,518,107)

func tour_card(i):
	return Rect2(w*.5-530+i*360,(h-720)*.5+326,338,254)

func loadout():
	var names=[]
	for id in g.tour.cards: names.append(g.tour.CARDS[id][0])
	return "   +   ".join(names)

func draft():
	var r=g.tour
	var x=w*.5
	var y=(h-720)*.5
	draw_rect(Rect2(0,0,w,h),navy)
	for i in 12: slab(x-705+i*137,y+10,66,8,pink if i%3==0 else mint)
	if g.crisis.series:
		var stage=g.crisis.ORDER[g.crisis.index]
		back_tab()
		label(x,y+86,"最终特急     0%d / 04"%(g.crisis.index+1),34,Color.WHITE,true)
		slab(x-491,y+131,969,135,Color("233054"))
		label(x,y+190,g.crisis.TITLES[stage]+"   /   "+g.Rail.NODES[stage].name,37,lemon,true)
		label(x,y+235,g.crisis.BRIEF[stage],23,Color.WHITE,true)
		label(x,y+303,"选票发车   /   三张车票全部带进第四关",21,mint,true)
	else:
		slab(49,43,158,57,navy)
		label(132,81,"<   路线图",22,mint,true)
		label(x,y+79,"特急远征   /   0%d  —  03"%(r.leg+1),40,lemon,true)
		var event=r.contract
		var zone=g.Rail.NODES[r.routes[event.red]].zone
		label(x,y+124,"沿线任务 +5000    /    挑战线在达标前撞车或错过区间，本站奖金归零",21,Color.WHITE,true)
		for i in 2:
			var p=tour_route(i).position
			var k=r.routes[i]
			var dest=g.Rail.NODES[k]
			var tint=navy if i==r.side else Color.WHITE
			var red=i==event.red
			var color=pink if red else mint
			slab(p.x,p.y,506,107,color if i==r.side else Color("233054"))
			slab(p.x,p.y,7,107,color)
			label(p.x+32,p.y+43,("✓  " if i==r.side else "")+dest.name,27,tint)
			label(p.x+32,p.y+81,dest.job,20,tint)
			label(p.x+405,p.y+43,"挑战  +8000" if red else "稳行  保护 ×1",21,tint if i==r.side else color,true)
			label(p.x+410,p.y+80,"%d M"%(dest.track[1]-dest.track[0]),17,tint,true)
		var hint="稳行保障    /    首次撞栏或断桥失误自动救援，保留连击"
		if r.side==event.red:
			var origin=g.Rail.NODES[r.routes[event.red]].track[0]
			hint="%d–%d m  %s    /    %s · %s"%[zone[0]-origin,zone[1]-origin,event.TASKS[event.move],event.RELICS[r.leg],event.EFFECTS[r.leg]]
		label(x,y+301,hint,21,lemon if r.side==event.red else mint,true)
	for i in 3:
		var p=tour_card(i).position
		var c=r.CARDS[r.offers[i]]
		var tone=[lemon,mint,pink][i]
		slab(p.x+6,p.y+7,321,250,tone)
		slab(p.x,p.y,321,248,Color("fff6df"))
		slab(p.x,p.y,321,72,tone)
		label(p.x+31,p.y+48,c[0],32,navy)
		label(p.x+276,p.y+45,"0%d"%(i+1),22,navy,true)
		label(p.x+28,p.y+119,c[1],22,navy)
		label(p.x+28,p.y+156,c[2],21,navy)
		draw_dashed_line(p+Vector2(13,181),p+Vector2(315,181),navy,2,9)
		var id=r.offers[i]
		var combo=r.leg==1 and r.PARTNER[id]==r.cards[0]
		if combo: slab(p.x+10,p.y+189,300,50,mint)
		label(p.x+28,p.y+224,r.LINKS[id] if combo else "装配发车       >>>",20 if combo else 23,navy)
	var recap="选线路，再点一张车票发车    /    满电后落地按 BOOST 超频"
	if g.crisis.series: recap="累计 %d   /   "%g.crisis.total+loadout()+"   ·   闯关失败可重试本站"
	elif r.leg>0:
		var event=r.contract
		var prev=r.results[-1]
		var outcome=["稳行到站","","获得"+event.RELICS[r.leg-1],"失约"][prev[4]]
		recap=loadout()+"    /    上站%s  +%d    /    点票发车"%[outcome,prev[1]]
	label(x,y+631,recap,21,mint,true)
	label(x,y+678,"车次  #%d       /       累计  %07d       /       最佳  %07d"%[r.ticket,g.crisis.total if g.crisis.series else r.total,g.crisis.best if g.crisis.series else g.tour_best],19,Color.WHITE,true)

func tour_result():
	var r=g.tour
	var x=w*.5
	var y=(h-720)*.5
	draw_rect(Rect2(0,0,w,h),Color("080916ed"))
	back_tab()
	label(x,y+88,"特急到站    /    #%d"%r.ticket,32,mint,true)
	label(x,y+187,"%07d"%r.total,94,lemon,true)
	label(x,y+227,loadout(),23,Color.WHITE,true)
	for i in 3:
		var a=r.results[i]
		var cy=y+286+i*73
		slab(x-441,cy-37,874,62,Color("233054"))
		label(x-411,cy+5,g.Rail.NODES[a[0]].name,24,Color.WHITE)
		var route_note=["稳行","",r.contract.RELICS[i],"失约"][a[4]]
		label(x-125,cy+5,route_note+" +%d"%a[5],19,lemon if a[4]==2 else mint,true)
		label(x+74,cy+5,"超频 ×%d"%a[3],21,lemon,true)
		label(x+307,cy+5,"%07d"%a[1],26,Color.WHITE,true)
	label(x,y+510,("新纪录    " if g.new_record else "远征最佳    ")+str(g.tour_best),24,pink,true)
	for fresh in [false,true]:
		var b=result_button(fresh)
		slab(b.position.x,b.position.y,388,83,lemon if fresh else mint)
		label(b.get_center().x,b.position.y+53,"新车次   >>" if fresh else "同一车次再战",28,navy,true)

func stop_rect(index):
	return Rect2(w*.5-563+floori(index/3.0)*234,(h-720)*.5+219+(index%3)*112,169,80)

func map_button(i):
	return Rect2(w*.5+166,(h-720)*.5+478+i*91,386,76)

func map_hit(p):
	if g.tour.leg==0 and g.focus_node in g.crisis.ORDER and Rect2(w*.5+64,(h-720)*.5+38,253,74).has_point(p): return 64
	if p.x<219 and p.y<118: return 10
	for i in 9:
		if stop_rect(i).has_point(p): return 50+i
	for i in 2:
		if map_button(i).has_point(p): return 60+i
	if Rect2(w*.5+328,(h-720)*.5+38,228,74).has_point(p): return 62
	return -2

func railway_map():
	var r=g.tour
	var x=w*.5
	var y=(h-720)*.5
	var net=g.Rail
	var k=g.focus_node
	var dest=net.NODES[k]
	var accent=Color(dest.color)
	var available=k in r.routes
	draw_rect(Rect2(0,0,w,h),navy)
	for i in 17:
		draw_line(Vector2(x-700+i*54,0),Vector2(x-920+i*54,h),Color("111b34"),2)
	slab(45,42,156,60,Color("1d2c4b"))
	label(129,81,"<   主界面",22,mint,true)
	label(x-368,y+90,"世界铁路",46,Color.WHITE)
	label(x-155,y+85,"RAIL  /  #%d"%r.ticket,21,lemon)
	if r.leg==0:
		if k in g.crisis.ORDER:
			slab(x+67,y+42,239,59,pink)
			label(x+190,y+81,g.crisis.TITLES[k]+"  >>",22,navy,true)
		slab(x+335,y+42,207,59,Color("223254"))
		label(x+445,y+81,"换一班车   >>",21,Color.WHITE,true)
	else: label(x+434,y+84,"累计  %07d"%r.total,23,lemon,true)
	for col in 3:
		var pos=stop_rect(col*3).position
		var color=lemon if col==r.leg else Color("88a6c9")
		label(pos.x+84,y+179,["01   海岸","02   山野","03   终点"][col],24,color,true)
		slab(pos.x,y+192,157,4,color)
	# Draw the full timetable first, then the highlighted itinerary above it.
	for layer in 2:
		for col in 2:
			for row in 3:
				var source=net.COLUMNS[col][row]
				var a=stop_rect(col*3+row).get_center()
				for target in net.pair(r.ticket,col+1,source):
					var b=stop_rect((col+1)*3+net.COLUMNS[col+1].find(target)).get_center()
					var driven=col<r.leg and r.results[col][0]==source and target==(r.results[col+1][0] if col+1<r.leg else r.stage())
					var next=col==r.leg and source==r.stage()
					if layer==1 and not driven and not next: continue
					var ink=Color("304468") if layer==0 else lemon if driven else mint
					draw_polyline(PackedVector2Array([a,a+Vector2(83,0),b-Vector2(83,0),b]),ink,4 if layer==0 else 7,true)
	for i in 9:
		var col=floori(i/3.0)
		var code=net.COLUMNS[col][i%3]
		var loc=net.NODES[code]
		var p=stop_rect(i).position
		var active=code in r.routes
		var focus=code==k
		var red=code==r.routes[r.contract.red]
		var done=col<r.leg and code==r.results[col][0]
		var tone=lemon if done else (pink if red else mint) if active else Color(loc.color)
		if focus: slab(p.x-5,p.y-5,167,90,Color.WHITE)
		slab(p.x,p.y,157,80,tone if focus or done else Color("1b2b4d"))
		slab(p.x,p.y,7,80,tone)
		var ink=navy if focus or done else Color.WHITE
		label(p.x+83,p.y+34,loc.name,24,ink,true)
		var sub="已到站" if done else ("挑战" if red else "稳行") if active else "%d m"%(loc.track[1]-loc.track[0])
		label(p.x+83,p.y+62,sub,17,navy if focus or done else tone,true)
		if g.stamps.has(loc.id):
			draw_circle(p+Vector2(148,15),9,navy)
			draw_circle(p+Vector2(148,15),5,lemon)
	label(x-559,y+586,"到站印章   %d / 9"%g.stamps.size(),24,lemon)
	label(x-559,y+626,"点站名查看当地车票，连线表示下一站可选去向。",20,Color.WHITE)
	label(x-559,y+660,"本段二选一    /    青色稳行    ·    粉色挑战",19,mint)
	var left=x+151
	slab(left,y+143,419,520,Color("162241"))
	slab(left+8,y+143,413,9,accent)
	label(left+32,y+211,dest.name,38,accent)
	label(left+317,y+206,"%d m"%(dest.track[1]-dest.track[0]),21,Color.WHITE,true)
	label(left+32,y+258,"沿线任务   /   "+dest.job,21,Color.WHITE)
	label(left+32,y+296,dest.hint,17,Color("b7d5f7"))
	draw_dashed_line(Vector2(left+28,y+322),Vector2(left+390,y+322),Color("54749b"),2,8)
	label(left+32,y+367,"地区票   "+dest.pass,26,accent)
	label(left+32,y+405,dest.effect,20,Color.WHITE)
	label(left+32,y+446,"本站自动装配    /    完成任务后到站盖章",17,Color("b7d5f7"))
	for i in 2:
		var p=map_button(i).position
		var enabled=available if i==0 else r.leg==0
		slab(p.x,p.y,374,76,lemon if enabled and i==0 else mint if enabled else Color("263754"))
		var msg=("远征选票   >>" if available else "本段不可达") if i==0 else ("本站直达   >>" if enabled else "远征中   /   只可换乘")
		label(p.x+192,p.y+49,msg,25,navy if enabled else Color("98b1d0"),true)

func event_button():
	return Rect2(tour_button().position+Vector2(296,0),Vector2(184,74))

func event_rect(i):
	var x=w*.5
	var y=(h-720)*.5
	if i==4: return Rect2(x-525,y+526,1050,122)
	return Rect2(x-525+535*(i%2),y+147+182*floori(i/2.0),515,163)

func event_panel():
	var c=g.crisis
	var y=(h-720)*.5
	draw_rect(Rect2(0,0,w,h),navy)
	back_tab()
	label(w*.5,y+89,"灾变列车   /   ALERT",44,lemon,true)
	for i in 4:
		var p=event_rect(i).position
		var k=c.ORDER[i]
		var tint=[mint,Color("ff8850"),Color("a1eaff"),pink][i]
		slab(p.x+5,p.y+6,500,156,tint)
		slab(p.x,p.y,500,156,Color("1b2947"))
		slab(p.x,p.y,8,156,tint)
		label(p.x+33,p.y+56,c.TITLES[k],35,tint)
		label(p.x+384,p.y+53,g.Rail.NODES[k].name,21,Color.WHITE,true)
		label(p.x+31,p.y+100,c.BRIEF[k],18,Color.WHITE)
		label(p.x+31,p.y+135,"单站试驾   >>>",17,tint)
	var q=event_rect(4).position
	slab(q.x,q.y,1038,122,lemon)
	label(q.x+34,q.y+60,"最终特急    /    四站连战",35,navy)
	label(q.x+34,q.y+96,"前三站各选一张车票，第四站全套迎战紫电号",20,navy)
	label(q.x+839,q.y+75,"BEST   %07d   >>"%c.best,24,navy,true)

func event_gauge():
	var c=g.crisis
	var x=w*.5-15
	var tint=pink if c.edge>.65 or c.submerged else lemon
	slab(x-174,87,338,40,navy)
	label(x,114,c.prompt(g),20,tint,true)
	slab(x-169,126,327,5,Color("273356"))
	slab(x-169,126,maxf(1,327*(c.edge if c.stage in [8,9] else 1-c.edge)),5,tint)
	if c.stage==11 and c.started:
		var size=12+52*c.edge
		for i in (6 if g.eco else 14):
			var u=fposmod(i*.618+(0 if g.calm else c.clock*.55),1.0)
			var p=Vector2(w*(.12+u*.76),h-(i%4)*size*.16)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-size,h-p.y),p-Vector2(0,size*.58),p+Vector2(size,h-p.y)]),Color("d4f6ff") if i%2 else Color("91c4ee"))

func event_result():
	var c=g.crisis
	var x=w*.5
	var y=(h-720)*.5
	var tone=pink if c.lost else mint
	draw_rect(Rect2(0,0,w,h),Color("080916df"))
	slab(49,43,158,57,navy)
	label(132,81,"<   灾变列车",21,mint,true)
	var title="脱险失败" if c.lost else "全线制霸" if c.series and c.index==3 else "安全到站"
	label(x,y+145,c.TITLES[c.stage]+("    0%d/04"%(c.index+1) if c.series else ""),30,Color.WHITE,true)
	slab(x-428,y+185,844,122,tone)
	label(x,y+272,title,69,navy,true)
	label(x,y+360,c.result,30,tone,true)
	label(x,y+421,"本段 %07d    /    %.2f 秒"%[g.score,g.elapsed],27,Color.WHITE,true)
	if c.series: label(x,y+475,"累计 %07d    /    最佳 %07d"%[c.total,c.best],24,lemon,true)
	for retry in [false,true]:
		var b=result_button(retry)
		var cmd="重试本站" if c.lost else "下一关" if c.series and c.index<3 else "再来一趟"
		slab(b.position.x,b.position.y,386,80,lemon if retry else mint)
		label(b.get_center().x,b.position.y+52,cmd+"  >>" if retry else "返回灾变列车",28,navy,true)
