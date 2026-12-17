extends SceneTree

const DIR = "res://world/kanto/"
const NATURE = "res://assets/vegetacao/nature/glTF/"
const W = 801
const STEP = 5.0
var data = FileAccess.get_file_as_bytes(DIR+"terrain.bin")
const FW=3201
var fine=FileAccess.get_file_as_bytes(DIR+"relevo.bin").to_float32_array()
var refine=FileAccess.get_file_as_bytes(DIR+"malha.bin")
const NORTH_ROWS=300
var north=FileAccess.get_file_as_bytes(DIR+"dunas.bin")
var land = ShaderMaterial.new()
var sea = ShaderMaterial.new()
var world = Node3D.new()
var groups = {}
var rng = RandomNumberGenerator.new()

func height(x, z):
	if roundi(z)<-300: return north.decode_float(16*(clampi(roundi(z)+300+NORTH_ROWS,0,NORTH_ROWS-1)*W+clampi(roundi(x)+400,0,800)))
	return data.decode_float(16 * (clampi(roundi(z)+300,0,600)*W+clampi(roundi(x)+400,0,800)))

func attach(n, parent, label):
	parent.add_child(n,true)
	n.name = label
	n.owner = world
	return n

func tile(x0,z0,water):
	var ids={}
	var verts = PackedVector3Array()
	var normals = PackedVector3Array()
	var colors = PackedColorArray()
	var uv = PackedVector2Array()
	var indices = PackedInt32Array()
	for j in 101:
		for i in 101:
			var x = x0+i
			var z = z0+j
			var h = height(x,z)
			var p = 16*((z+300)*W+x+400)+(7 if water else 4)
			verts.append(Vector3(x*STEP,0 if water else h,z*STEP))
			if z < -300:
				p+=NORTH_ROWS*W*16
				colors.append(Color8(north[p],north[p+1],north[p+2]))
			else: colors.append(Color8(data[p],data[p+1],data[p+2]))
			normals.append(Vector3.UP if water else Vector3(height(x-1,z)-height(x+1,z),2*STEP,height(x,z-1)-height(x,z+1)).normalized())
			uv.append(Vector2(-h,0))
			if i<100 and j<100:
				if water and h>4 and height(x+1,z)>1 and height(x,z+1)>1 and height(x+1,z+1)>1:
					continue
				if not water and z>=-300 and refine[(z+300)*W+x+400]>=2: continue
				var k = i+j*101
				indices.append_array(PackedInt32Array([k,k+1,k+101,k+1,k+102,k+101]))
	if not water and z0>=-300:
		for j in 100:
			for i in 100:
				var base=(z0+j+300)*W+x0+i+400
				if refine[base]<2: continue
				var row=PackedInt32Array()
				for b in 5:
					for a in 5:
						var gx=(x0+i+400)*4+a
						var gz=(z0+j+300)*4+b
						var id=gz*FW+gx
						if not ids.has(id):
							ids[id]=verts.size()
							var h=fine[id]
							verts.append(Vector3(gx*1.25-2000,h,gz*1.25-1500))
							normals.append(Vector3(fine[id-1]-fine[id+1],2.5,fine[id-FW]-fine[id+FW]).normalized())
							var p=16*(base+(1 if a>=2 else 0)+(W if b>=2 else 0))+4
							colors.append(Color8(data[p],data[p+1],data[p+2]))
							var low=h
							var high=h
							for offset in [4,-4,4*FW,-4*FW,3*FW+3,3*FW-3,-3*FW+3,-3*FW-3]:
								low=minf(low,fine[id+offset])
								high=maxf(high,fine[id+offset])
							uv.append(Vector2(-h,smoothstep(2.1,3.8,minf(high-h,h-low))))
						row.append(ids[id])
						if a>0 and b>0:
							var t=b*5+a
							indices.append_array(PackedInt32Array([row[t-6],row[t-5],row[t-1],row[t-5],row[t],row[t-1]]))
	if indices.is_empty(): return
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],preload("res://world/kanto/lod_setores.gd").levels(arrays,water))
	var node = attach(MeshInstance3D.new(),groups["Mar" if water else "Terreno"],"Setor_%d_%d"%[x0,z0])
	node.mesh=mesh
	node.material_override=sea if water else land
	if water:
		node.cast_shadow=0
	else:
		var body = attach(StaticBody3D.new(),node,"Solo")
		attach(CollisionShape3D.new(),body,"Forma").shape=mesh.create_trimesh_shape()

