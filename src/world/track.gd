extends RefCounted

# Arc distances are metres. Cache slots 1..45 hold the main ring, 61..64 branches.
const LENGTH=2160
const CHUNK_LENGTH=48
const CHUNKS=45
const BRANCH_BASE=60
const CACHE_VERSION="coast-1.12"
const CACHE="res://assets/world/bay.res"
const HURDLES=[534,972,1708]
# Each pickup stores distance, lane and route.
const PICKUPS=[[296,-1,0],[655,-1,0],[1102,-1,0],[1379,-1,0],[1899,1,0],[430,0,1],[843,0,2],[1535,0,3]]
const DECKS=[344,748,1416]
static func deck(s):
	for start in DECKS:
		if s>=start and s<start+108: return start
	return -1

static func kicker(s):
	return -2.65 if s==748 else 2.65

const LOW_X=-8.7
const HIGH_X=8.4
const PIPE_ENDS=[280,1304]
static func pipe_end(s):
	return PIPE_ENDS[0] if s<1120 else PIPE_ENDS[1]

static func pipe(s,wire):
	return (1120<=s and s<PIPE_ENDS[1]) or (not wire and s>=156 and s<PIPE_ENDS[0])

static func road(s):
	return 20*sin(TAU*6*s/float(LENGTH))+9*sin(TAU*10*s/float(LENGTH))

const R=float(LENGTH)/TAU
const START=[0,320,680,1400,1920]
const STOP=[LENGTH,608,1080,1760,2140]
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
	return ring(d,road(d)+p.x+x,p.y+y)
