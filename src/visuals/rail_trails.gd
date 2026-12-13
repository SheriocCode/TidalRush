extends MeshInstance3D

# A bounded history of world-space axle positions, rendered as two tapered strips.
# The camera sees real depth at crossovers. No particles or per-point scene nodes.
const COUNT = 10
const INTERVAL = 1.0 / 45.0
var ribbon=ImmediateMesh.new()
var left=PackedVector3Array()
var right=PackedVector3Array()
var head=0
var count=0
var clock=0.0
var last_a=Vector3.ZERO
var last_b=Vector3.ZERO

func _init():
	left.resize(COUNT)
	right.resize(COUNT)
	mesh=ribbon
	var ink=StandardMaterial3D.new()
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.vertex_color_use_as_albedo=true
	ink.cull_mode=BaseMaterial3D.CULL_DISABLED
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material_override=ink
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible=false

func reset():
	if count>0: ribbon.clear_surfaces()
	count=0
	head=0
	clock=0
	visible=false

func follow(g,dt):
	if g.eco or g.calm or g.stun>0 or g.state!=g.State.RUNNING or g.spinning:
		if count: reset()
		return
	var intensity=maxf(absf(g.drift),g.ride.launch)
	if g.grind and g.sweet: intensity=maxf(intensity,.6)
	if g.wall: intensity=maxf(intensity,.68)
	if g.boost>0: intensity=maxf(intensity,.78)
	if intensity<.22:
		if count: reset()
		return
	var origin=g.train.position+Vector3.UP*.44
	# Use the track tangent so that a rail 180 does not twist through the car.
	var tangent=(g.Track.point(g.s+1,g.route)-g.Track.point(g.s-1,g.route)).normalized()
	var lateral=tangent.cross(Vector3.UP).normalized()
	origin-=tangent*2.8
	var a=origin-lateral*1.17
	var b=origin+lateral*1.17
	if count and (dt>.12 or a.distance_squared_to(last_a)>64): reset()
	# Fixed 45 Hz samples plus one live tip, even on 30 Hz displays.
	if count==0:
		count=1
		left[head]=a
		right[head]=b
	else:
		var next=INTERVAL-clock
		while next<=dt+.000001:
			var u=clampf(next/maxf(.000001,dt),0,1)
			head=(head+1)%COUNT
			count=mini(COUNT,count+1)
			left[head]=last_a.lerp(a,u)
			right[head]=last_b.lerp(b,u)
			next+=INTERVAL
		clock=maxf(0,INTERVAL+dt-next)
	last_a=a
	last_b=b
	if count<2: return
	var tint=Color("ff51ab") if g.ride.style.rank>=5 else Color("50fff1") if g.boost>0 or g.grind or g.wall else Color("ffb52d")
	ribbon.clear_surfaces()
	for side_index in 2:
		var path=left if side_index==0 else right
		var tip=a if side_index==0 else b
		ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in range(-1 if clock>.00001 else 0,count):
			var p=tip if i<0 else path[(head-i+COUNT)%COUNT]
			var age=0.0 if i<0 else float(i)+clock/INTERVAL
			var strength=(1.0-age/(count-1+clock/INTERVAL))*minf(1.0,intensity)
			var width=Vector3.UP*(.017+strength*.116)
			var color=tint.lerp(Color.WHITE,strength*.68)
			color.a=strength*.9
			ribbon.surface_set_color(color)
			ribbon.surface_add_vertex(p-width)
			ribbon.surface_set_color(color)
			ribbon.surface_add_vertex(p+width)
		ribbon.surface_end()
	visible=true
