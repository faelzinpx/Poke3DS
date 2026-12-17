extends SceneTree
func _initialize():run.call_deferred()
func run():
	var world=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(world)
	var player=world.get_node("Jogador")
	for i in 7:
		player.test_speed=[0.,1.65,3.6,6.6,6.6,0.,0.][i]
		player.test_axis=Vector2.UP if i else Vector2.ZERO
		if i==4:player.jump_buffer=.15
		if i==5:player.yaw=PI-.5
		if i==6:player.yaw=1.5
		for frame in [45,55,65,65,21,55,32][i]:await physics_frame
		await RenderingServer.frame_post_draw
		print(i," ",player.position," ",player.anim.current_animation," ",player.grounded," ",player.arm)
		root.get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%(1400+i))
	print("Trunks ",player.grove.get_shape_owners().size())
	for i in 2:
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_V
		Input.parse_input_event(key)
		for f in 6:await process_frame
		if i==0:world.get_node("ProvaAvatar").cycle(0,1)
	print("Wardrobe ",player.model.roupa," ",world.get_node("ProvaAvatar").saved.roupa)
	player.yaw=0
	player.spawn_at(0,536)
	player.test_speed=6.6
	for f in 108:await physics_frame
	player.test_speed=0.
	for f in 12:await physics_frame
	print("Gate ",player.position," ",player.arm)
	assert(player.position.z<531)
	player.spawn_at(3.8,690)
	player.yaw=PI
	for f in 32:await physics_frame
	print("Wall ",player.position," ",player.arm)
	quit()
