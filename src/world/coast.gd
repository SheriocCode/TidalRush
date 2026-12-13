extends "res://src/visuals/mesh_builder.gd"

const Landmarks=preload("res://src/world/landmarks.gd")
const PALETTE=["ff5177","ff9b34","fff264","53ffbe","4adfff","8676ff","f67eff"]
func cable_height(d):
	var t=fposmod(d-4180,136)/136.0
	return 3+18*pow(2*t-1,2)

# Shared endpoint section keeps both the crown and underside continuous.
func bridge_cable(d,side):
	var a=Track.point(d,7,side*7.6,cable_height(d))
	var b=Track.point(d+4,7,side*7.6,cable_height(d+4))
	var u=Track.point(d,7,.29)-Track.point(d,7)
	var v=Track.point(d+4,7,.29)-Track.point(d+4,7)
	var h=Vector3.UP*.34
	face(a-u+h,b-v+h,b+v+h,a+u+h,"ff7645")
	face(a-u-h,b-v-h,b+v-h,a+u-h,INK)
	for i in [-1,1]:
		face(a+i*u-h,b+i*v-h,b+i*v+h,a+i*u+h,RED)

func wind_flags():
	for gate in Track.Layout.WIND_FLAGS:
		var x=gate[1]*4
		var z=-gate[0]
		var color=GOLD if gate[2] else Track.Layout.COLOURS[Track.Layout.WINDWAY]
		# Freestanding pennants outside the running envelope. No crossbar over jumps.
		for side in [-1,1]:
			box(side*6.55,3.4,z,.32,8,.36,INK)
			box(side*6.55,6.35,z,.42,1.75,.46,color)
			for row in 3:
				box(side*7.95,6.75-row*.55,z+row*.24,2.6-row*.48,.55,.17,color if row!=1 else ICE)
		for i in 6:
			var at=z+4+i*4
			for sign_x in [-1,1]:
				box(x+sign_x*1.42,.13,at,.26,.08,3.25,color)
			box(x,.14,at,1.38,.08,.46,ICE)
		if gate[2]:
			for i in 16:
				var a=TAU*i/16
				box(x+3.45*cos(a),5.4+3.45*sin(a),z,.32,1.38,.3,color if i%4 else ICE,a)
		else:
			box(x,.12,z,3.44,.08,2.8,color)
			for i in [-1,0,1]: box(x+i*.94,.19,z,.43,.05,2.7,INK)

