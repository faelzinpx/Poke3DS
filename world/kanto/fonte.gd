extends RefCounted

static func install(base:MeshInstance3D):
	var src=preload("res://world/kanto/FonteMares.glb").instantiate()
	for i in base.mesh.get_surface_count():
		base.set_surface_override_material(i,null)
	base.mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
	src.free()
	var hit=base.get_node("Corpo/Forma")
	hit.shape=CylinderShape3D.new()
	hit.shape.radius=8.04
	hit.shape.height=.84
	hit.position.y=.35
	var pool=SurfaceTool.new()
	pool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in [0,1]:
		var radius=7.42 if not level else 2.13
		var y=.615 if not level else 3.208
		for i in 129:
			var a=i*TAU/128.
			for j in 27:
				var r=lerpf(2.26 if not level else .39,radius,j/26.)
				pool.set_uv(Vector2(level,0))
				pool.set_normal(Vector3.UP)
				pool.add_vertex(Vector3(cos(a)*r,y,sin(a)*r))
				if i and j:quad(pool,level*3483+i*27+j,27)
	draw(base,pool,preload("res://world/kanto/bacia.gdshader"),"Espelho",0.)
	var falls=SurfaceTool.new()
	falls.begin(Mesh.PRIMITIVE_TRIANGLES)
	var index=0
	for k in 16:
		var main=k<8
		var a=k*PI/4.
		var axis=Vector3(cos(a),0,sin(a))
		var tangent=Vector3(-sin(a),0,cos(a))
		for i in 41:
			var t=i/40.
			var y=3.216+.57*t-3.27*t*t if main else 4.36+4.6*t-5.8*t*t
			var r=2.04+2.04*t if main else .075+1.64*t
			for j in 9:
				var u=j/8.
				var w=(u-.5)*2.
				var width=.315+.105*t if main else .064+.024*t
				falls.set_uv(Vector2(u,t))
				falls.set_normal(axis)
				falls.add_vertex(axis*(r+width*.19*(1.-w*w))+tangent*w*width+Vector3.UP*(y-.042*w*w))
				if i and j:quad(falls,index,9)
				index+=1
	draw(base,falls,preload("res://world/kanto/queda.gdshader"),"Cascatas",0.)
	var spray=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	var drop=SphereMesh.new()
	drop.radial_segments=6
	drop.rings=3
	drop.radius=.027
	drop.height=.068
	mm.mesh=drop
	mm.instance_count=256
	for i in mm.instance_count:
		var a=(i%8)*PI/4.
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(cos(a)*4.10,.62,sin(a)*4.10)))
	spray.multimesh=mm
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://world/kanto/respingos.gdshader")
	spray.material_override=mat
	spray.cast_shadow=0
	spray.extra_cull_margin=1.
	spray.visibility_range_end=40.
	base.add_child(spray)

static func quad(st,id,stride):
	for k in [id-stride-1,id-stride,id,id-stride-1,id,id-1]:st.add_index(k)

static func draw(base,st,shader,label,limit):
	var obj=MeshInstance3D.new()
	obj.mesh=st.commit()
	obj.name=label
	var mat=ShaderMaterial.new()
	mat.shader=shader
	obj.material_override=mat
	obj.cast_shadow=0
	obj.visibility_range_end=limit
	base.add_child(obj)

