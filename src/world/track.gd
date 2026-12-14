extends RefCounted

const Layout=preload("res://src/world/shio_bay.gd")
static var atlas

# Arc distances are metres. Cache slots 1..216 hold detail, 301..312 branches, 321..374 permanent scenery.
const LENGTH=Layout.LENGTH
const CHUNK_LENGTH=Layout.CHUNK_LENGTH
const CHUNKS=int(LENGTH/float(CHUNK_LENGTH))
const BRANCH_BASE=300
const WORLD_BASE=320
const GROUP_SIZE=4
const FAR_PLANE=2050.0
const CACHE_VERSION="flights-1.31"

static func detail_ahead(eco):
	return 288 if eco else 384

static func detail_visible(d,index,eco):
	var delta=wrapf(index*CHUNK_LENGTH-d,-LENGTH*.5,LENGTH*.5)
	return delta>=-96-CHUNK_LENGTH and delta<=detail_ahead(eco)

const CACHE="res://assets/world/bay.res"
const HURDLES=Layout.HURDLES
# Each pickup stores distance, lane and route.
const PICKUPS=Layout.PICKUPS
const DECKS=Layout.DECKS
static func deck(s):
	for start in (atlas.decks if atlas and atlas.key<0 else DECKS):
		if s>=start and s<start+108: return start
	return -1

static func kicker(s):
	return -2.65 if s==748 else 2.65

const LOW_X=-8.7
const HIGH_X=8.4
# Start, end, wall side. First section has a single low pipe.
const RUNS=Layout.RUNS
const CRESTS=Layout.CRESTS
const CORNERS=Layout.CORNERS

static func section(d,pad=0):
	for run in (atlas.runs if atlas and atlas.key<0 else RUNS):
		if d>=run[0]-pad and d<run[1]+pad: return run
	return []

static func pipe_end(s):
	for run in (atlas.runs if atlas and atlas.key<0 else RUNS):
		if s<run[1]+4: return run[1]
	return LENGTH

static func pipe(s,wire):
	return (not wire or s>=1120) and not section(s).is_empty()

static func flank(d):
	var run=section(d,68)
	return run[2] if not run.is_empty() else 1

static func rail_x(d,upper):
	if d<1120: return -4.0
	var x=HIGH_X if upper else LOW_X
	if upper and d>2160:
		var run=section(d)
		if not run.is_empty():
			var u=(d-run[0])/float(run[1]-run[0])
			x+=6.0*pow(sin(PI*u),2)
	return flank(d)*x

static func gate_height(i):
	return 3.55 if i%2==0 else 1.65

static func crest(d):
	if atlas and atlas.key<0:
		for run in atlas.runs:
			if d>=run[0]-32 and d<=run[0]-12: return true
		return false
	for lip in CRESTS:
		if d>=lip-16 and d<=lip+4: return true
	return false

# Short vertical bends at the longest near-tangents. Only the relevant
# interval contributes, and each shoulder has zero slope at its endpoints.
static func rise(d,center,width,height):
	var t=absf(d-center)/width
	if t>=1: return 0.0
	var c=cos(t*PI*.5)
	return height*c*c

static func elevation(d):
	if atlas: return atlas.sample(d).y
	var lift=0.0
	if d<2112:
		if d<500: lift=rise(d,242,74,2.6)
		elif d<1080: lift=rise(d,816,76,2.8)
		elif d<1600: lift=rise(d,1328,76,2.6)
		else: lift=rise(d,1898,78,2.4)
	elif d>=5900 and d<6350:
		lift=rise(d,6072,85,-2.4)+rise(d,6250,76,2.5)
	elif d>=7640 and d<7900: lift=rise(d,7770,78,2.7)
	elif d>=8820 and d<9280: lift=rise(d,8964,76,2.4)+rise(d,9160,72,4.0)
	return terrain(d)+lift

static func terrain(d):
	if d>=5184:
		var ridge=58*(smoothstep(5184,5488,d)-smoothstep(5740,5952,d))
		var forest=24*(smoothstep(6340,6484,d)-smoothstep(6540,6800,d))+30*(smoothstep(6820,6992,d)-smoothstep(7060,7280,d))
		var snow=92*(smoothstep(7296,7684,d)-smoothstep(7890,8448,d))
		var city=18*(smoothstep(8580,8736,d)-smoothstep(8860,9050,d))+27*(smoothstep(9410,9584,d)-smoothstep(9710,9900,d))+16*(smoothstep(9900,10032,d)-smoothstep(10120,10340,d))
		return ridge+forest+snow+city
	if d>=2880:
		var canopy=14*(smoothstep(3552,3648,d)-smoothstep(3720,3896,d))
		var bluff=22*(smoothstep(4072,4192,d)-smoothstep(4260,4456,d))
		var home=12*(smoothstep(4880,4976,d)-smoothstep(5024,5160,d))
		return canopy+bluff+home
	if d<2112 or d>=2848: return 0.0
	return 12*(smoothstep(2112,2200,d)-smoothstep(2240,2400,d))+19*(smoothstep(2416,2520,d)-smoothstep(2600,2760,d))+6*(smoothstep(2760,2800,d)-smoothstep(2800,2848,d))

