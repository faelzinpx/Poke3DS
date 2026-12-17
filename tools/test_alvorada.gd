extends SceneTree
func _initialize():run.call_deferred()
func run():
	var world=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(world)
	var p=world.get_node("Jogador")
	for i in 12:await physics_frame
	p.set_physics_process(false)
	var route=JSON.parse_string(FileAccess.get_file_as_string("res://world/kanto/subida.json"))
	var space=world.get_world_3d().direct_space_state
	var steep=0.
	var bad=0
	var previous=Vector2(-207,1251)
	for q in route:
		var dest=Vector2(q[0],q[1])
		var steps=ceili(previous.distance_to(dest))
		for j in steps:
			var pt=previous.lerp(dest,float(j)/steps)
			var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(pt.x,690,pt.y),Vector3(pt.x,-10,pt.y)))
			if not hit or hit.position.y<1:
				bad+=1
				continue
			var angle=rad_to_deg(hit.normal.angle_to(Vector3.UP))
			if angle>steep:steep=angle
			if angle>46:
				if bad<6:print("steep ",hit.position," ",angle)
				bad+=1
		previous=dest
	print("bad ",bad," max ",steep)
	var views=[[Vector3(420,840,867),Vector3(-245,182,1970)],[Vector3(-220,95,1370),Vector3(-235,184,2020)],[Vector3(-179,23,1590),Vector3(-80,40,1660)],[Vector3(0,115,730),Vector3(-200,175,2030)],[Vector3(-215,570,2105),Vector3(-240,525,2190)]]
	views.append([Vector3(-202,44,1450),Vector3(-210,20,1575)])
	views.append([Vector3(-120,34,1560),Vector3(-252,52,1740)])
	for i in views.size():
		p.camera.look_at_from_position(views[i][0],views[i][1])
		for f in 16:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/world_design/vistas/%s.png"%(1650+i))
	p.set_physics_process(true)
	for index in [34,61,196,294]:
		var q=route[index]
		var next=route[index+1]
		p.yaw=atan2(q[0]-next[0],q[1]-next[1])
		p.pitch=-.09
		p.spawn_at(q[0],q[1])
		for f in 66:await physics_frame
		await RenderingServer.frame_post_draw
		print(index," ",p.position," ",p.grounded," fps ",Engine.get_frames_per_second())
		root.get_texture().get_image().save_png("res://docs/world_design/vistas/%s.png"%(1700+index))
	quit()


