const fs=require('fs')
const grid=Buffer.concat(['dunas','terrain'].map(n=>fs.readFileSync('world/kanto/'+n+'.bin')))
const id=(x,z)=>(z+600)*801+x+400
const h=i=>grid.readFloatLE(i*16)
const start=id(105,-225),goal=id(0,-385)
let queue=[start],visited=new Set(queue)
for(let j=0;j<queue.length;j++){
 const p=queue[j]
 for(let d of [-1,1,801,-801]){
  let i=p+d
  if(visited.has(i)||i>id(0,-200)||i<801||h(i)<1||grid[i*16+14]||Math.abs(h(i)-h(p))>2.45)continue
  visited.add(i);queue.push(i)
 }
}
console.log('Ligação por terra entre flanco e dunas',visited.has(goal))
let z=-600
while(z<0&&h(id(0,z))<0)z++
console.log('Costa central',z*5,'Cratera',h(id(-6,-217)))
// Northern edge and corners of the aerial view. Exclude the oasis.
let gaps=0
for(let z=-460;z<=-234;z++)for(let x=-248;x<=203;x++){
 if(Math.hypot((x+25)/26,(z+343)/18)>1 && h(id(x,z))<=0)gaps++
}
console.log('Amostras de água fora do oásis',gaps)
if(gaps||!visited.has(goal))process.exitCode=1
if(process.argv[2]){
 const old=fs.readFileSync(process.argv[2])
 let area=0
 const offset=grid.length-old.length
 for(let i=0;i<grid.length;i+=16)area+=25*((grid.readFloatLE(i)>0)-(i>=offset&&old.readFloatLE(i-offset)>0))
 console.log('Ganho m²',area)
}
