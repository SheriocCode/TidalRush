extends SceneTree
const Track=preload("res://src/world/track.gd")

func _initialize():
	if OS.get_cmdline_user_args().has("verify-existing"):
		var previous=load(Track.CACHE) if ResourceLoader.exists(Track.CACHE) else null
		if not previous is MeshLibrary or 1 not in previous.get_item_list() or previous.get_item_name(1)!=Track.CACHE_VERSION:
			push_error("Stale bay.res. Run godot --headless -s tools/bake.gd in the repository root.")
			quit(1)
			return
	var c=preload("res://src/world/coast.gd").new()
	var lib=MeshLibrary.new()
	for i in range(Track.CHUNKS):
		var node=c.segment(i*Track.CHUNK_LENGTH)
		lib.create_item(i+1)
		lib.set_item_mesh(i+1,node.mesh)
		node.free()
		if (i+1)%Track.GROUP_SIZE==0:
			var group=c.world_batch.finish()
			var slot=Track.WORLD_BASE+floori(i/float(Track.GROUP_SIZE))+1
			lib.create_item(slot)
			lib.set_item_mesh(slot,group.mesh)
			group.free()
	for route in range(1,Track.START.size()):
		var node=c.branch(route)
		lib.create_item(Track.BRANCH_BASE+route)
		lib.set_item_mesh(Track.BRANCH_BASE+route,node.mesh)
		node.free()
	lib.set_item_name(1,Track.CACHE_VERSION)
	var status=ResourceSaver.save(lib,Track.CACHE,ResourceSaver.FLAG_COMPRESS)
	print("BAKE ",status)
	quit(status)
