extends Node3D

# Opaque fragments, low-poly plumes and one moving surface, outside the bay cache.
var batch
var rival
var count=0
var phase=0.0
var sheet=ImmediateMesh.new()
var sheet_paint=ShaderMaterial.new()
var clouds
var cloud_count=0
const WHITE=Color("f2ffff")
const ICE=Color("87ceff")
const FOAM=Color("29ddff")
const FIRE=Color("ff4a18")
const GOLD=Color("ffe444")

func build(g):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.instance_count=384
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
	var volume=MeshInstance3D.new()
	volume.mesh=sheet
	sheet_paint.shader=preload("res://assets/shaders/surge.gdshader")
	volume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(volume)
	var puff=SphereMesh.new()
	puff.radial_segments=7
	puff.rings=4
	puff.material=sheet_paint
	clouds=MultiMesh.new()
	clouds.transform_format=MultiMesh.TRANSFORM_3D
	clouds.use_colors=true
	clouds.instance_count=224
	clouds.mesh=puff
	var plumes=MultiMeshInstance3D.new()
	plumes.multimesh=clouds
	plumes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plumes)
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

func puff(p,size,tint):
	clouds.set_instance_transform(cloud_count,Transform3D(Basis.from_scale(size),p))
	clouds.set_instance_color(cloud_count,tint)
	cloud_count+=1

func beam(a,b,width,tint):
	var along=b-a
	block((a+b)*.5,Basis.looking_at(along,Vector3.UP if absf(along.normalized().y)<.99 else Vector3.FORWARD),Vector3(width,width,along.length()),tint)

func bridge(g,c):
	var since=c.since(c.BRIDGE_INDEX)
	var slabs=g.station.get_meta("slabs")
	for i in slabs.size():
		var t=maxf(0,since-c.slab_time(i>=4,i%4))
		var pivot=slabs[i][0]
		pivot.visible=t<1.55
		pivot.position=slabs[i][1]+Vector3((i%3-1)*t,-11*t*t,0)
		pivot.rotation=Vector3(t*(.4+i%4*.3),.12*t,(i%3-1)*t*.68)
		if t>0 and t<1.35:
			for j in 5:
				var q=pivot.position+Vector3((j-2)*3,5*t-4*t*t,cos(j*7)*t*5)
				block(q,Basis.IDENTITY,Vector3(.55,.8,1.45),Color("415678"),j+t*4)
	if absf(g.s-c.BRIDGE)>235: return
	# The last stays tear off the pylons and recoil as the deck drops.
	for side in [-1,1]:
		for end in [-1,1]:
			var fall=smoothstep(1.08,2.34,since)
			var top=g.Track.point(c.BRIDGE+9*end,0,9*side,22)
			top+=Vector3(side*6,-27,-19*end)*fall
			for j in 4:
				var snap=smoothstep(.98+j*.14,1.65+j*.14,since)
				var foot=g.Track.point(c.BRIDGE+(19+8*j)*end,0,side*6,0)
				foot+=Vector3(side*5,-4,-end*8)*snap
				var mid=top.lerp(foot,.5)+Vector3(side*2,9*sin(snap*PI)-8*snap,0)
				beam(top,mid,.24,WHITE)
				beam(mid,foot,.21,Color("8baad4"))
	if since>.84 and since<1.28:
		var a=g.Track.point(c.BRIDGE,0,5)
		for i in 10:
			var b=a+Vector3(sin(i*36)*6,9,cos(i*24)*4)
			beam(a,b,.45,WHITE)
			a=b
	if since>1.42 and since<2.8:
		for i in 26:
			var t=clampf((since-1.42-.36*sin(i))*1.1,0,1)
			var h=(8+5*sin(i*7))*4*t*(1-t)
			var p=g.Track.point(c.BRIDGE+sin(i)*9,0,(1 if i%2 else -1)*(6+t*7),h-3)
			puff(p,Vector3(2,4,3),ICE if i%2 else WHITE)
	if since>2.4 and since<4.7:
		for i in 14:
			var t=smoothstep(2.5+i%4*.17,3.7+i%4*.17,since)
			var p=g.Track.point(c.BRIDGE+cos(i)*8,7,7*sin(i),-1-22*t)
			block(p,Basis.IDENTITY,Vector3(.62,2.4,.75),ICE,i+t*4)

