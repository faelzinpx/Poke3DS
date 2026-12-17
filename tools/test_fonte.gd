extends SceneTree
func _initialize():run.call_deferred()
func shot(i):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%i)
func run():
	var world=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(world)
	var p=world.get_node("Jogador")
	for f in 12:await physics_frame
	p.spawn_at(0,719)
	p.test_speed=0.
	for f in 30:await physics_frame
	p.set_physics_process(false)
	var c=p.camera
	var center=Vector3(0,8,710)
	for j in 75:await process_frame
	for i in 4:
		c.look_at_from_position(center+[Vector3(8,15,16),Vector3(4,3,13),Vector3(-5,2.2,7.8),Vector3(-5,2.2,7.8)][i],center+Vector3.UP*[1.,2.,1.65,1.65][i])
		for f in 36:await process_frame
		await shot(1610+i)
		print(i," fps ",Engine.get_frames_per_second())
	quit()

