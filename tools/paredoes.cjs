// Sample continuous terraces in world coordinates, with a 4x refinement near rock.
module.exports=(buf,base,hills,rise,noise,ease,roads)=>{
 const fs=require("fs"),{min,max,hypot,sin,cos,atan2,abs,floor}=Math
 const W=3201,N=W*2401
 const high=new Float32Array(N), profile=new Float32Array(N)
 const mask=new Uint8Array(801*601)
 const ground=Float32Array.from(rise,(_,i)=>base.readFloatLE(i*16))
 const coarse=Float32Array.from(rise,(_,i)=>buf.readFloatLE(i*16))
 const weight=Float32Array.from(rise,(_,i)=>ease((buf[i*16+10]-24)/42)*ease((roads[i]-2)/6)*ease((ground[i]-2)/5))
 function interp(v,i,a,b){
  return a+b<=1?v[i]*(1-a-b)+v[i+1]*a+v[i+801]*b:v[i+802]*(a+b-1)+v[i+801]*(1-a)+v[i+1]*(1-b)
 }
 for(const [k,[cx,cz,w,d,h]] of hills.entries()){
  const steps=2+k%3
  for(let iz=-6*d;iz<=6*d;iz++)for(let ix=-6*w;ix<=6*w;ix++){
   const x=cx+ix/4,z=cz+iz/4,u=ix/(4*w),v=iz/(4*d)
   if(hypot(u,v)>1.41)continue
   const t=atan2(v,u),r=hypot(u,v)*(1+.12*sin(3*t+k)+.08*cos(5*t-k)+.115*noise(x,z,9))
   const q=1.08-r
   if(q<-.1)continue
   const f=1.5*noise(x,z,3.6)+.66*noise(x,z,1.65)+.23*noise(x,z,.67)
   let elevation=0, previous=0
   const tooth=abs(noise(x+21,z-8,2.75))
   const planes=1.65*noise(x,z,2.2)+.95*noise(x+34,z,1.24)-1.15*tooth
   const bend=sin(4*t+k)+.51*sin(7*t-k)+.27*noise(x,z,6)
   for(let j=0;j<steps;j++){
    const shift=.12*sin(t*(j+2)+k)+.066*cos(t*5+k+j*3)+.037*sin(t*9+j)
    const a=(q*steps-j*.85-.36+shift)*min(w,d)/steps+f+planes*.81
    const level=j===steps-1?1:(j+1+.23*bend+.125*sin(t*3+j*3)+.12*noise(x,z,7))/steps
    const strength=level-previous
    previous=level
    const span=.86+.96*(.5+.5*cos(t*3+j+k))
    const rib=1.18*noise(x+17,z+16,2.9)
    const part=.22+.25*ease(.5+rib)
    elevation+=strength*((.86-part)*ease(.5+(a-.22-rib*.34)/span)+part*ease(.5+(a+.68+rib*.31)/(span*.78))+.14*ease(.5+a/4))
   }
   const p=(z+300)*4*W+(x+400)*4
   profile[p]=max(profile[p],h*(.89*elevation+.11*ease(q)))
  }
 }
 for(let z=0;z<=2400;z++)for(let x=0;x<=3200;x++){
  const col=min(799,x>>2),row=min(599,z>>2),i=row*801+col,p=z*W+x
  const a=x/4-col,b=z/4-row
  const y=interp(coarse,i,a,b),old=interp(rise,i,a,b)
  const g=interp(ground,i,a,b)
  let mix=interp(weight,i,a,b)*ease((g-2)/5)
  const val=y+(profile[p]-old)*mix
  high[p]=val
  if(abs(val-y)>.005){
   for(let j=-1;j<=1;j++)for(let k=-1;k<=1;k++)mask[i+j*801+k]=1
  }
  if(!(x%4||z%4))buf.writeFloatLE(val,16*((z>>2)*801+(x>>2)))
 }
 // Round isolated spurs without smoothing paths or flat summits.
 const raw=high.slice()
 for(let z=8;z<2392;z++)for(let x=8;x<3192;x++){
  const i=(z>>2)*801+(x>>2)
  if(!mask[i]||buf[i*16+10]<29)continue
  const p=z*W+x, v=raw[p]
  const x0=raw[p-1],x1=raw[p+1],z0=raw[p-W],z1=raw[p+W]
  const limit=max(abs(x0-x1),abs(z0-z1))
  if(limit<1.25)continue
  high[p]+=.48*((x0+x1+z0+z1)*.25-v)
 }
 for(let z=0;z<=600;z++)for(let x=0;x<=800;x++)
  buf.writeFloatLE(high[z*4*W+x*4],(z*801+x)*16)
 // Refine steep faces only. Outside them both triangles remain planar.
 for(let z=1;z<599;z++)for(let x=1;x<799;x++){
  const i=z*801+x
  if(!mask[i])continue
  let error=0
  const p=z*4*W+x*4
  const corners=[high[p],high[p+4],high[p+4*W],high[p+4*W+4]]
  for(let j=0;j<=4;j++)for(let k=0;k<=4;k++){
   const [a,b,c,d]=corners
   const linear=j+k<=4?(a*(4-j-k)+b*k+c*j)/4:(d*(j+k-4)+b*(4-j)+c*(4-k))/4
   error=max(error,abs(high[p+j*W+k]-linear))
  }
  if(error>.035)mask[i]=2
 }
 for(let z=1;z<599;z++)for(let x=1;x<799;x++){
  const i=z*801+x
  if(mask[i]!==2)continue
  for(let j=-1;j<=1;j++)for(let k=-1;k<=1;k++)if(mask[i+j*801+k]!==2)mask[i+j*801+k]=3
 }
 // Snap the perimeter exactly to neighbouring coarse edges.
 for(let z=0;z<600;z++)for(let x=0;x<800;x++){
  const i=z*801+x
  if(mask[i]>=2)continue
  const p=z*4*W+x*4
  const a=high[p],b=high[p+4],c=high[p+4*W],d=high[p+4*W+4]
  for(let j=0;j<=4;j++)for(let k=0;k<=4;k++)
   high[p+j*W+k]=j+k<=4?(a*(4-j-k)+b*k+c*j)/4:(d*(j+k-4)+b*(4-j)+c*(4-k))/4
 }
 console.log("Células refinadas",mask.filter(v=>v>=2).length)
 fs.writeFileSync("world/kanto/relevo.bin",Buffer.from(high.buffer))
 fs.writeFileSync("world/kanto/malha.bin",mask)
}
