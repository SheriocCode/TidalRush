extends Sky

func _init():
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://assets/shaders/summer.gdshader")
	sky_material=paint
	radiance_size=Sky.RADIANCE_SIZE_32
	process_mode=Sky.PROCESS_MODE_QUALITY
