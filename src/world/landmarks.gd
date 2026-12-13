extends RefCounted

# Static silhouettes share the same baked surface as the road. Coordinates are
# relative to the ring, not the moving centreline, so rigid structures stay rigid.
const Track=preload("res://src/world/track.gd")
const INK="192750"
const RED="fa384d"
const WHITE="fff4d7"
const GOLD="ffce39"

const WIND=[2256,2448,2640,4320,4512,4704]
const INNER=-178.0
const DECK=6.0

static func hub_height(s):
	return 30+(int(s/48)%3)*5

static func crane_at(d):
	return d>=3000 and d<3900 and int(d)%96==2

static func build(m,s):
	# A separate commuter ring. Baked into the existing permanent chunks.
	for i in 3:
		var z=-s-8-i*16
		m.box(INNER,DECK-.68,z,4.7,1.36,16,"416491")
		m.box(INNER+2.36,DECK-.26,z,.14,.5,16,"c8e1ed")
	m.box(INNER,-1.5,-s,2.1,14,2.7,"4f6894")
	m.box(INNER,4,-s,4.3,1.5,3.5,INK)
	m.box(INNER,-7.6,-s,5,1.4,6,"2d4783")
	var x=Track.road(s)
	if s==1008: ferry(m,x-82,-s)
	if s==1728: shrine(m,x-75,-s)
	if s in WIND: turbine(m,x-89,-s,hub_height(s))
	if s==3216 or s==3792:
		tower(m,x-94,-s)
	if s==5088: ferry(m,x-66,-s)

static func ferry(m,x,z):
	# Ocean liner with a stepped hull, wraparound bridge and two slanted stacks.
	m.box(x,-6,z,48,5,12,INK)
	for side in [-1,1]:
		m.box(x+side*23,-5,z,8,4,11,INK,side*.36)
	m.box(x,-3.2,z,51,1.1,12.4,RED)
	for floor_index in 3:
		var y=-1+floor_index*3.2
		var width=44-floor_index*6
		m.box(x,y,z,width,3.25,11,WHITE)
		m.box(x,y+.35,z+5.56,width-1,1.38,.25,"226590")
		for window in range(-4,5):
			m.box(x+window*width*.104,y+.35,z+5.78,.29,1.45,.2,WHITE)
		m.box(x,y+1.64,z,width+1,.29,11.8,INK)
	for side in [-1,1]:
		m.box(x+side*7,10,z,4.4,6,5,RED,-.17)
		m.box(x+side*7+.5,13,z,4.6,1.1,5.1,INK,-.17)
	m.box(x,12,z,.32,11,.42,INK)
	m.box(x+2,16,z,4,2,.36,GOLD)

static func shrine(m,x,z):
	m.box(x,-5,z,42,8,25,"415288")
	m.box(x,-.8,z,36,1,23,WHITE)
	for tier in 5:
		var w=20-tier*2.65
		var y=2+tier*6.4
		m.box(x,y,z,w,5.5,w,RED)
		m.box(x,y+.1,z+w*.5,w*.94,2.9,.3,INK)
		for i in range(-2,3):
			m.box(x+i*w*.172,y,z+w*.5+.3,w*.11,2.4,.25,GOLD)
		for row in 3:
			m.box(x,y+2.2+row*.8,z,w+9-row*4,.92,w+8-row*4,INK if row!=1 else "327491")
		for side in [-1,1]:
			m.box(x+side*(w*.5+4),y+2.7,z,4,.76,w+8,INK,side*.45)
			m.box(x+side*(w*.5+5.5),y+3.48,z+w*.5+3.6,.9,1.15,.88,GOLD)
	m.box(x,34,z,.52,10,.55,INK)
	for i in 5: m.box(x,32+i*1.32,z,3-i*.44,.47,3-i*.44,GOLD)

static func turbine(m,x,z,h):
	m.box(x,-5,z,9,7,9,"384c77")
	m.box(x,h*.5-1,z,2.3,h+3,2.3,WHITE)
	m.box(x,1,z,2.6,5,2.6,RED)
	m.box(x,h,z,4.4,3.4,5.2,INK)
	m.box(x,h,z+2.64,1.9,1.9,1.2,GOLD)

static func tower(m,x,z):
	m.box(x,-4,z,30,10,24,"334875")
	for side in [-1,1]:
		m.box(x+side*5,18,z,3,39,6,"3ac5cd",side*.17)
		for i in 4: m.box(x,5+8*i,z,1,13,2,WHITE,side*.86)
	m.box(x,36,z,18,7,13,INK)
	m.box(x,36,z,18.5,3.8,13.5,"65ebf2")
	for i in range(-3,4): m.box(x+i*2.82,36,z+6.82,.4,4,.38,INK)
	m.box(x,40,z,21,1.25,15,RED)
	m.box(x,46,z,.56,12,.64,WHITE)
	m.box(x,52,z,1.2,1.2,1.2,RED)
