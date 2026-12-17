const fs=require('node:fs')
const map=fs.readFileSync('world/kanto/terrain.bin')
const old=process.argv[2] ? fs.readFileSync(process.argv[2]) : map
for(const [source,step] of (process.argv[2] ? [[old,1],[map,5]] : [[map,5]])){
 const get=(x,z)=>source.readFloatLE(16*((z+300)*801+x+400))
 const samples=[],paths=[]
 for(let z=-215;z<245;z++)for(let x=-350;x<360;x++){
   const h=get(x,z), p=16*((z+300)*801+x+400)
   if(map.readFloatLE(p)<1||old.readFloatLE(p)<1||map.readFloatLE(p)<1||old.readFloatLE(p)>23||map.readFloatLE(p)>23)continue
   const grade=Math.atan(Math.hypot(get(x+1,z)-h,get(x,z+1)-h)/step)*180/Math.PI
   samples.push(grade)
   if(map[p+10]<=10)paths.push(grade)
 }
 for(const set of [samples,paths]){
   set.sort((a,b)=>a-b)
   console.log(step,set.length, 'p95',set[Math.floor(.95*set.length)],'max',set.at(-1),'over 25',set.filter(x=>x>25).length)
 }
 if(step===1)continue
 for(const [x,z,u,v] of [[-79,22,-52,24],[92,143,139,165],[139,165,170,190],[170,190,210,210]]){
   let max=-Infinity,at
   for(let i=0;i<=200;i++){
    const a=i/200,px=x+(u-x)*a,pz=z+(v-z)*a
    const y=get(x,z)*(1-a)+get(u,v)*a+.08
    let diff=-Infinity
    for(let lateral=-2.5;lateral<=2.5;lateral+=.25){
      const angle=Math.atan2(v-z,u-x)
      const tx=px-Math.sin(angle)*lateral/5, tz=pz+Math.cos(angle)*lateral/5
      const ix=Math.floor(tx),iz=Math.floor(tz),s=tx-ix,t=tz-iz
      const ground=s+t<=1 ? get(ix,iz)*(1-s-t)+get(ix+1,iz)*s+get(ix,iz+1)*t :
        get(ix+1,iz+1)*(s+t-1)+get(ix,iz+1)*(1-s)+get(ix+1,iz)*(1-t)
      diff=Math.max(diff,ground-y)
    }
    if(diff>max){max=diff;at=[px,pz]}
   }
   console.log('bridge',x,'max ground above deck',max,at)
 }
}

