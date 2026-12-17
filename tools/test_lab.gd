extends SceneTree
func _initialize():run.call_deferred()
var lab
var p
func shot(id):
	await RenderingServer.frame_post_draw
	print(id," ",lab.to_local(p.position)," grounded ",p.grounded," arm ",p.arm)
	root.get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%id)
func go(target,id):
	for f in 300:
		var pos=lab.to_local(p.position)
		var diff=target-Vector2(pos.x,pos.z)
		if diff.length()<.1:break
		p.test_speed=minf(3.6,diff.length()*5.)
		p.test_axis=diff.normalized().rotated(p.yaw-lab.rotation.y)
		await physics_frame
	p.test_speed=0.
	for i in 16:await physics_frame
	await shot(id)
func run():
	var world=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(world)
	lab=world.get_node("Cidade/LaboratorioCampo_2")
	p=world.get_node("Jogador")
	for f in 20:await physics_frame
	var start=lab.to_global(Vector3(0,0,12))
	p.spawn_at(start.x,start.z)
	p.yaw=lab.rotation.y
	p.distance=7.
	p.pitch=.19
	for i in 42:await physics_frame
	p.set_physics_process(false)
	p.camera.look_at_from_position(lab.to_global(Vector3(-7,7,22)),lab.to_global(Vector3(0,4.8,0)))
	await shot(1620)
	p.set_physics_process(true)
	p.pitch=-.14
	p.distance=3.05
	await go(Vector2(0,1.32),1621)
	await go(Vector2(0,4.56),1622)
	p.set_physics_process(false)
	p.camera.look_at_from_position(lab.to_global(Vector3(-2.84,2.5,5.31)),lab.to_global(Vector3(.3,1.24,0)))
	await shot(1633)
	p.set_physics_process(true)
	await go(Vector2(6,4.56),1623)
	await go(Vector2(6,-4.25),1624)
	await go(Vector2(3.54,-4.25),1625)
	assert(lab.to_local(p.position).y>4.)
	p.yaw+=PI
	await go(Vector2(3.54,0),1626)
	p.yaw=lab.rotation.y+PI*.5
	await go(Vector2(3.54,2.53),1627)
	p.yaw=lab.rotation.y
	p.set_physics_process(false)
	p.camera.look_at_from_position(lab.to_global(Vector3(-2.62,6.73,5.21)),lab.to_global(Vector3(0,5.37,0)))
	await shot(1634)
	p.set_physics_process(true)
	await go(Vector2(3.54,-4.23),1628)
	await go(Vector2(6,-4.23),1629)
	p.yaw+=PI
	await go(Vector2(6,4.38),1630)
	await go(Vector2(0,4.38),1631)
	await go(Vector2(0,10),1632)
	assert(lab.to_local(p.position).z>9.)
	quit()



