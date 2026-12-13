extends "res://src/visuals/mesh_builder.gd"

func shell(y0,y1,w0,w1,l0,l1,bevel,tint,edge):
	for i in [-1,1]:
		face(Vector3(i*w0,y0,-l0+bevel),Vector3(i*w0,y0,l0-bevel),Vector3(i*w1,y1,l1-bevel),Vector3(i*w1,y1,-l1+bevel),edge)
		face(Vector3(-w0+bevel,y0,i*l0),Vector3(w0-bevel,y0,i*l0),Vector3(w1-bevel,y1,i*l1),Vector3(-w1+bevel,y1,i*l1),tint)
		for j in [-1,1]:
			face(Vector3(j*w0,y0,i*(l0-bevel)),Vector3(j*(w0-bevel),y0,i*l0),Vector3(j*(w1-bevel),y1,i*l1),Vector3(j*w1,y1,i*(l1-bevel)),edge if i*j>0 else tint)

func wheel(side,z):
	for layer in 3:
		var x=side*(1.26+layer*.025)
		var r=[.294,.194,.11][layer]
		for i in 12:
			var a=TAU*i/12
			var b=TAU*(i+1)/12
			var o=Vector3(x,.343,z)
			var u=Vector3(0,r*sin(a),r*cos(a))
			var v=Vector3(0,r*sin(b),r*cos(b))
			st.set_color(Color([INK,"75849b",INK][layer]))
			for vertex in [o,o+u,o+v]: st.add_vertex(vertex)

# Thin wipers and the route plate follow the same sloped glass as the cab.
func windscreen(x,y):
	return Vector3(x,y,3.762-(y-1.69)*.195)

func cab_trim():
	for side in [-1,1]:
		var x=side*.43
		face(windscreen(x-.021,1.69),windscreen(x+.021,1.69),windscreen(x+side*.27+.021,2.14),windscreen(x+side*.27-.021,2.14),"090e23")
		box(x,1.69,3.79,.10,.09,.045,INK)
		box(side*1.315,2.27,3.56,.075,.48,.23,INK)
		box(side*1.35,2.27,3.69,.14,.29,.05,"76efff")
		box(side*1.34,.9,3.615,.067,.37,.09,ICE)
		for j in [-1,1]:
			var z=2.52*j
			for edge in [-1,1]:
				box(side*1.542,1.1,z+edge*.56,.035,.87,.038,INK)
			box(side*1.565,.67,z,.075,.082,1.19,ICE)
			box(side*1.558,1.29,z-j*.28,.04,.16,.21,INK)
		box(side*.72,3.259,-1.9,.31,.19,.33,INK)
		for k in 3: box(side*.72,3.34+.066*k,-1.9,.22,.043,.23,ICE)
		box(side*.81,2.71,3.54,.32,.045,.095,"fffade")
	box(0,2.68,3.543,1.16,.34,.115,INK)
	box(0,2.68,3.61,1.04,.25,.05,"080e29")
	for j in 4:
		box(-.39+.086*j,2.68,3.647,.064,.12,.02,"2ffbc8")
	for j in [-1,1]:
		box(.10,2.68+j*.079,3.647,.18,.036,.02,GOLD)
		box(.10+j*.075,2.68,3.647,.035,.17,.02,GOLD)
	box(.341,2.68,3.647,.047,.19,.02,GOLD)
	box(.307,2.755,3.647,.09,.037,.02,GOLD)

