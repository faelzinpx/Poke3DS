extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var source=load("res://world/avatar/avatar.tscn")
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=5.34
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
	for i in 18:
		var obj=source.instantiate()
		obj.roupa=i%17
		obj.cabelo=i%17
		root.add_child(obj)
		obj.position.x=(i%6-2.5)*1.38
		obj.position.y=(1-floori(i/6.))*1.73
		obj.rotation.y=[.4,-.75,1.32][i%3]
		var anim=AnimationPlayer.new()
		obj.rig.add_child(anim)
		anim.add_animation_library("",load("res://world/avatar/locomotion.res"))
		anim.play(["Idle_Loop","Idle_Loop","Walk_Loop","Jog_Fwd_Loop"][i%4])
		anim.seek(.07,true)
		anim.pause()
	for f in 5:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/world_design/vistas/1543.png")
	quit()



