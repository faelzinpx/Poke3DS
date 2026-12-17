extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var region=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(region)
	var cam=root.get_camera_3d()
	cam.visit(7)
	for j in 25: await RenderingServer.frame_post_draw
	var start=Time.get_ticks_usec()
	for i in 180:
		cam.position+=Vector3(-.112,.009,-.183)
		await RenderingServer.frame_post_draw
	print("MOV FPS ",180000000./(Time.get_ticks_usec()-start))
	root.get_texture().get_image().save_png("res://docs/world_design/vistas/passagem.png")
	quit()
