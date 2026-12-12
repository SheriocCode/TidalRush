extends Node2D

const CLOUDS=preload("res://assets/world/horizon.png")
var yaw=0.0
var pitch=0.0

func track(angle,tilt):
	yaw=angle
	pitch=tilt
	queue_redraw()

func _draw():
	var size=get_viewport_rect().size
	var lower=size.y*clampf(.63+pitch*1.04,.14,1.2)
	var width=maxf(size.x*1.38,lower*3.0)
	var left=(size.x-width)*(.5+.46*sin(yaw))
	draw_rect(Rect2(Vector2.ZERO,size),Color("6cd7ed"))
	draw_texture_rect(CLOUDS,Rect2(left,lower-width/3.0,width,width/3.0),false)
