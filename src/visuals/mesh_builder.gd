extends RefCounted
var st=SurfaceTool.new()
var mat=StandardMaterial3D.new()
var rng=RandomNumberGenerator.new()
var bent=false
var on_wire=false
const INK="182044"
const RED="ff394e"
const ICE="fff6dc"
const GOLD="ffce39"

const Track = preload("res://src/world/track.gd")
var wrapping=false
var line=0

func _init():
	rng.seed=431
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish():
	var m=MeshInstance3D.new()
	st.index()
	m.mesh=st.commit()
	m.material_override=mat
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return m

# Alpha tags opaque scenery for the cel shader (glass, wet decks, rail heads).
func box(x,y,z,w,h,d,t,rot=0.0,paint_tag=1.0):
	var p=[]
	for i in 8:
		var a=Vector3(w*(float(i&1)-0.5),h*(float((i>>1)&1)-0.5),d*(float(i>>2)-0.5)).rotated(Vector3.BACK,rot)+Vector3(x,y,z)
		if on_wire: a.x+=Track.rail_x(-a.z,true)-Track.HIGH_X*Track.flank(-a.z)
		if bent: a=Track.point(-a.z,line,a.x,a.y)
		elif wrapping: a=Track.ring(-a.z,a.x,a.y)
		p.append(a)
	var c=Color(t)
	c.a=paint_tag
	var k=0
	for face in [[0,1,5,4],[0,2,3,1],[1,3,7,5],[0,4,6,2],[4,5,7,6],[2,6,7,3]]:
		st.set_color(c*([Color("73759a"),Color("a6b3de"),Color("939acd"),Color("ffdeb6"),Color.WHITE,Color.WHITE][k]))
		for i in [0,1,2,0,2,3]: st.add_vertex(p[face[i]])
		k+=1

func face(a,b,c,d,tint):
	st.set_color(Color(tint))
	for p in [a,b,c,a,c,d]: st.add_vertex(p)
