extends CharacterBody3D

var model
var camera=Camera3D.new()
var anim=AnimationPlayer.new()
var body_mesh:MeshInstance3D
var grip_index:int
const GAITS={"Walk_Loop":1.65,"Jog_Fwd_Loop":3.6,"Sprint_Loop":6.6}
var yaw=0.
var pitch=-.125
var distance=4.55
var arm=4.55
var focus_y=0.
var grounded=false
var airborne=0.
var landing=0.
var jump_buffer=0.
var coyote=0.
var spawned=false
var free_mode=false
var testing=false
var test_axis=Vector2.ZERO
var test_speed=0.
var trunks={}
var last_cell=Vector2i(999,999)
var grove=StaticBody3D.new()
var probe=PhysicsShapeQueryParameters3D.new()
@onready var wardrobe=get_parent().get_node("ProvaAvatar")
@onready var spectator=get_parent().get_node("Explorar")

func _ready():
	var args=OS.get_cmdline_user_args()
	if not args.is_empty() and not args.has("jogar") and not args.has("playtest"):
		set_physics_process(false)
		set_process_input(false)
		return
	testing=args.has("playtest")
	spectator.set_process(false)
	spectator.set_process_unhandled_input(false)
	model=load("res://world/avatar/avatar.tscn").instantiate()
	add_child(model)
	sync_look()
	model.rotation.y=PI
	index_trunks()
	for mesh in model.rig.get_children():mesh.layers=3
	var collider=CollisionShape3D.new()
	var capsule=CapsuleShape3D.new()
	capsule.radius=.29
	capsule.height=1.61
	collider.shape=capsule
	collider.position.y=.81
	add_child(collider)
	floor_snap_length=.38
	floor_max_angle=deg_to_rad(47)
	floor_constant_speed=true
	body_mesh=model.rig.get_node("Corpo")
	grip_index=body_mesh.find_blend_shape_by_name("Grip")
	model.rig.add_child(anim)
	anim.add_animation_library("",preload("res://world/avatar/locomotion.res"))
	anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	anim.play("Idle_Loop")
	add_child(camera)
	camera.top_level=true
	camera.set_meta("follow_target",self)
	camera.fov=53
	camera.near=.045
	camera.make_current()
	probe.shape=SphereShape3D.new()
	probe.shape.radius=.19
	probe.exclude=[get_rid()]
	if not testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	camera.global_position=Vector3(0,10,574.55)

func sync_look():
	for key in wardrobe.saved:model.set(key,wardrobe.saved[key])
	model.aplicar()

func spawn_at(x,z):
	var hit=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,720,z),Vector3(x,-50,z),1,[get_rid()]))
	if hit.is_empty():return
	global_position=hit.position+Vector3.UP*.04
	velocity=Vector3.ZERO
	focus_y=global_position.y+1.27
	spawned=true
	follow(.016)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_V:
			call_deferred("toggle_wardrobe")
			return
		if is_instance_valid(wardrobe.panel):return
		if e.keycode==KEY_F:
			free_mode=not free_mode
			spectator.set_process(free_mode)
			spectator.set_process_unhandled_input(free_mode)
			if free_mode:
				spectator.global_transform=camera.global_transform
				spectator.make_current()
			else:camera.make_current()
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if free_mode else Input.MOUSE_MODE_CAPTURED
		if free_mode:return
		if e.keycode==KEY_ESCAPE:
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		if e.keycode==KEY_SPACE:jump_buffer=.15
	if free_mode or is_instance_valid(wardrobe.panel):return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(2.15,distance-.44)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(7.8,distance+.44)
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw-=e.relative.x*.003
		pitch=clampf(pitch-e.relative.y*.003,-1.15,.39)

func toggle_wardrobe():
	var opened=is_instance_valid(wardrobe.panel)
	if not opened:sync_look()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if opened or free_mode else Input.MOUSE_MODE_CAPTURED

func follow(dt):
	var rise=global_position.y+lerpf(.91,1.36,smoothstep(2.15,4.55,distance))
	focus_y=lerpf(focus_y,rise,1.-exp(-dt*13.))
	var pivot=Vector3(position.x,focus_y,position.z)
	var basis_cam=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)
	probe.transform=Transform3D(Basis.IDENTITY,pivot)
	probe.motion=basis_cam.z*distance
	var safe=get_world_3d().direct_space_state.cast_motion(probe)[0]*distance
	arm=minf(safe,lerpf(arm,distance,1.-exp(-dt*8.)))
	# Pull the focus down and widen the view when backing into a wall.
	var close=1.-smoothstep(.78,1.94,arm)
	camera.fov=lerpf(camera.fov,lerpf(57. if velocity.length()>5. else 53.,85.,close),1.-exp(-dt*12.))
	camera.global_transform=Transform3D(basis_cam,pivot+basis_cam.z*maxf(.07,arm)-Vector3.UP*.06*close)
	model.visible=arm>.55

