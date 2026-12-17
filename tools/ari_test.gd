extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var source=load("res://world/avatar/avatar.tscn")
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=1.88
	camera.position=Vector3(0,.82,5)
	var sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-32,25,0)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("d9e5ed")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.65
	root.world_3d.environment=env
	for i in 3:
		var obj=source.instantiate()
		root.add_child(obj)
		obj.position.x=i-1
		obj.rotation.y=[0.,-.55,.35][i]
		var sk=obj.find_children("*","Skeleton3D",true,false)[0]
		assert(sk.get_bone_count()==22 and sk.get_child_count()==92)
		obj.cabelo_curto=i==2
		obj.jaqueta=i!=2
		obj.bolsos=i!=2
		obj.aplicar()
		if i==1:obj.pose(true)
	for f in 10:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/world_design/vistas/ari.png")
	quit()
