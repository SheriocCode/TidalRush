extends RefCounted

const Layout=preload("res://src/world/shio_bay.gd")

# Arc distances are metres. Cache slots 1..60 hold detail, 81..84 branches, 101..115 permanent scenery.
const LENGTH=Layout.LENGTH
const CHUNK_LENGTH=Layout.CHUNK_LENGTH
const CHUNKS=int(LENGTH/float(CHUNK_LENGTH))
const BRANCH_BASE=80
const WORLD_BASE=100
const GROUP_SIZE=4
const FAR_PLANE=1250.0
const CACHE_VERSION="coast-1.14"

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
	for start in DECKS:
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
	for run in RUNS:
		if d>=run[0]-pad and d<run[1]+pad: return run
	return []

static func pipe_end(s):
	for run in RUNS:
		if s<run[1]+4: return run[1]
	return LENGTH

static func pipe(s,wire):
	return (not wire or s>=1120) and not section(s).is_empty()

static func flank(d):
	return -1 if d>=2100 and d<2460 else 1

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
	for lip in CRESTS:
		if d>=lip-16 and d<=lip+4: return true
	return false

static func elevation(d):
	if d<2112 or d>=2848: return 0.0
	return 12*(smoothstep(2112,2200,d)-smoothstep(2240,2400,d))+19*(smoothstep(2416,2520,d)-smoothstep(2600,2760,d))+6*(smoothstep(2760,2800,d)-smoothstep(2800,2848,d))

static func road(s):
	var d=fposmod(s,LENGTH)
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
	if k==0: return Vector2.ZERO
	var f=clampf((d-START[k])/float(STOP[k]-START[k]),0,1)
	if k==4:
		var u=smoothstep(0,.65,f)
		return Vector2(38*u+6*sin(PI*f),3*u)
	var a=sin(PI*f)
	var cross=-sin(TAU*f)*(.48+.52*a)
	var lift=smoothstep(.065,.39,minf(f,1-f))
	if k==1: return Vector2(33*cross,12*lift)
	return Vector2(47*cross,23*lift+4*sin(3*PI*f)*lift)

static func point(d,k,x=0.0,y=0.0):
	var p=offset(d,k)
	return ring(d,road(d)+p.x+x,p.y+y+elevation(d))
