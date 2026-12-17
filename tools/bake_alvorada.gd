extends SceneTree
const DIR="res://world/kanto/"
const W=481
var data=FileAccess.get_file_as_bytes(DIR+"alvorada.tmp").to_float32_array()
var region=Node3D.new()
func attach(node,label):
	region.add_child(node,true)
	node.name=label
	node.owner=region
	return node
func h(x,z):return data[(clampi(z,0,560)*W+clampi(x,0,480))*4]
func _initialize():
	region.name="SerraAlvorada"
	var mat=ShaderMaterial.new()
	mat.shader=load(DIR+"alvorada.gdshader")
	mat.set_shader_parameter("snow_tex",load("res://assets/neve/snow_10.png"))
	var distant=PackedFloat32Array()
	for j in range(0,561,8):
		for i in range(0,481,8):distant.append(h(i,j))
	var file=FileAccess.open(DIR+"crista.bin",FileAccess.WRITE)
	file.store_buffer(distant.to_byte_array())
	file.close()
	for z in range(0,560,80):
		for x in range(0,480,80):
			var st=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var top=-100.
			for j in 81:
				for i in 81:
					var u=x+i
					var v=z+j
					var k=(v*W+u)*4
					top=maxf(top,data[k])
					st.set_uv(Vector2(data[k+1],data[k+2]))
					st.set_normal(Vector3(h(u-1,v)-h(u+1,v),6.,h(u,v-1)-h(u,v+1)).normalized())
					st.add_vertex(Vector3(-960+u*3,data[k],1152+v*3))
					if i*j==0:continue
					var id=j*81+i
					for idx in [id-82,id-81,id-1,id-81,id,id-1]:st.add_index(idx)
			if top < -20.:continue
			var tile=attach(MeshInstance3D.new(),"Relevo_%s_%s"%[x,z])
			tile.mesh=st.commit()
			tile.material_override=mat
			var body=StaticBody3D.new()
			tile.add_child(body)
			body.owner=region
			var shape=CollisionShape3D.new()
			body.add_child(shape)
			shape.owner=region
			shape.shape=tile.mesh.create_trimesh_shape()
			if z<80:continue
			var sea=SurfaceTool.new()
			sea.begin(Mesh.PRIMITIVE_TRIANGLES)
			var wet=false
			for j in 41:
				for i in 41:
					var u=x+i*2
					var v=z+j*2
					var depth=-h(u,v)
					sea.set_color(Color("218bb6"))
					sea.set_uv(Vector2(depth+15.*smoothstep(4.,10.,depth),0))
					sea.set_normal(Vector3.UP)
					sea.add_vertex(Vector3(-960+u*3,0,1152+v*3))
					if i*j==0 or v<118:continue
					if minf(minf(h(u,v),h(u-2,v)),minf(h(u,v-2),h(u-2,v-2)))>3:continue
					wet=true
					var k=j*41+i
					for idx in [k-42,k-41,k-1,k-41,k,k-1]:sea.add_index(idx)
			if wet:
				var ocean=attach(MeshInstance3D.new(),"Costa_%s_%s"%[x,z])
				ocean.mesh=sea.commit()
				ocean.cast_shadow=0
	var src=load("res://assets/vegetacao/nature/glTF/Pine_2.gltf").instantiate()
	var pine=src.find_children("*","MeshInstance3D",true,false)[0].mesh.duplicate()
	src.free()
	var snow=ShaderMaterial.new()
	snow.shader=load(DIR+"geada.gdshader")
	for i in pine.get_surface_count():
		var m=pine.surface_get_material(i)
		print(m.resource_name)
		if "Leaves" in m.resource_name:
			snow.set_shader_parameter("leaf",m.albedo_texture)
			pine.surface_set_material(i,snow)
	var cells={}
	for p in JSON.parse_string(FileAccess.get_file_as_string(DIR+"pinheiros.tmp")):
		var cell=Vector2i(floori(p[0]/108),floori(p[2]/108))
		if not cells.has(cell):cells[cell]=[]
		cells[cell].append(Transform3D(Basis(Vector3.UP,p[4]).scaled(Vector3.ONE*p[3]),Vector3(p[0],p[1],p[2])))
	for c in cells:
		var node=attach(MultiMeshInstance3D.new(),"Pine_Gelo_%s_%s"%[c.x,c.y])
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=pine
		mm.instance_count=cells[c].size()
		for i in mm.instance_count:mm.set_instance_transform(i,cells[c][i])
		assert(mm.get_instance_transform(0).origin.z>1200.)
		node.multimesh=mm
		node.visibility_range_end=975.
		node.visibility_range_end_margin=35.
	var packed=PackedScene.new()
	print("pack ",packed.pack(region))
	print("save ",ResourceSaver.save(packed,DIR+"alvorada.scn",ResourceSaver.FLAG_COMPRESS))
	region.free()
	quit()


