extends "res://src/visuals/mesh_builder.gd"

const Disaster=preload("res://src/gameplay/disaster.gd")
const L=Track.Layout
# Deck, running light, valley floor, cliff, summit.
const PAINT={
	13:["754b63","ff96bc","39cad3","336669","ffadc9"],
	7:["293451","ffc335","215475","344463","ff8242"],
	8:["485580","fff49b","1baec8","345883","8decd9"],
	14:["723949","ffcc63","67caba","60374e","d96c59"],
	9:["54263a","ffbe49","91383b","612e45","f8542d"],
	10:["205755","6cffe1","00bfb6","1d5355","66d460"],
	11:["3b5380","5afaff","6599cb","4c6da5","f0ffff"],
	15:["553d54","ffca50","99574c","6d3c50","efab66"],
	16:["311e58","4efaff","402c89","231946","f144ca"],
	-8:["162747","ffbd31","087c9e","115678","befaff"],
	-9:["301c36","ffad24","ff4216","391d35","7e2e33"],
	-11:["2c426c","ffb32c","73afe0","324d87","dbf8ff"],
	-16:["100e32","ff38a3","160e3b","181535","633adf"]
}
var map
var id
var ink

func build():
	map=Track.atlas
	id=map.key
	ink=PAINT[id]
	bent=true
	var root=Node3D.new()
	if id<0:
		var weather=ShaderMaterial.new()
		weather.shader=preload("res://assets/shaders/calamity.gdshader")
		weather.set_shader_parameter("stage",-id)
		root.set_meta("climate",weather)
		var ruins=preload("res://src/world/falling_landmarks.gd").new()
		ruins.build(root,-id)
		root.set_meta("ruins",ruins)
	for start in range(map.origin-32,map.end+112,128):
		for d in range(start,start+128,4):
			line=0
			landscape(d)
			roadbed(d)
			for k in map.lines:
				if d<L.START[k] or d>=L.STOP[k]: continue
				line=k
				roadbed(d)
		var chunk=finish()
		if id<0: chunk.material_override=root.get_meta("climate")
		root.add_child(chunk)
	if id==-8:
		var slabs=[]
		for k in [0,L.VIADUCT]:
			line=k
			for d in range(Disaster.BRIDGE-8,Disaster.BRIDGE+8,4):
				var origin=Track.point(d+2,k)
				box(0,-.65,-d-2,12.5,1.18,4,ink[0])
				for lane in [-4,0,4]:
					for edge in [-.78,.78]: box(lane+edge,0,-d-2,.15,.12,4,ICE)
				var slab=finish()
				slab.position=-origin
				var pivot=Node3D.new()
				pivot.position=origin
				pivot.add_child(slab)
				root.add_child(pivot)
				slabs.append([pivot,origin])
		root.set_meta("slabs",slabs)
	return root

func roadbed(d):
	if line==L.GLACIER and d>=L.GAP_IN and d<L.GAP_OUT: return
	var z=-d-2
	if id==-8 and absf(d+2-Disaster.BRIDGE)<Disaster.HALF_GAP: return
	if id==-8 and (d==4508 or d==4528):
		for j in 5: box(5-j*2.5,-1,z,2.2,1.9,3.95,INK,j*.18)
	var light=ink[1] if line==0 else L.COLOURS[line]
	var deck=ink[0] if line==0 else "25385c"
	var split=line!=0 and minf(d-L.START[line],L.STOP[line]-d)<32
	box(0,-.56,z,12.5,1,4,deck)
	if id==-16:
		for side in [-1,1]: box(side*5.67,.06,z,.12,.09,4,"72faff")
	for lane in [-1,0,1]:
		var x=lane*4
		for edge in [-.78,.78]:
			box(x+edge,.005,z,.15,.11,4,"ffe6ba" if id==-9 else "bde5ff")
		if d%8==0: box(x,-.03,z,2.6,.05,.48,INK)
		if not split and lane!=0: box(lane*6,.08,z,.22,.25,4,light)
	if d%24==0 and not split:
		box(0,-1.4,z,12,.8,2.8,INK)
		box(0,-20,z,2.6,37,2.4,ink[3])
	if line==0:
		features(d,z)
	elif line==L.MAPLE and d%16==0:
		portico(z,7,13,"e93419",GOLD)
	elif line==L.SKYLINE:
		gates(d,L.NEON)
	elif line==L.WINDWAY: gates(d,L.WIND_FLAGS)
	elif line==6:
		for gate in L.RINGS:
			if d==gate[0]: beacon(gate[1]*4,z,4.2,GOLD)

