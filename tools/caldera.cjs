// Coordinates in 5 m grid units, distance texture in metres.
module.exports=(noise,smooth,hash)=>{
 const {sin,cos,max,min,hypot,abs,round,PI}=Math
 const size=1024,field=Buffer.alloc(size*size)
 function pool(x,z,width){
  x=x*5+512;z=z*5+512
  const radius=width+6
  for(let j=round(z-radius);j<=z+radius;j++)for(let i=round(x-radius);i<=x+radius;i++){
   const p=j*size+i
   field[p]=max(field[p],round(255*smooth((width+5-hypot(i-x,j-z))/7)))
  }
 }
 const branches=[[.13,58],[.72,75],[1.28,73],[1.91,74],[2.58,72],[3.21,64],[3.85,53],[4.49,44],[5.33,52],[5.78,61]]
 for(const [a,length] of branches){
  for(let r=7;r<=length;r+=.12){
   const angle=a+.083*sin(r*.15+a*8)+.028*cos(r*.38+a*7)+.24*noise(a*24,r,13)
   let x=r*cos(angle),z=r*sin(angle)
   const width=3.35+2.2*sin(a*13+r*.28)+1.4*cos(r*.52)+3*smooth((r-47)/16)
   pool(x,z,width)
   if(r>length-3)pool(x+1.4*sin(r*1.6),z+.85*cos(r*2.3),6+(r-length+3)*2.55)
   if(r>35 && r<length-8)pool(x+sin(a)*(r-35)*.31,z-cos(a)*(r-35)*.31,2.1)
  }
 }
 require("fs").writeFileSync("world/kanto/magma.bin",field)
 const heat=(x,z)=>abs(x)<101&&abs(z)<101?field[round(512+5*z)*size+round(512+5*x)]/255:0
 // Clusters share an axis of erosion and taper at different heights.
 const peaks=[]
 for(let i=0;i<51;i++){
  const a=i*2.4,r=53+30*(hash(i,17)+1)*.5
  const x=cos(a)*r,z=sin(a)*r*.81
  for(let j=-2;j<=2;j++){
   const w=3.9+hash(i,j)*1.65
   peaks.push([x+j*4.7,z+j*2.2+hash(j,i)*2,w,w*.8,(32+hash(i,66)*13)*(1-.23*abs(j))])
  }
 }
 for(const [x,z] of [[-49,49],[-9,72],[30,61],[48,42],[-72,19],[68,11]]){
  for(let j=-2;j<=2;j++)peaks.push([x+j*4.4,z+hash(j,x)*2,4.3,5.6,(1-.22*abs(j))*(46+12*hash(x,j))])
 }
 for(const [x,z] of [[-84,54],[72,59],[-48,94],[38,86],[86,19],[-92,-8]]){
  for(let j=0;j<4;j++)peaks.push([x+6*j,z+j*2,8-j,5+j*.3,23-j*4])
 }
 return (x,z,road)=>{
  if(abs(x)>120||abs(z)>110)return [0,0]
  const hot=heat(x,z)
  let top=0
  for(const [a,b,w,d,h] of peaks){
   if(abs(x-a)>w*1.5||abs(z-b)>d*1.5)continue
   const q=hypot((x-a)/w,(z-b)/d)+noise(x,z,2.7)*.17
   top=max(top,h*(.32*smooth((1.42-q)/1.12)+.68*smooth((.99-q)/.54)))
  }
  return [top*smooth((road-3)/5)*(1-smooth(hot*.84)),hot]
 }
}
