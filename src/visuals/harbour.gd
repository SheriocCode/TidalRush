extends Node3D

const Track=preload("res://src/world/track.gd")
const Land=preload("res://src/world/landmarks.gd")
const Builder=preload("res://src/visuals/mesh_builder.gd")
const RADIUS=Track.R+Land.INNER
const FLEET=5
const CARS=4
const SPEED=22.0
var moving=ShaderMaterial.new()
var express
var rotors
var hoists
var clock=0.0

func batch(builder,poses,kind):
	var data=MultiMesh.new()
	data.transform_format=MultiMesh.TRANSFORM_3D
	data.use_custom_data=true
	data.use_colors=true
	builder.st.index()
	data.mesh=builder.st.commit()
	data.instance_count=poses.size()
	for i in poses.size():
		data.set_instance_transform(i,poses[i])
		data.set_instance_color(i,Color.WHITE)
		data.set_instance_custom_data(i,Color(kind,fposmod(.618034*i+.13,1.0),0,1))
	var node=MultiMeshInstance3D.new()
	node.multimesh=data
	node.material_override=moving
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin=24
	add_child(node)
	return node

func wind_farm():
	var m=Builder.new()
	for blade in 3:
		var a=blade*TAU/3
		for j in 4:
			var r=3.5+5*j
			m.box(-r*sin(a),r*cos(a),0,2.45-.43*j,5.1,.8,Land.RED if j==3 else Land.WHITE,a)
	m.box(0,0,.8,3.5,3.5,1.5,Land.GOLD)
	var poses=[]
	for s in Land.WIND:
		var hub=Track.ring(s-3,Track.road(s)-89,Land.hub_height(s))
		poses.append(Transform3D(Basis(Vector3.UP,(s-3)/Track.R),hub))
	return batch(m,poses,0.0)

func cargo():
	var m=Builder.new()
	m.box(0,-.5,0,3.3,1,2.1,Land.GOLD)
	for side in [-1,1]:
		m.box(side*1.15,-4.5,0,.13,7,.14,Land.INK)
	m.box(0,-8.25,0,4.85,.52,2.65,Land.GOLD)
	m.box(0,-9.86,0,5,2.75,2.6,Land.RED)
	for i in 5: m.box(-2+i,-9.86,1.32,.14,2.48,.14,"932050")
	m.box(0,-11.25,0,5.15,.22,2.75,Land.INK)
	var poses=[]
	for d in range(2,Track.LENGTH,96):
		if Land.crane_at(d):
			poses.append(Transform3D(Basis(Vector3.UP,d/Track.R),Track.point(d,0,61,22.1)))
	return batch(m,poses,.5)

func car_pose(index):
	var group=floori(index/float(CARS))
	var angle=.41+group*TAU/FLEET+(index%CARS)*16.65/RADIUS
	var facing=Basis(Vector3.UP,angle)
	return Transform3D(facing,facing*Vector3(RADIUS,Land.DECK,0))

func commuter():
	var m=Builder.new()
	m.box(0,.5,0,3.32,1,15.5,Land.INK)
	m.box(0,2.31,0,3.8,3.25,16,Land.WHITE)
	m.box(0,1.48,0,3.89,.76,16.12,"ff5236")
	m.box(0,2.88,0,3.91,1.28,16.15,Land.INK)
	m.box(0,4.06,0,3.59,.32,15.78,"6adcfc")
	for i in 5: m.box(0,2.88,-6+i*3,3.96,1.31,.28,Land.WHITE)
	for side in [-1,1]:
		m.box(0,4.39,side*4,2.42,.45,3.62,"486790")
		m.box(0,1.45,side*8.1,2.9,.31,.14,"ffed75")
	var poses=[]
	for i in FLEET*CARS: poses.append(car_pose(i))
	var train=batch(m,poses,1.0)
	train.position.x=-Track.R
	return train

func _ready():
	moving.shader=preload("res://assets/shaders/harbour.gdshader")
	rotors=wind_farm()
	hoists=cargo()
	express=commuter()
	sample_motion(0,false,false)

func sample_motion(dt,eco,calm):
	express.visible=not eco
	if not eco and not calm: clock+=dt
	moving.set_shader_parameter("clock",clock)
	express.rotation.y=-fmod(clock*SPEED/RADIUS,TAU)
