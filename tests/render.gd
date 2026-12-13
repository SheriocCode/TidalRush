extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game=preload("res://tests/fixture.gd").new()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	for d in [-1,25,1150]:
		if d>=0:
			game.scenario(d)
			game.hud.queue_redraw()
			game.update_view(1)
		for i in 4: await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		assert(not shot.is_empty())
		shot.resize(640,360,Image.INTERPOLATE_BILINEAR)
		print("VIEW_",d,"=",Marshalls.raw_to_base64(shot.save_jpg_to_buffer(.85)))
	print("RENDER PASS")
	quit()
