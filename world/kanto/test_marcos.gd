extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	var grupo=scene.get_node("RotaDasPegadas")
	var sail=grupo.get_node("Velas")
	var original=sail.transform.basis
	for frame in 6: await physics_frame
	var rotor_basis=sail.transform.basis
	for j in 360:
		sail._process(TAU/(360.*.31))
		assert(sail.basis.z.is_equal_approx(rotor_basis.z))
	assert(sail.basis.is_equal_approx(rotor_basis))
	print("Volta completa com eixo fixo")
	var space=scene.get_world_3d().direct_space_state
	var blocks=0
	for gate in [532,862]:
		for x in range(-2,3):
			for y in [8.2,9.,10.]:
				var ray=PhysicsRayQueryParameters3D.create(Vector3(x,y,gate-4),Vector3(x,y,gate+4))
				if not space.intersect_ray(ray).is_empty(): blocks+=1
	print("Passagens obstruidas ",blocks," velas em movimento ",not original.is_equal_approx(sail.transform.basis))
	print("Modelos ",grupo.find_children("*","MeshInstance3D",true,false).size()," corpos ",grupo.find_children("*","StaticBody3D",true,false).size())
	quit()
