extends Node3D

var snow=GPUParticles3D.new()

func _ready():
	var flake=QuadMesh.new()
	flake.size=Vector2(.038,.038)
	var material=ShaderMaterial.new()
	material.shader=preload("res://world/kanto/floco.gdshader")
	flake.material=material
	snow.draw_pass_1=flake
	snow.amount=1100
	snow.lifetime=6.
	snow.visibility_aabb=AABB(Vector3(-23,-19,-23),Vector3(46,38,46))
	snow.cast_shadow=0
	snow.local_coords=false
	var air=ParticleProcessMaterial.new()
	air.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	air.emission_box_extents=Vector3(13,2,13)
	air.gravity=Vector3(0,-.14,0)
	air.direction=Vector3(.31,-1,.09)
	air.spread=15.
	air.initial_velocity_min=1.65
	air.initial_velocity_max=2.6
	air.scale_min=.4
	air.scale_max=1.16
	snow.process_material=air
	snow.emitting=false
	add_child(snow)

func _process(_delta):
	var camera=get_viewport().get_camera_3d()
	if not camera:return
	var p=camera.global_position
	var forest=Vector2((p.x+253.)/390.,(p.z-1580.)/244.).length()
	var summit=Vector2(p.x+240.,p.z-2190.).length()
	snow.emitting=(forest<1. and p.y<61.) or (summit<346. and p.y>267. and p.y<565.)
	if snow.emitting:snow.global_position=p+Vector3(-2,6.5,0)