func branch(k):
	line=k
	wrapping=true
	bent=true
	var sky=k in [2,3]
	var tint=Track.Layout.COLOURS[k]
	for d in range(Track.START[k],Track.STOP[k],4):
		if k==Track.Layout.GLACIER and d>=Track.Layout.GAP_IN and d<Track.Layout.GAP_OUT: continue
		if k>=Track.Layout.MAPLE and d>=Track.START[k]+40 and d<Track.STOP[k]-40: express_detail(k,d)
		trail(self,k,d+2)
		var z=-d-2
		var idx=int(d/4.0)
		var col=PALETTE[idx%7] if sky else tint
		var departing=d-Track.START[k]<40
		var merging=Track.STOP[k]-d<=40
		var lead=4*(Track.merge_lane(k) if merging else Track.Layout.ENTRY[k])
		var narrow=departing or merging
		var middle=lead if narrow else 0
		var width=1.8 if narrow else 5.85
		box(middle,-.48,z,width*2,.65,4,"323261" if sky else "244664")
		for j in ([lead] if narrow else [-4,0,4]):
			box(j,-.13,z,3.55,.075,4,PALETTE[(idx+j+7)%7] if sky else "4e7096",0,0.25)
			for i in [-1,1]: box(j+i*.87,.045,z,.19,.16,4,ICE,0,0.5)
		for i in [-1,1]:
			if (k>=Track.Layout.MAPLE or k in [4,Track.Layout.WINDWAY,Track.Layout.SKYLINE]) and (d<Track.START[k]+12 or d>=Track.STOP[k]-12): continue
			box(middle+i*width,.15,z,.27,.58,4,col)
			if not narrow and idx%4==0:
				box(i*5.85,1,z,.2,2,.3,INK)
				box(i*5.85,2,z,.25,.6,.35,col)
		if k>=5 and not narrow:
			if k==Track.Layout.SKYLINE:
				for gate in Track.Layout.NEON:
					if absf(d+2-gate[0])>13: continue
					var x=4*gate[1]
					if gate[1]==0:
						if d==gate[0]:
							for j in 16:
								var angle=TAU*j/16
								box(4.65*cos(angle),5.2+4.65*sin(angle),-d,.42,1.72,.45,INK,angle)
								box(4.65*cos(angle),5.2+4.65*sin(angle),-d+.25,.26,1.6,.2,ICE if j%2 else col,angle)
						continue
					box(x,.122,z,3.45,.06,4,"7031a5")
					for sign_x in [-1,1]:
						box(x+sign_x*1.52,.19,z,.16,.08,4,"3afff4")
						if d==gate[0]:
							box(x+sign_x*1.86,1.6,z,.14,3.2,.21,col)
							box(x+sign_x*1.86,3.4,z,.22,.6,.28,ICE)
			if k==6:
				for side in [-1,1]:
					box(side*5.44,.05,z,.44,.06,4,PALETTE[int(idx/3)%7])
			if k==5 and d>=3200 and d<3260 and idx%2==0:
				fork_mark(self,d+2,6,5)
			if k==7 and d>=4180 and d<=4860:
				var phase=fposmod(d-4180,136)/136.0
				var height=cable_height(d+2)
				for side in [-1,1]:
					if d<4860: bridge_cable(d,side)
					if idx%2==0 and phase!=0: box(side*7.6,height*.5,z,.21,height,.24,ICE)
					if phase==0:
						box(side*7.6,10,z,1.65,25,2.2,RED)
						box(side*7.6,21,z,1.9,.95,2.44,ICE)
				if phase==0:
					box(0,17,z,16.5,1.85,2.2,RED)
					box(0,16,z,16.5,.24,2.3,INK)
			if k in [5,7] and idx%10==0 and absf(Track.offset(d,k).x)>24:
				var depth=Track.offset(d,k).y+Track.elevation(d)+9
				box(0,-depth*.5,z,3.2,depth,3.4,"465279")
				box(0,-1.52,z,11.8,1.46,3.7,INK)
		if sky and not narrow and idx%9==0:
			for j in 11:
				var a=PI*j/10
				box(7*cos(a),.5+7*sin(a),z,.42,2.25,.47,PALETTE[(idx+j)%7],a)
		if k==1 and not narrow and idx%6==0 and absf(Track.offset(d,k).x)>10: box(0,-10,z,2,19,2,"406691")
		if k==4 and d>=1992 and d<=2112 and idx%3==0:
			for i in [-1,1]:
				box(i*11.5,1,z,6,4,10,"b76049")
				for j in 5: box(i*11.5,3+j*.53,z,8-j*1.3,.61,12-j,INK)
				for j in 4: box(i*8.4,1.6,z-3+j*2,.16,1.6,1.45,GOLD)
				box(i*7,3,z,.85,1.35,.85,RED)
	if k==Track.Layout.WINDWAY: wind_flags()
	if k==6:
		for gate in Track.Layout.RINGS:
			for i in 18:
				var a=TAU*i/18
				box(gate[1]*4+3.35*cos(a),5.8+3.35*sin(a),-gate[0],.34,1.04,.33,GOLD if i%3 else ICE,a)
			for step in 4:
				box(gate[1]*4,.2,18+step*4-gate[0],2.66,.06,.85,GOLD if step<2 else "ff408f")
	if k==4:
		box(0,-1.45,-2084,30,.8,84,"49ebda")
		for i in [-1,1]:
			box(i*7.4,6,-2052,.6,14,.6,RED)
			for j in 6: box(i*(8+j*.43),1+j*.77,-2052-j,1.6,1.3,2,"d7ffff",.4)
		box(0,14,-2052,16,.7,.6,RED)
		box(0,14.4,-2052,17,.3,.9,INK)
	line=0
	wrapping=false
	bent=false
	return finish()

func swift():
	bent=false
	wrapping=false
	for side in [-1,1]:
		var beak=Vector3(0,.12,-.68)
		var wing=Vector3(1.15*side,.48,.22)
		var tail=Vector3(.38*side,.18,.86)
		var fold=Vector3(.33*side,-.05,.17)
		face(beak,wing,fold,beak,"ff692a")
		face(beak,fold,tail,Vector3(0,.04,.33),"ffde34")
		face(fold,wing,wing+Vector3(0,-.09,0),fold+Vector3(0,-.07,0),INK)
	box(0,.08,0,.21,.21,.9,ICE)
	var node=finish()
	node.visible=false
	return node

