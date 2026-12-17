import bpy, math, random
from math import sin,cos,pi
from mathutils import Vector
root="C:/Poke3DS/world/kanto/"
wood="59373a"; oak="a55e37"; linen="fff0cc"; gold="f9b84b"; jade="238881"; sea="16526a"; ink="26324a"; coral="cf4637"; slate="686985"; pearl="c7bcaf"; mint="78dae0"; berry="fc5262"
v=[];f=[];colors=[];smooth=[]
def face(ids,c,s=False):
    f.append(ids);colors.append(c);smooth.append(s)
def band(p,q,a,b,c,n=32,phase=0,s=True,cap=True):
    axis=(Vector(q)-Vector(p)).normalized()
    u=axis.cross(Vector((0,1,0)))
    if u.length<.01:u=Vector((1,0,0))
    u.normalize()
    w=axis.cross(u)
    start=len(v)
    for pos,rad in [(p,a),(q,b)]:
        for j in range(n):
            t=phase+2*pi*j/n
            v.append(Vector(pos)+(u*cos(t)+w*sin(t))*rad)
    for j in range(n):
        i=start+j;k=start+(j+1)%n
        face((i,k,k+n,i+n),c,s)
    if cap:
        face(tuple(reversed(range(start,start+n))),c)
        face(tuple(range(start+n,start+2*n)),c)
def drum(z,h,r,t,c,x=0,y=0,n=40):
    band((x,y,z),(x,y,z+h),r,t,c,n)
def rod(p,q,r,c):band(p,q,r,r,c,12)
def ball(x,y,z,a,b,d,c,n=16):
    start=len(v)
    for j in range(11):
        e=pi*(j/10-.5)*.998
        for i in range(n):
            t=i*2*pi/n
            v.append((x+a*cos(e)*cos(t),y+b*cos(e)*sin(t),z+d*sin(e)))
            if j:
                u=start+(j-1)*n+i;w=start+(j-1)*n+(i+1)%n
                face((u,w,w+n,u+n),c,True)
