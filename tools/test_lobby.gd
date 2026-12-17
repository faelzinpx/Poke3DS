extends SceneTree
func _initialize():run.call_deferred()
func run():
	var world=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(world)
	var p=world.get_node("Jogador")
	for f in 15:await physics_frame
	p.spawn_at(0,692)
	p.yaw=0.
	for f in 60:await physics_frame
	var id=1520 if "before" in OS.get_cmdline_user_args() else 1530
	for stage in 4:
		p.test_axis=Vector2.DOWN if stage==3 else Vector2.UP
		p.test_speed=0. if stage==2 else 3.6
		var samples=[]
		var start=Time.get_ticks_usec()
		var last=start
		while Time.get_ticks_usec()-start<[1900000,2200000,1700000,4050000][stage]:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			if now-last>35000:print("slow ",(now-last)*.001," ",p.position," physics ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
			samples.append((now-last)*.001)
			last=now
		samples.sort()
		print(stage," fps ",snappedf(1000000.*samples.size()/(last-start),.1)," p95 ms ",samples[int(samples.size()*.95)]," max ",samples.back()," z ",p.position.z," arm ",p.arm," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		root.get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%(id+stage))
		await RenderingServer.frame_post_draw
	quit()