# Paint the three chase targets into existing batches, no per-marker nodes.
func trail(m,k,d):
	for row in Track.Layout.FLIGHTS:
		if row[0]!=k or d<row[1][0]-20 or d>row[3][0]+4: continue
		for i in range(1,4):
			var p=row[i]
			if d>p[0]+2 or d<p[0]-18: continue
			var x=p[1]*4
			var tint="ff7134" if p[2] else "29ffd3"
			for side in [-1,1]:
				m.box(x+side*1.42,.205,-d,.16,.07,3.78,tint)
				if d==p[0]-2:
					m.box(x+side*1.72,.46,-d,.18,.94,.32,INK)
					m.box(x+side*1.72,1,-d,.24,.24,.42,tint)
			if d==p[0]-2 and p[2]:
				for side in [-1,1]: m.box(x+side*.6,5.55,-d,1.52,.22,.2,GOLD,-side*.49)

func express_detail(k,d):
	var z=-d-2
	var idx=int((d-Track.START[k])/4)
	if k==Track.Layout.MAPLE and idx%4==2:
		for side in [-1,1]:
			box(side*7.8,5.8,z,.64,14,.77,RED)
			box(side*7.8,1.3,z,.87,3,.98,INK)
			box(side*7.8,9,z,1.46,1.92,1.46,GOLD)
			box(side*7.8,8,z,1.51,.28,1.51,INK)
		box(0,13.2,z,18.6,.63,1.44,RED)
		box(0,13.8,z,19.5,.66,1.86,INK)
	elif k==Track.Layout.FALLS:
		# Two separate cascades, stepped basalt and a gap out to the market.
		var rim=15+7*sin(idx*.37)
		box(-16,rim*.5-6,z,7,rim+13,4,"224655")
		box(-16,rim+.5,z,8,2,4,"48b65a")
		if (d>=6812 and d<6844) or (d>=6864 and d<6904):
			var h=17+sin(idx*.45)*6
			box(-11.7,h*.5-4,z,2,h+10,4,"24b8ed",.075,.70)
			box(-10.4,h*.5-4,z,.24,h+9,.55,"96f7ff",.07,.70)
			box(-10.2,1.1+sin(idx),z,2.8,2.3,4.45,"d9ffff",idx*.37,.80)
		else:
			box(-12,-4,z,4,11,4,"246159")
		if idx%3==0:
			box(6.7,1,z,.5,3.7,.55,"5f3829")
			box(6.7,2.95,z,.72,.45,.75,"8bff53")
		if idx%4==0:
			box(-6.6,10.8,z,.56,6,.55,"196748",-.25)
			box(-6.6,8,z,1.3,1.2,1.8,"87df3d")
	elif k==Track.Layout.GLACIER:
		for side in [-1,1]:
			box(side*6.46,-.45,z,1.12,1.22,4,ICE)
			if idx%3==1:
				box(side*6.6,1.25,z,.13,2.66,.15,RED)
				box(side*7.38,2.2,z,1.5,.81,.2,"339af0")
		if d>=Track.Layout.GAP_IN-28 and d<Track.Layout.GAP_IN:
			for x in [-4,0,4]: box(x,.19,z,2.8,.06,1.54,GOLD if idx%2 else RED)

func token(kind):
	if kind==0:
		for i in 4:
			var a=i*PI/2+PI/4
			box(.43*cos(a),1.48+.43*sin(a),0,.19,.98,.22,GOLD,a)
		box(0,1.48,0,.46,.46,.28,ICE,PI/4)
	elif kind==1:
		box(0,.6,0,3.65,1.2,.65,INK)
		for j in 7: box(-1.5+j*.5,.6,.35,.26,1,.06,"ff5c39",-.4)
		for i in [-1,1]: box(i*1.56,1.26,0,.4,.14,.6,GOLD)
	else:
		for i in [-1,1]:
			box(i*6,4,0,.4,9,.5,INK)
			box(i*2,7,0,4,.42,.65,"28ffeb")
		box(0,7,0,.55,.55,.7,ICE,PI/4)
	return finish()

# Interpolate on the same wall planes as the building, even on tight bends.
func panel(a,b,u,v,w,h,tint):
	var l=a.lerp(b,u)
	var r=a.lerp(b,u+w)
	var bottom=Vector3.UP*v
	var top=Vector3.UP*(v+h)
	face(l+bottom,r+bottom,r+top,l+top,tint)

