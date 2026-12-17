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
	await shot(1550)
	p.pitch=-.28
	p.distance=2.45
	for i in 3:
		p.yaw=[1.57,2.65,3.15][i]
		for f in 35:await physics_frame
		await shot(1551+i)
	quit()
