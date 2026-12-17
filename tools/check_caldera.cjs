const fs=require("fs"),grid=fs.readFileSync("world/kanto/relevo.bin"),hot=fs.readFileSync("world/kanto/magma.bin")
const paths=require("../world/kanto/routes.json")
const {hypot,min,max,round,floor}=Math
const ground=(x,z)=>grid.readFloatLE(4*((z+1200)*3201+x+1600))
function height(x,z){
 x/=1.25;z/=1.25
 const i=floor(x),j=floor(z),a=x-i,b=z-j
 return a+b<1?ground(i,j)*(1-a-b)+ground(i+1,j)*a+ground(i,j+1)*b:ground(i+1,j+1)*(a+b-1)+ground(i+1,j)*(1-b)+ground(i,j+1)*(1-a)
}
for(const route of paths.slice(-2)){
 let distance=0,grade=0,low=999,heat=0
 for(let i=1;i<route.length;i++){
  let [x,z]=route[i-1],dx=route[i][0]-x,dz=route[i][1]-z,L=hypot(dx,dz)
  distance+=L
  for(let k=0;k<L;k++){
   const a=x+dx*k/L,b=z+dz*k/L,h=height(a,b)
   low=min(h,low)
   grade=max(grade,Math.abs(height(a+dx/L,b+dz/L)-h))
   for(let s=-9;s<=9;s++){
    const u=round(a+30-s*dz/L)+512,v=round(b+1085+s*dx/L)+512
    if(u>=0&&v>=0&&u<1024&&v<1024)heat=max(heat,hot[v*1024+u])
   }
  }
 }
 console.log(route.at(-1),{distance,low,grade:Math.atan(grade)*180/Math.PI,heat})
}
