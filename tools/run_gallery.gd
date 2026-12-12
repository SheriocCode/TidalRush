extends SceneTree

func _initialize():
	DirAccess.make_dir_recursive_absolute("res://.build")
	root.add_child.call_deferred(preload("res://tools/gallery.gd").new())