func atmosphere():
	var env = Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.ground_horizon_color=Color("accfe5")
	sky.ground_bottom_color=Color("3269a4")
	sky.sky_top_color=Color("377ddb")
	sky.sky_horizon_color=Color("c0e8fa")
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d6e4ff")
	env.ambient_light_energy=.42
	env.fog_enabled=true
	env.fog_density=.000067
	env.fog_light_color=Color("a6d2ed")
	env.fog_sky_affect=.15
	attach(WorldEnvironment.new(),world,"Atmosfera").environment=env
	var sun=attach(DirectionalLight3D.new(),world,"Sol")
	sun.rotation_degrees=Vector3(-47,-38,0)
	sun.light_color=Color("fff0d7")
	sun.light_energy=1.08
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=52
	var camera=attach(Camera3D.new(),world,"Explorar")
	camera.position=Vector3(0,2480,2950)
	camera.look_at_from_position(camera.position,Vector3(0,0,-3))
	camera.fov=47
	camera.far=12000
	camera.set_script(load(DIR+"camera.gd"))

func _initialize():
	rng.seed=831
	world.name="Kanto"
	for label in ["Terreno","Mar","Bosque","Campos","Pantano","Arquipelago","MonteRocha","Cidade","Caverna","Pontes"]:
		groups[label]=attach(Node3D.new(),world,label)
	land.shader=load(DIR+"land.gdshader")
	sea.shader=load(DIR+"sea.gdshader")
	var lava_map=Image.create_from_data(1024,1024,false,Image.FORMAT_R8,FileAccess.get_file_as_bytes(DIR+"magma.bin"))
	lava_map.generate_mipmaps()
	land.set_shader_parameter("magma",ImageTexture.create_from_image(lava_map))
	populate()
	for x in range(-400,400,100):
		for z in range(-300-NORTH_ROWS,300,100):
			tile(x,z,false)
			tile(x,z,true)
	atmosphere()
	var scene = PackedScene.new()
	print("PACK ",scene.pack(world))
	print("SAVE ",ResourceSaver.save(scene,DIR+"region.scn",ResourceSaver.FLAG_COMPRESS))
	world.free()
	quit()



var library = {}
var batches = {}
var materials = {}

func paint(code):
	if not materials.has(code):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(code)
		mat.roughness=.78
		materials[code]=mat
	return materials[code]

func scatter(region, species, point, scale_factor):
	# Draw once even for skipped stones to preserve the placement RNG stream.
	var yaw=rng.randf_range(0,TAU)
	var sample_key=hash(point)%100
	if species.begins_with("Rock_Medium") and region!="Caverna":
		if sample_key>=(9 if region=="MonteRocha" else 24): return
	if species.begins_with("Pebble_Round") and sample_key>=32: return
	if not library.has(species):
		var source=load(DIR+species+".glb" if ResourceLoader.exists(DIR+species+".glb") else NATURE+species+".gltf").instantiate()
		var mesh_node=source.find_children("*","MeshInstance3D",true,false)[0]
		source.add_to_group("sample")
		var transform=mesh_node.transform
		var parent=mesh_node.get_parent()
		while parent!=null:
			transform=parent.transform*transform
			parent=parent.get_parent()
		library[species]=[mesh_node.mesh,transform]
		source.free()
	var cell=48.0 if region=="Bosque" or region=="Pantano" else 78.0
	var key="%s_%s_%d_%d"%[region,species,floor(point.x/cell),floor(point.z/cell)]
	if not batches.has(key): batches[key]=[region,species,[]]
	var transform=Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_factor),point)
	batches[key][2].append(transform*library[species][1])
	if "Tree" in species or "Pine" in species:
		shade_ground(point+groups[region].position,scale_factor)

func flush():
	var total=0
	for key in batches:
		var batch=batches[key]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=library[batch[1]][0]
		mm.instance_count=batch[2].size()
		total+=mm.instance_count
		for i in mm.instance_count: mm.set_instance_transform(i,batch[2][i])
		var parent=groups[batch[0]]
		var node=attach(MultiMeshInstance3D.new(),parent,key)
		if batch[0] in ["MonteRocha","Arquipelago"]: node.position=-parent.position
		node.multimesh=mm
		node.cast_shadow=0
		if batch[0]=="Cidade": node.cast_shadow=1
		node.visibility_range_end=48
		if batch[1].begins_with("Pebble"): node.visibility_range_end=85
		if batch[1].begins_with("Rock"): node.visibility_range_end=220
		if "Tree" in batch[1] or "Pine" in batch[1]:
			canopies(batch,node,key)
		if batch[1].begins_with("F") or batch[1].begins_with("Grass") or batch[1].begins_with("Bush"):
			node.visibility_range_end=83
			node.visibility_range_end_margin=18
			node.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			node.cast_shadow=0
	flush_distant()
	print("Instancias ",total," lotes ",batches.size())

var occupied={}
var tree_count=0
var smallest_gap=INF

func reserve(pos:Vector3, radius:float, tree:bool):
	var cell=Vector2i(floori(pos.x/16),floori(pos.z/16))
	var gap=INF
	for x in range(cell.x-1,cell.x+2):
		for z in range(cell.y-1,cell.y+2):
			for other in occupied.get(Vector2i(x,z),[]):
				var dist=Vector2(pos.x-other.x,pos.z-other.y).length()
				if dist<radius+other.z: return false
				if tree and other.w>0: gap=minf(gap,dist)
	if not occupied.has(cell): occupied[cell]=[]
	occupied[cell].append(Vector4(pos.x,pos.z,radius,float(tree)))
	if tree:
		tree_count+=1
		smallest_gap=minf(smallest_gap,gap)
	return true