func shop(x,h,z,style):
	var a=Track.point(-z-5.5,0,x-5.08)
	var b=Track.point(-z+5.5,0,x-5.08)
	var c=Track.point(-z-5.59,0,x+5)
	var end=Track.point(-z-5.59,0,x-5)
	var accent=["ff423d","04a99e","ffad13","2465cb"][style]
	# Ink keylines, eaves and continuous shadow band.
	for edge in [[a,b],[end,c]]:
		panel(edge[0],edge[1],0,-3,.012,h+3,INK)
		panel(edge[0],edge[1],.988,-3,.012,h+3,INK)
		panel(edge[0],edge[1],0,h-.52,1,.36,"67618d")
		panel(edge[0],edge[1],0,h-.16,1,.15,INK)
	# Move glazing towards the approaching train along the track tangent.
	var pane=(Track.point(-z-5.7,0,x)-Track.point(-z-5.6,0,x)).normalized()*.045
	for floor_idx in int(h/2.8):
		var y=h-floor_idx*2.8-2.38
		for col in 3:
			var u=.057+col*.313
			panel(end,c,u,y,.247,1.59,INK)
			panel(end+pane,c+pane,u+.012,y+.13,.104,1.3,"1b537b")
			panel(end+pane,c+pane,u+.128,y+.13,.104,1.3,"4794b5")
			panel(end,c,u-.017,y-.15,.282,.14,ICE)
		if floor_idx%2==style%2:
			box(x-5.48,y-.09,z,.89,.18,9.65,INK)
			box(x-5.91,y+.17,z,.11,.43,9.66,ICE)
			box(x-5.92,y+.51,z,.14,.095,9.7,INK)
			for k in 5: box(x-5.92,y+.36,z-4.72+k*2.36,.10,.32,.08,INK)
	# Striped canvas and rooftop fittings.
	box(x-5.72,1.34,z,1.49,.16,8.6,INK,.18)
	for k in 9:
		var tint=accent if k%2==0 else ICE
		box(x-5.72,1.45,z+(k-4)*.94,1.52,.10,.94,tint,.18)
		box(x-6.43,1.16,z+(k-4)*.94,.09,.36,.94,tint)
	if style%2==0:
		box(x-2,h+1.8,z,.084,3.65,.09,INK)
		for k in 3: box(x-2,h+2.55+k*.43,z,1.75-k*.38,.075,.11,INK)
	else:
		for k in 3: box(x,h+.52+k*.37,z+2.54,3.15,.16,.09,"405277")

func blossom(x,y,z,size,tint):
	var center=Track.point(-z,0,x,y)
	var top=center+Vector3.UP*size*.82
	var base=center-Vector3.UP*size*.73
	for k in 7:
		var a=TAU*k/7+x
		var b=a+TAU/7
		var u=center+Vector3(cos(a),.16*sin(3*a),sin(a))*size
		var v=center+Vector3(cos(b),.16*sin(3*b),sin(b))*size
		for tri in [[top,u,v,tint],[base,u,v,"cb4080" if k%3 else "f85f92"]]:
			st.set_color(Color(tri[3]))
			for i in 3: st.add_vertex(tri[i])

# Both layers use the same vertices and RNG pass. No duplicate road surface.
var world_batch=preload("res://src/visuals/mesh_builder.gd").new()

