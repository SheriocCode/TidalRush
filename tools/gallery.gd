extends "res://tests/fixture.gd"

func _process(dt):
	super(dt)
	var demo=OS.get_cmdline_user_args().has("demo")
	if OS.get_cmdline_user_args().has("shots"):
		if frame==8: mode_select=true
		if frame==14: begin_stage(1)
		if frame==17:
			scenario(481,-1)
			route=1
			jump()
			action(0,0)
		if frame==36: action(2,0)
		if frame==130:
			scenario(847,0)
			route=2
			sky_done=true
			stars=1
		if frame==165:
			begin_stage(4)
			s=2159.8
		if frame in [5,11,29,48,67,95,119,146,173]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://.build/v13_%d.png"%frame)
		if frame==180: get_tree().quit()
	if OS.get_cmdline_user_args().has("gallery"):
		var idx=int((frame-1)/6.0)
		if frame%6==1:
			start()
			s=[35,290,389,454,652,763,874,950,1140,1220,1314,1811,2050,2121,555,350,1100,1500][idx]
			route=[0,0,1,1,0,2,2,2,0,0,0,0,4,4,0,0,0,3][idx]
			sky_ready=idx==4
			spring_key=route==4
			if idx==8:
				side=-4
				lane=-1
				grind=true
				height=2.8
			if idx==9:
				side=4
				lane=1
				wall=true
				height=2.6
				held[1]=true
			while items[cursor][0]<s: cursor+=1
		if frame%6==5:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://.build/shot%d.png"%(400+idx))
			if idx==17: get_tree().quit()
	if demo:
		if frame in [4,55,99,118,159,284,331,345]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://.build/shot%d.png"%frame)
		if frame==6: start()
		if frame in [75,81]: action(2,1)
		if frame==152: pause_run()
		if frame==176: pause_run()
		if frame==240: action(4,2)
		if frame==292: print("DRAW CALLS ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," PRIMITIVES ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if frame==295:
			s=768
			action(3,1)
		if frame==339:
			while state==State.RUNNING: _physics_process(1.0/60)
		if frame==350: get_tree().quit()
