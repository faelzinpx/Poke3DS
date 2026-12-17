// node tools/pomar.cjs from project root. Preserve authored positions, UVs and fruit.
const fs=require('node:fs'),cp=require('node:child_process');
const input=fs.readFileSync('world/kanto/Pomar.glb'),end=20+input.readUInt32LE(12);
const doc=JSON.parse(input.toString('utf8',20,end)),bin=input.subarray(end+8);
const png=doc.bufferViews[doc.images[2].bufferView];
const alpha=cp.execFileSync('powershell.exe',['-NoProfile','-NonInteractive','-Command',`
Add-Type -AssemblyName System.Drawing
$bytes=[IO.File]::ReadAllBytes((Resolve-Path world/kanto/Pomar.glb))
$s=[IO.MemoryStream]::new($bytes,${end+8+png.byteOffset},${png.byteLength})
$src=[Drawing.Bitmap]::FromStream($s)
$im=[Drawing.Bitmap]::new($src,256,256)
$r=$im.LockBits([Drawing.Rectangle]::new(0,0,256,256),1,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
$data=[byte[]]::new(262144)
[Runtime.InteropServices.Marshal]::Copy($r.Scan0,$data,0,$data.Length)
[Console]::OpenStandardOutput().Write($data,0,$data.Length)
`]);
if(alpha.length!==262144)throw Error('Invalid atlas');
const primitives=doc.meshes[0].primitives;
function arr(id,T=Float32Array){
 const a=doc.accessors[id],v=doc.bufferViews[a.bufferView];
 return new T(bin.buffer,bin.byteOffset+v.byteOffset,v.byteLength/T.BYTES_PER_ELEMENT)
}
const cards=[];
for(const p of primitives){
 if(!doc.materials[p.material].name.startsWith('Leaves'))continue;
 const pos=arr(p.attributes.POSITION),uv=arr(p.attributes.TEXCOORD_0),ix=arr(p.indices,Uint16Array);
 for(let j=0;j<ix.length;j+=6){
 const pts=[...ix.slice(j,j+6)].map(i=>[pos[3*i],pos[3*i+1],pos[3*i+2],uv[2*i],uv[2*i+1]]);
 cards.push({p,j,pts,score:0});
 }
}
// For each angle count the visible texels per card, scoring both peak and total contribution.
const N=384,depth=new Float32Array(N*N),owner=new Int32Array(N*N),counts=new Uint32Array(cards.length);
for(let k=0;k<48;k++){
 depth.fill(-Infinity); owner.fill(-1);counts.fill(0);
 const ang=k*2.399963,cos=Math.cos(ang),sin=Math.sin(ang),y=(k+.5)/24-1,h=Math.sqrt(1-y*y);
 for(let i=0;i<cards.length;i++){
 const pts=cards[i].pts.map(([x,b,z,u,v])=>{
 x+=2;b-=4;let w=x*sin+z*cos;
 return [192+(x*cos-z*sin)*23,192+((b*h)-w*y)*23,w*h+b*y,u*255,v*255]});
 for(let j=0;j<6;j+=3){
 const [a,b,c]=pts.slice(j,j+3),dx=b[0]-a[0],dy=b[1]-a[1],ex=c[0]-a[0],ey=c[1]-a[1],det=dx*ey-dy*ex;
 if(Math.abs(det)<.01)continue;
 const x0=Math.max(0,Math.ceil(Math.min(a[0],b[0],c[0]))),x1=Math.min(N-1,Math.max(a[0],b[0],c[0]));
 const y0=Math.max(0,Math.ceil(Math.min(a[1],b[1],c[1]))),y1=Math.min(N-1,Math.max(a[1],b[1],c[1]));
 for(let r=y0;r<=y1;r++)for(let x=x0;x<=x1;x++){
 const f=((x-a[0])*ey-(r-a[1])*ex)/det,g=((r-a[1])*dx-(x-a[0])*dy)/det,t=1-f-g;
 if(f<0||g<0||t<0)continue;
 const q=r*N+x,d=t*a[2]+f*b[2]+g*c[2];if(d<=depth[q])continue;
 const u=Math.round(t*a[3]+f*b[3]+g*c[3]),v=Math.round(t*a[4]+f*b[4]+g*c[4]);
 if(alpha[(v*256+u)*4+3]<51)continue;
 depth[q]=d;owner[q]=i;
 }
 }
 }
 for(const id of owner)if(id>=0)counts[id]++;
 cards.forEach((card,i)=>{card.score+=counts[i];card.max=Math.max(card.max||0,counts[i])})
}
cards.sort((a,b)=>(b.score+7*b.max)-(a.score+7*a.max));
const keep=Math.ceil(cards.length*Number(process.argv[2]||.52));
console.log('cards',cards.length,'keep',keep,'peak discarded',cards[keep].max);
for(const p of primitives){
 const list=cards.slice(0,keep).filter(c=>c.p===p).sort((a,b)=>a.j-b.j);
 if(!list.length)continue;
 const ix=arr(p.indices,Uint16Array),out=list.flatMap(c=>Array.from(ix.slice(c.j,c.j+6)));
 ix.set(out);doc.accessors[p.indices].count=out.length;
}
// Retain separate surfaces, share the existing imported materials at runtime.
let chunks=[],size=0;
for(const v of doc.bufferViews){
 if(doc.images.some(im=>doc.bufferViews[im.bufferView]===v)){v.byteOffset=0;v.byteLength=4;continue}
 let data=bin.subarray(v.byteOffset,v.byteOffset+v.byteLength);v.byteOffset=size;
 chunks.push(data);size+=data.length;
 if(size%4){chunks.push(Buffer.alloc(4-size%4));size+=4-size%4}
}
for(const name of ['images','textures','samplers'])delete doc[name];
doc.materials=doc.materials.map(m=>({name:m.name+'Trim',doubleSided:true}));
doc.buffers[0].byteLength=size;
let json=Buffer.from(JSON.stringify(doc));json=Buffer.concat([json,Buffer.alloc((4-json.length%4)%4,32)]);
const head=Buffer.from(input.subarray(0,20)),tail=Buffer.from(input.subarray(end,end+8));
head.writeUInt32LE(28+json.length+size,8);head.writeUInt32LE(json.length,12);tail.writeUInt32LE(size,0);
fs.writeFileSync('world/kanto/PomarCopa.glb',Buffer.concat([head,json,tail,...chunks]));

