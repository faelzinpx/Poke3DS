const data=require('fs').readFileSync('world/kanto/relevo.bin')
const routes=require('../world/kanto/subidas.json')
const h=(x,z)=>data.readFloatLE(4*((z+1200)*3201+x+1600))
function sample(x,z){
 x/=1.25;z/=1.25
 let i=Math.floor(x),j=Math.floor(z),a=x-i,b=z-j
 return a+b<=1?h(i,j)*(1-a-b)+h(i+1,j)*a+h(i,j+1)*b:h(i+1,j+1)*(a+b-1)+h(i+1,j)*(1-b)+h(i,j+1)*(1-a)
}
for(const [k,r] of routes.entries()){
 let slope=0
 for(let i=1;i<r.length;i++){
  const [x,z]=r[i-1],dx=r[i][0]-x,dz=r[i][1]-z,len=Math.hypot(dx,dz)
  for(let j=0;j<32;j++){
   const a=x+dx*j/32,b=z+dz*j/32
   slope=Math.max(slope,Math.abs(sample(a,b)-sample(a+dx/32,b+dz/32))*32/len)
  }
 }
 console.log(k,Math.round(sample(...r.at(-1))-sample(...r[0])),(Math.atan(slope)*180/Math.PI).toFixed(1))
}
