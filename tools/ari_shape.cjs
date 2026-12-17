// Rebuild from the unmodified modular Blender export. Preserve joint indices and skin.
const fs=require('fs'), dir='world/avatar/', file=fs.readFileSync(dir+'Ari.glb')
const end=20+file.readUInt32LE(12), doc=JSON.parse(file.toString('utf8',20,end))
const bin=file.subarray(end+8), view=a=>bin.subarray((doc.bufferViews[a.bufferView].byteOffset||0)+(a.byteOffset||0))
const smooth=(a,b,x)=>{let t=Math.min(1,Math.max(0,(x-a)/(b-a)));return t*t*(3-2*t)}
const peak=(y,c,w)=>Math.exp(-(((y-c)/w)**2))
const seen=new Set()
for(const m of doc.meshes)for(const p of m.primitives){
 const get=k=>doc.accessors[p.attributes[k]], pos=get('POSITION')
 if(seen.has(pos))continue
 seen.add(pos)
 const xyz=view(pos), joints=view(get('JOINTS_0')),weights=view(get('WEIGHTS_0'))
 const scales=[], normals=view(get("NORMAL"))
 pos.min=[Infinity,Infinity,Infinity];pos.max=pos.min.map(x=>-x)
 for(let i=0;i<pos.count;i++){
  const [x,y,z]=[0,4,8].map(k=>xyz.readFloatLE(i*12+k)),s=Math.sign(x)
  let arm=0,head=0
  for(let k=4*i;k<4*i+4;k++){
   const j=joints[k],w=weights.readFloatLE(k*4)
   if(j>=5&&j<=7||j>=9&&j<=11)arm+=w
   if(j===13)head+=w
  }
  const leg=1-smooth(.68,.84,y), chest=peak(y,1.16,.105),hip=peak(y,.79,.102)
  const shin=peak(y,.32,.093), thigh=peak(y,.635,.115)
  const core=1-head-arm
  const width=core*(.055+.098*chest+.055*hip+leg*(.035+.09*shin+.086*thigh))
  const depth=core*(.105+.12*chest+.14*hip+leg*(.065+.113*shin+.115*thigh-.1*(1-smooth(.12,.23,y))))
  const center=Math.min(.11,.07+(.8-y)*.058)
  const sleeve=.135+.073*peak(y,1.165,.07)+.06*peak(y,.96,.055)
  const axis=Math.min(.228,Math.max(.14,.14+(1.21-y)*.22))
  const X=x+width*(x-leg*s*center)+core*leg*s*.008*smooth(.12,.36,y)+arm*(s*.021+sleeve*(x-s*axis))
  const Z=z*(1+depth+arm*sleeve)+core*(.004*chest-.013*hip-.009*shin+.008*thigh)
  scales.push([1+width+arm*sleeve,1,1+depth+arm*sleeve])
  const n=scales[i].map((scale,k)=>normals.readFloatLE(i*12+k*4)/scale)
  const len=Math.hypot(...n)||1
  n.forEach((v,k)=>normals.writeFloatLE(v/len,i*12+k*4))
  ;[X,y,Z].forEach((v,k)=>{xyz.writeFloatLE(v,12*i+4*k);pos.min[k]=Math.min(pos.min[k],v);pos.max[k]=Math.max(pos.max[k],v)})
 }
 for(const target of p.targets||[]){
  const a=doc.accessors[target.POSITION],sp=a.sparse, data=view(sp?sp.values:a)
  a.min=[0,0,0];a.max=[0,0,0]
  for(let i=0;i<(sp?sp.count:a.count);i++){
   const j=sp?view(sp.indices).readUInt16LE(i*2):i
   scales[j].forEach((factor,k)=>{const offset=i*12+4*k,v=data.readFloatLE(offset)*factor;data.writeFloatLE(v,offset);a.min[k]=Math.min(a.min[k],v);a.max[k]=Math.max(a.max[k],v)})
  }
 }
}
let json=Buffer.from(JSON.stringify(doc))
json=Buffer.concat([json,Buffer.alloc((-json.length)&3,32)])
const output=Buffer.concat([file.subarray(0,20),json,file.subarray(end)])
output.writeUInt32LE(output.length,8);output.writeUInt32LE(json.length,12)
fs.writeFileSync(dir+'AriAtleta.glb',output)
console.log(seen.size)

