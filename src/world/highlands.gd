extends RefCounted

const T=preload("res://src/world/track.gd")
const INK="192545"
const ICE="f6ffff"
const GOLD="ffca31"

# Faceted terrain follows the same deformation as the rails. Rings close
# on the same four-metre samples to keep seams out of the banked shoulders.
static func peak(m,x,y,d,r,h,tint,cap):
	var apex=T.point(d,0,x+r*.15,y+h)
	for i in 7:
		var a=TAU*i/7
		var b=TAU*(i+1)/7
		var u=T.point(d+sin(a)*r,0,x+r*cos(a),y)
		var v=T.point(d+sin(b)*r,0,x+r*cos(b),y)
		var p=u.lerp(apex,.68)
		var q=v.lerp(apex,.68)
		m.face(u,v,q,p,tint if i%3 else Color(tint).darkened(.19))
		m.st.set_color(Color(cap if i%3 else Color(cap).darkened(.14)))
		for vertex in [p,q,apex]: m.st.add_vertex(vertex)

static func tree(m,x,d,kind,height):
	m.box(x,height*.28-2,-d,.7,height*.69,.75,"593531")
	if kind==2:
		for j in 3: peak(m,x,height*(.25+j*.22)-2,d,3.6-j*.72,height*.52,"2d6381",ICE)
	elif kind==1:
		for j in 2:
			peak(m,x,height*.55+j*2-3,d,5.3-j,height*.4,"106556" if j==0 else "168b58","68d646")
		for i in 4:
			var a=TAU*i/4+d
			var c=T.point(d,0,x,height-1)
			var tip=T.point(d+sin(a)*5,0,x+cos(a)*5,height-2)
			var wing=Vector3.UP.cross(tip-c).normalized()*1.35
			var mid=c.lerp(tip,.5)+Vector3.UP*2
			m.face(c,mid+wing,tip,mid-wing,"b1ed45" if i%2 else "32c767")
	else:
		peak(m,x,height*.36-2,d,4.7,height*.75,"b8323a" if int(d)%3 else "ec5d19","ffb32b")

static func city(m,detail,d,n,night):
	if n%4!=0: return
	var z=-d
	var index=int(d/16)
	for side in [-1,1]:
		var x=side*(23+abs(index*7+side)%10)
		var h=14+abs(index*17+side*9)%(50 if night else 18)
		var neon=["24efeb","ff4487","ffd440"][index%3]
		if absf(d-8850)<42 and side<0: continue
		if absf(d-9698)<52: continue
		m.box(x,h*.5-3,z,12,h+4,14,["344276","3c618a","5a548e"][index%3] if night else ["dd8961","fff1ba","ebae72"][index%3])
		m.box(x,h-1,z,13,.95,15,INK)
		if not night:
			for j in 3: m.box(x,h+j*.92,z,13-j*3,1,15-j*2,"943944" if j<2 else "ff7445")
		else:
			m.box(x-side*6.15,h*.5,z,.43,h,1.2,neon)
			m.box(x,h,z,12,.8,14,neon)
		for j in range(3,h-2,5):
			detail.box(x,j,z+7.12,9.8,1.85,.25,"78f5fc" if night else "435074",0,0)
			detail.box(x-side*6.06,j,z,.24,1.8,11,"f3cc66" if night else "455578",0,0)
		if night and index%2==0:
			m.box(side*62,h-2,z,22,h*2,22,"343461")
			m.box(side*62,h*2-2,z,22,2,22,neon)
		# Street lights leave the entire grind envelope open.
		if T.section(d,18).is_empty():
			m.box(side*8,2.3,z,.22,6,.25,INK)
			m.box(side*8,5.5,z,.6,1.4,.63,neon if night else GOLD)