func district(d,n):
	var z=-d
	for span in Track.Layout.GALLERIES:
		if d<span[0] or d>=span[1]: continue
		# Open sea side, continuous overhead roof above a full jump and camera arm.
		world_batch.box(0,16,z,19,1.22,4,"263663")
		world_batch.box(9,7.5,z,1,16,4,"414674")
		if n%3==0:
			for sign_x in [-1,1]:
				world_batch.box(8.6*sign_x,7.5,z,.82,16,.86,INK)
				world_batch.box(8.12*sign_x,7.5,z,.12,16,.73,"42ffe3")
			world_batch.box(0,15.25,z,17.1,.24,.92,ICE)
		world_batch.box(8.32,2.35,z,.21,.53,4,"fa4693")
		for gate in Track.Layout.THREADS:
			var gap=gate[0]-d
			if gap<=0 or gap>12: continue
			var x=gate[1]*4
			world_batch.box(x,.136,z,3.28,.035,4,"185381")
			for flank in [-1,1]:
				world_batch.box(x+flank*1.55,.19,z,.16,.065,4,"47ffcd")
				world_batch.face(Track.point(d+1,0,x,.195),Track.point(d,0,x,.195),Track.point(d-1,0,x+flank*1.2,.195),Track.point(d,0,x+flank*1.2,.195),GOLD)
				if gap<4:
					world_batch.box(x+flank*1.83,.29,z,.13,.48,.23,INK)
					world_batch.box(x+flank*1.83,.29,z+.14,.094,.4,.1,"42ffe3")
	if d>=3000 and d<3900 and n%6==0 and (not Track.Layout.rest(d) or Landmarks.crane_at(d)):
		# Port cranes on an independent quay, clear of both viaducts.
		var x=80
		world_batch.box(x,-4,z,29,7,24,"324374")
		for i in 3:
			world_batch.box(x-8,1+i*3,z,5.2,2.9,17,PALETTE[(int(d/24)+i)%7])
			for rib in 5: box(x-10.7,1+i*3,z-7+3.5*rib,.21,2.7,.23,INK)
		if Landmarks.crane_at(d):
			for side in [-1,1]: world_batch.box(x+side*3,11,z,1.3,24,2,GOLD,-side*.21)
			world_batch.box(x-7,23,z,34,1.5,2.35,GOLD)
			world_batch.box(x-7,22.21,z,33,.26,1.24,INK)
	if d>=4070 and d<4960 and n%4==0 and not Track.Layout.rest(d):
		var h=13+9*sin(d*.027)
		for tier in 3:
			world_batch.box(81+tier*4,h*.5-7+tier*4,z,32-tier*6,h+7,18,["33476c","497287","25bd97"][tier])
	if n%3==0 and ((d>=2936 and d<3000) or (d>=3992 and d<4056)):
		var exit_id=Track.Layout.CITY if d<3000 else Track.Layout.VIADUCT
		var dir=Track.Layout.ENTRY[exit_id]
		world_batch.box(dir*7.5,3.2,z,2.5,2.9,.31,INK)
		for j in [-1,1]: world_batch.box(dir*7.5,3.2+j*.45,z+.21,.36,1.67,.18,Track.Layout.COLOURS[exit_id],dir*j*.8)
		world_batch.box(dir*7.5,1,z,.34,2,.32,INK)

# Two painted chevrons on the actual entry lane. Follow the parent deck on tier 2.
func fork_mark(batch,d,k,parent_line):
	var dir=Track.Layout.ENTRY[k]
	var x=dir*4
	var tint=Track.Layout.COLOURS[k]
	for offset in [0,1.65]:
		for wing in [-1,1]:
			var v=d+offset
			batch.face(Track.point(v+.55,parent_line,x,.19),Track.point(v-.28,parent_line,x,.19),Track.point(v-1.18,parent_line,x+wing*1.19,.19),Track.point(v-.35,parent_line,x+wing*1.19,.19),tint)
	batch.box(dir*5.55,.18,-d,.22,.09,3.3,tint)

const Places=preload("res://src/world/places.gd")
const Highlands=preload("res://src/world/highlands.gd")

