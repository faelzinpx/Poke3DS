import bpy, math, random
from math import sin,cos,pi
root="C:/Poke3DS/world/kanto/"
def cliff(seed):
    rng=random.Random(726+seed)
    def r(a,b):return rng.uniform(a,b)
    v=[]; faces=[]
    def block(x,y,w,d,h,lean):
        start=len(v)
        n=36
        power=r(.43,.89)
        phase=r(0,6)
        def curve(t):return math.copysign(abs(t)**power,t)
        angles=[2*pi*(i+r(-.27,.27))/n for i in range(n)]
        chips=[r(-.14,.092) for i in angles]
        for j,(z,rad) in enumerate([(-1.45,.4),(-.76,.86),(-.44,1.03),(-.2,.93),(-.14,1.02),(.13,.95),(.29,1),(.415,.89),(.49,.69),(.51,.33)]):
            for i,a in enumerate(angles):
                t=a+.08*z
                b=rad*(1+chips[i]+.055*sin(a*5+phase)+r(-.062,.062))
                v.append((x+w*b*curve(cos(t))+lean*z,y+d*b*curve(sin(t))-.26*min(z,0)+.12*z*math.sin(seed+1),(z+b*(.04*cos(3*a+phase)+.033*sin(a)+r(-.016,.016)))*h))
                if j:
                    u=start+(j-1)*n
                    k=(i+1)%n
                    faces.append((u+i,u+k,u+n+k,u+n+i))
        faces.extend([tuple(range(start+n-1,start-1,-1)),tuple(range(start+9*n,start+10*n))])
    lean=r(-.28,.29)
    block(0,0,.43,.37,1,lean)
    for i in range(3+seed%3):
        block(-.4+i*.8/(2+seed%3),-.245+r(-.08,.07),r(.11,.23),r(.155,.26),r(.33,1.03),lean+r(-.04,.04))
    name="Laje"+str(seed)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(v,[],faces)
    mesh.update()
    for p in mesh.polygons:p.use_smooth=True
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    bpy.ops.export_scene.gltf(filepath=root+name+".glb",use_selection=True)
    bpy.data.objects.remove(obj,do_unlink=True)
for i in range(5):cliff(i)