static func clock_tower(m,d):
	var x=-33
	var z=-d
	m.box(x,20,z,16,48,16,"c36245")
	for sign_x in [-1,1]: m.box(x+sign_x*7.5,21,z+8,.88,46,.8,"ffe0a4")
	for y in [8,28,44]: m.box(x,y,z,18,1.2,18,INK)
	for j in 7: m.box(x,45+j*1.9,z,18-2.5*j,2,18-2.5*j,"246465")
	m.box(x,60,z,.56,10,.56,GOLD)
	for i in 12:
		var a=i*TAU/12
		m.box(x+5.75*cos(a),36+5.75*sin(a),z+8.36,1.6,3.3,.54,INK,a)
		m.box(x+5.75*cos(a),36+5.75*sin(a),z+8.73,1,.5,.33,GOLD,a)
	m.box(x,36,z+8.13,9.3,9.3,.2,"fff2bb")
	m.box(x,38,z+8.57,.55,4.5,.32,INK)
	m.box(x+1.4,35.1,z+8.59,3.8,.62,.32,INK,-.54)

static func twin_towers(m,d):
	for side in [-1,1]:
		var x=side*32
		var col="fc348b" if side<0 else "37fafa"
		m.box(x,37,-d,18,82,18,"283162")
		for i in [-1,1]:
			m.box(x+i*7,39,-d+9.1,1.6,79,1,col)
			m.box(x+i*5,84,-d,2.3,18,2.3,ICE)
		for j in 11: m.box(x,j*6+5,-d+9.25,11,2,.7,"7a9dcc",0,0)
		for j in 4: m.box(x,78+j*2,-d,22-j*4,2,22-j*4,col if j%2==0 else INK)
	m.box(0,38,-d,51,6,9,INK)
	m.box(0,38,-d+4.6,48,2,.4,"3bead4")
	for j in range(-4,5): m.box(j*5,38,-d+5,.55,6,.5,ICE,.45 if j%2 else -.45)

static func build(m,detail,d,n):
	var snow=d>=7296 and d<8448
	var forest=d>=6336 and d<7296
	var urban=d>=8448
	var tunnel=d>=5952 and d<6336
	var z=-d
	var ground="64698d" if urban else "e8f7ff" if snow else "298d50" if forest else "cc7540"
	m.box(0,-4,z,172,3,4,ground)
	if tunnel:
		m.box(-9,7.5,z,1,16,4,"314266")
		m.box(-8.32,2.35,z,.24,.52,4,"ffbb36")
		if n%3==0:
			for side in [-1,1]:
				m.box(side*7.83,12.9,z,.68,5.05,1.25,INK,side*.63)
				m.box(side*7.36,12.9,z+.13,.18,5.02,1.3,"4cffee",side*.63)
		if d==5954 or d==6334:
			for side in [-1,1]: m.box(side*12,6,z,6,20,4,INK)
			m.box(0,19,z,34,6,4,"454663")
			m.box(0,16.65,z,19,1,4.3,GOLD)
	if urban:
		city(m,detail,d,n,d>=9408)
		if d==8850: clock_tower(m,d)
		if d==9698: twin_towers(m,d)
		return
	for side in [-1,1]:
		if n==0:
			var high=34+abs(int(d)*7)%47
			peak(m,side*62,-5,d,36,high,"6483a9" if snow else "327552" if forest else "884350",ICE if snow else "6bc555" if forest else "e88b47")
		if not tunnel and n%3==0:
			var x=side*(23+abs(int(d)*13+side*7)%11)
			tree(m,x,d,2 if snow else 1 if forest else 0,10+abs(int(d)*5+side)%9)
			if forest: tree(m,x+side*13,d+6,1,23)
	if snow:
		for gate in T.Layout.SNOW_GATES:
			if absf(d-gate[0])>14: continue
			var x=4*gate[1]
			m.box(x,.15,z,3.35,.04,3.7,"187eda")
			if d<gate[0]:
				for side in [-1,1]: m.box(x+side*.6,.2,z,1.6,.06,.57,ICE)
			if d==gate[0]+2:
				for side in [-1,1]:
					m.box(x+side*1.95,1.65,-gate[0],.14,3.4,.17,RED_FLAG)
					m.box(x+side*2.55,2.92,-gate[0],1.2,.74,.19,RED_FLAG)

const RED_FLAG="ff2857"
