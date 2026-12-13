extends RefCounted

const NAMES=["环线流转","盛夏晴空","雨后海湾","橘红夕照","霓虹夜景"]
const FIXED=[Vector3.ZERO,Vector3.ZERO,Vector3.BACK,Vector3.RIGHT,Vector3.UP]
var mode=0
var current=Vector3(-1,-1,-1)
var environment
var materials=[]

# X sunset, Y night, Z rain-cleared sky. Daylight is the remaining weight.
func palette(d):
	if mode!=0: return FIXED[mode]
	if d>=5184:
		if d<7296: return Vector3.BACK*(smoothstep(6150,6460,d)-smoothstep(6870,7296,d))
		if d<9200: return Vector3.RIGHT*smoothstep(8110,8580,d)
		if d<9580: return Vector3.RIGHT.lerp(Vector3.UP,smoothstep(9200,9580,d))
		return Vector3.UP*(1.0-smoothstep(9970,10354,d))
	if d<1720: return Vector3.BACK*(smoothstep(580,1020,d)-smoothstep(1440,1720,d))
	if d<2620: return Vector3.RIGHT*smoothstep(1720,2140,d)
	if d<3080: return Vector3.RIGHT.lerp(Vector3.UP,smoothstep(2620,3080,d))
	if d<4320: return Vector3.UP
	if d<4740: return Vector3.UP.lerp(Vector3.RIGHT,smoothstep(4320,4740,d))
	return Vector3.RIGHT*(1.0-smoothstep(4740,5150,d))

func sample_at(d):
	var next=palette(d)
	# Quantise the blend only, never the vehicle or route sample.
	next=next.snapped(Vector3.ONE/96.0)
	if next==current: return
	current=next
	for m in materials: m.set_shader_parameter("weather",next)
	var day=1-next.x-next.y-next.z
	environment.fog_light_color=Color("abeaff")*day+Color("ff997e")*next.x+Color("353481")*next.y+Color("95c9de")*next.z
	environment.fog_density=.0023+.0007*next.z-.00052*next.y
