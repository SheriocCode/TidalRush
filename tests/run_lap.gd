extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game=preload("res://tests/lap.gd").new()
	root.add_child(game)
	game.smoke_test()
