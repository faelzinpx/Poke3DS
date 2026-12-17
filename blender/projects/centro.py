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
# structural envelope
rounded(0,0,-.43,16.25,12.4,.51,.56,slate)
for i in range(-8,8):
    for j in range(-6,6):box(i+.5,j+.5,.08,.995,.995,.05,ice if (i+j)%2 else "c8e4e7")
box(0,5.88,2.87,16,.3,5.7,linen)
for s in [-1,1]:
    box(s*7.86,0,2.87,.32,12,5.7,linen)
    box(s*4.8,-5.86,2.87,6.4,.33,5.7,ice)
    for z,h,c in [(.44,.67,blue),(1.01,.16,coral),(4.41,.24,sea)]:
        box(s*4.85,-5.86,z,6.48,.44,h,c)
        box(s*7.86,0,z,.42,12,h,c)
    for x in [1.83,7.55]:
        drum(.05,4.92,.33,.33,blue,s*x,-6)
        for z in [.19,4.03]:drum(z,.19,.39,.39,gold,s*x,-6)
    for side in [-1,1]:
        y=-5.86+side*.20
        box(s*4.75,y,2.75,4.56,.13,2.55,sea)
        for i in range(3):
            box(s*4.75+(i-1)*1.45,y+side*.066,2.75,1.35,.08,2.32,glass)
            box(s*4.75+(i-1)*1.45,y+side*.11,3.61,1.35,.04,.45,"85d8e1")
    for y in [-3,0,3]:
        box(7.86*s,y,3.1,.51,2.48,2.45,blue)
        box(7.86*s,y,3.1,.56,2.27,2.17,glass)
        box(7.86*s,y,3.1,.62,.12,2.17,ice)
    plant(6.98*s,-4.8)
    plant(6.81*s,4.82)
box(0,-5.86,4.85,3.25,.37,1.66,sea)
for z,w,d,h,c in [(4.83,17.23,13.34,.38,wine),(5.19,17.45,13.53,.48,red),(5.65,17.29,13.38,.16,linen),(5.8,17.12,13.24,.29,red),(6.07,16.26,12.6,.72,ink),(6.8,16.82,13.01,.48,red)]:
    rounded(0,0,z,w,d,h,1.52,c)
for i in range(9):
    a=i*pi/18
    rounded(0,0,7.23+1.42*sin(a),12.7+4*cos(a),9+4*cos(a),.26,1.65,"fa5252" if i>5 else red)
for i in range(-5,6):box(i*1.15,-6.32,6.43,1.04,.11,.39,glass)
# projecting arcade and crest
rounded(0,-6.38,4.13,6.45,3.41,.29,1.1,blue)
rounded(0,-6.38,4.42,6.63,3.59,.26,1.2,red)
rounded(0,-6.38,4.68,6.38,3.37,.12,1.1,gold)
for r,y,c in [(2.33,-6.93,wine),(2.13,-7.14,red),(1.65,-7.28,sea)]:
    band((0,y,6.81),(0,-5.82,6.81),r,r,c,64)
ring((0,-7.29,6.81),1.65,.094,gold)
esfera(0,-7.32,6.81,1.54,.24)
for s in [-1,1]:
    box(s*1.61,-5.88,2.12,.11,.54,4.1,mint)
    for x in [2.37,6.89]:
        drum(-.15,.76,.39,.44,slate,x*s,-6.81)
        drum(.62,.25,.44,.42,"ffc559",x*s,-6.81)
rounded(0,-6.92,-.16,4.5,2.15,.252,.49,pearl)
rounded(0,-4.75,.108,3.35,1.86,.046,.32,red)
save("Centro",.032)
# door, local centre
box(0,0,2.08,1.61,.123,4,blue)
box(0,-.05,2.17,1.43,.09,3.39,glass)
for z in [1.18,3.35]:box(0,0,z,1.63,.24,.093,mint)
box(0,0,.27,1.62,.23,.27,red)
save("FolhaPorta",.021)
# Lobby
rounded(0,2.02,.11,7.8,2.12,.24,.89,blue)
rounded(0,2.02,.34,7.63,2.03,.88,.84,red)
rounded(0,2.02,.83,7.66,2.05,.12,.82,linen)
rounded(0,2.02,1.21,7.95,2.31,.17,.88,linen)
band((0,.84,.78),(0,1.23,.78),.56,.56,blue)
esfera(0,.825,.78,.495,.22)
for j in range(6):
    x=(j-2.5)*.77
    drum(1.38,.08,.319,.315,ink,x,1.84)
    drum(1.46,.053,.275,.275,mint,x,1.84)
    esfera(x,1.84,1.784,.282)