func segment(s):
	world_batch.wrapping=true
	world_batch.bent=true
	wrapping=true
	bent=true
	for n in 12:
		var z=-s-n*4-2
		var covered=Track.Layout.covered(-z)
		if -z>=2880: district(-z,n)
		if s>=5040: Highlands.build(world_batch,self,-z,n)
		Places.build(world_batch,-z)
		if 1336<=-z and -z<1352: continue
		trail(world_batch,0,-z)
		if n%2==0:
			for k in range(1,Track.START.size()):
				if k==6: continue
				var gap=Track.START[k]+z
				if gap>2 and gap<62 and not (k==4 and -z<1880): fork_mark(world_batch,-z,k,0)
		if 156<=-z and -z<280:
			world_batch.box(-4,2.48,z,.52,.48,4,"0791c9")
			world_batch.box(-4,2.75,z,.27,.09,4,ICE)
			world_batch.box(-4,2.25,z,.62,.12,4,INK)
			if n%3==0:
				world_batch.box(-4,1.12,z,.22,2.22,.3,"2675a4")
				world_batch.box(-4,2.44,z,.59,.58,.23,GOLD)
		var run=Track.section(-z)
		if not run.is_empty():
			var side=run[2]
			var dist=-z-run[0]
			world_batch.box(side*6.2,2.02,z,.32,4.04,4,"26285a")
			world_batch.box(side*6,2.48,z,.16,.52,4,"ff4a88" if side>0 else "447aff")
			for i in [-1,1]: world_batch.box(side*6,2.05+i*1.65,z,.19,.19,4,GOLD)
			# The broad mint bands mark scoring windows, entirely flush to the wall.
			var step=int(dist/48)
			if absf(dist%48-36)<=6:
				var level=Track.gate_height(step)
				world_batch.box(side*5.94,level,z,.12,.88,4,"20f9d4")
				world_batch.box(side*5.86,level,z,.08,.19,2.7,ICE)
		if Track.crest(-z):
			world_batch.box(0,.15,z,3.12,.05,4,"194681")
			for i in [-1,1]:
				world_batch.box(i*1.47,.2,z,.13,.06,4,GOLD)
				world_batch.face(Track.point(-z+1,0,0,.2),Track.point(-z,0,0,.2),Track.point(-z-1,0,i*1.28,.2),Track.point(-z,0,i*1.28,.2),ICE)
		if 1800<=-z and -z<1880:
			world_batch.box(0,.121,z,11.8,.02,4,"ff4b73" if n%2 else "ffa133")
			for i in [-4,0,4]: world_batch.box(i,.14,z,1.2,.018,1.1,ICE)
		if 1312<=-z and -z<1336:
			for i in [-4,0,4]: world_batch.box(i,.13,z,1,.02,2,GOLD)
		world_batch.box(0,-.63,z,13,1,4,"354477" if covered else "586184",0,0.25)
		if s>=2112 and n%6==0:
			var depth=Track.elevation(-z)+9
			world_batch.box(0,-depth*.5-1,z,3.1,depth,2.8,"395389")
			world_batch.box(0,-1.65,z,11.8,1,3.1,"263961")
			for i in [-1,1]:
				world_batch.box(i*3,-3.2,z,.76,5.1,1.45,"ffe4b1",-i*.78)
				world_batch.box(i*5.75,-1.51,z,.32,1.24,3.2,GOLD)
		for corner in Track.CORNERS:
			var ahead=abs(corner)+z
			if ahead< -9 or ahead>43: continue
			if not run.is_empty(): continue
			var outside=-signi(corner)
			var color="43ffd5" if abs(ahead)<6 else GOLD
			world_batch.box(5.96*outside,.65,z,.085,.42,3.65,color)
			if n%2==0:
				world_batch.box(6.51*outside,2,z,.12,3,.14,INK)
				world_batch.box(6.35*outside,3.15,z,1.62,1.74,.17,INK)
				for j in [-1,1]:
					world_batch.box(6.28*outside,3.15+j*.34,z+.12,.21,1,.13,color,-outside*j*.74)
			break
		var plaza=Track.deck(-z)
		if plaza>=0:
			world_batch.box(0,-.04,z,12.1,.22,4,"52679b" if n%3==0 else "495a8d",0,0.25)
			for flank in [-1,1]:
				world_batch.box(5.7*flank,.09,z,.22,.02,4,"43ffe1")
				if n%2==0: world_batch.box(5.29*flank,.09,z,.16,.02,2.2,ICE)
			var delta=-z-plaza
			var pad=Track.kicker(plaza)
			if delta<48:
				world_batch.box(pad,.09,z,3.3,.03,4,"213459")
				for flank in [-1,1]:
					world_batch.box(pad+flank*1.54,.12,z,.16,.05,4,GOLD)
					var p=pad+flank*.68
					world_batch.face(Track.point(-z+1,0,pad,.14),Track.point(-z,0,pad,.14),Track.point(-z-1,0,pad+flank*1.36,.14),Track.point(-z,0,pad+flank*1.36,.14),GOLD if delta<36 else "44fff4")
				if delta>36:
					for i in 4: world_batch.box(pad,.14+(delta-38+i)*.055,z+1.5-i,3.28,.17,1,"21dfdd" if i%2==0 else "3170a7")
		for lane in ([] if plaza>=0 else [-4,0,4]):
			for j in 3: box(lane,-.09,z-1.33+j*1.33,2.86,.12,.29,"22264c" if covered else "393b62",0,0.25)
			for i in [-1,1]:
				world_batch.box(lane+i*.87,.02,z,.17,.19,4,"8da3e1" if covered else "d1e6f5",0,0.5)
		for i in [-1,1]:
			if i==1 and (absf(-z-Track.START[4])<16 or absf(-z-Track.STOP[4])<16): continue
			if (i==1 and absf(-z-Track.START[Track.Layout.WINDWAY])<16) or (i==-1 and absf(-z-Track.STOP[Track.Layout.WINDWAY])<16): continue
			world_batch.box(i*6.2,.12,z,.42,.56,4,("98a7db" if covered else "e8eee9") if n%4 else "394170")
			box(i*6.2,1,z,.12,.16,4,INK)
			box(i*6.2,1.1,z,.14,.06,4,"ff523c")
			box(i*6.2,.66,z,.12,.8,.15,INK)
		if s<144: world_batch.box(0,10.32,z,.043,.044,4,INK)
		if n%6==0 and s<144:
			for i in [-1,1]:
				world_batch.box(i*6,5.45,z,.2,10.9,.24,"363867")
				world_batch.box(i*6,3,z,.24,1,.28,GOLD)
			world_batch.box(0,10.86,z,12.25,.25,.35,INK)
			for i in [-4,0,4]: world_batch.box(i,10.55,z,1.7,.32,.22,"42446b")
		if -z<5184 and n%3==0 and not Track.Layout.rest(-z) and (-z<3000 or -z>=4960 or (-z>=3900 and -z<4070)):
			var clear=(300<=-z and -z<620) or (666<=-z and -z<1100) or -z>1380
			var x=rng.randf_range(14,27)+(50 if clear else 0)
			if -z>=1080 and -z<1350: x+=9
			if -z>=2100:
				var foundation=Track.elevation(-z)+12
				world_batch.box(x,-foundation*.5-2,z,13,foundation,13,"395389")
				world_batch.box(x,-2,z,13.35,.45,13.4,ICE)
			var h=rng.randf_range(2,19)
			world_batch.box(x,h/2-4,z,10,h+8,11,["fff2da","ffa683","b4d7ed","fed384"][rng.randi()%4])
			world_batch.box(x,h+.2,z,10.4,.41,11.45,"456396")
			world_batch.box(x,h+1,z,4,2,5,"e4ecee")
			for j in int(h/2.8):
				for l in 4: box(x-5.04,h-j*2.8-1.6,z+l*2.55-3.8,.12,1.5,1.95,"385885",0,0)
			if n==0:
				box(x-5.5,h-1,z+4,.85,5,1.1,RED)
				for b in 4: box(x-5.5,h+.6-b*1.04,z+4.58,.56,.52,.1,ICE,.25)
			if not clear:
				shop(x,h,z,(int(s/48)+int(n/3))%4)
			if n==3 and not clear:
				var tree_x=19 if -z>=1080 and -z<1350 else 10
				world_batch.box(tree_x,3,z,.4,9,.5,"653e62")
				for j in 10:
					blossom(tree_x+rng.randf_range(-2,2),7+rng.randf_range(-1,1),z+rng.randf_range(-3,3),1.75+j%3*.18,["ff91ac","fff3e3","ffbacb"][j%3])
	# Sea arch section and checkerboard terminal
		if s>=768 and s<912 and n%3==1:
			for i in [-1,1]:
				world_batch.box(i*6.7,4.5,z,.54,10,.68,RED)
				world_batch.box(i*6.7,1.4,z,.66,3,.8,INK)
				world_batch.box(i*5.5,8.4,z,.22,3.7,.42,GOLD,-i*.75)
			world_batch.box(0,9.6,z,16,.67,1,RED)
			world_batch.box(0,10,z,17,.24,1.2,INK)
		if n==2 and s in [240,624,1344,1872]:
			var direction=1 if s==1872 else -1
			for q in 3:
				for sign_y in [-1,1]:
					world_batch.box(direction*(6.8+q*1.1),3+sign_y*.45,z,.31,1.5,.3,GOLD,direction*sign_y*.78)
		if s==0 and n==0:
			for i in [-1,1]: world_batch.box(i*6.4,4,z,.65,8,.65,GOLD)
			for row in 3:
				for col in 22:
					world_batch.box(-6.3+col*.6,6.2+row*.6,z,.6,.6,.5,ICE if (col+row)%2 else INK)
	bent=false
	world_batch.bent=false
	Landmarks.build(world_batch,s)
	if s==144:
		var x=Track.road(s)-57
		world_batch.box(x,-6,-s,47,6,14,"3a689a")
		world_batch.box(x,-2.85,-s,48,.4,15,ICE)
		for j in [-1,1]:
			world_batch.box(x+j*5,8,-s,1.05,26,2,ICE,j*.41)
		for j in 36:
			var a=j*TAU/36
			for r in [18,20]:
				world_batch.box(x+r*cos(a),20+r*sin(a),-s,.44,r*.18,.65,RED if r==20 else ICE,a)
			if j%2==0:
				world_batch.box(x+9*cos(a),20+9*sin(a),-s,.24,18,.31,ICE,a-PI/2)
				var u=x+20*cos(a)
				var v=19+20*sin(a)
				world_batch.box(u,v,-s+1,2.4,2.4,2,PALETTE[j%7])
				world_batch.box(u,v+.32,-s+1,2.49,1.05,2.05,INK)
				world_batch.box(u,v+1.2,-s+1,2.6,.23,2.2,ICE)
		world_batch.box(x,20,-s,4,4,3,RED,PI/4)
		world_batch.box(x,20,-s+1.7,2.6,2.6,.6,GOLD,PI/4)
	if s in [0,240,1200,1920,2880,4032]:
		var x=Track.road(s)-48
		world_batch.box(x,-6,-s,15,6,12,"6382a1")
		for j in 6: world_batch.box(x,-2+j*3,-s,5-j*.37,3,5-j*.37,ICE if j%2 else RED)
		world_batch.box(x,15,-s,5,.5,5,INK)
		world_batch.box(x,16.5,-s,3,2.5,3,GOLD)
		world_batch.box(x,18,-s,4,.7,4,RED)
		world_batch.box(x,19,-s,.24,2,.24,INK)
	if s<5184 and s%96==0 and s not in [2208,2400,2592,3168,3744,4224,4416,4608,4992]:
		for j in 2:
			var x=Track.road(s)-rng.randf_range(30,79)
			var z=-s-14-j*21
			world_batch.box(x,-7.7,z,6,.86,2,INK)
			world_batch.box(x,-7,z,5.4,.64,1.9,RED)
			world_batch.box(x,-3,z,.14,8,.14,INK)
			for k in 9: world_batch.box(x-1.65+k*.18,-6.2+k*.73,z,3.3-k*.36,.74,.14,ICE)
	if s<5184 and s%144==0 and s not in [1008,1728,2448,4320]:
		var x=Track.road(s)-102
		for j in 8:
			var radius=18-j*1.9
			world_batch.box(x,-7+j*1.35,-s,radius*2,1.8,radius*1.6,["fce5b2","39c49d","2eb998","29ad9f"][mini(3,j)],.04)
		for j in 4:
			world_batch.box(x+j*3,5,-s+j,2,.9,3,"fff5cd")
			world_batch.box(x+j*3,5.8,-s+j,2.4,.75,3.4,RED)
	for j in (30 if s<5184 else 3): box(rng.randf_range(-145,15),-8,-s-rng.randf_range(0,48),rng.randf_range(1,12),.05,.42,"97f6f7")
	return finish()


