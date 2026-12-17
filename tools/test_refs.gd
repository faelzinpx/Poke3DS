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
	for i in 2:
		var obj=source.instantiate()
		obj.roupa=11
		obj.cabelo=6
		root.add_child(obj)
		obj.position.x=(i-1.5)*.79
		obj.rotation.y=[0.,1.57,-1.17,.75][i]
		var anim=AnimationPlayer.new()
		obj.rig.add_child(anim)
		anim.add_animation_library("",load("res://world/avatar/locomotion.res"))
		anim.play(["Idle_Loop","Idle_Loop","Walk_Loop","Jog_Fwd_Loop"][i])
		anim.seek(.07,true)
		anim.pause()
	for f in 5:await RenderingServer.frame_post_draw
	var sheet=root.get_texture().get_image()
	for file in ["codex-clipboard-e5b4c283-7d1a-4d78-9551-f34282c273f2.png","ari_ref.jpg"]:
		var ref=Image.load_from_file(OS.get_environment("TEMP")+"/"+file)
		if file=="ari_ref.jpg":ref=ref.get_region(Rect2i(240,0,190,405))
		ref.resize(240,roundi(240.*ref.get_height()/ref.get_width()),Image.INTERPOLATE_LANCZOS)
		ref.convert(sheet.get_format())
		sheet.blit_rect(ref,Rect2i(Vector2i.ZERO,ref.get_size()),Vector2(720 if file=="ari_ref.jpg" else 480,10))
	sheet.save_png("res://docs/world_design/vistas/1561.png")
	quit()






