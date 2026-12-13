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
func windscreen(x,y,end):
	return Vector3(x,y,end*(3.762-(y-1.69)*.195))

func cab_trim():
	for side in [-1,1]:
		var x=side*.43
		for end in [-1,1]:
			face(windscreen(x-.024,1.69,end),windscreen(x+.024,1.69,end),windscreen(x+side*.27+.024,2.18,end),windscreen(x+side*.27-.024,2.18,end),"090e23")
			box(x,1.69,end*3.79,.10,.09,.045,INK)
			box(side*1.315,2.27,end*3.56,.075,.48,.23,INK)
			box(side*1.35,2.27,end*3.69,.14,.29,.05,"76efff")
			box(side*1.34,.9,end*3.615,.067,.37,.09,ICE)
			box(side*.81,2.71,end*3.54,.32,.045,.095,"fffade")
		for j in [-1,1]:
			var z=2.52*j
			for edge in [-1,1]:
				box(side*1.542,1.1,z+edge*.56,.035,.87,.038,INK)
			box(side*1.565,.67,z,.075,.082,1.19,ICE)
			box(side*1.558,1.29,z-j*.28,.04,.16,.21,INK)
		box(side*.72,3.259,-1.9,.31,.19,.33,INK)
		for k in 3: box(side*.72,3.34+.066*k,-1.9,.22,.043,.23,ICE)
	for end in [-1,1]:
		box(0,2.655,end*3.55,1.32,.35,.13,INK)
		box(0,2.655,end*3.63,1.16,.286,.05,"080e29")
		# Three segmented service bars and a two-digit destination display.
		for j in 3: box(end*(-.48+.12*j),2.655,end*3.672,.08,.166,.024,"2ffbc8")
		for digit in [0,.32]:
			box(end*digit,2.655,end*3.672,.25,.24,.021,"050b22")

# The rear cooler is legible from above during a roll. All faces share the cab draw.
func rotor_point(radius,a,h):
	return Vector3(radius*cos(a),h,1.13+radius*sin(a))

func roof_fan():
	for i in 24:
		var a=TAU*i/24
		var b=TAU*(i+1)/24
		face(rotor_point(.68,a,3.35),rotor_point(.68,b,3.35),rotor_point(.56,b,3.35),rotor_point(.56,a,3.35),ICE if i<10 else "689dc3")
		face(rotor_point(.56,a,3.35),rotor_point(.56,b,3.35),rotor_point(.13,b,3.35),rotor_point(.13,a,3.35),INK)
	for i in 8:
		var a=TAU*i/8
		face(rotor_point(.14,a,3.36),rotor_point(.53,a+.18,3.36),rotor_point(.49,a+.64,3.36),rotor_point(.14,a+.32,3.36),"75a7bd")
	box(0,3.36,1.13,.27,.045,.27,GOLD)
	for side in [-1,1]:
		box(side*.58,3.354,1.89,.19,.044,.09,RED)

# Three pairs of lamp wells frame a swept roof crest. The same mesh carries
# the running lights, so charging never adds another material or draw.
func roof_crest():
	for side in [-1,1]:
		for end in [-1,1]:
			for i in 3:
				var x=side*(.33+i*.31)
				var z=end*(2.49+i*.13)
				box(x,3.224,z,.30,.088,.42,INK)
				box(x,3.282,z,.215,.04,.31,ICE,0,.2*(i+1))
			# Winglets and a hard lower edge, set back from the windscreen.
			box(side*1.025,3.135,end*2.68,.145,.12,.97,INK)
			box(side*1.025,3.212,end*2.68,.109,.042,.92,GOLD)
			box(side*1.022,3.25,end*3.04,.118,.053,.15,RED)
			# Split blade motif above each destination plate.
			for j in 2:
				var y=2.82+j*.075
				face(Vector3(side*.15,y,end*(3.49-j*.08)),Vector3(side*.59,y,end*(3.49-j*.08)),Vector3(side*.73,y+.059,end*(3.43-j*.08)),Vector3(side*.28,y+.059,end*(3.43-j*.08)),ICE if j==0 else GOLD)

