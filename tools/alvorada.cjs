// South coast, metre coordinates. Run node tools/alvorada.cjs before baking.
const fs=require('fs'), {sin,cos,exp,atan2,hypot,max,min,abs,PI,floor}=Math
const dir='world/kanto/', W=481,H=561,N=W*H
const grid=Buffer.alloc(N*16), coast=fs.readFileSync(dir+'terrain.bin')
function sm(t){t=max(0,min(1,t));return t*t*(3-2*t)}
function hash(x,y){let k=Math.imul(x,1597334677)^Math.imul(y,3812015801);k=Math.imul(k^(k>>>15),2246822519);return ((k^(k>>>13))>>>0)/2147483648-1}
function n(x,z,s){
 x/=s;z/=s;const i=floor(x),j=floor(z),u=sm(x-i),v=sm(z-j)
 return (1-v)*((1-u)*hash(i,j)+u*hash(i+1,j))+v*((1-u)*hash(i,j+1)+u*hash(i+1,j+1))
}
const peak=(x,z,w,d)=>exp(-((x/w)**2+(z/d)**2))
const cx=-240,cz=2190
for(let j=0;j<H;j++)for(let i=0;i<W;i++){
 const x=-960+i*3,z=1152+j*3,k=(j*W+i)*16
 const u=x-cx,v=z-cz,r=hypot(u,v),a=atan2(v,u)
 let b=1-min(hypot(u/643,v/578),hypot((u+25)/461,(z-1695)/426),hypot((x+211)/219,(z-1445)/210))
 b+=.056*n(x,z,94)+.029*n(x,z,36)+.015*n(x,z,14)
 let y=-10+sm((b+.12)/.44)*(34+10*n(x,z,81)+5*n(x,z,35)+1.6*n(x,z,16))
 const q=max(0,1-r/513*(1+.081*sin(5*a+.001*r)+.073*cos(3*a)+.054*sin(9*a+.006*r)+.11*n(x,z,96)+.045*n(x,z,33)))
 let height=q*283
 for(let h=0;h<8;h++)height+=29*sm((q-h*.119-.018)/.051)
 height+=sm(q*5)*(12*n(x,z,56)+3*n(x,z,16))
 height+=max(0,1-r/90)*13
 y+=height+113*peak(u+337,v-76,89,153)+131*peak(u-339,v-84,101,94)+74*peak(u-238,v+279,80,75)
 y+=(543-y)*sm((29-r)/25)
 const lake=hypot((x+109)/85,(z-1598)/55)+.12*n(x,z,43)
 y+=(18.5-y)*sm((1.78-lake)/.84)
 if(z<1330){
  const old=coast.readFloatLE(16*((Math.round(z/5)+300)*801+Math.round(x/5)+400))
  y=min(y,old-2+sm((z-1245)/83)*40)
 }
 grid.writeFloatLE(y,k)
 grid.writeFloatLE(0,k+4)
 grid.writeFloatLE(sm((1.05-lake)/.12),k+8)
 grid.writeFloatLE(n(x,z,17),k+12)
}
const line=[]
for(let i=0;i<=225;i++){
 let t=i/225
 line.push([-207-33*t-38*sin(PI*t*3)*sin(PI*t),1251+429*t,3.25+19*t+2.35*sin(2*PI*t)])
}
for(let i=1;i<=970;i++){
 let t=i/970,r=510*(1-t)+sin(t*PI)**2*(14*sin(t*32)+7*sin(t*51)),a=4.8*t-.32*sin(2*PI*t)
 const y=22.25+520.75*(.63*t+.37*sm(t))
 line.push([cx+r*sin(a),cz-r*cos(a),y])
}
const dist=new Float32Array(N).fill(500), target=new Float32Array(N)
for(const [x,z,h] of line){
 let a=Math.round((x+960)/3),b=Math.round((z-1152)/3)
 for(let j=b-23;j<=b+23;j++)for(let i=a-23;i<=a+23;i++){
  let d=hypot(x+960-i*3,z-1152-j*3),k=j*W+i
  if(d<dist[k]){dist[k]=d;target[k]=h}
 }
}
for(let k=0;k<N;k++){
 let y=grid.readFloatLE(k*16),d=dist[k],z=1152+3*floor(k/W)
 const weight=sm((z-1248)/18)*sm((61-d)/50)
 grid.writeFloatLE(y+(target[k]-y)*weight,k*16)
 grid.writeFloatLE(sm((5.8-d)/3),k*16+4)
}
function sample(x,z){
 const i=Math.round((x+960)/3),j=Math.round((z-1152)/3)
 return grid.readFloatLE(16*(i+j*W))
}
let top=0,worst=0,trees=[],len=0,prev
for(const [x,z,h] of line){
 if(prev)len+=hypot(x-prev[0],z-prev[1],h-prev[2])
 prev=[x,z,h]
 worst=max(worst,hypot(sample(x+3,z)-sample(x-3,z),sample(x,z+3)-sample(x,z-3))/6)
}
for(let j=4;j<H-4;j++)for(let i=4;i<W-4;i++){
 const k=j*W+i,x=-960+i*3,z=1152+j*3,y=sample(x,z)
 top=max(top,y)
 if(z<1311||y<6||y>368||dist[k]<8.6||grid.readFloatLE(k*16+8)>0||hash(i,j)<(dist[k]<43?.66:.84))continue
 if(hypot(sample(x+3,z)-sample(x-3,z),sample(x,z+3)-sample(x,z-3))>3.45)continue
 if(hash(i+7,j+5)>.30+.72*n(x,z,54)-sm((y-65)/180)*.78+(dist[k]<43?.71:0))continue
 if(trees.some(p=>abs(x-p[0])<11&&hypot(x-p[0],z-p[2])<9.4))continue
 trees.push([x,y-.28,z,1.19+.38*hash(j,i),hash(i+44,j+92)*PI])
}
console.log({top,worst,len,trees:trees.length})
const shelf=Buffer.alloc(289*51*4)
for(let j=0;j<51;j++)for(let i=0;i<289;i++){
 const depth=-sample(-960+i*5,1250+j*5)
 shelf.writeFloatLE(depth+15*sm((depth-4)/6),4*(j*289+i))
}
fs.writeFileSync(dir+'enseada.bin',shelf)
fs.writeFileSync(dir+'alvorada.tmp',grid)
fs.writeFileSync(dir+'pinheiros.tmp',JSON.stringify(trees))
fs.writeFileSync(dir+'subida.json',JSON.stringify(line.filter((_,i)=>i%4===0||i===line.length-1)))