# Paired upward chevrons count down to the end of a grind.
func launch_signs(end_m):
	bent=true
	for i in 3:
		var z=-end_m+24-i*12
		var tint=GOLD if i==0 else "44ffe0"
		var h=3.8+i*.55
		for side in [-1,1]:
			var x=side*(14.4 if end_m>=1304 else 7.6)
			box(x,h*.5,z,.18,h,.28,INK)
			box(x,h,z,1.72,2.32,.24,INK)
			box(x,h+1.13,z+.14,1.68,.11,.07,tint)
			for j in 2:
				for wing in [-1,1]:
					box(x+wing*.32,h-.4+j*.68,z+.17,.84,.22,.08,tint,-wing*.58)
			for stripe in 3:
				box(x,h-1.45-stripe*.27,z,.26,.13,.32,ICE)
		if end_m==Track.RUNS[0][1]: box(-4,2.81,z,.32,.035,.74,tint)
	bent=false
	return finish()



# Two uninterrupted solid beams, each outside the main train envelope.
func elevated_rail(upper):
	bent=true
	line=0
	on_wire=upper
	for run in Track.RUNS:
		if run[0]<1120: continue
		var x=run[2]*(Track.HIGH_X if upper else Track.LOW_X)
		for d in range(run[0],run[1],4):
			var z=-d-2
			if upper:
				box(x,5.58,z,.44,.32,4,"ff3e94")
				box(x,5.76,z,.24,.05,4,"fff1a5")
			else:
				box(x,2.48,z,.49,.47,4,"13dfff")
				box(x,2.75,z,.23,.09,4,ICE)
				box(x,2.25,z,.61,.12,4,INK)
		for i in 3:
			box(x,5.81 if upper else 2.81,-run[1]+24-i*12,.17 if upper else .32,.035,.74,GOLD if i==0 else "44ffe0")
	on_wire=false
	bent=false
	return finish()
