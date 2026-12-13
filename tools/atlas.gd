extends SceneTree

# Export the same baked ArrayMeshes that the Android build loads, with no
# dependency on a GPU, browser CDN or server. Keep developer data out of APKs.
const T=preload("res://src/world/track.gd")
const Coast=preload("res://src/world/coast.gd")
var parts=[]
var triangles=0

func pack_mesh(mesh,layer,d,branch=0):
	for i in mesh.get_surface_count():
		var arrays=mesh.surface_get_arrays(i)
		var pos=arrays[Mesh.ARRAY_VERTEX]
		var colors=arrays[Mesh.ARRAY_COLOR]
		var idx=arrays[Mesh.ARRAY_INDEX]
		var rgb=PackedByteArray()
		rgb.resize(pos.size()*3)
		for j in pos.size():
			var c=colors[j]
			rgb[3*j]=c.r8
			rgb[3*j+1]=c.g8
			rgb[3*j+2]=c.b8
		var raw=pos.to_byte_array()
		raw.append_array(idx.to_byte_array())
		raw.append_array(rgb)
		parts.append([layer,d,branch,pos.size(),idx.size(),Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))])
		triangles+=int(idx.size()/3.0)

func _initialize():
	var lib=load(T.CACHE)
	if not lib or lib.get_item_name(1)!=T.CACHE_VERSION:
		printerr("Bake the matching bay.res first")
		quit(1)
		return
	for i in T.CHUNKS:
		var d=i*T.CHUNK_LENGTH
		pack_mesh(lib.get_item_mesh(i+1),1,d)
		if i%T.GROUP_SIZE==0:
			pack_mesh(lib.get_item_mesh(T.WORLD_BASE+1+floori(i/float(T.GROUP_SIZE))),0,d)
	for k in range(1,T.START.size()):
		pack_mesh(lib.get_item_mesh(T.BRANCH_BASE+k),2,T.START[k],k)
	var builder=Coast.new()
	for high in [false,true]:
		var beam=builder.elevated_rail(high)
		pack_mesh(beam.mesh,3,0)
		beam.free()
	for run in T.RUNS:
		var signpost=builder.launch_signs(run[1])
		pack_mesh(signpost.mesh,3,run[1])
		signpost.free()
	var paths=[]
	for k in T.START.size():
		var path=[]
		for d in range(T.START[k],T.STOP[k]+1,4):
			var x=0
			if k and d-T.START[k]<40: x=4*T.Layout.ENTRY[k]
			if k and T.STOP[k]-d<=40: x=4*T.merge_lane(k)
			var p=T.point(d,k,x,0.4)
			path.append([p.x,p.y,p.z])
		paths.append(path)
	var data={"version":ProjectSettings.get_setting("application/config/version"),"length":T.LENGTH,"radius":T.R,"parts":parts,"triangles":triangles,"paths":paths,"start":T.START,"stop":T.STOP,"titles":T.Layout.TITLES,"districts":T.Layout.DISTRICTS,"colors":T.Layout.COLOURS,"runs":T.RUNS,"decks":T.DECKS,"tunnels":T.Layout.GALLERIES,"origins":preload("res://src/world/places.gd").ORIGINS,"goals":preload("res://src/world/places.gd").GOALS,"stops":preload("res://src/world/places.gd").STOPS,"phrases":T.Layout.SCORE,"flights":T.Layout.FLIGHTS,"ice":[T.Layout.GAP_IN,T.Layout.GAP_OUT],"hurdles":T.HURDLES,"pickups":T.PICKUPS,"bells":T.Layout.BELLS,"neon":T.Layout.NEON,"stamp":T.Layout.STAMP,"threads":T.Layout.THREADS,"snow":T.Layout.SNOW_GATES,"rings":T.Layout.RINGS,"flags":T.Layout.WIND_FLAGS}
	# Three ternary choices repeat every 27 train numbers. Export from the
	# simulator so the local viewer does not implement its own route RNG.
	var network=preload("res://src/gameplay/railway.gd")
	data.stations=network.NODES
	data.services=[]
	for number in 27:
		var paths_by_ticket=[]
		for a in network.pair(number,0,0):
			for b in network.pair(number,1,a):
				for c in network.pair(number,2,b):
					paths_by_ticket.append([a,b,c])
		assert(paths_by_ticket.size()==8)
		data.services.append(paths_by_ticket)
	var template=FileAccess.get_file_as_string("res://tools/atlas.html")
	if not template.contains("/*ATLAS_DATA*/null") or triangles<10000:
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://dist"))
	var out=FileAccess.open("res://dist/TidalRush-Atlas.html",FileAccess.WRITE)
	if not out:
		quit(3)
		return
	out.store_string(template.replace("/*ATLAS_DATA*/null",JSON.stringify(data)))
	out.close()
	print("ATLAS PASS ",parts.size()," meshes / ",triangles," triangles")
	quit()
