extends Node3D

const Track=preload("res://src/world/track.gd")
var material=ShaderMaterial.new()
var rng=RandomNumberGenerator.new()

func tri(st,a,b,c,col):
	st.set_color(Color(col))
	for v in [a,b,c]: st.add_vertex(v)

func shape(petal):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if petal:
		var top=Vector3(0,.025,-.14)
		var bottom=Vector3(0,-.02,.12)
		tri(st,top,Vector3(-.083,0,-.04),bottom,"ffeeef")
		tri(st,top,bottom,Vector3(.08,.045,-.042),"ffffff")
	else:
		# Distinct shoulder, wrist and primary feathers. The shader folds them in sequence.
		var beak=Vector3(0,0,-.72)
		var tail=Vector3(0,.04,.61)
		for sign_x in [-1,1]:
			var root=Vector3(sign_x*.115,0,0)
			var crown=Vector3(0,.14,-.05)
			var belly=Vector3(0,-.12,0)
			tri(st,beak,root,crown,"fffef0")
			tri(st,beak,belly,root,"9dc3e7")
			tri(st,tail,crown,root,"fffef0")
			tri(st,tail,root,belly,"5879ad")
			var shoulder=Vector3(0,0,-.18)
			var wrist=Vector3(sign_x*.69,.17,-.22)
			var joint=Vector3(sign_x*.68,.17,.125)
			var back=Vector3(0,0,.25)
			var tip=Vector3(sign_x*1.32,.04,.22)
			var mid=Vector3(sign_x*1.06,.1,-.02)
			tri(st,shoulder,wrist,joint,"ffffff")
			tri(st,shoulder,joint,back,"c3deff")
			tri(st,wrist,mid,joint,"ffffff")
			tri(st,mid,tip,joint,"243664")
			tri(st,tail,Vector3(sign_x*.24,.065,.68),root,"abc8e2")
	return st.commit()

func batch(petal,origins):
	var instances=MultiMesh.new()
	instances.transform_format=MultiMesh.TRANSFORM_3D
	instances.use_custom_data=true
	instances.use_colors=true
	instances.mesh=shape(petal)
	instances.instance_count=origins.size()
	for i in origins.size():
		var data=origins[i]
		var orientation=Basis(Vector3.UP,data.x/Track.R)
		var pos=Track.point(data.x,0,data.y,data.z)
		instances.set_instance_transform(i,Transform3D(orientation,pos))
		var tint=Color("ffaaca") if petal else Color.WHITE
		if petal and data.x>=5000:
			if data.x<6000: tint=Color("ff7126") if i%3 else Color("ffda41")
			elif data.x<7090 or (data.x<7450 and i%100>100*smoothstep(7090,7450,data.x)):
				tint=Color("79dd4b") if i%3 else Color("e4ff6a")
			else: tint=Color("e4faff")
		instances.set_instance_color(i,tint)
		instances.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),1.0 if petal else 0.0,0.0 if data.y>0 and not petal else 1.0))
	var visual=MultiMeshInstance3D.new()
	visual.multimesh=instances
	visual.material_override=material
	visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.extra_cull_margin=26
	add_child(visual)

func _ready():
	rng.seed=7665
	material.shader=preload("res://assets/shaders/breeze.gdshader")
	var birds=[]
	var petals=[]
	for d in [106,290,654,916,1276,1560,2016,2300,2704,2996,3444,3840,4152,4576,4968]:
		for i in 7:
			var wing=(i+1)>>1
			birds.append(Vector3(d-wing*3,-32+wing*(4 if i%2 else -4),10+rng.randf_range(-2,3)))
	# Low flights at the outer shoulder. The vertex shader steers the flock
	# away from the cab, leaving the middle of the driving view clear.
	for d in [188,855,1504,2104,2920,4030,4860]:
		for i in 5:
			birds.append(Vector3(d+2*i,10+i*.87,3.3+i*.68))
	for i in Track.CHUNKS:
		var d=i*Track.CHUNK_LENGTH+14
		if d>=666 or (d>=300 and d<620): continue
		for j in 15: petals.append(Vector3(d+rng.randf_range(-6,7),rng.randf_range(7,11),rng.randf_range(6,9)))
	# Keep all seasons in the existing instanced petal draw call.
	for d in range(5056,8464,24):
		var weight=smoothstep(5056,5340,d)-smoothstep(5680,5930,d)
		weight+=smoothstep(6336,6550,d)-smoothstep(8070,8464,d)
		for j in roundi(weight*(13 if d>7180 else 7)):
			petals.append(Vector3(d+rng.randf_range(-9,9),rng.randf_range(-5,16),rng.randf_range(6,16)))
	batch(false,birds)
	batch(true,petals)

func sample_motion(clock,eco,calm):
	visible=not eco
	if visible:
		material.set_shader_parameter("clock",clock if not calm else 0.0)
		if calm: material.set_shader_parameter("cab",Vector3(0,-500,0))