for s in [-1,1]:
    x=s*3.16
    box(x,2,1.61,.14,.21,.53,sea)
    box(x,2,2.01,1.03,.14,.73,ink)
    box(x,1.92,2.01,.91,.035,.58,"103746")

    for j in range(3):
        x=s*6.48;y=-3.37+1.22*j
        rounded(x,y,.12,1.34,1.15,.4,.18,blue)
        rounded(x,y,.51,1.35,1.17,.27,.18,"ff805e")
        rounded(x+s*.53,y,.67,.34,1.16,.98,.16,red)
    # treatment couches
    x=s*5.72
    rounded(x,3.08,.13,2.41,3.2,.67,.44,sea)
    rounded(x,3.08,.73,2.52,3.32,.28,.47,ice)
    rounded(x,3.08,.98,2.24,3,.17,.36,"60cbcb")
    ball(x,4,1.23,.92,.49,.21,linen)
    box(x,4.98,1.72,2.31,.27,3.17,sea)
    box(x,4.82,2.42,2.12,.12,1.27,ink)
    box(x,4.738,2.42,2.01,.052,1.14,"103746")
    for j in range(4):
        box(s*(3.41+j*.39),5.55,2.46,.24,.21,4.53,oak)
box(0,5.49,2.46,6.65,.47,4.81,blue)
band((0,5.1,3.15),(0,5.33,3.15),1.3,1.3,red)
ring((0,5.1,3.15),1.29,.059,mint)
esfera(0,5.075,3.15,1.205,.21)
for s in [-1,1]:
    for j in range(3):
        x=s*2.35;z=.98+1.11*j
        box(x,5.04,z,1.47,.47,.12,linen)
        for k in range(4):
            a=x+(k-1.5)*.31
            drum(z+.06,.45,.117,.117,[coral,jade,gold,ice][(j+k)%4],a,5)
            drum(z+.46,.11,.096,.096,linen,a,5)
for x in [-4.4,0,4.4]:
    for y in [-2.49,2.46]:
        drum(4.54,.26,.87,.84,sea,x,y)
        drum(4.49,.088,.81,.81,"ffc559",x,y)
drum(.108,.035,1.85,1.85,blue,0,-1.9)
drum(.143,.018,1.7,1.7,jade,0,-1.9)
ring((0,-1.9,.169),1.51,.039,linen,pi/2)
esfera(0,-1.9,.169,1.452,.015,True)
# Layered canopy, warm soffits and narrow pools of light
box(0,0,4.825,15.62,11.58,.14,"b2c5ce")
for s in [-1,1]:
    for j in range(7):
        box(s*(5.16+j*.37),0,4.7,.285,11.5,.16,"bd805c")
    box(s*4.85,0,4.68,.17,11.45,.16,blue)
    box(s*4.69,0,4.67,.084,11.46,.085,mint)
    for j in range(6):
        box(s*7.53,-5+j*2,4.29,.22,.19,1.04,oak)
    box(s*7.53,0,4.39,.34,11.41,.23,blue)
    box(s*7.51,0,4.26,.33,11.36,.062,"ffc559")
    for j in range(12):
        box(s*7.51,-5.4+j*.97,.81,.18,.905,1.28,"b97550" if j%2 else "c98a60")
    box(s*7.47,0,1.5,.28,11.46,.11,wood)
    # beds, quilt, headwall and status strip
    x=s*5.72
    rounded(x,2.22,1.132,2.27,1.32,.107,.15,"308da8")
    for y in [1.76,2.67]:box(x,y,1.249,2.17,.061,.021,ice)
    rounded(x,3.08,.23,2.44,3.21,.057,.39,mint)
    box(x,4.88,3.62,2.89,.28,.55,blue)
    box(x,4.72,3.34,2.83,.05,.056,mint)
    for side in [-1,1]:
        rod((x+side*1.06,2.98,1.1),(x+side*1.06,2.98,1.49),.055,pearl)
        rod((x+side*1.06,2.98,1.49),(x+side*1.06,3.95,1.49),.055,ice)
        rod((x+side*1.06,3.95,1.49),(x+side*1.06,3.95,1.1),.055,pearl)
    for i in range(3):
        box(x+(i-1)*.54,4.81,1.52,.43,.18,.119,[mint,gold,berry][i])
    # drawer fronts and counter recess
    for j in range(5):
        box(s*(.99+j*.52),.992,.56,.39,.072,.33,wine)
        box(s*(.99+j*.52),.942,.56,.32,.04,.27,"ba3541")
    box(s*1.995,.969,1.125,2.54,.059,.045,mint)
    box(s*2.31,.97,.32,1.85,.11,.055,gold)
    # recovery station pylons
    x=s*2.41
    rounded(x,1.96,1.36,.27,.54,.87,.11,blue)
    rounded(x,1.96,2.19,.31,.56,.13,.115,ice)
    box(x,1.685,1.8,.094,.041,.48,mint)
    box(s*3.15,1.29,1.413,.89,.282,.067,ink)
    for j in range(8):
        box(s*3.15+(j-3.5)*.098,1.29,1.456,.073,.161,.026,"86b8ca")
    # lounge armrests, reading lights, inset floor stripe
    for y in [-3.99,-.3]:
        rounded(s*6.46,y,.31,1.26,.17,.69,.08,wood)
        rounded(s*6.46,y,.94,1.33,.21,.13,.092,"efb57e")
    for y in [-3.37,-2.15,-.93]:
        box(s*6.79,y,1.31,.17,1.02,.45,"ff9976")
        box(s*6.22,y,.94,.77,1.04,.07,coral)
    box(s*4.01,0,.112,.076,11.38,.01,jade)
    box(s*4.15,0,.112,.035,11.38,.01,gold)
    for j in range(3):
        x=s*(1.48+j*.688)
        for z in [1.48,2.59,3.7]:
            box(x,5.225,z,.037,.067,.95,"245d74")
