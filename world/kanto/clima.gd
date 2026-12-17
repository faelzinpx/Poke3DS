extends Node

func noise_map(seed_value:int,frequency:float,normal:bool):
	var noise=FastNoiseLite.new()
	noise.seed=seed_value
	noise.frequency=frequency
	noise.fractal_octaves=4
	var tex=NoiseTexture2D.new()
	tex.width=256
	tex.height=256
	tex.seamless=true
	tex.as_normal_map=normal
	tex.bump_strength=4.
	tex.noise=noise
	return tex

var far_sea=ShaderMaterial.new()
var water=ShaderMaterial.new()
var sectors:Array[MeshInstance3D]=[]
var last_pos=Vector3.INF

var skyline=preload("res://world/kanto/horizonte.gd").new()
var meadow=preload("res://world/kanto/pomar_relva.gd").new()
func _ready():
	meadow.setup(get_parent())
	add_child(skyline)
	skyline.visible=false
	if not original_view: get_viewport().mesh_lod_threshold=1.65
	var env=get_parent().get_node("Atmosfera").environment
	env.sky=Sky.new()
	env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	env.sky.radiance_size=Sky.RADIANCE_SIZE_128
	env.sky.sky_material=preload("res://world/kanto/dia.tres")
	far_sea.shader=preload("res://world/kanto/mar_distante.gdshader")
	water.shader=preload("res://world/kanto/ondas.gdshader")
	water.set_shader_parameter("normalmap_a",noise_map(43,.032,true))
	water.set_shader_parameter("normalmap_b",noise_map(65,.054,true))
	water.set_shader_parameter("foam_texture",noise_map(84,.047,false))
	var shelf=FileAccess.get_file_as_bytes("res://world/kanto/enseada.bin").to_float32_array()
	for tile in get_parent().get_node("Mar").get_children():
		if tile is MeshInstance3D and tile.material_override is ShaderMaterial and tile.material_override.shader==preload("res://world/kanto/sea.gdshader"):
			# A malha de horizonte fica abaixo do vale mais fundo das ondas.
			if tile.position.y<-.1:
				tile.position.y=-.65
				tile.mesh=horizon_mesh()
				tile.material_override=far_sea
			else:
				if tile.name in ["Setor_-200_200","Setor_-100_200","Setor_0_200"]:
					join_coast(tile,shelf)
				sectors.append(tile)
				tile.material_override=water
	for tile in get_parent().get_node("SerraAlvorada").get_children():
		if tile.name.begins_with("Costa_"):
			sectors.append(tile)
			tile.material_override=water
	for tile in get_parent().get_node("Terreno").get_children():
		if tile is MeshInstance3D: tile.lod_bias=.57
	for group in ["Cidade","PracaTreinadores","MonteRocha"]:
		for item in get_parent().get_node(group).find_children("*","MeshInstance3D",true,false):
			if not item.mesh: continue
			var span=item.get_aabb().size.length()
			if item.name=="Recepcao" or item.get_parent().name=="Recepcao":
				item.visibility_range_end=110.
			elif span<5. and item.visibility_range_end==0.:
				item.visibility_range_end=maxf(160.,span*290.)
	for sector in sectors: sector.lod_bias=.66
	var sun=get_parent().get_node("Sol")
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1=.24
	optimize_trees()
	RenderingServer.directional_shadow_atlas_set_size(2048,true)
	_process(0.)

var sky_time=0.0
var original_view=OS.get_cmdline_user_args().has("original")
@onready var atmosphere:Environment=get_parent().get_node("Atmosfera").environment

func update_haze(camera:Camera3D):
	# Preserve aerial views and expand the frustum smoothly above the hills.
	var h=maxf(camera.global_position.y-65.,0.)
	var aerial=smoothstep(0.,850.,h)
	var reach=minf(11500.,1070.+h*4.3)
	camera.far=reach+55.
	if not OS.get_cmdline_user_args().has("sem_serras"): skyline.set_range(reach)
	atmosphere.fog_mode=Environment.FOG_MODE_DEPTH
	atmosphere.fog_light_color=Color(.56,.825,.98)
	atmosphere.fog_sky_affect=.12
	atmosphere.fog_density=1.-.65*smoothstep(6200.,11200.,reach)
	atmosphere.fog_depth_begin=42.+h*.9
	atmosphere.fog_depth_end=reach
	atmosphere.fog_depth_curve=1.12+aerial*.48