func surface(x,z):
	var u=clampf((x+400)*4,0,3199.999)
	var v=clampf((z+300)*4,0,2399.999)
	var i=floori(u)+floori(v)*FW
	var a=u-floor(u)
	var b=v-floor(v)
	if a+b<=1: return fine[i]*(1-a-b)+fine[i+1]*a+fine[i+FW]*b
	return fine[i+FW+1]*(a+b-1)+fine[i+FW]*(1-a)+fine[i+1]*(1-b)

func planting():
	var clusters=FastNoiseLite.new()
	clusters.frequency=.042
	clusters.seed=719
	for i in 278000:
		var x=rng.randf_range(-355,369)
		var z=rng.randf_range(-285,270)
		var h=surface(x,z)
		var index=16*((roundi(z)+300)*W+roundi(x)+400)
		var city=Vector2(x,z-142).length()
		var wet=data[index+11]>122
		var dry=data[index+12]>117
		var gold=data[index+13]>125
		var coast=x>115 and z>73
		if data[index+15]>0 and (abs(surface(x+.35,z)-h)>.68 or abs(surface(x,z+.35)-h)>.68): continue
		if h<.42 or city<13 or data[index+10]<22 or abs(height(x+1,z)-h)>.92 or abs(height(x,z+1)-h)>.92: continue
		if abs(x-99)<4 and abs(z+137)<4 or abs(x-210)<4 and abs(z-210)<4: continue
		if abs(x+146)<3 and abs(z-160)<3: continue
		var region="MonteRocha" if dry else ("Arquipelago" if coast else ("Pantano" if wet else ("Bosque" if x<57 and not gold else "Campos")))
		var pos=Vector3(x*STEP,h-.11,z*STEP)
		var density=clusters.get_noise_2d(x,z)
		var chance=rng.randf()
		var species="CommonTree_2"
		var size=rng.randf_range(.8,1.7)
		if chance<.066 or dry:
			if dry and chance>.22: continue
			species="Rock_Medium_"+str(rng.randi_range(1,3))
			if data[index+10]<29: continue
			size*=rng.randf_range(.35,1.22)
			if dry:
				if h>60 or data[index+14]>0: continue
				size*=1.38
			if coast: size*=1.8
		elif i<127000:
			if h<2 and not wet: continue
			if wet:
				size*=.5
				species="TwistedTree_2" if chance>.33 else "DeadTree_3"
			elif region=="Bosque":
				if density<-.32 and chance>.25: continue
				species=["CommonTree_1","CommonTree_2","CommonTree_4","Pine_2","CommonTree_5"][rng.randi_range(0,4)]
				size*=1.14
			else:
				if chance>.2+maxf(0,density)*.52: continue
				species="CommonTree_3" if gold else "CommonTree_1"
		else:
			if h<1.4 or density<-.38: continue
			species=["Grass_Common_Tall","Grass_Wispy_Short","Bush_Common","Fern_1","Flower_4_Group"][rng.randi_range(0,4)]
			if gold: species="Grass_Wispy_Tall"
			size*=.54
		if species=="Pine_2" and i%2==0: species="Tree_Serra"
		elif species.begins_with("CommonTree") and i%3==0:
			species="Tree_Vale" if i%2==0 else "Tree_Brisa"
		elif species in ["Fern_1","Flower_4_Group"] and i%3!=0:
			species=["Folha_Leque","Folha_Roseta","Flor_Aurora","Flor_Sol"][i%4]
			size*=.68
		var tree="Tree" in species or "Pine" in species
		var radius=clampf(3.15*size,3.7,6.8) if tree else minf(7.5,size*2.1 if "Rock" in species else size*.78)
		if reserve(pos,radius,tree): scatter(region,species,pos,size)
	# Concentrate understory on the verges while keeping the trail clear.
	for j in 72000:
		var x=rng.randf_range(-265,92)
		var z=rng.randf_range(-83,151)
		var index=16*((roundi(z)+300)*W+roundi(x)+400)
		if data[index+10]<17 or data[index+10]>38 or Vector2(x,z-142).length()<13: continue
		var y=surface(x,z)
		if y<2 or y>22 or abs(height(x+1,z)-y)>1.2: continue
		var pos=Vector3(x*STEP,y-.06,z*STEP)
		if reserve(pos,1.05,false):
			scatter("Bosque",["Fern_1","Flower_4_Group","Bush_Common","Grass_Common_Tall","Folha_Leque","Folha_Roseta","Flor_Aurora","Flor_Sol"][j%8],pos,rng.randf_range(.36,.68)*(.64 if j%8>=4 else 1.))
	print("Trees ",tree_count," min trunk distance ",smallest_gap)

