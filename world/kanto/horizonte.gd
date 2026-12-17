extends MeshInstance3D

# One sparse relief for the entire skyline. Positions are in world metres.
const STEP=5
const WIDTH=801
func _ready():
	var grid=FileAccess.get_file_as_bytes("res://world/kanto/dunas.bin")
	grid.append_array(FileAccess.get_file_as_bytes("res://world/kanto/terrain.bin"))
	var vertices=PackedVector3Array()
	var relief=PackedVector2Array()
	var indices=PackedInt32Array()
	var stride=800/STEP+1
	for z in range(0,901,STEP):
		for x in range(0,801,STEP):
			var h=grid.decode_float(16*(z*WIDTH+x))
			var west=grid.decode_float(16*(z*WIDTH+maxi(0,x-STEP)))
			var east=grid.decode_float(16*(z*WIDTH+mini(800,x+STEP)))
			relief.append(Vector2(clampf((east-west)/55.,-1.,1.),0.))
			
			var i=vertices.size()
			vertices.append(Vector3(x*5-2000,h,z*5-3000))
			if x==0 or z==0:continue
			var a=i-stride-1
			if maxf(maxf(h,vertices[a].y),maxf(vertices[a+1].y,vertices[i-1].y))<18.:continue
			indices.append_array(PackedInt32Array([a,a+1,i,a,i,i-1]))
	var ridge=FileAccess.get_file_as_bytes("res://world/kanto/crista.bin").to_float32_array()
	for j in 71:
		for i in 61:
			var id=j*61+i
			var k=vertices.size()
			vertices.append(Vector3(-960+i*24,ridge[id],1152+j*24))
			relief.append(Vector2(clampf((ridge[id]-ridge[maxi(0,id-1)])/40.,-1.,1.),1.))
			if i*j>0 and maxf(ridge[id],ridge[id-62])>12.:
				indices.append_array(PackedInt32Array([k-62,k-61,k-1,k-61,k,k-1]))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_INDEX]=indices
	arrays[Mesh.ARRAY_TEX_UV]=relief
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ignore_occlusion_culling=true
	custom_aabb=AABB(Vector3(-7000,-500,-7000),Vector3(14000,6000,14000))
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://world/kanto/horizonte.gdshader")

func set_range(limit:float):
	visible=limit<5700.
	if visible:material_override.set_shader_parameter("reach",limit)

