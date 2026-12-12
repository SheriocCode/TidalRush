extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game=preload("res://tests/fixture.gd").new()
	root.add_child(game)
	var u=game.updates
	assert(game.hud.hit(Vector2(1080,70)) == 17)
	var sample={"package":u.PACKAGE,"code":u.local_code,"version":"1.5","bytes":34000000}
	assert(u.accept_manifest(sample) and not u.available)
	sample.code -= 1
	assert(u.accept_manifest(sample) and not u.available)
	sample.code = u.local_code + 1
	for bad in ["", "-1.4", "1.2/../", "1.3-beta", "1..2", "https://example.com", null]:
		sample.version=bad
		assert(not u.accept_manifest(sample))
	sample.version="1.6.1"
	sample.package="other"
	assert(not u.accept_manifest(sample))
	sample.package=u.PACKAGE
	sample.url="https://example.com/other.apk"
	u._completed(HTTPRequest.RESULT_SUCCESS,200,[],JSON.stringify(sample).to_utf8_buffer())
	assert(u.available and u.download_url()=="https://github.com/SheriocCode/TidalRush-Releases/releases/download/v1.6.1/TidalRush.apk")
	assert(u.caption().contains("1.6.1"))
	print("UPDATES PASS")
	quit()