func shape(group,mesh,pos,color,solid=false):
	var node=attach(MeshInstance3D.new(),groups[group],"Peca")
	node.mesh=mesh
	node.position=pos
	node.material_override=paint(color)
	if solid:
		var body=attach(StaticBody3D.new(),node,"Solido")
		attach(CollisionShape3D.new(),body,"Colisao").shape=mesh.create_trimesh_shape()
	return node

func box(group,pos,size,color,solid=false):
	var mesh=BoxMesh.new()
	mesh.size=size
	return shape(group,mesh,pos,color,solid)

func drum(group,pos,radius,top,h,color,solid=false):
	var mesh=CylinderMesh.new()
	mesh.bottom_radius=radius
	mesh.top_radius=top
	mesh.height=h
	mesh.radial_segments=32
	return shape(group,mesh,pos,color,solid)

func populate():
	var deep=PlaneMesh.new()
	deep.size=Vector2(4200,4200)
	var ocean=shape("Mar",deep,Vector3(0,-.21,0),"17558d")
	ocean.cast_shadow=0
	ocean.material_override=sea
	var mesh=ArrayMesh.new()
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3(-6500,0,-6500),Vector3(6500,0,-6500),Vector3(-6500,0,6500),Vector3(6500,0,6500)])
	a[Mesh.ARRAY_NORMAL]=PackedVector3Array([Vector3.UP,Vector3.UP,Vector3.UP,Vector3.UP])
	a[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2(25,0),Vector2(25,0),Vector2(25,0),Vector2(25,0)])
	a[Mesh.ARRAY_COLOR]=PackedColorArray([Color("164d8b"),Color("164d8b"),Color("164d8b"),Color("164d8b")])
	a[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,1,3,2])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	ocean.mesh=mesh
	marcos()
	preload("res://world/kanto/rota_pokemon.gd").build(self)
	escarpas()
	planting()
	buildings()
	trails()
	flush()



var impostors={}
var distant_groups={}

func canopies(batch,node,key):
	var species=batch[1]
	var bounds=library[species][0].get_aabb()
	if not impostors.has(species):
		var geo=SurfaceTool.new()
		geo.begin(Mesh.PRIMITIVE_TRIANGLES)
		var span=bounds.get_longest_axis_size()*1.13
		for j in 3:
			var right=[Vector3.RIGHT,Vector3.FORWARD,Vector3.RIGHT][j]
			var up=Vector3.FORWARD if j==2 else Vector3.UP
			var center=Vector3.UP*bounds.size.y*.19 if j==2 else Vector3.ZERO
			for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				geo.set_uv(Vector2((j+uv.x)/3.,uv.y))
				geo.add_vertex(center+span*(right*(uv.x-.5)+up*(.5-uv.y)))
		var mat=ShaderMaterial.new()
		mat.shader=load(DIR+"copas.gdshader")
		mat.set_shader_parameter("views",load(DIR+species+"_views.png"))
		geo.set_material(mat)
		impostors[species]=geo.commit()
	# Keep the near batch centre for the same transition in larger distant batches.
	var box=batch[2][0]*bounds
	for tr in batch[2]: box=box.merge(tr*bounds)
	node.custom_aabb=box
	node.visibility_range_end=88
	node.visibility_range_end_margin=16
	node.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	var offset=node.get_parent().position+node.position
	var center=box.get_center()+offset
	var tile="%s_%d_%d"%[species,floor(center.x/360.),floor(center.z/360.)]
	if not distant_groups.has(tile): distant_groups[tile]=[species,[]]
	for tr in batch[2]:
		var shade=Color(1,1,.82).lerp(Color(.78,.96,.98),rng.randf())
		distant_groups[tile][1].append([Transform3D(tr.basis,tr*bounds.get_center()+offset),shade,Color(center.x,center.y,center.z)])

func flush_distant():
	for tile in distant_groups:
		var group=distant_groups[tile]
		var distant=MultiMesh.new()
		distant.transform_format=MultiMesh.TRANSFORM_3D
		distant.use_colors=true
		distant.use_custom_data=true
		distant.mesh=impostors[group[0]]
		distant.instance_count=group[1].size()
		for i in distant.instance_count:
			var item=group[1][i]
			distant.set_instance_transform(i,item[0])
			distant.set_instance_color(i,item[1])
			distant.set_instance_custom_data(i,item[2])
		var crown=attach(MultiMeshInstance3D.new(),world,tile+"_LOD")
		crown.multimesh=distant
		crown.cast_shadow=0

func buildings():
	groups["Cidade"].position.z=568
	groups["MonteRocha"].position=Vector3(396,0,-548)
	groups["Arquipelago"].position=Vector3(840,0,840)
	groups["Caverna"].position=Vector3(-584,height(-146,160)-11,640)
	var city="Cidade"
	preload("res://world/kanto/bairro.gd").build(self,groups[city])
	gardens()
	preload("res://world/kanto/clinica.gd").build(groups[city],world)
	bridge(Vector3(-79,9.2,22),Vector3(-52,8.4,24),5)
	bridge(Vector3(92,7.25,143),Vector3(139,5.25,165),3.5)
	bridge(Vector3(139,5.25,165),Vector3(170,5.25,190),3.5)
	bridge(Vector3(170,5.25,190),Vector3(210,5.25,210),3.5)
	ruins()
	cave()

