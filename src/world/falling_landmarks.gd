extends "res://src/visuals/mesh_builder.gd"

const Disaster=preload("res://src/gameplay/disaster.gd")
var pieces=[]

# Each solid has a local pivot. Poses are sampled from the encounter clock:
# a wreck stays down after the front passes, and a retry restores the skyline.
func build(root,stage):
	var rows=Disaster.FIELDS[stage]
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://assets/shaders/surge.gdshader")
	for i in rows.size():
		var row=rows[i]
		if stage==8 and row[0]!=Disaster.BRIDGE: continue
		for j in range(-2,3):
			var side=-row[1]
			var d=row[0]+j*16
			var x=side*33.0
			var delay=.18+.17*(j+2)
			var y=0.0
			match stage:
				8:
					if j==0: continue
					side=signi(j)
					d=row[0]+signi(j)*9
					x=-9 if absi(j)==1 else 9
					delay=1.05+.16*(j+2)
					pier()
				9:
					x=side*(22+2*cos(j*2))
					y=-4
					basalt(j)
				11:
					x=side*(36+3*cos(j))
					if side>0: x+=Track.offset(d,Track.Layout.GLACIER).x
					y=13+5*sin(j*3.7)
					ice_face(j)
				16:
					x=side*28
					if side>0: x+=maxf(0,Track.offset(d,Track.Layout.SKYLINE).x)
					delay=.42+.22*(j+2)
					city(j)
			var node=finish()
			node.material_override=paint
			node.position=Track.point(d,0,x,y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(node)
			pieces.append([node,node.position,i,j,side,delay])

func pier():
	box(0,7,0,2.6,30,2.6,"263654")
	box(0,21,0,4,2,4,"ffc03f")
	for s in [-1,1]:
		box(s*1.25,10,0,.34,18,2.9,"ff4e2e")
		box(0,14,s*3,1.3,16,1.4,"304e75",s*.24)
	box(0,23,0,5,1,7,"c1efff")

func basalt(j):
	var h=25+11*cos(j*2.5)
	box(0,h*.5,0,13,h,16,"451c36")
	for k in 4:
		var z=k*4-6
		var top=h+5*sin(k*4+j)
		box(0,top*.5,z,15,top,3.93,"301931" if k%2 else "642036")
		box(0,top,z,15.1,.8,3.95,"ff6025")
		box(0,top*.34,z,15.2,.55,4,"ffae28")
	box(0,7,0,13,20,16,"ff501e")

func ice_face(j):
	var h=36+10*sin(j*3.7)
	box(0,-16,0,19,35,16,"446198")
	box(0,h*.46,0,18,h,16,"73b7de",.16*sin(j))
	for k in 4:
		var z=k*4-6
		box(0,h*.5,z,19,16+6*sin(k+j),3.9,"ace8ff",.19*cos(k))
	box(0,h,0,24,11,18,"f6ffff",.2*sin(j*3))

func city(j):
	var h=54+12*cos(j*2.1)
	box(0,h*.5,0,14,h,14,"20183e")
	for k in range(3,int(h),4):
		box(0,k,0,14.2,1.3,14.2,"6230a5" if k%3 else "ffa548")
	for x in [-6,6]:
		box(x,h*.5,7.2,.65,h,.45,"ff39b7" if j%2 else "49eeff")
	box(0,h,0,15,3,15,"5426ae")
	box(0,h+5,0,1,10,1,"f64aad")

func sample(c):
	for piece in pieces:
		var node=piece[0]
		var t=c.since(piece[2])-piece[5]
		var j=piece[3]
		var side=piece[4]
		var f=smoothstep(0,1.68,t)
		var settle=smoothstep(.91,2.05,t)
		var p=piece[1]
		var rot=Vector3.ZERO
		match c.stage:
			8:
				rot.x=-side*1.46*f
				rot.z=-signf(p.x-Track.point(c.BRIDGE,0).x)*.52*f
				p.y-=settle*8
			9:
				# The vent lifts the basalt and breaks the cap outwards.
				p.y+=10*sin(f*PI)-15*settle
				p.x+=side*6*f
				rot.z=-side*(.85+.26*cos(j))*f
				rot.x=sin(j)*f*.58
			11:
				p.y-=f*46
				p.x-=side*5*f
				rot.z=side*.14*f
				rot.x=.16*f*sin(j*2)
			16:
				# Successive floors shear and pancake, leaving a leaning shell.
				rot.z=side*(.52*f-.22*settle)
				rot.x=-f*(.64+.25*cos(j))
				p.y-=settle*32
				p.x+=side*5*f
		node.position=p
		node.rotation=rot
