import bpy, bmesh, math
from mathutils import Matrix, Vector
bm=bmesh.new()
palette=['624035','94573c','bd7847','cc905c','435963','89918b','cec3a6','e4a63e','236272','ffe098']
def piece(p,size,mat,angle=0,rounds=0):
    if rounds:
        verts=bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=rounds,radius1=.5,radius2=.5,depth=1)['verts']
    else:
        verts=bmesh.ops.create_cube(bm,size=1)['verts']
    trans=Matrix.Translation(p)@Matrix.Rotation(angle,4,'X')@Matrix.Diagonal((*size,1))
    for v in verts:
        v.co=trans@v.co
        for face in v.link_faces: face.material_index=mat
def beam(x,y,z,y2,z2,w,d,c):
    piece((x,(y+y2)/2,(z+z2)/2),(w,math.hypot(y2-y,z2-z),d),c,math.atan2(z2-z,y2-y))
for i in range(32):
    piece((0,-6+(i+.5)*.375,-.09),(5.3,.371,.18),[2,3,2,1,2][i%5])
for s in (-1,1):
    x=s*2.36
    piece((x,0,-.39),(.48,12,.44),0)
    piece((x,0,-.26),(.54,12,.09),7)
    piece((x,0,.99),(.19,12,.15),8)
    piece((x,0,1.09),(.23,12,.08),3)
    piece((x,0,.25),(.14,12,.14),1)
    for i in range(4):
        y=-6+3*i
        piece((x,y,0),(.28,.28,2.5),0)
        for z in (.18,.9,1.24):
            piece((x,y,z),(.35,.35,.085),7)
        for k in range(1,6):
            piece((x,y+.5*k,.61),(.085,.082,.63),8)
        for sign in (-1,1):
            beam(x,y+1.5,.31,y+1.5+sign*.72,.61,.15,.065,7)
            beam(x,y+1.5+sign*.72,.61,y+1.5,.92,.15,.065,7)
    for i in range(18):
        y=-6+12*i/18
        def arch(u): return -.81-2.95*(u/6)**2
        beam(x,y,arch(y),y+2/3,arch(y+2/3),.48,.38,1)
        beam(x+s*.245,y,arch(y),y+2/3,arch(y+2/3),.055,.088,7)
        if i%2==1:piece((x,y,(arch(y)-.52)/2),(.24,.23,-arch(y)-.52),8)
    piece((x,-6,-8),(1.32,1.62,13),5,0,12)
    for z in (-1.25,-1.7,-3.6,-5.9):
        piece((x,-6,z),(1.61,1.91,.29),6,0,12)
    piece((x,-6,1.45),(.19,.19,.5),8,0,12)
    piece((x,-6,1.93),(.46,.46,.62),9,0,8)
    for z in (1.63,2.26):piece((x,-6,z),(.62,.62,.11),8,0,8)
    for k in (-1,1):
        for l in (-1,1):piece((x+k*.16,-6+l*.16,1.93),(.046,.046,.62),4)
    piece((x,-6,2.39),(.35,.35,.18),7,0,8)
    piece((x,-6,2.56),(.14,.14,.21),7,0,8)
piece((0,-6,-.87),(6.27,.72,.54),4)
bmesh.ops.bevel(bm,geom=list(bm.edges),offset=.019,segments=2,affect='EDGES',clamp_overlap=True)
mesh=bpy.data.meshes.new('Passarela da Enseada')
bm.to_mesh(mesh)
bm.free()
obj=bpy.data.objects.new('Enseada',mesh)
bpy.context.collection.objects.link(obj)
for hexcode in palette:
    m=bpy.data.materials.new('Ponte_'+hexcode)
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=tuple((int(hexcode[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
    bs.inputs['Roughness'].default_value=.66
    if hexcode=='ffe098':
        bs.inputs['Emission Color'].default_value=(1,.57,.16,1)
        bs.inputs['Emission Strength'].default_value=1.6
    mesh.materials.append(m)
bpy.ops.object.select_all(action='DESELECT')
obj.select_set(True)
bpy.context.view_layer.objects.active=obj
bpy.ops.export_scene.gltf(filepath='C:/Poke3DS/world/kanto/enseada.glb',use_selection=True,export_format='GLB')
print(len(mesh.polygons),obj.dimensions)