func bridge(a,b,width):
	a=Vector3(a.x*STEP,height(a.x,a.z)+.08,a.z*STEP)
	b=Vector3(b.x*STEP,height(b.x,b.z)+.08,b.z*STEP)
	var direction=a.direction_to(b)
	# Leave a level turning area at each junction on the islands.
	if a.x>600: a+=direction*3.5
	if b.x>600: b-=direction*3.5
	var axis=Basis.looking_at(b-a)
	var length=a.distance_to(b)
	var count=roundi(length/12)
	var segment=load(DIR+"enseada.glb").instantiate()
	var mesh=segment.find_children("*","MeshInstance3D",true,false)[0].mesh
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=count
	for i in count:
		var center=a.lerp(b,(i+.5)/count)
		var basis=axis*Basis.from_scale(Vector3(width/5.,1,length/count/12))
		mm.set_instance_transform(i,Transform3D(basis,center))
	attach(MultiMeshInstance3D.new(),groups["Pontes"],"Enseada").multimesh=mm
	segment.free()
	var body=attach(StaticBody3D.new(),groups["Pontes"],"Travessia")
	body.transform=Transform3D(axis,(a+b)/2)
	for side in [-1,0,1]:
		var collision=attach(CollisionShape3D.new(),body,"Limite")
		var shape=BoxShape3D.new()
		shape.size=Vector3(width if side==0 else .18,.3 if side==0 else 1.12,length)
		collision.position=Vector3(side*width*.47,-.15 if side==0 else .56,0)
		collision.shape=shape

func ruins():
	var area="Arquipelago"
	for x in [202,218]:
		for z in [203,210,217]:
			var h=8.5 if z==203 else rng.randf_range(2.5,6)
			drum(area,Vector3(x,5+h/2,z),1.05,.85,h,"bda886",true)
			for y in [.35,h]: box(area,Vector3(x,5+y,z),Vector3(2.5,.65,2.5),"e1c591")
			scatter(area,"Bush_Common",Vector3(x+3,5,z)+groups[area].position,1.1)
	for i in 13:
		var a=i*PI/12
		box(area,Vector3(210+8*cos(a),13.5+6*sin(a),203),Vector3(2.1,1.45,1.8),"d4c1a0").rotation.z=a-PI/2
	for i in 9:
		box(area,Vector3(210,5.06,201+i*2),Vector3(4.7,.25,1.85),"d5bea1",true)
	for i in 6:
		box(area,Vector3(202,6,204+i*2),Vector3(1.4,2.9+rng.randf()*2,2),"ac987d",true)

func cave():
	var area="Caverna"
	var origin=Vector3(-146,11,160)
	for i in 13:
		var a=i*PI/12
		var pos=origin+Vector3(7*cos(a),8*sin(a),0)
		var piece=box(area,pos,Vector3(2.35,3.5,6),"596377",true)
		piece.rotation.z=a-PI/2
		scatter(area,"Rock_Medium_2",pos+Vector3(0,0,2),1.4)
	box(area,origin+Vector3(0,3,-2.9),Vector3(11,7,.4),"141d34")
	for x in [-4,-3,4]:
		drum(area,origin+Vector3(x,1.2,2),.63,.07,3.4,"52dcff").rotation.z=x*.08
	var light=attach(OmniLight3D.new(),groups[area],"LuzCeleste")
	light.position=origin+Vector3(0,3,1)
	light.light_color=Color("32baff")
	light.light_energy=5
	light.omni_range=9



func shade_ground(point,scale_factor):
	var radius=clampi(roundi(scale_factor*.8),1,2)
	for dx in range(-radius,radius+1):
		for dz in range(-radius,radius+1):
			var strength=maxf(0,1.-Vector2(dx,dz).length()/radius)
			var offset=16*((roundi(point.z/STEP)+dz+300)*W+roundi(point.x/STEP)+dx+400)
			for channel in range(4,7):
				data[offset+channel]=int(data[offset+channel]*(1.-.42*strength))

func gardens():
	for i in 12:
		if i%3==0 or i in [5,7]: continue
		var a=i*TAU/12
		var p=Vector3(sin(a)*23,8,142+cos(a)*23)
		drum("Cidade",p,3.65,3.45,.64,"be946b",true)
		drum("Cidade",p+Vector3.UP*.34,3.4,3.4,.18,"799b40")
		scatter("Cidade","CommonTree_4",p+Vector3.UP*.34,.75)
		for k in 6:
			var t=k*TAU/6
			scatter("Cidade","Flower_4_Group",p+Vector3(cos(t)*2,.38,sin(t)*2),.53)
	for i in 8:
		var a=TAU*i/8
		var origin=Vector3(sin(a)*13,8,142+cos(a)*13)
		drum("Cidade",origin+Vector3.UP*1.4,.12,.1,2.8,"364052")
		drum("Cidade",origin+Vector3.UP*3,.34,.38,.62,"ffe4a2")
		drum("Cidade",origin+Vector3.UP*3.5,.54,.04,.4,"365d66")
