extends RefCounted

# Local +Z is forward. Lock the stance foot against 1.65 m/s world travel.
const PERIOD=.76
const STRIDE=PERIOD*1.65/1.04
static func rot(x,y,z):
	return Quaternion.from_euler(Vector3(x,y,z))

static func build(sk:Skeleton3D):
	var anim=Animation.new()
	anim.length=PERIOD
	anim.loop_mode=Animation.LOOP_LINEAR
	var ids={}
	for i in range(1,sk.get_bone_count()):
		var t=anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(t,".:"+sk.get_bone_name(i))
		ids[i]=t
	var tr=anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(tr,".:Hips")
	for frame in 49:
		var u=frame/48.
		var a=TAU*u
		var sway=sin(a-.15)
		var twist=cos(a)
		var hips=Vector3(.021*sway,.753-.020*cos(2.*a-.37),0.)
		anim.position_track_insert_key(tr,u*PERIOD,hips)
		var pelvis=rot(.02,-.113*twist,-.046*sway)
		var pose={"Hips":pelvis,"Spine":rot(.022,.018*twist,.03*sway),"Chest":rot(.092+.016*cos(2*a),.132*twist,.055*sway),"Neck":rot(.066,.05*twist,.025*sway),"Head":rot(-.028+.012*cos(2*a-.5),.036*twist,.018*sway)}
		for side in [1.,-1.]:
			var suffix=".L" if side>0 else ".R"
			var phase=fposmod(u+(.5 if side<0 else 0.),1.)
			var swing=clampf((phase-.53)/.47,0.,1.)
			var lift=sin(PI*swing)
			var pitch=.37*exp(-pow((phase-.58)/.119,2.))-.155*cos(TAU*phase)*pow(maxf(cos(TAU*phase),0.),6.)
			var z=STRIDE*(.244-phase+smoothstep(0.,1.,swing))
			var sole=Vector3(0,-.09,.139 if pitch>0 else -.056)
			var ankle=Vector3(.091*side,-(rot(pitch,0,0)*sole).y+.046*lift*lift,z+.09*sin(pitch))
			var root=hips+pelvis*Vector3(.07*side,.02,0)
			solve_leg(pose,suffix,side,root,ankle,pitch)
			var sweep=side*cos(a-.23)
			pose["Clavicle"+suffix]=pose.Chest
			pose["Arm"+suffix]=rot(.14+.36*sweep,0,.036*side)
			pose["Forearm"+suffix]=rot(-.205+.33*sweep-.056*side*sin(a),0,-.128*side)
			pose["Hand"+suffix]=rot(-.19+.328*sweep,.15*side,.025*side)
		var globals=[Quaternion.IDENTITY]
		for i in ids:
			var name=sk.get_bone_name(i).replace("_",".")
			var q=(pose[name]*sk.get_bone_global_rest(i).basis.get_rotation_quaternion()).normalized()
			globals.append(q)
			var local=globals[sk.get_bone_parent(i)].inverse()*q
			anim.rotation_track_insert_key(ids[i],u*PERIOD,local.normalized())
	return anim


static func solve_leg(pose,suffix,side,root,ankle,pitch):
	var delta=ankle-root
	var axis=delta.normalized()
	var reach=minf(delta.length(),.7109)
	var upper=sqrt(.33*.33+.0005)
	var lower=sqrt(.38*.38+.0005)
	var along=(upper*upper-lower*lower+reach*reach)/(2.*reach)
	var pole=Vector3(side*.085,0,1).slide(axis).normalized()
	var knee=root+axis*along+pole*sqrt(maxf(0.,upper*upper-along*along))
	pose["Thigh"+suffix]=Quaternion(Vector3(.02*side,-.33,.01).normalized(),(knee-root).normalized())
	pose["Shin"+suffix]=Quaternion(Vector3(.02*side,-.38,-.01).normalized(),(ankle-knee).normalized())
	pose["Foot"+suffix]=rot(pitch,.055*side,0)
	pose["Toe"+suffix]=rot(minf(.12,pitch),.055*side,0)