func _process(dt):
	sky_time+=dt
	RenderingServer.global_shader_parameter_set("kanto_sky_time",sky_time)
	var camera=get_viewport().get_camera_3d()
	if not camera: return
	meadow.update(camera)
	var p=camera.global_position
	if p.distance_squared_to(last_pos)<16.: return
	last_pos=p
	if not original_view: update_haze(camera)
	for tile in sectors:
		var bounds=tile.get_aabb()
		var nearest=p.clamp(bounds.position,bounds.end)
		var cutoff=145. if tile.material_override==far_sea else 170.
		var mat=far_sea if p.distance_to(nearest)>cutoff else water
		if tile.material_override!=mat: tile.material_override=mat


# Keep the opaque horizon outside the mapped rectangle. The central
# opening allows the transparent shore to sample the real seabed.
func horizon_mesh():
	var mesh=ArrayMesh.new()
	var v=PackedVector3Array()
	var uv=PackedVector2Array()
	var idx=PackedInt32Array()
	for rect in [Vector4(-6500,-6500,6500,-2960),Vector4(-6500,1460,6500,6500),Vector4(-6500,-2960,-1960,1460),Vector4(1960,-2960,6500,1460)]:
		var k=v.size()
		for point in [Vector2(rect.x,rect.y),Vector2(rect.z,rect.y),Vector2(rect.x,rect.w),Vector2(rect.z,rect.w)]:
			v.append(Vector3(point.x,0,point.y))
			uv.append(Vector2(25,0))
		idx.append_array(PackedInt32Array([k,k+1,k+2,k+1,k+3,k+2]))
	var normals=PackedVector3Array()
	normals.resize(v.size())
	normals.fill(Vector3.UP)
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=v
	a[Mesh.ARRAY_NORMAL]=normals
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_INDEX]=idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return mesh


func optimize_trees():
	var processed={}
	var crown_scene=load("res://world/kanto/PomarCopa.glb").instantiate()
	var crown=crown_scene.find_children("*","MeshInstance3D",true,false)[0].mesh
	crown_scene.free()
	var configured=false
	for item in get_parent().get_node("RotaDasPegadas").get_children():
		if not item is MeshInstance3D: continue
		if not (item.name.begins_with("Pomar") or item.name.begins_with("Florada")): continue
		var mesh=item.mesh
		if item.name.begins_with("Pomar") and crown.get_surface_count()==mesh.get_surface_count():
			if not configured:
				for i in mesh.get_surface_count():
					crown.surface_set_material(i,mesh.surface_get_material(i))
				configured=true
			item.mesh=crown
			mesh=crown
		if processed.has(mesh): continue
		processed[mesh]=true
		for slot in mesh.get_surface_count():
			var mat=mesh.surface_get_material(slot)
			if mat is StandardMaterial3D and mat.resource_name.begins_with("Bark_NormalTree"):
				var opaque=mat.duplicate()
				opaque.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED
				mesh.surface_set_material(slot,opaque)


func join_coast(tile,shelf):
	var a=tile.mesh.surface_get_arrays(0)
	var v=a[Mesh.ARRAY_VERTEX]
	var uv=a[Mesh.ARRAY_TEX_UV]
	for k in v.size():
		var i=roundi((v[k].x+960.)/5.)
		var j=roundi((v[k].z-1250.)/5.)
		if i<0 or i>288 or j<0 or j>50:continue
		var d=shelf[j*289+i]
		var f=smoothstep(0.,8.,j)*smoothstep(0.,10.,mini(i,288-i))
		uv[k].x=lerpf(uv[k].x,minf(d,uv[k].x+15.*smoothstep(4.,10.,uv[k].x)),f)
	a[Mesh.ARRAY_TEX_UV]=uv
	var patched=ArrayMesh.new()
	patched.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	tile.mesh=patched
