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
	var previous=""
	var last=0.
	var worst=0.
	var rig=p.model.rig
	var foot=rig.find_bone("Foot.L")
	var rest=rig.get_bone_global_rest(foot)
	var count=0
	for speed in [1.65,3.6,6.6,3.6,1.65,0.]:
		p.test_speed=speed
		var past=-1.
		for f in 62:
			await physics_frame
			var clip=p.anim.current_animation
			var phase=p.anim.current_animation_position/p.anim.current_animation_length
			if previous!=clip:
				print(previous," ",snappedf(last,.001)," -> ",clip," ",snappedf(phase,.001))
			previous=clip
			last=phase
			if f>16 and speed>=3.6 and phase<(.20 if speed>5 else .31):
				var delta=rig.get_bone_global_pose(foot)*rest.affine_inverse()
				var toe=rig.to_global(delta*Vector3(rest.origin.x,0,.139))
				if past>0:worst=maxf(worst,absf(past-toe.z))
				past=toe.z
			else:past=-1.
		assert(p.anim.current_animation=={1.65:"Walk_Loop",3.6:"Jog_Fwd_Loop",6.6:"Sprint_Loop",0.:"Idle_Loop"}[speed])
		assert(worst<.002)
		print(speed," drift/frame ",worst," ",p.position)
		worst=0.
		await shot(1590+count)
		count+=1
	p.test_speed=3.6
	for f in 36:await physics_frame
	p.jump_buffer=.14
	for f in 112:await physics_frame
	print("land ",p.grounded," ",p.anim.current_animation)
	quit()

