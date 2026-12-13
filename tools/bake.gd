extends SceneTree
const Track=preload("res://src/world/track.gd")

func _initialize():
	var c=preload("res://src/world/coast.gd").new()
	var lib=MeshLibrary.new()
	for i in range(Track.CHUNKS):
		var node=c.segment(i*Track.CHUNK_LENGTH)
		lib.create_item(i+1)
		lib.set_item_mesh(i+1,node.mesh)
		node.free()
	for route in range(1,Track.START.size()):
		var node=c.branch(route)
		lib.create_item(Track.BRANCH_BASE+route)
		lib.set_item_mesh(Track.BRANCH_BASE+route,node.mesh)
		node.free()
	lib.set_item_name(1,Track.CACHE_VERSION)
	var status=ResourceSaver.save(lib,Track.CACHE,ResourceSaver.FLAG_COMPRESS)
	print("BAKE ",status)
	quit(status)
