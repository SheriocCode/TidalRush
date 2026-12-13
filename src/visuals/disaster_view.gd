extends Node3D

# A single batch of opaque cel fragments. Kept out of the baked world cache.
var batch
var rival
var count=0
var phase=0.0
const WHITE=Color("f2ffff")
const ICE=Color("87ceff")
const FOAM=Color("29ddff")
const FIRE=Color("ff4a18")
const GOLD=Color("ffe444")

func build(g):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.instance_count=112
	var box=BoxMesh.new()
	var paint=StandardMaterial3D.new()
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo=true
	box.material=paint
	mm.mesh=box
	batch=MultiMeshInstance3D.new()
	batch.multimesh=mm
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	rival=MeshInstance3D.new()
	rival.mesh=g.cars[0]
	rival.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rival_paint=StandardMaterial3D.new()
	rival_paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rival_paint.vertex_color_use_as_albedo=true
	rival_paint.albedo_color=Color("cc68ff")
	rival_paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	rival.material_override=rival_paint
	add_child(rival)

func clear_view(g):
	visible=false
	g.coast_paint.set_shader_parameter("washout",0.0)

func block(p,b,size,tint,tilt=0.0):
	var axes=b*Basis(Vector3.BACK,tilt)
	batch.multimesh.set_instance_transform(count,Transform3D(axes*Basis.from_scale(size),p))
	batch.multimesh.set_instance_color(count,tint)
	count+=1

func frame(g,d,k):
	var forward=(g.Track.point(d+1,k)-g.Track.point(d-1,k)).normalized()
	return Basis.looking_at(forward,Vector3.UP)

func snow(g,c):
	var front=c.frontier
	var basis=frame(g,front,0)
	var center=g.Track.point(front,0)
	# Centre rolls over the sleepers. The lateral plumes reach ahead of
	# the front and flank the camera without crossing the sight line.
	for i in 12:
		var size=2.8+1.3*sin(i*2.7+phase)
		var local=Vector3((i%6-2.5)*4.5,1.2+float(i/6)*3,3.8+sin(i)*1.4)
		block(center+basis*local,basis,Vector3(5,size,6),ICE if i<6 else WHITE,i*.51+phase*.35)
	for side in [-1,1]:
		for i in (13 if g.eco else 30):
			var f=fposmod(i*.618+phase*.065,1.0)
			var d=g.s-9+f*80
			var radius=1.1+(1-f)*(1.6+3*c.edge)
			var x=(10+radius+6*(1-c.edge)+sin(i*4.3)*2)*side
			var h=sin(PI*f)*(3+i%7)+1.4
			var p=g.Track.point(d,g.route,x,h)
			block(p,basis,Vector3(radius*1.7,radius*1.8,radius*2),WHITE if i%3 else ICE,i*.73+phase*.5)
			if i<10:
				var chip=g.Track.point(d,g.route,side*(6+f*5),h+2)
				block(chip,basis,Vector3(.26,.55,1.4),WHITE,i+phase)

func surge(g,c):
	var sea=c.stage==8
	var bend=frame(g,g.s,g.route)
	for side in [-1,1]:
		for i in (10 if g.eco else 24):
			var f=fposmod(i*.618+phase*.04,1)
			var d=g.s-10+f*110
			var size=1.2+sin(i*4+phase)*.5
			var height=(1+sin(phase*2+i*.74))*(3.8 if sea else 2.1)
			var x=side*(10+4*sin(f*PI)+size)
			var p=g.Track.point(d,g.route,x,height*.5-1)
			block(p,bend,Vector3(3,height+3,5),FOAM if sea else FIRE,side*.24)
			if i%2==0: block(p+Vector3.UP*(height*.5+2),bend,Vector3(2.9,size,3.8),WHITE if sea else GOLD,side*.46)
	for j in range(c.cursor,3):
		var gate=c.gates()[j]
		if gate[0]-g.s>160: break
		var axes=frame(g,gate[0],g.route)
		for lane in [-1,0,1]:
			var pos=g.Track.point(gate[0],g.route,lane*4,.19)
			var jump=sea and j==1
			if lane==gate[1] and not jump:
				for i in 3: block(pos+axes.z*i*2,axes,Vector3(3.25,.18,.75),Color("34ffb8"))
			else:
				block(pos,axes,Vector3(3.9,1.6,2.3),FOAM if sea else FIRE)
				block(pos+Vector3.UP*.84,axes,Vector3(3.8,.25,2),WHITE if sea else GOLD)

func sample(g,c):
	if batch==null: build(g)
	visible=true
	count=0
	phase=0.0 if g.calm else c.clock
	rival.visible=c.stage==16
	if c.stage==16:
		var d=minf(c.frontier,g.END)
		var axes=frame(g,d,0)
		var p=g.Track.point(d,0,c.rival_x)
		rival.transform=Transform3D(axes,p)
		for side in [-1,1]:
			block(p+axes*Vector3(side*.98,.6,6),axes,Vector3(.22,.28,4.2),Color("ff46e9"))
			block(p+axes*Vector3(side*.95,3.33,1),axes,Vector3(.21,.15,4),Color("b748ff"))
	elif c.stage==11:
		if c.started: snow(g,c)
	else:
		if c.stage==8: g.coast_paint.set_shader_parameter("washout",smoothstep(4420,4480,g.s))
		surge(g,c)
	batch.multimesh.visible_instance_count=count
