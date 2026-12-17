extends SceneTree

func _initialize():
	review.call_deferred()

func review():
	var scene=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(scene)
	var cam=root.get_camera_3d()
	cam.capture=true
	cam.fov=48
	var crowns=[]
	var fruit=[]
	for child in scene.get_node("RotaDasPegadas").get_children():
		if child.name.begins_with("Florada") or child.name.begins_with("Pomar"): crowns.append(child)
		if child.name.begins_with("Frutos"): fruit.append(child)
	var sheet=Image.create(1500,900,false,Image.FORMAT_RGB8)
	var aligned=0
	for i in crowns.size():
		var tree=crowns[i]
		if tree.name.begins_with("Pomar"):
			for cluster in fruit:
				if cluster.global_transform.is_equal_approx(tree.global_transform):aligned+=1
		var box=tree.global_transform*tree.get_aabb()
		var target=box.get_center()
		cam.look_at_from_position(target+Vector3(.35,.47,1.12)*box.size.y,target)
		for frame in 12:await RenderingServer.frame_post_draw
		var pic=root.get_texture().get_image()
		pic.convert(Image.FORMAT_RGB8)
		pic.resize(300,300)
		sheet.blit_rect(pic,Rect2i(0,0,300,300),Vector2i(i%5*300,floori(i/5.)*300))
		if i==0 or i==6:root.get_texture().get_image().save_png("res://docs/world_design/vistas/arvore_%d.png"%i)
	print("Coroas ",crowns.size()," frutos alinhados ",aligned)
	sheet.save_png("res://docs/world_design/vistas/arvores_mapa.png")
	quit(0 if crowns.size()==15 and aligned==9 else 1)