func bend(distance_m,length_m):
	return 2.65*sin(distance_m*.052)*smoothstep(10.,36.,distance_m)*smoothstep(0.,28.,length_m-distance_m)

func trails():
	var routes=JSON.parse_string(FileAccess.get_file_as_string(DIR+"routes.json"))
	var paths=Image.create(4001,3001,false,Image.FORMAT_R8)
	paths.fill(Color.WHITE)
	var segments=[]
	for route in routes:
		for i in range(1,route.size()):
			var a=Vector2(route[i-1][0],route[i-1][1])
			var b=Vector2(route[i][0],route[i][1])
			segments.append([a,b])
			var direction=a.direction_to(b)
			var length=a.distance_to(b)
			for x in range(int(minf(a.x,b.x))-11,int(maxf(a.x,b.x))+12):
				for z in range(int(minf(a.y,b.y))-11,int(maxf(a.y,b.y))+12):
					var delta=Vector2(x,z)-a
					var along=clampf(delta.dot(direction),0,length)
					var shift=0.0
					if a.distance_to(Vector2(0,710))>5 and a.x<460 and a.x!=-260:
						shift=bend(along,length)
					var dist=(delta-direction*along-direction.orthogonal()*shift).length()
					if dist<8 and dist/8<paths.get_pixel(x+2000,z+1500).r:
						paths.set_pixel(x+2000,z+1500,Color(dist/8,0,0))
	for x in range(-60,61):
		for z in range(-60,61):
			var radius=Vector2(x,z).length()
			var dist=minf(abs(radius-51),maxf(radius-21,0))
			if dist<8 and dist/8<paths.get_pixel(x+2000,z+2210).r:
				paths.set_pixel(x+2000,z+2210,Color(dist/8,0,0))
	var climbs=JSON.parse_string(FileAccess.get_file_as_string(DIR+"subidas.json"))
	for route in climbs:
		for j in range(1,route.size()):
			var a=Vector2(route[j-1][0],route[j-1][1])
			var b=Vector2(route[j][0],route[j][1])
			for x in range(floori(minf(a.x,b.x))-7,ceili(maxf(a.x,b.x))+8):
				for z in range(floori(minf(a.y,b.y))-7,ceili(maxf(a.y,b.y))+8):
					var p=Vector2(x,z)
					var d=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))/5.4
					if d<1 and d<paths.get_pixel(x+2000,z+1500).r:
						paths.set_pixel(x+2000,z+1500,Color(d,0,0))
	clareiras(paths)
	paths.generate_mipmaps()
	var texture=ImageTexture.create_from_image(paths)
	land.set_shader_parameter("roads",texture)
	var field=Image.create(W,601,false,Image.FORMAT_RGBAF)
	for j in 601:
		for i in W:
			var index=16*(j*W+i)
			field.set_pixel(i,j,Color(data.decode_float(index),data[index+5]/180.,data[index+13]/255.,1.-data[index+12]/255.))
	var grass=attach(MultiMeshInstance3D.new(),world,"Pradaria")
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	var tuft=load(DIR+"relva.glb").instantiate()
	mm.mesh=tuft.find_children("*","MeshInstance3D",true,false)[0].mesh
	tuft.free()
	const COUNT=175
	mm.instance_count=COUNT*COUNT
	for j in COUNT:
		for i in COUNT:
			mm.set_instance_transform(j*COUNT+i,Transform3D(Basis.IDENTITY,Vector3(i*100./COUNT,0,j*100./COUNT)))
	grass.multimesh=mm
	grass.custom_aabb=AABB(Vector3(-2100,-50,-1600),Vector3(4200,550,3200))
	grass.cast_shadow=0
	var mat=ShaderMaterial.new()
	mat.shader=load(DIR+"relva.gdshader")
	mat.set_shader_parameter("roads",texture)
	mat.set_shader_parameter("ground",ImageTexture.create_from_image(field))
	var terrain_img=Image.create_from_data(FW,2401,false,Image.FORMAT_RF,fine.to_byte_array())
	mat.set_shader_parameter("elevation",ImageTexture.create_from_image(terrain_img))
	grass.material_override=mat
	var meadow=attach(MultiMeshInstance3D.new(),world,"PradariaDistante")
	var outer=MultiMesh.new()
	outer.transform_format=MultiMesh.TRANSFORM_3D
	outer.mesh=mm.mesh
	const SIDE=136
	outer.instance_count=SIDE*SIDE
	for j in SIDE:
		for i in SIDE:
			outer.set_instance_transform(j*SIDE+i,Transform3D(Basis.IDENTITY,Vector3(i*280./SIDE,0,j*280./SIDE)))
	meadow.multimesh=outer
	meadow.custom_aabb=grass.custom_aabb
	meadow.cast_shadow=0
	meadow.material_override=mat.duplicate()
	meadow.material_override.set_shader_parameter("period",280.)
	var props=attach(Node3D.new(),world,"Trilhas")
	for segment in segments:
		var a:Vector2=segment[0]
		var b:Vector2=segment[1]
		if a.x>=460 and a.y>=715 or a.x==-260 and a.y==120: continue
		var forward=a.direction_to(b)
		var side=forward.orthogonal()
		var length=a.distance_to(b)
		for i in range(6,int(length)-4,4):
			if rng.randf()<.42: continue
			var t=i+rng.randf_range(-1.45,1.45)
			var offset=bend(t,length) if a.distance_to(Vector2(0,710))>5 and a.x<460 else 0.
			var point=a+forward*t+side*(offset+rng.randf_range(2.35,3.85)*(-1 if rng.randf()<.5 else 1))
			var pos=on_ground(point)
			if not rural(pos): continue
			for k in rng.randi_range(2,5):
				var pebble=on_ground(point+Vector2(rng.randf_range(-.52,.52),rng.randf_range(-.52,.52)))
				scatter("Campos","Pebble_Round_"+str(rng.randi_range(1,3)),pebble-Vector3.UP*.012,rng.randf_range(.24,.76))
		for t in range(8,int(length)-8,23):
			var curve=bend(t,length) if a.distance_to(Vector2(0,710))>5 and a.x<460 else 0.
			var verge=a+forward*t+side*(curve-5.1)
			for k in 3:
				var flower=on_ground(verge+forward*k*.86-side*(k%2)*.52)
				if not rural(flower) or paths.get_pixel(roundi(flower.x)+2000,roundi(flower.z)+1500).r<.62: continue
				if reserve(flower,.39,false):
					var variety=["Flor_Sol","Flor_Aurora","Folha_Roseta","Folha_Leque"]
					scatter("Campos",variety[(t+k)%4],flower-Vector3.UP*.025,.27+.035*k)
		var feature=18.0
		while feature<length-19:
			var curved=a.distance_to(Vector2(0,710))>5 and a.x<460
			var start=a+forward*feature+side*(5.3+(bend(feature,length) if curved else 0.))
			if rural(on_ground(start)):
				for k in 5:
					var p=on_ground(start+forward*3.2*k+side*(bend(feature+3.2*k,length)-bend(feature,length) if curved else 0.))
					var q=on_ground(start+forward*3.2*(k+1)+side*(bend(feature+3.2*(k+1),length)-bend(feature,length) if curved else 0.))
					if abs(p.y-q.y)>.75 or paths.get_pixel(roundi(p.x)+2000,roundi(p.z)+1500).r<.5: continue
					var fence=attach(load(DIR+"cerca.glb").instantiate(),props,"Cerca")
					fence.position=(p+q)*.5
					fence.rotation.y=atan2(p.z-q.z,q.x-p.x)
					fence.rotate_object_local(Vector3.BACK,atan2(q.y-p.y,3.2))
				if feature==18:
					var sign_pos=on_ground(a+forward*14+side*4.6)
					if paths.get_pixel(roundi(sign_pos.x)+2000,roundi(sign_pos.z)+1500).r>.46:
						var signpost=attach(load(DIR+"placa.glb").instantiate(),props,"Placa")
						signpost.position=sign_pos
						signpost.rotation.y=atan2(-forward.x,-forward.y)+.25
			feature+=119
	print("Trilhas ",props.get_child_count())