func features(d,z):
	var run=Track.section(d)
	if not run.is_empty():
		var side=run[2]
		box(side*6.3,2,z,.52,4,4,ink[3])
		box(side*6,3.7,z,.2,.3,4,ink[1])
		var n=d-run[0]
		if absf(n%48-34)<=6: box(side*5.99,Track.gate_height(int(n/48)),z,.22,.9,4,"52ffd9")
		box(Track.rail_x(d,false),2.59,z,.4,.42,4,"36dcff")
		if d>=1120:
			on_wire=true
			box(side*Track.HIGH_X,5.59,z,.45,.36,4,"ff4486")
			on_wire=false
	for k in map.lines:
		if k!=6 and L.START[k]-d in [12,20,28,36,44]:
			box(L.ENTRY[k]*4,.1,z,3,.08,1.7,L.COLOURS[k])
	for corner in map.corners:
		if absi(corner)-d in range(0,44) and d%12==0:
			for j in [-1,1]:
				box(-signi(corner)*8,2+j*.48,z,1.5,.38,.3,ink[1],-j*signi(corner)*.7)
	var deck=Track.deck(d)
	if deck>=0 and d-deck in [32,36,40,44]:
		var h=(d-deck-30)*.065
		box(Track.kicker(deck),h*.5,z,3,h,4,ink[1])
	if (id==14 and d>=1800 and d<1880) or (id==9 and d>=L.STAMP[0] and d<L.STAMP[1]):
		box(0,.09,z,11.8,.08,3.7,RED if d%8 else GOLD)
	if absi(id)==11: gates(d,L.SNOW_GATES)
	if id==15:
		for bell in L.BELLS:
			if absi(d-bell)<L.BELL_RADIUS: box(0,.1,z,12,.09,1,GOLD)
			if d==bell:
				portico(z,8,18,"974829",GOLD)
				box(0,15,z,4,4,4,GOLD)
				box(0,13,z,5,.55,5,"fff1a1")
	if d==map.end-4:
		portico(z,9,17,INK,ink[1])
		for i in 12: box(i-5.5,.11,z,1,.08,2,ICE if i%2 else INK)

func gates(d,rows):
	for row in rows:
		if d==row[0]: beacon(row[1]*4,-d,4 if row.size()>2 and row[2] else 2,ink[1])

func beacon(x,z,h,color):
	for side in [-1,1]: box(x+side*1.85,h,z,.24,3.8,.35,color)
	box(x,h+1.9,z,4,.23,.35,color)
	box(x,h-1.9,z,4,.23,.35,color)

func portico(z,w,h,stone,edge):
	for side in [-1,1]:
		box(w*side,h*.5-2,z,1.1,h+5,1.4,stone)
		box((w-.6)*side,h*.5,z,.18,h,1,edge)
	box(0,h,z,2*w+4,1.2,2,stone)
	box(0,h-.6,z,2*w+2,.26,2.1,edge)

