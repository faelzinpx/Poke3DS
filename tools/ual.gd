extends SceneTree
func _initialize():run.call_deferred()
func run():
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	var path=OS.get_cmdline_user_args()[0]
	assert(doc.append_from_file(path,state)==OK)
	var src=doc.generate_scene(state)
	root.add_child(src)
	var sk=src.find_children("*","Skeleton3D",true,false)[0]
	var ap=src.find_children("*","AnimationPlayer",true,false)[0]
	var target=load("res://world/avatar/avatar.tscn").instantiate()
	root.add_child(target)
	var dst=target.rig
	var names={"Hips":"hips","Spine":"spine.001","Chest":"spine.003","Head":"head","Neck":"neck","Clavicle":"shoulder","Arm":"upper_arm","Forearm":"forearm","Hand":"hand","Thigh":"thigh","Shin":"shin","Foot":"foot","Toe":"toe"}
	var lib=AnimationLibrary.new()
	for clip in ["Idle_Loop","Walk_Loop","Jog_Fwd_Loop","Sprint_Loop","Jump_Start","Jump_Loop","Jump_Land"]:
		if clip in ["Jog_Fwd_Loop","Sprint_Loop"]:
			lib.add_animation(clip,preload("res://tools/corrida.gd").build(dst,clip=="Sprint_Loop"))
			continue
		if clip=="Walk_Loop":
			lib.add_animation(clip,preload("res://tools/passo.gd").build(dst))
			continue
		var anim=Animation.new()
		anim.length=ap.get_animation(clip).length
		if clip.ends_with("Loop"):anim.loop_mode=Animation.LOOP_LINEAR
		var n=ceili(anim.length*30.)
		var tr=anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(tr,".:Hips")
		var tracks={}
		for i in range(1,dst.get_bone_count()):
			var bn=dst.get_bone_name(i)
			var name=bn.replace("_",".")
			var part=name.get_slice(".",0)
			var j=sk.find_bone("DEF-"+names[part]+name.substr(part.length()))
			assert(j>=0)
			var tid=anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(tid,".:"+bn)
			tracks[i]=[tid,j,part]
		ap.play(clip)
		for f in n+1:
			var time=anim.length*f/n
			ap.seek(minf(time,anim.length-.0001),true)
			sk.force_update_all_bone_transforms()
			var rotations=[Quaternion.IDENTITY]
			var source_hip=sk.find_bone("DEF-hips")
			var offset=sk.get_bone_global_pose(source_hip).origin-sk.get_bone_global_rest(source_hip).origin
			var hip=dst.get_bone_rest(1).origin+offset*Vector3(.8,.82,.22)
			dst.set_bone_pose_position(1,hip)
			for i in tracks:
				var j=tracks[i][1]
				var part=tracks[i][2]
				var parent=rotations[dst.get_bone_parent(i)]
				var rest=dst.get_bone_global_rest(i).basis.get_rotation_quaternion()
				var global_rot=sk.get_bone_global_pose(j).basis.get_rotation_quaternion()*sk.get_bone_global_rest(j).basis.get_rotation_quaternion().inverse()*rest
				var idle=clip=="Idle_Loop"
				if idle:
					var weight=.33 if part in ["Thigh","Shin","Foot","Toe"] else .42
					global_rot=rest.slerp(global_rot.normalized(),weight)
					var breath=sin(TAU*time/anim.length)
					if part=="Spine":
						global_rot=Quaternion(Vector3.BACK,.048)*Quaternion(Vector3.RIGHT,-.073+.012*breath)*global_rot
					if part=="Chest":
						global_rot=Quaternion(Vector3.BACK,-.065+.012*breath)*Quaternion(Vector3.RIGHT,.055+.014*breath)*global_rot
					if part=="Head":
						global_rot=Quaternion(Vector3.RIGHT,-.065+.015*breath)*Quaternion(Vector3.UP,.055*breath)*global_rot
				if part in ["Arm","Forearm"]:
					# Transport the swing without baking the source T-pose wrist roll.
					var side=1. if dst.get_bone_name(i).ends_with("L") else -1.
					var swing=sk.get_bone_global_pose(j).basis*sk.get_bone_global_rest(j).basis.inverse()
					var aim=(swing*Vector3.RIGHT*side).normalized()
					if idle:
						var bend=-.21 if part=="Arm" else .35
						aim=Vector3(side*(.265 if part=="Arm" else .035),-1.,bend+.085*side).normalized().slerp(aim,.18)
					else:
						aim.x=side*clampf(side*aim.x,.17 if part=="Arm" else -.035,.37)
					global_rot=Quaternion(rest*Vector3.UP,aim.normalized())*rest
				if part in ["Clavicle","Hand"]:
					global_rot=parent*dst.get_bone_rest(i).basis.get_rotation_quaternion()
				if part=="Hand" and clip in ["Jog_Fwd_Loop","Sprint_Loop"]:
					global_rot=Quaternion(Vector3.RIGHT,.09)*global_rot
				global_rot=global_rot.normalized()
				rotations.append(global_rot)
				var local=(parent.inverse()*global_rot).normalized()
				dst.set_bone_pose_rotation(i,local)
				anim.rotation_track_insert_key(tracks[i][0],time,local)
			dst.force_update_all_bone_transforms()
			var low=10.
			for side in [".L",".R"]:
				var foot=dst.get_bone_global_pose(dst.find_bone("Foot"+side))
				var delta=foot*dst.get_bone_global_rest(dst.find_bone("Foot"+side)).affine_inverse()
				for z in [-.048,.133]:
					low=minf(low,(delta*Vector3(dst.get_bone_global_rest(dst.find_bone("Foot"+side)).origin.x,0,z)).y)
			if not clip.begins_with("Jump"):hip.y-=low
			else:hip.y=clampf(hip.y,.69,.81)
			anim.position_track_insert_key(tr,time,hip)
		lib.add_animation(clip,anim)
		print(clip," ",anim.length)
	print(ResourceSaver.save(lib,"res://world/avatar/locomotion.res"))
	quit()






