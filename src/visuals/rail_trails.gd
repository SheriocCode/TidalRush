extends MeshInstance3D

# A bounded history of world-space axle positions, rendered as two tapered strips.
# The camera sees real depth at crossovers. No particles or per-point scene nodes.
const COUNT = 10
const INTERVAL = 1.0 / 45.0
var ribbon=ImmediateMesh.new()
var left=PackedVector3Array()
var right=PackedVector3Array()
var flecks=0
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
	flecks=0
	if count>0: ribbon.clear_surfaces()
	count=0
	head=0
	clock=0
	visible=false

# Reconstruct each spark from its rail contact in the bounded axle history.
# Ages follow the fixed sample clock, not the number of rendered frames.
func spray(g,tangent,lateral):
	var hot=Color("fff9ca") if g.sweet else Color("ffde50")
	var cool=Color("52ffed") if g.sweet else Color("ff6322")
	var amount=16 if g.sweet else 10
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in amount:
		var side=-1.0 if i%2==0 else 1.0
		var t=fposmod(g.elapsed*5.65+i*.618034,1.0)
		var sample_age=maxf(0,t*.177-clock)/INTERVAL
		if sample_age>=count-1: continue
		var idx=(head-floori(sample_age)+COUNT)%COUNT
		var prior=(idx+COUNT-1)%COUNT
		var contact=(left[idx]+right[idx])*.5
		var previous=(left[prior]+right[prior])*.5
		var p=contact.lerp(previous,sample_age-floorf(sample_age))-Vector3.UP*.32
		var spread=side*(1.65+.32*(i%5))
		var kick=.8+.41*(i%4)
		p+=lateral*(side*.19+t*spread)+Vector3.UP*(t*kick-.76*t*t)
		var velocity=-tangent*(.177*g.speed)+lateral*spread+Vector3.UP*(kick-1.52*t)
		var tail=p-velocity*(.096+.024*(i%3))
		# A vertical-only triangle collapses when seen directly along the rail.
		var edge=(Vector3.UP-lateral*(side*.68))*(.118-.064*t)
		ribbon.surface_set_color(cool)
		ribbon.surface_add_vertex(tail)
		ribbon.surface_set_color(hot)
		ribbon.surface_add_vertex(p+edge)
		ribbon.surface_set_color(hot)
		ribbon.surface_add_vertex(p-edge)
		flecks+=1
	ribbon.surface_end()

func follow(g,dt):
	if g.eco or g.calm or g.stun>0 or g.state!=g.State.RUNNING or g.spinning:
		if count: reset()
		return
	var intensity=maxf(absf(g.drift),g.ride.launch)
	if g.grind: intensity=maxf(intensity,.72 if g.sweet else .45)
	if g.wall: intensity=maxf(intensity,.68)
	if g.boost>0: intensity=maxf(intensity,.78)
	if intensity<.22:
		if count: reset()
		return
	var origin=g.train.position+Vector3.UP*.44
	# Use the track tangent so that a rail 180 does not twist through the car.
	var tangent=(g.Track.point(g.s+1,g.route)-g.Track.point(g.s-1,g.route)).normalized()
	var lateral=tangent.cross(Vector3.UP).normalized()
	var slip=0.0 if g.grind or g.wall or g.air>0 else clampf(g.drift,-1,1)
	# Match the cab yaw, including the outward arc of the rear bogie.
	var rear=2.8*cos(slip*.94)
	origin+=-tangent*rear-lateral*(2.8*sin(slip*.94))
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
	flecks=0
	if g.grind and count>=4: spray(g,tangent,lateral)
	for side_index in 2:
		var outside=slip*(1 if side_index==0 else -1)
		var path=left if side_index==0 else right
		var tip=a if side_index==0 else b
		ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in range(-1 if clock>.00001 else 0,count):
			var p=tip if i<0 else path[(head-i+COUNT)%COUNT]
			var age=0.0 if i<0 else float(i)+clock/INTERVAL
			var strength=(1.0-age/(count-1+clock/INTERVAL))*minf(1.0,intensity)
			var flare=1.0 if side_index==0 else -1.0
			var width=(Vector3.UP+lateral*flare)*strength*(.145+maxf(0,outside)*.14)
			var color=tint if strength<.57 else tint.lerp(Color.WHITE,.56)
			if g.grind and not g.sweet: color=Color("ff7632")
			if outside>.3 and g.boost<=0: color=Color("ff4267") if strength<.52 else Color("ffe445")
			color.a=.94 if strength>.28 else .62
			ribbon.surface_set_color(color)
			ribbon.surface_add_vertex(p-width)
			ribbon.surface_set_color(color)
			ribbon.surface_add_vertex(p+width)
		ribbon.surface_end()
	visible=true
