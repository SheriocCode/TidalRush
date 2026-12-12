extends "res://src/gameplay/game.gd"

# Simulations must never change the player profile.
func persist():
	pass

func advance_to(d):
	for i in 5000:
		if s>=d or state!=State.RUNNING: break
		_physics_process(1.0/60)
		route_hint()

func scenario(d,l=0):
	start()
	s=d
	lane=l
	side=l*4
	while cursor<items.size() and items[cursor][0]<s: cursor+=1