func tower(g,c):
	var row=c.source()
	var sign_x=row[1]
	var base=g.Track.point(row[0],0,-sign_x*14,.6)
	var angle=c.tower_angle()
	var along=Vector3(sign_x*sin(angle),cos(angle),0)
	var across=Vector3(cos(angle),-sign_x*sin(angle),0)
	var tip=base+along*16
	for side in [-1,1]:
		beam(base+across*side,tip+across*side*.65,.49,Color("7677b1"))
		beam(base+along*13+Vector3.BACK*side*4,tip,.4,Color("ff439c"))
	for j in 8:
		var w=1 if j%2==0 else -1
		beam(base+along*j*2+across*w,base+along*(j+1)*2-across*w,.35,ICE)
	beam(tip+Vector3.BACK*5,tip-Vector3.BACK*5,.56,Color("b545ff"))
	for side in [-1,1]:
		var wire=tip+Vector3.BACK*side*5
		for i in 10:
			var end=wire+Vector3(-sign_x*1.22,sin(i*31+phase*12)*.92+.28,side*1.42)
			beam(wire,end,.18,WHITE)
			beam(wire+Vector3.DOWN*.19,end+Vector3.DOWN*.19,.28,Color("457fff"))
			wire=end
	if c.age>1.8:
		for j in 28:
			var t=fposmod(j*.317+phase*1.24,1)
			var pos=tip+Vector3(sin(j)*6*t,t*(18-16*t),cos(j)*8*t)
			block(pos,Basis.IDENTITY,Vector3(.13,.62,.14),WHITE if j%3 else GOLD,j+t)

# Loft a continuous moving surface, with the leading edge sampled from physics.
# Cross sections follow the actual grade and bend, including the high sea line.
func flow(g,c):
	var sea=c.stage==8
	var lava=c.stage==9
	var row=c.source()
	var side=row[1]
	var center=c.center()
	var span=c.reach()
	var rows=16 if g.eco else 32
	var prev=[]
	var palette=[WHITE,FOAM,Color("167eb0"),Color("09538c"),FOAM,WHITE,Color("77e6fa"),Color("17669f")]
	if lava: palette=[GOLD,FIRE,Color("c22b17"),GOLD,FIRE,Color("9e2418"),Color("ff9a23"),FIRE]
	elif not sea: palette=[WHITE,Color("bceaff"),ICE,Color("deffff"),WHITE,Color("dfedff"),ICE,Color("70a1ca")]
	sheet.surface_begin(Mesh.PRIMITIVE_TRIANGLES,sheet_paint)
	for i in rows+1:
		var u=2.0*i/rows-1
		var d=center+span*u
		var p=g.Track.point(d,0,c.lip(u)*side)
		var ragged=sin(u*17+phase*4)+.5*cos(u*27-phase*3)
		var swell=sqrt(maxf(0,1-u*u))*smoothstep(0,.78,c.age)
		var peak=((14+ragged*1.5 if side<0 else 26+ragged*3) if sea else 23+ragged*4)*swell
		var section=[]
		for j in 9:
			var back=[0,.45,1.6,4,7,10,12,19,36][j]
			var y=c.depth(back)*swell
			if j==0: y=-.1
			if not lava and j>=4:
				y=peak*[.26,.57,.86,1,.12][j-4]
				if sea and j==6: back=5+ragged
			if lava: y=maxf(c.flood_height(),y+minf(back*.12,1.0)*ragged*.55)
			if j==8: y=-4
			section.append(p+Vector3(-side*back,y,0))
		if i>0:
			for j in 8:
				sheet.surface_set_color(palette[j]*(.9+.07*sin(i*.7+j)))
				for v in [prev[j],section[j],section[j+1],prev[j],section[j+1],prev[j+1]]:
					sheet.surface_add_vertex(v)
		prev=section
		if lava:
			if c.fissure() and i%2==0:
				var vent=section[4]+Vector3.UP*(1+sin(i+phase*6))
				puff(vent,Vector3(2,2,2),GOLD if i%4 else FIRE)
			continue
		var crest=section[6]
		var scale=(5.2+ragged)*swell+.1
		puff(crest,Vector3(scale,scale*.78,6),WHITE if i%3 else ICE)
		var t=fposmod(phase*.77+i*.73,1)
		var roll=crest+Vector3(side*t*6,5*t-11*t*t,t*3)
		puff(roll,Vector3.ONE*scale*(1-t),WHITE)
		if not sea: puff(section[3],Vector3(4,3.4,7)*(.1+swell),WHITE)
		if not sea and i%2==0:
			var fall=clampf((c.age-.55-absf(u)*.85)*.8,0,1)
			var rock=p+Vector3(-side*(18-14*fall),32*(1-fall*fall)+1.6,2*sin(i))
			block(rock,Basis.IDENTITY,Vector3(4,3,5),ICE if i%4 else WHITE,fall*4+i)
	sheet.surface_end()
	if lava: eruption(g,c,side,center)

func eruption(g,c,side,center):
	var vent=g.Track.point(center,0,-side*14,-2)
	var rise=smoothstep(0,.65,c.age)
	for j in (30 if g.eco else 60):
		var t=fposmod(phase*.63+j*.618,1)
		var h=(22+9*sin(j*9))*rise
		var drift=Vector3(side*(10+5*cos(j))*t,4*h*t*(1-t),sin(j*7)*t*17)
		var p=vent+drift
		var direction=Vector3(side*9,4*h*(1-2*t),sin(j*7)*17)
		beam(p,p-direction*.047,1.3-t,GOLD if j%3 else FIRE)
		if j%2==0:
			var ash=vent+Vector3(-side*t*7,h+t*25,cos(j)*6)
			puff(ash,Vector3.ONE*(6+15*t)*rise,Color("492d40") if j%4 else Color("713849"))
		if j%4==0: block(p,Basis.IDENTITY,Vector3.ONE*1.6,Color("4f2436"),phase*4+j)

