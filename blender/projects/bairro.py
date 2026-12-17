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


def roof(x,y,z,w,d,h,c,front=False):
    def pt(u,b,k):return (x-b,y+u,z+k) if front else (x+u,y+b,z+k)
    def slab(corners,col):
        j=len(v);v.extend([pt(*p) for p in corners])
        for ids in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
            face(tuple(j+t for t in ids),col)
    for s in [-1,1]:
        a,b=sorted([0,s*d/2])
        slab([(u,t,k+h*(1-abs(t)*2/d)) for k in [-.23,.03] for u,t in [(-w/2,a),(w/2,a),(w/2,b),(-w/2,b)]],c)
        for i in range(1,10):
            t=s*d*i/18
            rod(pt(-w/2,t,h*(1-i/9)),pt(w/2,t,h*(1-i/9)),.063,c)
        for u in [-w/2,w/2]:
            rod(pt(u,0,h),pt(u,s*d/2,0),.106,linen)
        if s==1:continue
        j=len(v)
        for u in [-w/2+.48,w/2-.48]:
            v.extend([pt(u,t,k) for t,k in [(-d/2+.28,-.3),(d/2-.28,-.3),(0,h-.12)]])
        face((j+2,j+1,j),linen);face((j+3,j+4,j+5),linen)

    rod(pt(-w/2,0,h),pt(w/2,0,h),.16,c)
def window(x,y,z,w=1.62,h=1.54,flowers=False):
    box(x,y,z,w+.28,.19,h+.25,linen)
    box(x,y-.11,z,w,.09,h,sea)
    box(x,y-.17,z,w-.14,.056,h-.15,"59a4c5")
    box(x,y-.21,z,.084,.07,h,ice)
    box(x,y-.21,z+.22,w,.07,.075,ice)
    box(x,y-.18,z-h/2-.09,w+.39,.38,.15,pearl)
    if flowers:
        box(x,y-.34,z-h/2-.22,w+.1,.44,.28,oak)
        for j in range(7):
            a=x+(j-3)*w/7
            ball(a,y-.39,z-h/2,.18,.19,.16,"479650",8)
            ball(a,y-.47,z-h/2+.12+.048*sin(j*4),.105,.106,.099,[berry,linen,gold][j%3],8)
def entry(x,y,c):
    rounded(x,y-.49,0,2.44,1.34,.19,.24,pearl)
    rounded(x,y-.36,.19,2.03,.94,.15,.13,linen)
    box(x,y,1.55,1.82,.26,2.79,linen)
    box(x,y-.15,1.55,1.49,.15,2.52,c)
    box(x,y-.24,1.014,1.09,.077,.84,wood)
    box(x,y-.24,2.09,1.12,.08,.95,sea)
    for t in [-.26,.26]:box(x+t,y-.29,2.09,.46,.05,.81,glass)
    ball(x+.55,y-.35,1.4,.097,.097,.097,gold)
    box(x+.99,y-.21,2.28,.32,.27,.56,wood)
    box(x+.99,y-.36,2.28,.25,.18,.39,"ffc559")
for i in range(6):
    c=["df493c","2579b3","2a9b82","f58732","7361ab","bb334c"][i]
    wall=["fff1d6","f3fcff","ffdfa1","fff9df","ffdfcd","feefcf"][i]
    high=i in [1,3,4]
    h=6.48 if high else 3.84
    w=[8.4,7.7,8.87,8.41,7.9,8.66][i]
    x=[-1.98,0,1.94,-1.95,1.88,0][i]
    rounded(0,0,-.09,w,6.6,h,.18,wall)
    rounded(0,0,0,w+.16,6.76,.54,.15,"b79381")
    for t in [-1,1]:
        for j in [-1,1]:
            box(t*(w/2-.16),j*3.18,h/2,.36,.36,h,linen)
            for z in ([1.94,4.92] if high else [1.94]):
                box(t*w/2,j*1.4,z,.23,1.8,1.8,linen)
                box(t*(w/2+.125),j*1.4,z,.1,1.6,1.59,glass)
                box(t*(w/2+.18),j*1.4,z,.07,.09,1.59,ice)
            box(j*1.87,3.32,2,1.96,.22,1.87,linen)
            box(j*1.87,3.45,2,1.75,.12,1.63,glass)
            box(j*1.87,3.53,2,.09,.06,1.63,ice)
    entry(x,-3.36,c)
    if x:window(-x*.85,-3.36,2,2.42,1.62,True)
    else:
        for t in [-1,1]:window(t*2.52,-3.36,2,1.54,1.47,True)
    if high:
        rounded(0,0,3.24,w+.26,6.84,.19,.13,c)
        for t in [-1,1]:window(t*1.92,-3.34,4.89,1.91,1.56,i==3)
    if i in [1,4]:
        roof(0,0,h,7.65,w+1,2.19,c,True)
        band((0,-3.4,h+.58),(0,-3.61,h+.58),.49,.49,sea)
        ring((0,-3.65,h+.58),.47,.07,linen)
    else:roof(0,0,h,w+1,7.65,2.26 if i!=2 else 1.46,c)
    if i in [0,3,5]:
        roof(x,-3.74,3.28,2.6,3.54,1.12,c,True)
        for t in [-1,1]:drum(.05,3.11,.117,.117,linen,x+t*1.48,-4.59)
    if i in [1,4]:
        b=0 if i==1 else -1.58
        rounded(b,-3.91,3.14,4.51,1.47,.21,.14,wood)
        for k in range(-6,7):box(b+k*.34,-4.53,3.77,.074,.074,.92,linen)
        box(b,-4.53,4.24,4.31,.14,.13,oak)
        for t in [-1,1]:box(b+t*2.04,-3.96,3.78,.094,1.16,.88,linen)
    if i in [2,4]:
        for k in range(-4,5):
            box(x+.34*k,-3.87,3.09,.34,1.25,.14,c if k%2==0 else linen)
            ball(x+.34*k,-4.45,3.05,.17,.11,.18,c if k%2==0 else linen)
    if i in [0,1,3,5]:
        box(2.35,.98,h+1,.87,.87,3.38,"b46752")
        box(2.35,.98,h+2.69,1.04,1.04,.23,linen)
    plant(-3.23 if x>=0 else 3.23,-4.18)
    drum(-.09,1.16,.09,.09,wood,3.79,-5.16)
    rounded(3.79,-5.16,1,.61,.76,.46,.13,c)
    box(3.79,-5.55,1.26,.41,.035,.068,ink)
    save("Moradia"+str(i),.026)

