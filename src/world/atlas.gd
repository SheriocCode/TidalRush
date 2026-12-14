extends RefCounted

# Independent point-to-point alignments. Keys below zero are disaster routes.
# Cross-sections are [east, altitude] at equal intervals along the new line.
# Stationing retains the mission trigger IDs; world coordinates start at z=0.
const PROFILES={
	13:[[0,3],[23,9],[11,16],[-36,8],[-54,2],[-25,4],[26,21],[30,18],[-18,6],[-48,3]],
	7:[[0,5],[-34,8],[-62,28],[-40,35],[4,20],[22,9],[-6,6],[-51,18],[-66,37],[-32,44],[8,32]],
	8:[[0,30],[36,13],[66,6],[58,5],[12,10],[-43,22],[-70,45],[-55,51],[-9,42],[23,16],[6,8]],
	14:[[0,2],[-18,9],[8,30],[51,39],[68,28],[38,21],[-12,24],[-29,41],[1,56],[47,47]],
	9:[[0,4],[44,22],[50,46],[14,67],[-28,70],[-35,59],[10,41],[51,32],[46,17],[5,4],[-26,8]],
	10:[[0,55],[-41,45],[-43,21],[1,12],[36,19],[17,24],[-27,14],[-30,4],[15,2],[47,7]],
	11:[[0,27],[36,44],[34,72],[-8,90],[-55,102],[-64,85],[-27,58],[20,36],[27,16],[-12,11],[-52,22]],
	15:[[0,6],[-39,9],[-52,21],[-14,31],[31,23],[26,9],[-17,7],[-49,14],[-32,19],[6,14]],
	16:[[0,3],[20,22],[5,38],[-40,37],[-52,19],[-17,12],[24,32],[27,52],[-13,59],[-50,41]],
	-8:[[0,16],[-36,5],[-51,3],[-21,12],[30,19],[48,7],[18,3],[-29,8],[-40,16],[-4,5],[43,3],[68,18]],
	-9:[[0,52],[-32,32],[-49,14],[-17,6],[29,9],[38,26],[-2,32],[-42,18],[-37,6],[4,3],[40,11]],
	-11:[[0,191],[-26,181],[-68,153],[-64,122],[-20,110],[16,84],[6,55],[-42,41],[-55,22],[-20,6],[25,2]],
	-16:[[0,49],[-31,44],[-29,19],[14,4],[51,8],[40,27],[-4,39],[-16,24],[20,9],[68,4]]
}
const LINES={13:[1,2],7:[5,6],8:[7],14:[4,8],9:[10],10:[11],11:[12],15:[],16:[9],
	-8:[7],-9:[],-11:[12],-16:[9]}
var key
var origin
var end
var knots=PackedVector2Array()
var step
var corners=[]
var lines
var hurdles=[]
var runs=[]
var decks=[]

func _init(id,first,last):
	key=id
	origin=first
	end=last
	lines=LINES[id]
	match key:
		-8: runs=[[4096,4192,-1],[4640,4816,1]]
		-9: runs=[[5520,5712,-1],[5904,6064,1]]
		-11:
			runs=[[7648,7816,-1],[8200,8392,1]]
		-16:
			runs=[[9744,9944,-1],[10096,10192,1]]
			decks=[9488]
	for p in PROFILES[id]: knots.append(Vector2(p[0],p[1]))
	step=float(last-first)/(knots.size()-1)
	for i in range(1,knots.size()-1):
		var dx=knots[i-1].x+knots[i+1].x-2*knots[i].x
		if absf(dx)>25: corners.append(signi(roundi(dx))*roundi(first+i*step))
	for p in {13:[212,936],7:[468,822],8:[372,1040],14:[112,648],9:[318,956],
			10:[358,802],11:[253,948],15:[202,436],16:[349,802]}.get(key,[]):
		hurdles.append(first+p)

func sample(d):
	var t=clampf((d-origin)/step,0,knots.size()-1)
	var i=mini(floori(t),knots.size()-2)
	return knots[i].cubic_interpolate(knots[i+1],knots[maxi(0,i-1)],knots[mini(i+2,knots.size()-1)],t-i)

func branch(d,k,layout):
	if k==0: return Vector2.ZERO
	var a=layout.START[k]
	var b=layout.STOP[k]
	var u=clampf((d-a)/float(b-a),0,1)
	var edge=minf(d-a,b-d)
	var parent=branch(d,5,layout) if k==6 else Vector2.ZERO
	var width=clampf((b-a)*.076,15,36)
	var height=clampf((b-a)*.035,7,23)
	if key==-8:
		width=23
		height=17
	if key==-16: height=31
	var bend=width*(.8+.2*sin(PI*u))*smoothstep(0,width*3,edge)
	return parent+Vector2(layout.ENTRY[k]*bend,height*smoothstep(6,height*5+16,edge))
