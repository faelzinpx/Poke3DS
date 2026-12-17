extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	var camera=root.get_camera_3d()
	camera.capture=true
	var meadow=scene.get_node("Clima").meadow
	var sectors={}
	for i in 16:
		var a=TAU*i/16.
		camera.look_at_from_position(Vector3(-23,10,472),Vector3(-23+cos(a)*10,9,472+sin(a)*10))
		for j in 10: await RenderingServer.frame_post_draw
		sectors[meadow.last_sector]=true
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/pomar-volta-%d.png"%i)
	camera.visit(44)
	for j in 3: await RenderingServer.frame_post_draw
	var restored=meadow.nodes[0].multimesh==meadow.full[0] and meadow.nodes[1].multimesh==meadow.full[1]
	print("Setores ",sectors," grade externa restaurada ",restored)
	quit(0 if sectors.size()==8 and restored else 1)