func shockwave(g,c):
	var k=c.stage
	var row=c.source()
	var side=row[1]
	var t=c.age
	var origin=g.Track.point(row[0],0)
	if k==8: return
	if k==9:
		# A pressure ring in the plume precedes the falling cinders.
		var f=smoothstep(.25,2.68,t)
		var base=origin+Vector3(-side*14,6+f*34,0)
		for i in (16 if g.eco else 32):
			var a=TAU*i/(16 if g.eco else 32)
			var point=base+Vector3(cos(a),.08*sin(7*a),sin(a))*(4+f*46)
			puff(point,Vector3(11,5,13)*(1-.64*f),Color("98433d") if i%3 else Color("e57532"))
		return
	# The collapse travels along the row of buildings / ice faces.
	for i in 5:
		var u=clampf((t-i*(.22 if k==16 else .17)-.65)*.55,0,1)
		if u==0: continue
		var d=row[0]+(i-2)*16
		var offset=g.Track.offset(d,g.Track.Layout.SKYLINE).x if k==16 and side<0 else 0
		var p=g.Track.point(d,0,offset-side*23,2)
		for j in (3 if g.eco else 7):
			var dust=p+Vector3(side*(4+sin(j)*5)*u,11*u+cos(j*7)*4,sin(j*2)*8)
			var color=WHITE if k==11 else Color("655581") if j%2 else Color("38395d")
			puff(dust,Vector3(16,24,18)*(sin(PI*u)*.8+.22),color)
			var chip=p+Vector3(side*(6+j)*u,27*(1-u*u)+sin(j)*4,j*2-6)
			block(chip,Basis.IDENTITY,Vector3(2.4,1.5,2),ICE if k==11 else Color("826194"),u*6+j)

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
		var size=4.8+1.3*sin(i*2.7+phase)
		var local=Vector3((i%6-2.5)*4.5,1.2+float(i/6)*3,3.8+sin(i)*1.4)
		puff(center+basis*local,Vector3(9,size*3,10),ICE if i<6 else WHITE)
	for side in [-1,1]:
		for i in (7 if g.eco else 15):
			var f=fposmod(i*.618+phase*.065,1.0)
			var d=g.s-9+f*80
			var radius=.25+(1-f)*(.7+7*c.edge)
			var x=(11+radius+5*(1-c.edge)+sin(i*4.3)*2-9*c.edge)*side
			var h=sin(PI*f)*(3+i%7)+1.4
			var p=g.Track.point(d,g.route,x,h)
			puff(p,Vector3(radius*1.7,radius*1.8,radius*2),WHITE if i%3 else ICE)
			if i<10:
				var chip=g.Track.point(d,g.route,side*(6+f*5),h+2)
				block(chip,basis,Vector3(.26,.55,1.4),WHITE,i+phase)

func spray(g,c):
	var sea=c.stage==8
	var bend=frame(g,g.s,g.route)
	for side in [-1,1]:
		for i in (12 if g.eco else 36):
			var f=fposmod(i*.618+phase*.57,1)
			var d=g.s+fposmod(i*17.1-g.s,86)
			var x=side*(9+5*sin(i*2.1))+(f*8-4 if sea else 0)
			var p=g.Track.point(d,g.route,x,(1-f if sea else f)*14)
			block(p,bend,Vector3(.09,.95 if sea else .26,.12),WHITE if sea else GOLD,.62 if sea else i)

func sample(g,c):
	if batch==null: build(g)
	visible=true
	count=0
	cloud_count=0
	sheet.clear_surfaces()
	phase=0.0 if g.calm else c.clock
	g.station.get_meta("ruins").sample(c)
	var climate=g.station.get_meta("climate")
	climate.set_shader_parameter("clock",phase)
	var front=c.blackout
	var shock=0.0
	if c.age>=0:
		front=c.center()-g.departure()
		shock=1-smoothstep(0,.34,absf(c.age-.82))
		if c.stage==16:
			front=c.blackout
			shock=1-smoothstep(0,.25,absf(c.age-2.1))
			tower(g,c)
		elif c.source()[1]!=0: flow(g,c)
		shockwave(g,c)
	if c.stage==8: bridge(g,c)
	climate.set_shader_parameter("front",front)
	climate.set_shader_parameter("flood",c.flood_height()+3 if c.stage==9 else 0.0)
	climate.set_shader_parameter("shock",0.0 if g.calm else shock)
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
		spray(g,c)
	batch.multimesh.visible_instance_count=count
	clouds.visible_instance_count=cloud_count