static func road(s):
	if atlas: return atlas.sample(s).x
	var d=fposmod(s,LENGTH)
	if d>=5184:
		var u=PI*(d-5184)
		# Damp the short bends in the bore and along the clock boulevard.
		# Keep the turns at their authored drift cues and open up the downhill.
		var bore=smoothstep(5780,6000,d)-smoothstep(6240,6440,d)
		var plaza=smoothstep(8800,9024,d)-smoothstep(9200,9410,d)
		var descent=smoothstep(7580,7890,d)-smoothstep(8160,8410,d)
		var curve=(19+5*descent)*sin(u/216)+(9-6*bore)*sin(u/144)+4*sin(u/96)
		curve*=1-.42*bore-.68*plaza
		# Match the entry and loop seam tangents of the original coast.
		if d<5248: return curve+.21*(d-5184)*(1-smoothstep(5184,5248,d))
		if d>LENGTH-64: return curve-.02*(d-LENGTH)*smoothstep(LENGTH-64,LENGTH,d)
		return curve
	if d>=2880:
		var t=TAU*(d-2880)/2304.0
		return 22*sin(6*t)+11*sin(9*t)+3*sin(19*t)
	if d>=2160:
		var phase=TAU*(d-2160)/720.0
		return 20*sin(2*phase)+10*sin(3*phase)
	return 20*sin(TAU*6*d/2160.0)+9*sin(TAU*10*d/2160.0)

const R=float(LENGTH)/TAU
const START=Layout.START
const STOP=Layout.STOP
static func ring(d,x,h):
	var angle=d/R
	return Vector3((R+x)*cos(angle)-R,h,-(R+x)*sin(angle))

static func offset(d,k):
	if atlas: return atlas.branch(d,k,Layout)
	if k==0: return Vector2.ZERO
	var f=clampf((d-START[k])/float(STOP[k]-START[k]),0,1)
	if k>=Layout.MAPLE:
		var edge=minf(d-START[k],STOP[k]-d)
		var split=smoothstep(0,46,edge)
		var arch=smoothstep(8,96,edge)
		var width=13.2+2.4*sin(PI*f)
		var rise=18.0 if k==Layout.GLACIER else 8.0 if k==Layout.FALLS else 14.0
		return Vector2(Layout.ENTRY[k]*split*width,arch*rise)
	if k==Layout.SKYLINE:
		var edge=minf(d-START[k],STOP[k]-d)
		# Separate the narrow entry from the main track before widening.
		var rise=smoothstep(6,90,edge)
		var wave=sin(TAU*f)
		var flank=13.0*smoothstep(0,44,edge)
		var offset_x=lerpf(10.6*wave,signf(wave)*flank,1-smoothstep(48,110,edge))
		return Vector2(offset_x,rise*(18+2.2*wave))
	if k==Layout.WINDWAY:
		var edge=minf(d-START[k],STOP[k]-d)
		var rise=smoothstep(12,132,edge)
		return Vector2(32*sin(TAU*f),rise*(22+6*pow(sin(PI*f),4)))
	if k>=Layout.CITY:
		# The third level departs from and returns to the city deck.
		var base=offset(d,Layout.CITY) if k==Layout.AURORA else Vector2.ZERO
		var approach=minf(d-START[k],STOP[k]-d)
		var lift=smoothstep(16,128,approach)
		var width=28 if k==Layout.AURORA else 43
		var side=Layout.ENTRY[k]*width*sin(TAU*f)
		var rise=26 if k==Layout.AURORA else 21 if k==Layout.CITY else 24
		return base+Vector2(side,lift*(rise+3*sin(PI*f*3)))
	if k==4:
		var shore=sin(PI*f)
		return Vector2(42*shore,6*shore*shore)
	var a=sin(PI*f)
	var cross=-sin(TAU*f)*(.48+.52*a)
	var lift=smoothstep(.065,.39,minf(f,1-f))
	if k==1: return Vector2(33*cross,12*lift)
	return Vector2(47*cross,23*lift+4*sin(3*PI*f)*lift)

static func merge_lane(k):
	if k>=Layout.MAPLE: return Layout.ENTRY[k]
	return 1 if k==4 else -Layout.ENTRY[k]

static func multiplier(k):
	return 3 if k==Layout.AURORA else 2 if k in [2,3,Layout.WINDWAY,Layout.SKYLINE] else 1

static func point(d,k,x=0.0,y=0.0):
	var p=offset(d,k)
	if atlas:
		var center=atlas.sample(d)+p
		return Vector3(center.x+x,center.y+y,atlas.origin-d)
	return ring(d,road(d)+p.x+x,p.y+y+elevation(d))