func train():
	# Octagonal body, slanted glazing and inset end plates.
	box(0,.51,0,2.48,.33,6.75,INK)
	shell(.43,.66,1.25,1.48,3.29,3.58,.21,"293050",INK)
	shell(.66,1.39,1.48,1.52,3.58,3.72,.21,"ff1722","b51c46")
	shell(1.39,1.55,1.52,1.52,3.72,3.72,.21,ICE,GOLD)
	shell(1.55,2.71,1.52,1.46,3.72,3.49,.21,INK,"293a67")
	shell(2.71,2.83,1.46,1.43,3.49,3.44,.21,"ff6052","dc2142")
	shell(2.83,3.06,1.43,1.21,3.44,3.23,.21,"ff944e","fa5044")
	box(0,3.04,0,2.39,.07,6.34,"ff6143")
	box(0,3.118,-.12,1.86,.14,4.6,"313951")
	for j in 2:
		box(0,3.22,1.13-j*2.23,1.68,.13,2.08,"bacde0")
		for l in 7: box(0,3.298,1.82-j*2.23-l*.21,1.38,.035,.112,"344067")
	for i in [-1,1]:
		# Articulated collector and roof running strips.
		box(i*1.08,3.12,0,.07,.09,5.94,ICE)
		box(i*.51,3.56,-1.9,.072,1.26,.082,INK,i*.91)
		box(i*.50,4.21,-1.9,.08,1.28,.082,INK,-i*.99)
		box(i*1.1,4.57,-1.9,.3,.082,.11,GOLD)
		box(i*.89,.28,0,.36,.37,5.9,INK)
		for j in [-1,1]:
			box(i*1.1,.44,j*2.23,.28,.31,1.76,"293450")
			for k in [-1,1]: wheel(i,j*2.23+k*.56)
			box(i*1.29,.41,j*2.23,.12,.09,.72,"657087")
		for j in 5:
			var z=-2.52+j*1.26
			face(Vector3(i*1.525,1.7,z-.528),Vector3(i*1.525,1.7,z+.528),Vector3(i*1.476,2.58,z+.528),Vector3(i*1.476,2.58,z-.528),"015a72")
			face(Vector3(i*1.52,2.18,z-.525),Vector3(i*1.52,2.36,z+.525),Vector3(i*1.49,2.58,z+.525),Vector3(i*1.49,2.58,z-.525),"83e6f2")
			if j==0 or j==4:
				box(i*1.545,1.51,z,.035,1.85,.045,INK)
				box(i*1.55,1.15,z+.12,.035,.19,.04,ICE)
		face(Vector3(i*1.54,.78,-.67),Vector3(i*1.54,.78,-.32),Vector3(i*1.54,1.62,.61),Vector3(i*1.54,1.62,.1),GOLD)
		box(i*1.565,2.31,3.12,.18,.38,.18,INK)
		for sign_z in [-1,1]:
			# Windshield planes are parallel to the sloping cab face.
			face(Vector3(i*.052,1.69,sign_z*3.71),Vector3(i*1.2,1.69,sign_z*3.71),Vector3(i*1.15,2.46,sign_z*3.56),Vector3(i*.052,2.46,sign_z*3.56),"016278")
			face(Vector3(i*.052,2.08,sign_z*3.65),Vector3(i*1.15,2.28,sign_z*3.61),Vector3(i*1.15,2.46,sign_z*3.58),Vector3(i*.052,2.46,sign_z*3.58),"37f6ea")
			face(Vector3(i*.22,1.7,sign_z*3.735),Vector3(i*.47,1.7,sign_z*3.735),Vector3(i*.98,2.46,sign_z*3.594),Vector3(i*.73,2.46,sign_z*3.594),"8afff9")
			box(i*.63,1.75,sign_z*3.755,.76,.034,.045,INK,-i*.14)
			box(i*.91,1.06,sign_z*3.68,.72,.42,.18,INK)
			box(i*.93,1.06,sign_z*3.79,.54,.26,.06,"ff6754" if sign_z>0 else GOLD)
			box(i*.93,1.06,sign_z*3.832,.41,.12,.024,"fffacd")
			box(i*.86,.56,sign_z*3.58,.72,.13,.18,"171c34")
			box(i*.86,.57,sign_z*3.68,.56,.052,.035,"5dfaff")
			box(i*1.02,2.58,sign_z*3.55,.32,.07,.05,RED)
			box(i*.28,1.17,sign_z*3.752,.53,.081,.035,ICE,i*.29)
	box(0,4.57,-1.9,2.14,.068,.08,INK)
	for i in [-1,1]:
		box(0,1.11,i*3.81,.334,.334,.09,INK,PI/4)
		box(0,1.11,i*3.874,.22,.22,.06,GOLD,PI/4)
		box(0,.57,i*3.67,.58,.23,.25,INK)
		box(0,2.63,i*3.565,.96,.23,.07,INK)
		if i<0:
			for j in 8: box(-.37+j*.106,2.63,i*3.611,.074,.105,.025,GOLD)
	# Axle boxes, two-stage suspension and handrails on both sides.
	for flank in [-1,1]:
		for truck in [-2.23,2.23]:
			box(flank*1.33,.52,truck,.095,.19,1.43,INK)
			for dz in [-.56,.56]:
				box(flank*1.392,.39,truck+dz,.062,.24,.29,"596484")
				box(flank*1.436,.4,truck+dz,.042,.12,.13,GOLD)
			for h in 3:
				box(flank*1.418,.38+.078*h,truck,.075,.04,.54,ICE if h==1 else "6486a2")
		for end in [-1,1]:
			box(flank*1.48,1.34,end*2.995,.058,1.17,.052,INK)
			box(flank*1.514,1.34,end*2.995,.042,.94,.042,GOLD)
			box(flank*.67,.53,end*3.65,.48,.21,.13,INK)
			box(flank*.67,.53,end*3.727,.36,.075,.03,ICE)
			box(flank*1.185,1.06,end*3.835,.083,.229,.037,"fff6c8")
			for row in 3:
				box(flank*.96,2.91+.047*row,end*(3.382-.037*row),.38,.024,.049,INK)
	# Vent frame and two banks of roof louvers with highlighted leading edges.
	for fan in [-1.10,1.13]:
		for flank in [-1,1]:
			box(flank*.765,3.292,fan,.057,.053,1.99,INK)
			for bolt in [-.86,.86]:
				box(flank*.765,3.338,fan+bolt,.075,.05,.075,GOLD)
		for j in 7:
			box(0,3.32,fan+.79-j*.21,1.34,.02,.026,"d7fbff")
	cab_trim()
	# Livery, paired roof conduits and a split rear light bar in the same mesh.
	for i in [-1,1]:
		box(i*.97,3.18,.32,.075,.09,4.92,INK)
		box(i*.97,3.24,.32,.044,.042,4.83,GOLD)
		for z in [-1.54,.06,1.73]:
			box(i*.97,3.24,z,.16,.09,.09,"bdd9eb")
		box(i*.98,3.105,2.89,.28,.06,.34,INK)
		box(i*.98,3.144,2.89,.18,.03,.18,"6dfaff")
		box(i*.91,1.06,3.858,.045,.24,.024,INK)
		box(i*.77,.755,3.705,.92,.085,.07,"93153f")
		box(i*.77,.755,3.75,.81,.032,.035,"ffef9a")
		for n in 3:
			box(i*(.48+n*.21),.43,3.645,.104,.19,.08,"586790",i*.33)
		for n in 3:
			box(i*1.535,1.03,1.36+n*.34,.045,.62,.135,ICE if n==0 else GOLD)
		box(i*.52,3.12,2.68,.75,.08,.13,ICE)
	box(0,3.13,2.68,.52,.09,.52,INK)
	box(0,3.19,2.68,.32,.045,.32,GOLD)
	return finish()
