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
	var plaza=world.get_node("PracaTreinadores")
	assert(plaza.find_children("BancoTreinador*","MeshInstance3D",true,false).size()==11)
	var seat=plaza.get_child(1)
	var pos=seat.global_position+seat.global_basis.z*1.05
	p.spawn_at(pos.x,pos.z)
	p.yaw=seat.rotation.y+1.
	p.distance=3.2
	for f in 40:await physics_frame
	await shot(1511)
	p.yaw=0.
	p.distance=4.55
	p.spawn_at(0,692)
	p.test_axis=Vector2.UP
	p.test_speed=3.6
	for i in 4:
		for f in [15,74,65,56][i]:await physics_frame
		print("clinic ",p.position," ",p.arm," ",world.get_node("Cidade/CentroPokemon").abertura)
		await shot(1512+i)
	p.test_speed=0.
	for f in 45:await physics_frame
	await shot(1516)
	assert(p.global_position.z<681. and p.global_position.z>678.)
	p.test_speed=3.6
	p.test_axis=Vector2.DOWN
	for f in 160:await physics_frame
	print("exit ",p.position)
	assert(p.position.z>686.)
	quit()


