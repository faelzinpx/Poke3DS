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
	p.spawn_at(0,570)
	p.distance=2.78
	p.pitch=-.19
	p.yaw=1.57
	p.test_axis=Vector2.RIGHT
	for f in 45:await physics_frame
	await shot(1570)
	p.test_speed=1.65
	for f in 102:
		await physics_frame
		if f in [38,52,64,75]:
			print(p.position," ",p.anim.current_animation," ",p.grounded)
			await shot(1571+[38,52,64,75].find(f))
	quit()
