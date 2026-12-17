import bpy,bmesh,math,random
from mathutils import Matrix,Vector
def part(p,size,c,a=0,sides=0):
    if sides:
        vs=bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=sides,radius1=.5,radius2=.5,depth=1)['verts']
    else:
        vs=bmesh.ops.create_cube(bm,size=1)['verts']
    matrix=Matrix.Translation(p)@Matrix.Rotation(a,4,'Y')@Matrix.Diagonal((*size,1))
    for v in vs:
        v.co=matrix@v.co
        for face in v.link_faces:face.material_index=c
def save(name):
    if name!='relva':
        bmesh.ops.bevel(bm,geom=list(bm.edges),offset=.014,segments=3,affect='EDGES',clamp_overlap=True)
    mesh=bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    for color in ['724131','a7673b','d39954','215965','e7b54d','fff0bc']:
        mat=bpy.data.materials.new(name+color)
        mat.use_nodes=True
        bs=mat.node_tree.nodes.get('Principled BSDF')
        bs.inputs['Base Color'].default_value=tuple((int(color[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
        mesh.materials.append(mat)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    bpy.ops.export_scene.gltf(filepath='C:/Poke3DS/world/kanto/'+name+'.glb',use_selection=True,export_format='GLB')
    print(name,len(mesh.polygons))
    bpy.data.objects.remove(obj,do_unlink=True)
bm=bmesh.new()
for x in [-1.5,1.5]:
    part((x,0,.39),(.17,.2,1.52),0)
    part((x,0,1.04),(.205,.235,.09),3)
    part((x,0,1.15),(.21,.24,.105),2)
    for z in [.38,.84]:
        part((x,-.14,z),(.06,.05,.06),4,0,8)
for z in [.38,.84]:
    part((0,-.079,z),(3.18,.099,.158),1)
    part((0,-.08,z+.076),(3.16,.105,.025),2)
save('cerca')
bm=bmesh.new()
part((0,0,1),(.185,.19,2.67),0)
for z in [.29,1.31,2.28]:part((0,0,z),(.215,.215,.092),4)
part((0,0,2.4),(.32,.32,.16),3,0,8)
part((0,0,2.57),(.155,.155,.23),4,0,8)
for d,z,c in [(1,2.04,3),(-1,1.58,1)]:
    part((d*.24,-.165,z),(1.45,.13,.39),c)
    part((d*.95,-.165,z),(.278,.13,.278),c,.785)
    for k in [-1,1]:
        part((d*.84,-.242,z+k*.055),(.17,.035,.044),5,d*k*.76)
    part((d*.42,-.24,z),(.33,.035,.04),5)
    part((d*.11,-.245,z),(.153,.04,.153),4,.785)
    for k in [-1,1]:part((d*.25,-.236,z+k*.162),(1.33,.023,.02),2)
save('placa')
bm=bmesh.new()
r=random.Random(42)
for i in range(13):
    a=r.random()*6.28
    x,y=r.uniform(-.24,.24),r.uniform(-.24,.24)
    w=r.uniform(.017,.042)
    h=r.uniform(.16,.36)
    verts=[]
    for level,side in [(0,-1),(0,1),(.6,1),(1,0),(.6,-1)]:
        bend=h*.48*level**2
        span=side*w*(1-level*.62)
        verts.append(bm.verts.new((x+math.cos(a)*span+math.sin(a)*bend,y+math.sin(a)*span-math.cos(a)*bend,h*level-.026)))
    bm.faces.new(verts)
save('relva')
