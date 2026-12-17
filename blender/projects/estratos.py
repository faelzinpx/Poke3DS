import bpy, math, random
from math import sin,cos,pi
def sculpt(seed):
    rng=random.Random(219+seed)
    def r(a,b):return rng.uniform(a,b)
    # x follows the contour, -y faces the valley, z interpolates foot to crest.
    verts=[]; faces=[]
    count=5+seed%6
    spans=[r(.52,1.65) for i in range(count)]
    total=sum(spans)
    edge=-.5
    steps=[(.26,-.68),(.58,-.32),(.55,.04),(.47,.19),(.39,.23),(.38,.39),(.295,.43),(.33,.46),(.31,.6),(.27,.74),(.215,.79),(.256,.81),(.23,.92),(.18,.975),(.092,1),(-.11,1.012),(-.36,.95),(-.56,.57),(-.6,-.42)]
    n=len(steps)
    for j,span in enumerate(spans):
        w=span/total
        depth=r(-.13,.13)
        crown=r(-.25,.085)
        slant=r(-.38,.13)
        seam=r(-.21,.2)
        tilt=r(-.085,.085)
        for k,(u,off) in enumerate([(0,-.19),(.055,-.042),(.16,.008),(.49,.034),(.79,.028),(.94,-.022)]):
            for m,(y,z) in enumerate(steps):
                x=edge+w*u
                shift=.021*sin(seed+x*7+z*2)+.025*cos(8*x+seed)*z
                cut=sin(11*x+seed+z*3)
                lift=crown+tilt*(u-.5)+.038*cut
                front=depth+off+slant*(z-.45)+.047*cut
                if k==0:
                    lift=-.185+.047*cut
                    front=-.13+.052*cut
                if 4<=m<=7:z+=seam*.64
                if 9<=m<=12:z-=seam*.43
                front+=.055*sin(seed*7+x*29+z*4)+r(-.024,.024)
                y+=front*r(.87,1.12) if m<15 else r(-.03,.03)
                z+=lift*max(0,z)+r(-.018,.018)
                verts.append((x+shift,-y,z))
                if j or k:
                    a=len(verts)-1
                    b=a+1 if m<n-1 else a+1-n
                    faces.append((a-n,a,b,b-n))
        edge+=w
    faces.extend([tuple(reversed(range(n))),tuple(range(len(verts)-n,len(verts)))])
    name="Estrato"+str(seed)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    for p in mesh.polygons:p.use_smooth=True
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    bpy.ops.export_scene.gltf(filepath="C:/Poke3DS/world/kanto/"+name+".glb",use_selection=True)
    bpy.data.objects.remove(obj,do_unlink=True)
for i in range(12):sculpt(i)