func _physics_process(dt):
	if not spawned:
		spawn_at(0,570)
		if not spawned:return
	if free_mode or is_instance_valid(wardrobe.panel):return
	var axis=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	var speed=6.6 if Input.is_key_pressed(KEY_SHIFT) else 1.65 if Input.is_key_pressed(KEY_CTRL) else 3.6
	if testing:
		axis=test_axis
		speed=test_speed
	elif Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:axis=Vector2.ZERO
	var dir=Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)
	var flat=Vector3(velocity.x,0,velocity.z).move_toward(dir*speed,dt*(25. if grounded else 12.))
	velocity.x=flat.x
	velocity.z=flat.z
	if dir.length_squared()>.01 and speed>0.:
		model.rotation.y=lerp_angle(model.rotation.y,atan2(dir.x,dir.z),1.-exp(-dt*17.))
	velocity.y=maxf(-38.,velocity.y-21.*dt)
	coyote=.12 if grounded else coyote-dt
	if jump_buffer>0 and coyote>0:
		velocity.y=7.1
		coyote=0.
		jump_buffer=0.
	jump_buffer-=dt
	nearby_trunks()
	move_and_slide()
	grounded=is_on_floor()
	if grounded:
		if airborne>.18:landing=.15
		airborne=0.
	else:airborne+=dt
	landing-=dt
	var travel=get_position_delta()
	var v=Vector2(travel.x,travel.z).length()/dt
	var clip="Idle_Loop" if v<.16 else "Walk_Loop" if v<2.44 else "Jog_Fwd_Loop" if v<4.96 else "Sprint_Loop"
	if not grounded and airborne>.025:clip="Jump_Start" if velocity.y>4 else "Jump_Loop"
	elif landing>0:clip="Jump_Land"
	# Keep the same supporting leg when changing speed. Advance on physics ticks
	# so moving into a wall does not keep playing a full-speed stride.
	var old=anim.current_animation
	if old!=clip:
		var switch_gait=GAITS.has(old) and GAITS.has(clip)
		var phase=anim.current_animation_position/anim.current_animation_length if switch_gait else 0.
		anim.play(clip,.115 if switch_gait else (.075 if clip.begins_with("Jump") else .14))
		if switch_gait:anim.seek(phase*anim.current_animation_length,false)
	anim.speed_scale=clampf(v/GAITS[clip],.35,1.48) if GAITS.has(clip) else 1.
	anim.advance(dt)
	var grip_target=.94 if clip=="Sprint_Loop" else (.79 if clip=="Jog_Fwd_Loop" else 0.)
	body_mesh.set_blend_shape_value(grip_index,move_toward(body_mesh.get_blend_shape_value(grip_index),grip_target,dt*6.))

	if position.y< -4:spawn_at(0,570)
	follow(dt)

# Group trunk positions once. Only the surrounding cells own physics shapes.
func cell(p:Vector3):
	return Vector2i(floori(p.x/16.),floori(p.z/16.))

func trunk(p:Vector3,r:float):
	var key=cell(p)
	if not trunks.has(key):trunks[key]=[]
	trunks[key].append(Vector4(p.x,p.y,p.z,r))

func index_trunks():
	add_child(grove)
	grove.top_level=true
	grove.global_transform=Transform3D.IDENTITY
	for item in get_parent().find_children("*","MultiMeshInstance3D",true,false):
		if not ("Tree" in item.name or "Pine" in item.name) or "LOD" in item.name:continue
		var mm=item.multimesh
		for i in mm.instance_count:
			var t=item.global_transform*mm.get_instance_transform(i)
			trunk(t.origin,clampf(.24*t.basis.x.length(),.17,.58))
	for item in get_parent().get_node("RotaDasPegadas").get_children():
		if item.name.begins_with("Pomar") or item.name.begins_with("Florada"):
			trunk(item.global_position,.47*item.scale.x)

func nearby_trunks():
	var current=cell(position)
	if current==last_cell:return
	last_cell=current
	for id in grove.get_shape_owners():grove.remove_shape_owner(id)
	for x in range(-1,2):
		for z in range(-1,2):
			for p in trunks.get(current+Vector2i(x,z),[]):
				var shape=CylinderShape3D.new()
				shape.radius=p.w
				shape.height=4.
				var owner_id=grove.create_shape_owner(grove)
				grove.shape_owner_set_transform(owner_id,Transform3D(Basis.IDENTITY,Vector3(p.x,p.y+1.85,p.z)))
				grove.shape_owner_add_shape(owner_id,shape)






