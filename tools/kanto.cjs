// Coordinates are metres, north is negative Z.
const fs = require('fs')
const {sin,cos,hypot,min,max,abs,exp,round,floor}=Math
const clamp=x=>min(1,max(0,x))
function smooth(x){x=clamp(x);return x*x*(3-2*x)}
const mix=(a,b,t)=>a+(b-a)*t
const tint=(a,b,t)=>a.map((c,i)=>mix(c,b[i],clamp(t)))
function hash(x,y){let n=Math.imul(x,374761393)+Math.imul(y,668265263);n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/2147483648-1}
function noise(x,y,s){
 x/=s;y/=s
 let i=floor(x),j=floor(y),a=smooth(x-i),b=smooth(y-j)
 return mix(mix(hash(i,j),hash(i+1,j),a),mix(hash(i,j+1),hash(i+1,j+1),a),b)
}
const W=801,H=601
const roads=new Float32Array(W*H).fill(100)
const paths=[]
function path(points){
 paths.push(points.map(([x,z])=>[x*5,z*5]))
 for(let k=1;k<points.length;k++){
 let [a,b]=points[k-1],[c,d]=points[k],length=hypot(a-c,b-d)
 for(let j=0;j<=length*2;j++){
 let t=j/(length*2),x=mix(a,c,t)+400,y=mix(b,d,t)+300
 for(let v=round(y)-7;v<=y+7;v++)for(let u=round(x)-7;u<=x+7;u++){
 let p=v*W+u;roads[p]=min(roads[p],hypot(u-x,v-y))
 }
 }
 }
}
path([[0,142],[0,91],[-17,63],[-22,34],[9,-3],[23,-43],[4,-82],[22,-113],[63,-129],[99,-137]])
path([[-22,34],[-52,24],[-79,22],[-129,39],[-178,25],[-208,2],[-224,-33],[-194,-67],[-136,-90],[-84,-122],[4,-82]])
path([[0,142],[-66,141],[-95,166],[-146,164],[-176,166],[-197,137],[-189,109],[-161,66],[-129,39]])
path([[-95,166],[-83,193],[-98,221]])
path([[0,142],[66,143],[84,111],[91,73],[122,35],[163,19],[214,3],[271,24],[304,9]])
path([[122,35],[102,-12],[131,-43],[176,-74],[201,-143],[241,-150]])
path([[23,-43],[70,-26],[102,-12]])
path([[66,143],[92,143],[139,165],[170,190],[210,210]])
path([[0,142],[0,173],[12,196],[4,219],[-12,240],[-7,250]])
path([[22,-113],[4,-119],[-17,-126],[-36,-143],[-58,-151]])
const caldera=require('./caldera.cjs')(noise,smooth,hash)
fs.writeFileSync('world/kanto/routes.json',JSON.stringify(paths))
const islands=[[139,165,22,15],[170,190,18,13],[214,216,31,24],[260,204,17,13],[305,192,31,21],[337,145,15,19],[292,118,13,9],[229,134,22,13],[180,97,14,15],[254,80,12,8],[368,92,12,11],[126,214,9,7]]
const out=Buffer.alloc(W*H*16)
const preview=Buffer.alloc(W*H*3)
for(let j=0;j<H;j++)for(let i=0;i<W;i++){
 const x=i-400,z=j-300,p=j*W+i
 const n=s=>noise(x,z,s),f=n(23),g=n(8),b=n(48),grain=n(3)
 const X=x+10*f+4*g+grain*2,Z=z+11*n(31)+4*g+grain
 const ellipse=(a,c,w,h)=>(1-hypot((X-a)/w,(Z-c)/h))*min(w,h)
 let shore=max(ellipse(-35,-23,321,217),ellipse(-231,52,125,111),ellipse(207,-76,138,123),ellipse(274,-25,88,100),ellipse(-93,182,51,69),ellipse(-186,183,46,55),ellipse(0,144,106,70))
 shore=max(shore,ellipse(-8,207,79,58),ellipse(-65,214,43,41),ellipse(49,194,35,42),
   min(292+z,ellipse(-11,-202,137,85)),ellipse(-112,-186,52,63),ellipse(94,-181,68,66))
 shore=min(shore,-ellipse(236,161,129,132))
 for(const [a,c,w,h] of islands)shore=max(shore,(1-hypot((x+f*4+g*2-a)/w,(z+g*3-c)/h))*min(w,h))
 const city=hypot(x,z-142),vol=hypot(x+6+f*3+g,(z+217)*1.1),dry=smooth((-z-66+16*b-abs(x)*.24)/38)
 const west=smooth((-x-95)/90),gold=smooth((z-109)/50)*smooth((-x-30)/65)
 const marsh=smooth((ellipse(-241,64,72,60)+15)/28)
 const east=smooth((x-91)/70)
 let h=9+b*4+f*2+g*.55+grain*.18+dry*12+east*(7+6*b)+west*2
 const angle=Math.atan2(z+217,x+6)
 const [rock,flow]=caldera(x+6,z+217,roads[p])
 const lava=vol<13||flow>.53
 const dunes=dry*smooth((vol-60)/26)*smooth((roads[p]-3)/6)
 const sand=.5+.5*sin(x*.19+z*.35+2.5*f+.36*g)
 h+=dunes*(sand**2*10+5*f)+smooth((z-201)/26)*(4*b+3*f)
 h+=rock/(1+3.3*smooth((80-hypot(x+6,z+217))/35))
 h-=flow*.76
 h+=max(0,1-vol/86)**1.55*(128+sin(angle*9)*6+f*7+g*3)-max(0,1-vol/15)*67
 if(vol<13)h=83;else if(vol<31)h=mix(94+g*2+sin(angle*5)*2,h,smooth((vol-13)/18))
 h=mix(h,0.24+f*2.2+g*.6,marsh)
 const stream=abs(x-(-79+sin(z*.038)*16+sin(z*.092)*4))
 if(z>-64&&z<115)h=mix(h,-1,smooth((9-stream)/6)*smooth((z+64)/18)*smooth((115-z)/22))
 h=mix(h,-1.4,smooth((ellipse(-73,99,30,22)+5)/10))
 const cliff=east*smooth((90-z)/32)
 h=mix(-3+shore*.15,h,smooth((shore+4)/(22-15*cliff)))
 if(shore<0)h=min(h,shore*.32)
 if(z>69&&x>114)h=mix(h,mix(-3+min(0,shore)*.23,5+f*2,smooth((shore+4)/14)),smooth((z-69)/28)*smooth((x-114)/22))
 h=mix(h,8,smooth((80-city)/24))
 h=mix(h,5,smooth((20-hypot(x-210,z-210))/5))
 h=mix(h,21,smooth((25-hypot(x-99,z+137))/9)); for(const [a,c,y] of [[92,143,7],[139,165,5],[170,190,5],[-79,22,9],[-52,24,8]]) h=mix(h,y,smooth((10-hypot(x-a,z-c))/6)); const road=min(roads[p],abs(city-51),max(0,city-21))
 let color=tint([87,150,71],[167,197,79],.52+b*.55+f*.28)
 color=tint(color,[53,111,78],west*.78);color=tint(color,[57,96,72],marsh)
 color=tint(color,[235,184,69],gold);color=tint(color,[234+10*sand,166+21*sand,90+21*sand],dry)
 const ash=vol+f*10+g*4
 color=tint(color,[155,84,62],smooth((106-ash)/32))
 color=tint(color,[61,50,62],smooth((89-ash)/36))
 if(rock>2)color=tint(color,vol<82?[64,52,66]:[188,102,60],smooth(rock/8))
 if(marsh<.2&&h<4)color=tint(color,[247,218,151],smooth((4-h)/3))
 if(x>117&&z<66&&h>12) h=mix(h,15+max(0,x-125)*.064+2*b,smooth((13-road)/10))
 color=color.map(v=>min(255,max(0,v*(1+.075*g+.045*grain+.08*f))))
 const sea=tint([22,77,139],[46,206,202],smooth((h+13)/13))
 if(marsh>.2||x<0&&shore>15)sea.splice(0,3,48,128,119)
 const offset=p*16
 out.writeFloatLE(h,offset)
 ;[...color,...sea,min(255,road*10),marsh*255,dry*255,gold*255,lava?255:0,0].forEach((v,k)=>out[offset+4+k]=round(v))
 preview.set((h>0?color:sea).map(v=>min(255,v*(.9+h*.002))),p*3)
}
require('./grade.cjs')(out,roads,preview)
require('./dunas.cjs')(out,noise,smooth)
require('./serras.cjs')(out,roads,noise,smooth,preview)
fs.writeFileSync('world/kanto/terrain.bin',out)
fs.writeFileSync('docs/world_design/vistas/layout.ppm',Buffer.concat([Buffer.from('P6\n801 601\n255\n'),preview]))