def box(x,y,z,a,b,d,c,t=0):
    i=len(v)
    for l in [-1,1]:
        for m,o in [(-1,-1),(1,-1),(1,1),(-1,1)]:
            v.append((x+(a*m*cos(t)-b*o*sin(t))/2,y+(a*m*sin(t)+b*o*cos(t))/2,z+d*l/2))
    for ids in [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
        face(tuple(i+j for j in ids),c)
def ring(p,r,w,c,t=0,n=48):
    start=len(v)
    for j in range(n):
        a=2*pi*j/n
        for k in range(8):
            b=pi*k/4;d=r+w*cos(b)
            y=w*sin(b);z=d*sin(a)
            v.append((p[0]+d*cos(a),p[1]+y*cos(t)-z*sin(t),p[2]+z*cos(t)+y*sin(t)))
            i=start+j*8+k;h=start+j*8+(k+1)%8
            face((i,h,start+(h-start+8)%(8*n),start+(i-start+8)%(8*n)),c,True)
# Adapted from the red and white sphere in the uploaded Kanto plaza.
def esfera(x,y,z,r,depth=1.,floor=False):
    def pt(u,b,h):
        if floor:return (x+r*u,y+r*h,z-depth*r*b)
        return (x+r*u,y+depth*r*b,z+r*h)
    start=len(v)
    n=48
    for j in range(25):
        a=(j-12)*pi/24
        for i in range(n):
            t=2*pi*i/n
            v.append(pt(cos(a)*cos(t),cos(a)*sin(t),sin(a)))
            if j:
                k=start+(j-1)*n+i
                l=start+(j-1)*n+(i+1)%n
                face((k,l,l+n,k+n),"172235" if j in [12,13] else ("fa263b" if j>13 else "fffdf7"),True)
    for a,b,w,c in [(.91,1.03,.345,"172235"),(1.015,1.073,.23,"fffdf7"),(1.06,1.094,.15,"d1e6ed")]:
        band(pt(0,-a,0),pt(0,-b,0),r*w,r*w,c,40)
def save(name,bevel=.035):
    m=bpy.data.meshes.new(name)
    m.from_pydata(v,[],f);m.update()
    palette=[]
    for c in colors:
        if c in palette:continue
        palette.append(c)
        mat=bpy.data.materials.new(name+c)
        mat.use_nodes=True
        bs=next(node for node in mat.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
        rgb=tuple((int(c[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
        bs.inputs[0].default_value=rgb
        if c in [mint,"ffc559","ba91ff"]:
            bs.inputs["Emission Color"].default_value=rgb
            bs.inputs["Emission Strength"].default_value=1.45
        m.materials.append(mat)
    for i,p in enumerate(m.polygons):
        p.material_index=palette.index(colors[i]);p.use_smooth=smooth[i]
    ob=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(ob)
    bpy.ops.object.select_all(action="DESELECT");ob.select_set(True)
    bpy.context.view_layer.objects.active=ob
    if bevel:
        mod=ob.modifiers.new("Bordas","BEVEL");mod.width=bevel;mod.segments=3
        mod.harden_normals=True
    bpy.ops.export_scene.gltf(filepath=root+name+".glb",use_selection=True,export_apply=True)
    bpy.data.objects.remove(ob,do_unlink=True)
    v.clear();f.clear();colors.clear();smooth.clear()
red="e83942";wine="952440";ice="e5f6f5";glass="3895b0";blue="175271";light="fff3bd"
def rounded(x,y,z,w,d,h,r,c):
    start=len(v)
    for dz in [0,h]:
        for j in range(4):
            for k in range(9):
                a=pi*(j+k/8)/2
                v.append((x+(w/2-r)*(1 if j in [0,3] else -1)+r*cos(a),y+(d/2-r)*(1 if j<2 else -1)+r*sin(a),z+dz))
    for i in range(36):
        a=start+i;b=start+(i+1)%36
        face((a,b,b+36,a+36),c,True)
    face(tuple(reversed(range(start,start+36))),c)
    face(tuple(range(start+36,start+72)),c)
def plant(x,y):
    drum(.08,.61,.29,.42,linen,x,y)
    drum(.64,.13,.46,.46,sea,x,y)
    for j in range(12):
        a=j*2.4
        p=Vector((x,y,.7))
        b=p+Vector((cos(a)*.32,sin(a)*.32,.46+.24*sin(j)))
        band(p,b,.032,.148,jade,10)
        band(b,b+(b-p)*.81,.148,.005,["499656","92be45","3faa83"][j%3],10)

for z,h,r,t,c in [(-.2,.48,9,8.9,pearl),(.28,.19,8.72,8.6,linen),(.47,.35,7.8,7.94,sea),(.82,.12,8,8,gold),(.94,.17,8.12,8.1,linen),(1.11,.02,7.54,7.54,"21bdce"),(1.12,.6,2.8,2.4,ice),(1.7,.22,2.46,2.48,gold),(1.9,1.63,1.87,1.13,sea),(3.48,.3,1.28,2.16,linen),(3.78,.14,2.16,2.16,gold)]:
    drum(z,h,r,t,c,n=96)
for r in [7.42,2.98,3.16]:ring((0,0,1.14),r,.036,mint,pi/2,96)
esfera(0,0,5.85,2.32)
for i in range(12):
    a=i*pi/6
    def radial(r,z):return (sin(a)*r,cos(a)*r,z)
    rod(radial(1.86,1.94),radial(1.23,3.51),.096,gold)
    for k in range(21):
        t=k/20
        p=radial(2+4*t,3.83+4.8*t-7.5*t*t)
        if k:rod(prev,p,.092,"58deed")
        prev=p
    for j in range(3):ball(p[0]+.22*sin(j*2),p[1]+.22*cos(j*2),1.2,.19,.19,.15,ice)
    ring(p,.49,.033,mint,pi/2,24)
save("FonteTreinadores",.018)
rounded(0,0,-.52,17,25,.7,1.65,sea)
rounded(0,0,.18,16.95,24.95,.08,1.6,linen)
rounded(0,0,.26,16.5,24.5,.06,1.45,"309983")
rounded(0,0,.32,13.1,19.1,.012,.22,"6eb568")
box(0,0,.343,13,.15,.017,ice)
for s in [-1,1]:
    box(s*6.5,0,.34,.14,19,.02,ice)
    box(0,s*9.5,.34,13,.14,.02,ice)
    rounded(0,s*10.73,.329,4.5,1.6,.028,.64,red if s>0 else glass)
    for x in [-7.54,7.54]:
        y=s*10.7
        drum(.32,.71,.47,.34,sea,x,y)
        drum(1,1.76,.17,.14,linen,x,y)
        drum(2.72,.2,.36,.41,gold,x,y)
        esfera(x,y,3.32,.52)
        for j in range(3):drum(.61,.09,.13,.13,light,(j-1)*.39+x*.76,y)
ring((0,0,.35),3.49,.084,ice,pi/2,96)
esfera(0,0,.357,3.21,.014,True)
save("QuadraTreino",.009)
for x in [-1.17,1.17]:
    rounded(x,0,-.16,.32,.9,.69,.12,sea)
    rounded(x,.33,.49,.24,.21,.94,.07,sea)
    rounded(x,0,.73,.24,.92,.12,.09,gold)
for i in range(4):rounded(0,-.34+i*.205,.48,3.13,.19,.1,.06,oak)
for i in range(3):rounded(0,.21,.81+i*.21,3.13,.14,.198,.06,oak)
esfera(0,.109,1.11,.342,.18)
save("BancoTreinador",.023)

for x in [-3.4,3.4]:
    drum(-1,1.6,.76,.68,slate,x)
    drum(.52,5,.41,.32,coral,x)
    for z in [.63,1.1,4.48,5.25]:drum(z,.19,.51,.49,gold,x)
    rod((x,0,3.65),(x*.62,0,5.12),.17,oak)
    for side in [-1,1]:
        y=side*.71
        rod((x,0,4.58),(x,y,4.58),.06,wood)
        ball(x,y,4,.34,.34,.48,"ffc559")
        for z in [3.56,4.38]:drum(z,.12,.26,.26,wood,x,y)
box(0,0,5,9,.57,.41,wood)
for j in range(-10,11):
    x=j*.5;z=5.68+.024*x*x
    for k in range(4):
        box(x,0,z+k*.16,.53,2.1-.48*k,.2,[jade,sea,jade,gold][k])
    if j%2==0:
        rod((x,-1,z),(x,-1,z-.12),.11,gold)
band((0,-1.22,5.34),(0,-.78,5.34),.99,.99,coral)
ring((0,-1.24,5.34),.93,.071,gold)
esfera(0,-1.26,5.34,.84,.18)
esfera(0,1.13,5.34,.84,.18)
save("PortalTreinador")

drum(-.68,3.78,.18,.15,wood)
box(.4,0,3,1.55,.23,.21,oak)
box(.65,0,2.12,.96,.097,1.5,sea)
box(.65,-.02,1.4,.99,.129,.12,gold)
for x in [.3,1]:rod((x,0,3),(x,0,2.74),.058,gold)
esfera(.65,-.08,2.12,.406,.16)
esfera(0,0,3.31,.221)
save("BandeiraTreinador",.012)