func on_ground(p):
	return Vector3(p.x,surface(p.x/STEP,p.y/STEP),p.y)

func rural(p):
	return p.z > -500 and p.y>2 and p.y<60 and Vector2(p.x,p.z-710).length()>66 and Vector2(p.x+730,p.z-800).length()>25 and Vector2(p.x-495,p.z+685).length()>25


func escarpas():
	var gen=RandomNumberGenerator.new()
	gen.seed=731
	for j in 32000:
		var x=gen.randi_range(-330,310)
		var z=gen.randi_range(-204,149)
		var p=16*((z+300)*W+x+400)
		if data[p+15]<8 or data[p+10]<15: continue
		if abs(height(x+1,z)-height(x-1,z))+abs(height(x,z+1)-height(x,z-1))>4.1: continue
		var origin=Vector2(x,z)*STEP
		for k in 4:
			var location=origin+Vector2.from_angle(gen.randf()*TAU)*k*.93
			var pos=on_ground(location)
			if abs(on_ground(location+Vector2(.6,0)).y-pos.y)>.32 or abs(on_ground(location+Vector2(0,.6)).y-pos.y)>.32: continue
			if not reserve(pos,.64,false): continue
			var species=["Bush_Common","Folha_Leque","Flor_Sol","Flor_Aurora"][k]
			scatter("Campos",species,pos-Vector3.UP*.09,gen.randf_range(.65,1.18) if k==0 else gen.randf_range(.24,.43))

