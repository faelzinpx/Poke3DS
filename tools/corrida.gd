extends RefCounted
const Walk=preload("res://tools/passo.gd")

static func rot(x,y,z):
	return Quaternion.from_euler(Vector3(x,y,z))

# Hermite swing with backward velocity at touchdown and lift-off.
static func arc(p,q,v,w,t):
	return lerpf(p,q,t*t*(3.-2.*t))+t*(1.-t)*((1.-t)*v-t*w)

static func build(sk:Skeleton3D,sprint:bool):
	var anim=Animation.new()
	var period=.54 if sprint else .64
	var stance=.20 if sprint else .31
	var stride=period*(6.6 if sprint else 3.6)/1.04
	var lean=.395 if sprint else .22
	anim.length=period
	anim.loop_mode=Animation.LOOP_LINEAR
	var ids={}
	for i in range(1,sk.get_bone_count()):
		var t=anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(t,".:"+sk.get_bone_name(i))
		ids[i]=t
	var tr=anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(tr,".:Hips")
	for frame in 97:
		var u=frame/96.
		var a=TAU*u
		var sway=sin(a+.43)
		var twist=cos(a+.48)
		var compress=cos(2.*(a-stance*PI*.88))
		var hips=Vector3(.016*sway,(.724 if sprint else .731)-(.043 if sprint else .037)*compress,0.)
		anim.position_track_insert_key(tr,u*period,hips)
		var pelvis=rot(.055,-(.226 if sprint else .165)*twist,-.066*sway)
		var pose={"Hips":pelvis,"Spine":rot(lean*.71,.032*twist,.025*sway),"Chest":rot(lean+.024*compress,(.286 if sprint else .213)*twist,.083*sway),"Neck":rot(lean*.74,.083*twist,.04*sway),"Head":rot(.035+.018*sin(2.*a),.045*twist,.021*sway)}
		for side in [1.,-1.]:
			var suffix=".L" if side>0 else ".R"
			var phase=fposmod(u+(.5 if side<0 else 0.),1.)
			var t=clampf((phase-stance)/(1.-stance),0.,1.)
			var front=.277 if sprint else .264
			var z=front-stride*phase
			var pitch=.57*smoothstep(stance*.41,stance,phase)
			var lift=0.
			if t>0.:
				var v=-stride*(1.-stance)
				var back=-.533 if sprint else -.487
				var split=.286
				if t<split:
					z=arc(front-stride*stance,back,v*split,0.,t/split)
				else:
					z=arc(back,front,0.,v*(1.-split),(t-split)/(1.-split))
				pitch=.57+.57*smoothstep(0.,.26,t)-1.14*smoothstep(.32,.925,t)
				lift=(.299 if sprint else .215)*pow(sin(PI*t),2.)*(1.+.42*cos(PI*t))
			# Rotate about the toe, including the horizontal offset of the sole.
			var sole=rot(pitch,.055*side,0)*Vector3(0,-.09,.139)
			var ankle=Vector3(.087*side,-sole.y+lift,z+.139-sole.z)
			var root=hips+pelvis*Vector3(.07*side,.02,0)
			Walk.solve_leg(pose,suffix,side,root,ankle,pitch)
			pose["Toe"+suffix]=pose["Foot"+suffix]
			var swing=side*cos(a+.49)
			var delay=side*cos(a+.19)
			var upper=.49+(.94 if sprint else .76)*swing
			var fore=-1.07+(.81 if sprint else .67)*delay
			pose["Clavicle"+suffix]=pose.Chest
			pose["Arm"+suffix]=rot(upper,0,side*(.099+.068*swing))
			pose["Forearm"+suffix]=rot(fore,-side*(.21-.114*delay),-.154*side)
			pose["Hand"+suffix]=rot(fore-.028+.074*side*sin(a),-.22*side,-.11*side)*Quaternion(Vector3.UP,-.78*side)
		var globals=[Quaternion.IDENTITY]
		for i in ids:
			var name=sk.get_bone_name(i).replace("_",".")
			var q=(pose[name]*sk.get_bone_global_rest(i).basis.get_rotation_quaternion()).normalized()
			globals.append(q)
			var local=globals[sk.get_bone_parent(i)].inverse()*q
			anim.rotation_track_insert_key(ids[i],u*period,local.normalized())
	return anim