func landscape(d):
	if d%16!=0: return
	var z=-d-8
	var u=d-map.origin
	var depth=3 if id in [-8,-9,10] else 15+9*sin(u*.009)
	# Join adjacent sections at the same height instead of stepping the floor.
	for side in [-1,1]:
		var h=depth if id in [-8,-9,10] else 15+9*sin((u+16)*.009)
		if id in [-8,-9]:
			for j in range(0,16,4):
				for x in range(0,88,8):
					var a=side*x
					var b=side*(x+8 if x<80 else 270)
					face(Track.point(d+j,0,a,-3),Track.point(d+j,0,b,-3),
						Track.point(d+j+4,0,b,-3),Track.point(d+j+4,0,a,-3),ink[2]+"80")
		else:
			face(Track.point(d,0,0,-depth),Track.point(d,0,side*270,-depth),
				Track.point(d+16,0,side*270,-h),Track.point(d+16,0,0,-h),ink[2])
	var left=0.0
	var right=0.0
	for k in map.lines:
		for t in [d,d+16]:
			var shift=Track.offset(t,k).x
			left=minf(left,shift)
			right=maxf(right,shift)
	for side in [-1,1]:
		var shift=left if side<0 else right
		var x=shift+side*(19+5*sin(u*.016+side))
		var h=rng.randf_range(22,61)
		# The movable mass replaces this part of the bank, leaving a scar.
		var fracture=false
		if id<0:
			for row in Disaster.FIELDS[-id]:
				if row[1]==-side and absf(d+8-row[0])<44:
					fracture=true
					break
		if fracture and id in [-9,-11,-16]:
			box(shift+side*57,0,z,14,32,17,ink[3])
			continue
		if d%64==0:
			# A broken skyline beyond the playable valley, clear of elevated forks.
			var base=side*(145+24*sin(d*.012))
			var high=h*(.55 if id in [8,-8,13,7] else 1.65)
			var a=Track.point(d-68,0,base,-42)
			var b=Track.point(d+74,0,base,-42)
			var c=Track.point(d,0,base-side*38,-32)
			var peak=Track.point(d+22,0,base,high)
			face(a,c,peak,peak,ink[3])
			face(c,b,peak,peak,ink[4])
			if absi(id)==11:
				face(a.lerp(peak,.7),c.lerp(peak,.54),peak,peak,"b9dfff")
				face(c.lerp(peak,.54),b.lerp(peak,.72),peak,peak,"faffff")
		match id:
			-9:
				# Basalt shelves split by incandescent vertical fissures.
				x+=side*28*smoothstep(.15,.85,sin(u*.014+side))
				var vent=9+7*sin(u*.021+side)
				box(x+side*13,vent-17,z,21,40,17,ink[3],side*-.16)
				box(x+side*10,vent+3,z,14,1,17,"fe5431")
				if d%64==0:
					box(x+side*30,13,z,18,h+35,20,"271c33",side*-.25)
					box(x+side*2,vent*.5,z,3,vent+6,9,"ff6621",side*.14)
					box(x,vent*.5,z,1.3,vent+6,3,"ffcf31",side*.14)
					box(x,-2.7,z,11,.5,14,GOLD)
			-11,11:
				var cliff=side==-1 if id<0 else sin(u*.008)*side>0
				if not cliff:
					x+=side*(21+13*cos(u*.018))
				var top=h if cliff else -8+5*sin(d*.025)
				box(x+side*17,top*.5-12,z,24,top+26,19,ink[3],-side*.2)
				box(x+side*15,top,z,24,7,20,ink[4],side*.4)
				if id<0 and cliff:
					box(x+side*8,6,z,6,h,9,"97dafa",-side*.28)
					box(x+side*6,1,z,12,9,17,"e0fcff",side*.62)
				if not cliff and d%48==0:
					box(x,-1,z,3,28,3,"6786b5")
					box(x,11,z,11,4,6,"fffaff",side*.29)
			16,-16,15:
				var tower=x+side*10
				if id==-16: h*=1.7
				elif id==16:
					tower+=side*(25+18*sin(d*.014))
					if d%48==0: box(x+side*4,6,z,9,52,9,"4336ae")
				box(tower,h*.5-15,z,16,h+32,14,ink[3])
				box(tower,h,z,18,3,15,ink[4])
				if id==15:
					box(tower,h+6,z,9,10,9,ink[3],.78)
					for j in 4: box(tower-side*8,3+j*6,z,1,2,9,GOLD)
				else:
					for j in [-5,5]: box(tower-side*8, h*.5,z+j,.6,h,1,ink[1] if j>0 else ink[4])
					if d%64==0: box(tower,12,z+7,12,6,.6,ink[4])
			7:
				for j in 4:
					box(x+side*7,j*4-3,z,10,3.9,14,[ink[4],INK,"287a91",GOLD][(j+absi(d/16))%4])
				if d%80==0:
					box(x+side*14,17,z,4,50,4,GOLD)
					box(x,39,z,40,3,3,GOLD)
			10:
				box(x+side*14,1,z,22,h,19,ink[3])
				box(x+side*13,h*.5,z,26,6,19,ink[4])
				if d%48==0:
					box(x+side*2,h*.25-2,z,4,h*.5+4,11,"86edff")
					box(x,-2,z,9,3,14,"deffff")
			14:
				for j in 3:
					box(x+side*9,j*7,z,16,7,15,ink[3])
					box(x+side*9,j*7+3,z,19,1,16,ink[4])
					box(x+side*.9,j*7,z,.4,3,10,"ffbe56")
			13,9:
				x+=side*16*(1+cos(u*.014+side))
				box(x+side*14,-8,z,29,16,17,ink[3])
				if d%48==0:
					box(x+side*14,4,z,10,12,11,"ffe7b5")
					box(x+side*14,10,z,14,2,14,"5d2542")
				box(x+side*4,4,z,1.7,11,2,"562643",side*.23)
				for j in [-1,1]:
					box(x+side*5+j*3,9+j*2,z,8,7,10,ink[4] if j<0 else ink[1],j*.62)
			8:
				if d%64==0:
					box(x+side*8,10,z,2,56,2,ICE)
					for j in 3:
						var angle=j*TAU/3+u*.01
						box(x+side*8-8*sin(angle),38+8*cos(angle),z,1.6,17,1.2,ICE,angle)
	if (id==8 or (id==-8 and absf(d-Disaster.BRIDGE)>95)) and d%128==0:
		portico(z,14+maxf(-left,right),39 if id>0 else 33,ink[3],ink[1])
	if id==-16:
		# The elevated bypass runs above the enclosed lower expressway.
		if d>=9656 and d<9888 or d>=10048 and d<10208:
			box(0,19,z,36,2,16,INK)
			box(0,17.9,z,32,.22,1,"8ffaff")
			for side in [-1,1]:
				box(side*15,8,z,1,20,3,"6722ba")
				box(side*14.4,8,z,.25,20,.8,ink[1])
		elif d%48==0:
			portico(z,12+maxf(-left,right),52 if right>0 else 22,ink[4],ink[1])