# Research station
rounded(0,0,-.14,17,9,.46,.8,sea)
rounded(0,0,.31,16.9,8.9,.12,.78,ice)
for t in [-1,1]:
    x=5.49*t
    rounded(x,0,.4,5.82,8,5.03,.61,ice)
    rounded(x,0,.4,5.94,8.12,.71,.61,sea)
    window(x,-4.04,2.89,4.02,2.36)
    for j in [-1,1]:
        box(t*8.4,j*1.65,2.84,.17,2.85,2.41,glass)
        box(t*8.51,j*1.65,2.84,.084,.11,2.41,ice)
    rounded(x,0,5.21,6.18,8.4,.36,.74,sea)
    rounded(x,0,5.57,6.16,8.4,.19,.74,gold)
    roof(x,0,5.95,6.32,8.78,1.74,red)
    plant(7.52*t,-4.91)
    drum(.05,5.31,.24,.24,sea,2.7*t,-5.12)
    for z in [.4,4.62]:drum(z,.23,.32,.32,mint,2.7*t,-5.12)
rounded(0,.85,.39,5.34,6.36,.12,.16,"d2e1d8")
box(0,3.77,3.1,5.63,.32,5.6,blue)
for t in [-1,1]:
    box(t*2.55,.5,2.69,.19,6.8,4.65,ice)
    for j in range(3):
        box(t*2.39,j*1.92-1,2.54,.18,1.68,2.36,glass)
        for k in range(4):box(t*2.27,j*1.92-1,1.72+k*.5,.13,1.36,.083,mint)
rounded(0,-.18,.38,5.24,8.3,.09,.11,"bfdede")
rounded(0,-4.81,0,5.11,2,.21,.34,pearl)
rounded(0,-4.43,.2,4.68,1.71,.22,.31,ice)
rounded(0,-1.55,.46,3.67,1.16,.77,.32,blue)
rounded(0,-1.55,1.23,3.91,1.32,.14,.34,ice)
for i in range(-1,2):
    drum(1.37,.096,.43,.43,[jade,red,glass][i+1],i*1.08,-1.55)
    esfera(i*1.08,-1.55,1.8,.36)
    box(i*1.54,3.48,2.81,1.44,.18,1.28,ink)
    box(i*1.54,3.36,2.81,1.28,.12,1.15,glass)
    for j in range(6):box(i*1.54-.47+.19*j,3.29,2.69,.11,.04,.26+.47*sin(i+j)**2,mint)
rounded(0,-.76,5,6.47,10.16,.42,.69,sea)
rounded(0,-.76,5.42,6.53,10.24,.18,.71,mint)
rounded(0,0,5.58,6.13,8.56,2.38,.84,ice)
rounded(0,0,6.17,6.19,8.62,1.3,.84,glass)
rounded(0,0,7.86,6.52,8.94,.32,.87,sea)
drum(8.18,.33,2.83,2.83,linen)
ball(0,0,8.44,2.72,2.72,2.31,"44a3bd",40)
for k in range(12):
    a=k*pi/6
    for j in range(8):
        def dome(t):return (2.73*cos(t)*cos(a),2.73*cos(t)*sin(a),8.44+2.33*sin(t))
        rod(dome(j*pi/16),dome((j+1)*pi/16),.061,ice)
drum(10.72,.25,.47,.42,gold)
drum(10.96,1.54,.081,.046,sea)
ball(0,0,12.53,.16,.16,.16,"ffc559")
for t in [-1,1]:box(t*1.67,-4.87,5.97,.14,1.69,1.39,blue)
box(0,-5.76,6.23,5.21,.31,1.65,sea)
esfera(-1.56,-5.94,6.24,.68,.22)
for i,letter in enumerate(["100100100100111","010101111101101","110101110101110"]):
    for j,b in enumerate(letter):
        if b=="1":box(-.4+i*.91+j%3*.209,-5.96,6.68-j//3*.22,.216,.109,.226,ice)
save("LaboratorioCampo",.028)