# The running gear, lamps and glazing stay registered with the shared cab shader.
func equipment(model,accent):
	for side in [-1,1]:
		match model:
			1:
				# Twin swept fins and a deep side skirt.
				for end in [-1,1]:
					var a=Vector3(side*1.10,3.13,end*1.34)
					var b=Vector3(side*1.10,3.13,end*3.07)
					var c=Vector3(side*1.30,3.85,end*3.07)
					var d=Vector3(side*1.25,3.62,end*2.62)
					face(a,b,c,d,"ff3820")
					face(d,c,c+Vector3.UP*.08,d+Vector3.UP*.08,accent)
					box(side*1.59,.91,end*2.5,.07,.31,1.56,"ff3c17")
				box(side*1.53,.63,0,.13,.18,6.55,INK)
				for i in 4: box(side*1.59,1.05,.55*i-1,.05,.58,.26,accent)
			2:
				# Feathered shoulder ducts. Staggering the vanes preserves lamp sightlines.
				for n in 4:
					var z=1.52-n*.92
					box(side*1.27,3.16,z,.54,.13,.77,"218be8",side*.53)
					box(side*1.36,3.33,z+.04,.56,.12,.67,ICE,side*.65)
				for end in [-1,1]:
					box(side*1.05,2.94,end*3.26,.61,.09,.18,"167ac3",side*.22)
					box(side*1.57,1.38,end*1.86,.09,.22,2.6,accent)
			3:
				# Armoured shutters, reinforced end sill and ribbed roof packs.
				for end in [-1,1]:
					box(side*.74,.45,end*3.72,1.32,.28,.34,INK)
					for i in 4: box(side*(.26+i*.29),.45,end*3.90,.14,.25,.025,accent,-.38)
				for i in 5:
					box(side*1.58,1.07,i*1.24-2.48,.12,.57,1.11,"374563")
					box(side*1.60,1.28,i*1.24-2.48,.09,.07,1.04,accent)
				box(side*1.03,3.38,.29,.49,.46,3.43,INK)
				for i in 7: box(side*1.03,3.63,i*.45-1.08,.45,.07,.28,"e39732" if i%2 else accent)

func train(model=0):
	var body=["ff1722","aa1234","effeff","e7a225"][model]
	var panel=["b51c46","590f37","69c7ef","38435a"][model]
	var accent=[GOLD,"ffea50","54edff","ffcb23"][model]
	# Octagonal body, slanted glazing and inset end plates.
	box(0,.51,0,2.48,.33,6.75,INK)
	shell(.43,.66,1.25,1.48,3.29,3.58,.21,"293050",INK)
	shell(.66,1.39,1.48,1.52,3.58,3.72,.21,body,panel)
	shell(1.39,1.55,1.52,1.52,3.72,3.72,.21,ICE,accent)
	shell(1.55,2.71,1.52,1.46,3.72,3.49,.21,INK,"293a67")
	shell(2.71,2.83,1.46,1.43,3.49,3.44,.21,"ff6052" if model==0 else body,"dc2142" if model==0 else panel)
	shell(2.83,3.06,1.43,1.21,3.44,3.23,.21,"ff944e" if model==0 else accent,"fa5044" if model==0 else body)
	box(0,3.04,0,2.39,.07,6.34,"ff6143" if model==0 else panel)
	box(0,3.118,-.12,1.86,.14,4.6,"313951")
	for j in 2:
		box(0,3.22,1.13-j*2.23,1.68,.13,2.08,"bacde0")
		if j==1:
			for l in 7: box(0,3.298,1.82-j*2.23-l*.21,1.38,.035,.112,"344067")
		else: box(0,3.301,1.13,1.42,.05,1.68,INK)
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
		if fan>0: continue
		for j in 7:
			box(0,3.32,fan+.79-j*.21,1.34,.02,.026,"d7fbff")
	roof_fan()
	cab_trim()
	roof_crest()
	# Dark sill, chrome windscreen rim and split signal clusters on both ends.
	for end in [-1,1]:
		box(0,1.574,end*3.726,2.56,.062,.06,"0c1431")
		box(0,2.481,end*3.562,2.38,.043,.048,"93eeff")
		box(0,.405,end*3.456,2.35,.12,.29,INK)
		for i in [-1,1]:
			box(i*.91,1.06,end*3.858,.045,.24,.024,INK)
			box(i*.77,.755,end*3.705,.92,.085,.07,"93153f")
			box(i*.77,.755,end*3.75,.81,.032,.035,"ffef9a")
			for n in 3:
				box(i*(.48+n*.21),.43,end*3.645,.104,.19,.08,"586790",i*.33)
	for side in [-1,1]:
		# Long foreshortened strokes read as a wave on drift and wall rides.
		for i in 2:
			var z=-1.84+i*1.56
			face(Vector3(side*1.55,.75,z),Vector3(side*1.55,.75,z+.55),Vector3(side*1.55,1.36,z+1.37),Vector3(side*1.55,1.36,z+.56),ICE if i==0 else GOLD)
		box(side*1.516,.706,0,.04,.064,6.62,"171f40")
		box(side*1.53,1.635,0,.04,.048,6.52,"84fbff")
	# Livery, paired roof conduits and a split rear light bar in the same mesh.
	for i in [-1,1]:
		box(i*.97,3.18,.32,.075,.09,4.92,INK)
		box(i*.97,3.24,.32,.044,.042,4.83,GOLD)
		for z in [-1.54,.06,1.73]:
			box(i*.97,3.24,z,.16,.09,.09,"bdd9eb")
		for n in 3:
			box(i*1.535,1.03,1.36+n*.34,.045,.62,.135,ICE if n==0 else GOLD)
	for end in [-1,1]:
		box(0,3.16,end*2.68,.34,.13,.74,INK)
		box(0,3.24,end*2.68,.18,.04,.48,GOLD)
	equipment(model,accent)
	return finish()