var vista_root
var models={}
var pads=[]
func prop(kind,x,z,yaw=0.,size=1.,lift=0.):
	if not models.has(kind):
		var src=load(DIR+{"PortalPegadas":"PortalTreinador","Estandarte":"BandeiraTreinador"}.get(kind,kind)+".glb").instantiate()
		var mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
		if kind=="Florada":
			mesh=mesh.duplicate()
			for j in mesh.get_surface_count():
				var old=mesh.surface_get_material(j)
				print("Florada ",old.resource_name)
				if "Leaves" in old.resource_name:
					var petals=ShaderMaterial.new()
					petals.shader=load(DIR+"florada.gdshader")
					petals.set_shader_parameter("foliage",old.albedo_texture)
					mesh.surface_set_material(j,petals)
		models[kind]=mesh
		src.free()
	var point=on_ground(Vector2(x,z))
	if z< -1500: point.y=height(x/5.,z/5.)
	point.y+=lift
	var node=attach(MeshInstance3D.new(),vista_root,kind)
	node.mesh=models[kind]
	node.position=point
	node.rotation.y=yaw
	node.scale=Vector3.ONE*size
	var radius=0.
	match kind:
		"Moinho","Farol": radius=6.
		"Pomar","Florada": radius=4.7
		"PortalPegadas": radius=0.
		"Frutos","Velas": return node
		_: radius=1.
	if radius>0 and z>=-1500: reserve(point,radius*size,false)
	if kind=="Estandarte":
		node.visibility_range_end=235.
		node.visibility_range_end_margin=35.
		node.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	if kind in ["Moinho","Farol","PortalPegadas","Estandarte"]:
		var body=attach(StaticBody3D.new(),vista_root,"Colisao"+kind)
		body.position=point
		body.rotation.y=yaw
		var shape=attach(CollisionShape3D.new(),body,"Forma")
		var faces=node.mesh.get_faces()
		for i in faces.size(): faces[i]*=size
		var collision=ConcavePolygonShape3D.new()
		collision.set_faces(faces)
		shape.shape=collision
	if kind in ["Moinho","Farol","Pomar","Florada"]:
		pads.append([Vector2(x,z),size*({"Moinho":5.1,"Farol":5.1,"Pomar":1.2,"Florada":1.5}[kind])])
	return node

func marcos():
	vista_root=attach(Node3D.new(),world,"RotaDasPegadas")
	var mill=prop("Moinho",-35,440,.53,1.28)
	var rotor=prop("Velas",-35,440,0.,1.28)
	rotor.position=mill.transform*Vector3(0,9.4,4.36)
	rotor.rotation.y=.53
	rotor.set_script(load(DIR+"velas.gd"))
	prop("Farol",-6,1205,-2.3,1.35)
	for p in [Vector2(-6,548),Vector2(-8,560),Vector2(-12,458),Vector2(-22,450),Vector2(-30,1176),Vector2(-24,1185),Vector2(-16,1195)]:
		reserve(on_ground(p),4.,false)
	for z in [532,862]:
		prop("PortalPegadas",0,z,0,1.25)
		for side in [-1,1]:reserve(on_ground(Vector2(side*4.25,z)),1.5,false)
	for p in [Vector2(152,263),Vector2(-57,458),Vector2(106,752),Vector2(-294,694),Vector2(-110,201),Vector2(220,706)]:
		prop("Florada",p.x,p.y,p.x*.41,2.35 if p.x==152 else 1.38)
	for p in [Vector2(-25,461),Vector2(-37,467),Vector2(-50,472),Vector2(-13,480),Vector2(19,516),Vector2(33,535),Vector2(213,732),Vector2(-224,724),Vector2(11,1191)]:
		prop("Pomar",p.x,p.y,p.x,.99)
		prop("Frutos",p.x,p.y,p.x,.99)
	for p in [Vector2(-6,471),Vector2(6,508),Vector2(-6,595),Vector2(-7,838),Vector2(7,886),Vector2(-45,1189),Vector2(-16,1202),Vector2(136,272),Vector2(-235,712)]:
		prop("Estandarte",p.x,p.y,0. if p.y<700 else PI,1.05)
	print("Marcos ",vista_root.get_child_count())

func clareiras(paths):
	for pad in pads:
		if pad[0].y < -1490: continue
		var p=pad[0]
		var r=pad[1]
		for x in range(floori(p.x-r-3),ceili(p.x+r+3)):
			for z in range(floori(p.y-r-3),ceili(p.y+r+3)):
				var d=Vector2(x,z).distance_to(p)
				var c=clampf((d-r+1.4)/5.,0.,1.)
				if c<paths.get_pixel(x+2000,z+1500).r: paths.set_pixel(x+2000,z+1500,Color(c,0,0))








