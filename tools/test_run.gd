extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var source=load("res://world/avatar/avatar.tscn")
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.24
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
	var sprint=OS.get_cmdline_user_args().has("sprint")
	var clip="Sprint_Loop" if sprint else "Jog_Fwd_Loop"
	var period=load("res://world/avatar/locomotion.res").get_animation(clip).length
	var speed=6.6 if sprint else 3.6
	for i in 4:
		var obj=source.instantiate()
		obj.roupa=11
		obj.cabelo=6
		root.add_child(obj)
		var body=obj.rig.get_node("Corpo")
		body.set_blend_shape_value(body.find_blend_shape_by_name("Grip"),.94 if sprint else .79)
		obj.position.x=(i-1.5)*.99
		obj.rotation.y=1.57
		var anim=AnimationPlayer.new()
		obj.rig.add_child(anim)
		anim.add_animation_library("",load("res://world/avatar/locomotion.res"))
		anim.play(clip)
		anim.seek(i*period*.125,true)
		anim.pause()
		if i==0:
			var last=0.
			var error=0.
			var floor_min=10.
			var floor_max=-10.
			for j in 96:
				anim.play(clip)
				anim.seek(period*j/96.,true)
				obj.rig.force_update_all_bone_transforms()
				var low=10.
				for side in [".L",".R"]:
					var id=obj.rig.find_bone("Foot"+side)
					var rest=obj.rig.get_bone_global_rest(id)
					var trans=obj.rig.get_bone_global_pose(id)*rest.affine_inverse()
					for z in [-.056,.139]:
						var point=trans*Vector3(rest.origin.x,0,z)
						low=minf(low,point.y)
						if side==".L" and z>0 and j<=(18 if sprint else 29):
							var travel=point.z*1.04+speed*period*j/96.
							if j==1:last=travel
							if j>=1:error=maxf(error,absf(travel-last))
				floor_min=minf(low,floor_min)
				floor_max=maxf(low,floor_max)
			print("floor ",floor_min," .. ",floor_max," drift ",error)
			anim.seek(0.,true)
			anim.pause()
	for f in 5:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/world_design/vistas/%d.png"%(1585 if sprint else 1584))
	quit()









