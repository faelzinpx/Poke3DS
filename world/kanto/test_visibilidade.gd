extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	var camera=root.get_camera_3d()
	var clinic=scene.get_node("Cidade/CentroPokemon")
	var original=camera.far
	var errors=0
	for step in [[685.1,695.,true],[685.1,675.,false],[679.,689.,false],[687.,690.,true],[710.,680.,true]]:
		camera.look_at_from_position(Vector3(0,10,step[0]),Vector3(0,10,step[1]))
		for j in 24: clinic._process(1./60.)
		var sees_world=camera.far==original
		if sees_world!=step[2]: errors+=1
		print(step," exterior ",sees_world," abertura ",clinic.abertura)
	quit(errors)