# inset machine with six numbered luminous sockets
rounded(0,1.89,1.375,4.96,1.02,.087,.32,sea)
for j in range(6):
    x=(j-2.5)*.77
    ring((x,1.84,1.536),.317,.023,mint,pi/2)
    box(x,1.32,1.45,.36,.17,.08,blue)
    box(x,1.231,1.45,.248,.02,.037,mint)
    rod((x,2.31,1.42),(x,2.31,2.16),.044,blue)
    rod((x,2.31,2.16),(x,1.935,2.16),.044,blue)
    drum(2.105,.069,.129,.11,mint,x,1.935)
rounded(0,2.31,2.141,4.93,.29,.149,.1,red)
box(0,2.15,2.22,4.59,.045,.055,ice)
# waiting table
first=len(v)
rounded(-4.91,-2.17,.13,.87,2.17,.11,.41,sea)
for y in [-2.84,-1.51]:drum(.23,.53,.11,.11,oak,-4.91,y)
rounded(-4.91,-2.17,.72,.98,2.4,.12,.45,"efba7d")
for i in range(3):
    box(-4.91,-2.64,.885+.082*i,.58,.78,.081,[sea,ice,coral][i],i*.12)
    box(-4.91,-2.64,.897+.082*i,.59,.66,.044,linen,i*.12)
drum(.84,.37,.147,.21,linen,-4.91,-1.61)
for i in range(9):
    a=i*2.4
    ball(-4.91+.14*cos(a),-1.61+.14*sin(a),1.26+.081*sin(i),.11,.104,.17,["88bb49",jade][i%2])
for idx in range(first,len(v)):
    a,b,d=v[idx]
    v[idx]=(a,b-.36,d)
first=len(v)
# refrigerated drinks kiosk
x=6.41;y=.58
rounded(x,y,.11,1.52,1.08,2.87,.17,red)
box(x,y-.53,1.97,1.23,.16,1.56,ink)
for i in range(3):
    z=1.25+i*.46
    box(x,y-.67,z,1.19,.33,.061,ice)
    for j in range(5):
        a=x+(j-2)*.224
        drum(z+.04,.28,.083,.083,[gold,jade,berry,mint,coral][(i+j)%5],a,y-.68,12)
        drum(z+.32,.04,.074,.074,ice,a,y-.68,12)
        drum(z+.101,.073,.087,.087,linen,a,y-.68,12)
box(x,y-.55,.74,1.1,.11,.47,wine)
box(x,y-.63,.72,.97,.088,.23,ink)
box(x,y-.58,2.8,1.07,.08,.078,mint)
for idx in range(first,len(v)):
    a,b,d=v[idx]
    v[idx]=(6.78+(b-y),.68-(a-x),d)
# hanging sign

box(0,4.78,4.47,3.27,.24,.49,ink)
for x in [-1.36,1.36]:box(x,4.638,4.47,.093,.05,.3,gold)
for i in range(4):
    box(0,4.76,1.05+i*.21,2.47,.09,.072,"45788e")
plant(-6.52,.75)

save("Recepcao",.022)


