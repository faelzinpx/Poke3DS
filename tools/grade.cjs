// Preserve the steep rock faces. Smooth soil and limit gradients on routes.
module.exports = function grade(buffer, roads, preview) {
  const width = 801, length = width * 601
  let heights = Float32Array.from({length}, (_, i) => buffer.readFloatLE(i*16))
  const protectedRock = new Uint8Array(length)
  const blend = t => Math.min(1,Math.max(0,t))
  const ease = t => blend(t)**2*(3-2*blend(t))
  const landings = [[-79,22,9],[-52,24,8],[92,143,7],[139,165,5],[170,190,5],[210,210,5]]
  for(let i=0;i<length;i++){
    const x=i%width-400, z=Math.floor(i/width)-300
    const r=Math.hypot(x+6,z+217)
    const wall=heights[i]>24 || (x>145 && z<64 && heights[i]>10)
    protectedRock[i]=Number((wall || r<67) && roads[i]>7)
    const gain=ease((80-r)/35)
    heights[i]+=Math.max(0,heights[i]-20)*gain*3.3
  }
  for(let pass=0;pass<18;pass++){
    const next=heights.slice()
    for(let i=width+1;i<length-width-1;i++){
      if(protectedRock[i] || i%width===0 || i%width===800)continue
      const h=heights[i]
      const reach=roads[i]<4 ? 1.05 : 2.1
      let correction=0
      for(const d of [-1,1,-width,width]){
        const delta=heights[i+d]-h
        correction+=Math.max(-reach,Math.min(reach,delta))
      }
      next[i]+=correction*.21
    }
    heights=next
  }
  // Settle the unprotected ground along each route, including its shoulders.
  for(let pass=0;pass<32;pass++){
    const next=heights.slice()
    for(let i=width+1;i<length-width-1;i++){
      if(roads[i]>6)continue
      const average=(heights[i-1]+heights[i+1]+heights[i-width]+heights[i+width])/4
      next[i]+=(average-heights[i])*ease((6-roads[i])/3)*.84
    }
    heights=next
  }
  const spans=[[0,1],[2,3],[3,4],[4,5]]
  for(let i=0;i<length;i++){
    const x=i%width-400,z=Math.floor(i/width)-300
    const city=Math.hypot(x,z-142)
    let y=heights[i]
    for(const [from,to] of spans){
      const [ax,az,ay]=landings[from], [bx,bz,by]=landings[to]
      const length=Math.hypot(bx-ax,bz-az)
      const along=((x-ax)*(bx-ax)+(z-az)*(bz-az))/length
      const lateral=Math.abs((x-ax)*(bz-az)-(z-az)*(bx-ax))/length
      if(along<0 || along>length || lateral>5)continue
      const ceiling=ay+(by-ay)*along/length-.62
      y+=(Math.min(y,ceiling)-y)*ease((5-lateral)/2.5)
    }
    for(const [a,b,h] of landings){
      const weight=ease((3-Math.hypot(x-a,z-b))/2)
      y+=(h-y)*weight
    }
    heights[i]=y
  }
  // Limit the grade of adjoining grid edges. Keep steep cliffs away from roads.
  for(let pass=0;pass<64;pass++){
    for(let i=width+1;i<length-width-1;i++){
      if(protectedRock[i] && roads[i]>5)continue
      for(const d of [1,width]){
        if(protectedRock[i+d] && roads[i+d]>5)continue
        const delta=heights[i+d]-heights[i]
        const limit=roads[i]<3 ? .91 : 1.64
        if(Math.abs(delta)<=limit)continue
        const shift=(delta-Math.sign(delta)*limit)*.5
        heights[i]+=shift
        heights[i+d]-=shift
      }
    }
  }
  for(let i=0;i<length;i++){
    const x=i%width-400,z=Math.floor(i/width)-300
    const city=Math.hypot(x,z-142)
    let y=heights[i]
    if(city<13)y=8
    const p=i*16
    if(city<56 && roads[i]>1.4){
      buffer[p+4]=139; buffer[p+5]=179; buffer[p+6]=78
      buffer[p+10]=Math.min(255,roads[i]*10)
    }
    const road=Math.min(roads[i],Math.abs(city-10.2),Math.max(0,city-4.2))
    if(city<12 && road<1.45 && y>1){
      const t=ease((1.45-road)/.88)
      const path=city<12?[222,198,165]:[225,185,120]
      for(let k=0;k<3;k++)buffer[p+4+k]+=t*(path[k]-buffer[p+4+k])
    }
    buffer[p+10]=Math.min(255,road*10)
    buffer.writeFloatLE(y,p)
    for(let k=0;k<3;k++)preview[3*i+k]=buffer[p+(y>0?4:7)+k]
  }
}
