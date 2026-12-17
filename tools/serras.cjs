// Grid units are 5 m. Each summit has its own approach vector and terrace profile.
const fs=require('fs')
module.exports=(buf,roads,noise,ease,preview)=>{
 const {hypot,sin,cos,round,atan2,min,max,abs,PI}=Math
 const hills=[
 [-294,-17,55,77,92,49,6],[-269,-84,52,53,74,46,8],[-315,42,31,38,36,-5,29],
 [-155,-149,52,47,65,13,42],[-119,-177,37,39,43,31,12],
 [113,-177,38,30,42,4,32],[157,-132,33,38,48,-27,21],
 [222,-36,59,40,64,-12,39],[288,-8,40,30,39,-37,6],[248,-105,46,33,51,-26,27],
 [-151,128,33,25,29,3,24],[-38,65,24,26,30,22,1],[29,49,30,33,43,-29,8],
 [-141,-32,39,33,45,6,32],[58,-67,30,27,36,-28,-2],[60,103,27,25,23,5,23],
 [135,2,21,22,24,18,6],[-116,65,19,24,26,1,-24]]
 const idx=(x,z)=>(round(z)+300)*801+round(x)+400
 const height=i=>buf.readFloatLE(i*16)
 const rise=new Float32Array(801*601)
 const routes=[]
 const original=Buffer.from(buf)
 for(const [k,[a,b,w,d,h,dx,dz]] of hills.entries()){
  for(let z=b-2*d;z<=b+2*d;z++)for(let x=a-2*w;x<=a+2*w;x++){
   const i=idx(x,z)
   if(height(i)<2)continue
   const u=(x-a)/w,v=(z-b)/d,t=atan2(v,u)
   const radius=hypot(u,v)*(1+.12*sin(t*3+k)+.08*cos(5*t-k)+noise(x,z,9)*.115)
   const q=1.08-radius
   if(q<=0)continue
   const shelves=3+k%3
   let y=0
   for(let j=0;j<shelves;j++)y+=ease((q*shelves-j*.86-.28+.1*sin(t*(j+2)+k))/.33)/shelves
   const gain=h*(y*.71+.29*ease(q))*ease((height(i)-2)/5)*ease((roads[i]-2)/6)
   rise[i]=max(rise[i],gain)
  }
 }
 for(let i=0;i<rise.length;i++)if(rise[i]>0)buf.writeFloatLE(height(i)+rise[i],16*i)
 for(const [k,[a,b,w,d,h,dx,dz]] of hills.entries()){
  const n=hypot(dx,dz),route=[],start=height(idx(a+dx,b+dz)),end=height(idx(a,b))
  const dist=new Float32Array(801*601).fill(99),target=new Float32Array(dist.length),changed=[]
  for(let j=0;j<=100;j++){
   const t=j/100,s=.14*sin(t*PI*2)*(k%2?1:-1)
   const x=a+dx*(1-t)-dz*s,z=b+dz*(1-t)+dx*s
   if(j%5===0)route.push([x*5,z*5])
   for(let l=round(z)-6;l<=round(z)+6;l++)for(let m=round(x)-6;m<=round(x)+6;m++){
    const i=idx(m,l),r=hypot(m-x,l-z)
    if(r>=dist[i]||r>6)continue
    if(dist[i]===99)changed.push(i)
    dist[i]=r
    target[i]=start+(end-start)*(.82*t+.18*ease(t))
   }
  }
  for(const i of changed){
   const p=i*16
   buf.writeFloatLE(height(i)+(target[i]-height(i))*ease((6-dist[i])/3.7),p)
   buf[p+10]=min(buf[p+10],round(dist[i]*10))
   buf[p+15]=1
  }
  routes.push(route)
 }
 for(let i=0;i<rise.length;i++){
  const p=16*i
  if(rise[i]>1){
   const t=ease(rise[i]/12)
   const green=[122+noise(i%801,i/801,13)*24,176+noise(i%801,i/801,8)*18,81]
   for(let j=0;j<3;j++)buf[p+4+j]+=t*(green[j]-buf[p+4+j])
   buf[p+12]*=1-t
   buf[p+15]=max(1,min(255,rise[i]*5))
   for(let j=0;j<3;j++)preview[i*3+j]=buf[p+4+j]
  }
 }
 require('./paredoes.cjs')(buf,original,hills,rise,noise,ease,roads)
 fs.writeFileSync('world/kanto/subidas.json',JSON.stringify(routes))
}
