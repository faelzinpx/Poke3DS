extends SceneTree
func _initialize():run.call_deferred()
func run():
	var w=load("res://world/kanto/main_world.tscn").instantiate()
	root.add_child(w)
	var p=w.get_node("Jogador")
	for i in 6:await physics_frame
	p.spawn_at(-207,1251)
	p.yaw=0
	p.test_speed=6.6
	var path=JSON.parse_string(FileAccess.get_file_as_string("res://world/kanto/subida.json"))
	for i in path.size():
		var q=path[i]
		var target=Vector2(q[0],q[1])
		for f in 300:
			var diff=target-Vector2(p.position.x,p.position.z)
			if diff.length()<.8:break
			p.test_axis=diff.normalized()
			await physics_frame
			if f==299:
				print("BLOCKED ",i," ",p.position," to ",target)
				quit(1)
				return
		if i%40==0:print(i," ",p.position)
	print("CUME ",p.position)
	quit()
