extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	var cam=root.get_camera_3d()
	cam.capture=true
	var before=OS.get_cmdline_user_args().has("antes")
	var counts={}
	var removed=0
	for child in scene.get_node("RotaDasPegadas").get_children():
		for token in ["PostoCampo","Comedouro","Ninho","Geodo","Astrolabio","Degraus"]:
			if token in child.name:removed+=1
	for item in scene.find_children("*","MultiMeshInstance3D",true,false):
		if "_Rock_Medium_" in item.name or "_Pebble_Round_" in item.name:
			var key=item.name.get_slice("_",0) if "_Rock_" in item.name else "Trilhas"
			counts[key]=counts.get(key,0)+item.multimesh.instance_count
	print("Objetos e corpos ",removed," pedras ",counts)
	for i in [24,25,26,27,50]:
		if i==50:cam.look_at_from_position(Vector3(365,80,-1270),Vector3(360,12,-1350))
		else:cam.visit(i)
		for frame in 18:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%((1100 if before else 1200)+i))
	quit(1 if not before and removed else 0)
