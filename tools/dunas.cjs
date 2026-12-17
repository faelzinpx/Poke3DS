// Northern shelf. Grid coordinates are in 5 m units.
module.exports=(land,noise,ease)=>{
 const {min,max,abs,sin,cos,hypot,round}=Math
 const north=Buffer.alloc(801*300*16)
 const mesas=[
  [-217,-302,20,9,39],[-200,-308,9,7,24],[-245,-375,12,22,48],
  [-158,-414,30,10,33],[-139,-424,13,9,53],[-119,-431,8,6,24],
  [192,-336,14,24,45],[204,-351,10,9,32],[180,-315,7,8,22],
  [108,-437,26,12,53],[86,-433,9,7,22],[131,-448,13,10,31],
  [-61,-487,13,21,36],[-50,-503,9,9,24],[219,-468,19,9,33],
  [-217,-480,23,12,29],[14,-529,26,8,26],[-93,-318,22,13,35],[-73,-324,10,9,46],[-66,-315,7,5,19],[54,-352,18,12,38],[70,-360,11,8,27],[82,-359,6,5,17],[-28,-392,12,7,21],[110,-294,15,13,32],[-125,-281,12,10,19]]
 for(let z=-600;z<=-151;z++)for(let x=-400;x<=400;x++){
  const buf=z< -300?north:land,p=16*((z+(z< -300?600:300))*801+x+400)
  const n=noise(x,z,23),m=noise(x,z,8),g=noise(x,z,3)
  const X=x+9*n+3*m,Z=z+9*noise(x+60,z,31)+3*m
  const oval=(a,b,u,v)=>(1-hypot((X-a)/u,(Z-b)/v))*min(u,v)
  const shelf=165*(1-(abs((X+15)/322)**4+abs((Z+383)/165)**4)**.25)
  const edge=max(shelf,oval(-186,-254,144,96),oval(173,-249,128,97),oval(-229,-462,103,80),oval(153,-469,114,91),oval(-43,-505,121,65),oval(-8,-320,141,103),oval(94,-305,67,63),oval(-110,-297,55,64),oval(-77,-375,54,43))
  // Blend deep water too. Keep the volcanic core and the old foothills intact.
  const flank=ease((abs(x)-73)/47)
  const join=max(ease((-z-247)/40),flank*ease((-z-151)/49)*(z< -260?1:1-ease((buf.readFloatLE(p)-2)/19)))
  if(!join)continue
  const phase=.169*x+.286*z+2.45*n+.48*m+1.8*sin(x*.049)
  const crest=1-abs(sin(phase*.5)+.22*cos(phase*.5))*.96
  const dunes=(6+11*ease(.56+n))*max(0,crest)**1.45+3*sin(phase*.47)+1.4*m
  let y=16+7*n+dunes
  let rock=0
  for(const [a,b,u,v,h] of mesas){
   const d=hypot((x-a)/u,(z-b)/v)+.16*m+.085*g
   rock=max(rock,h*(.55*ease((1-d)/.24)+.28*ease((1.33-d)/.25)+.17*ease((1.66-d)/.52)))
  }
  y+=rock
  const basin=hypot((x+25+2*m)/16,(z+343+2*m)/10)
  y+=(-4+g-y)*ease((2.12-basin)/1.38)
  y=(-4+min(0,edge)*.23)*(1-ease((edge+3)/22))+y*ease((edge+3)/22)
  const old=buf.readFloatLE(p)
  const blend=join
  const h=old+(y-old)*blend
  buf.writeFloatLE(h,p)
  const red=ease(rock/16),sand=ease((h-1)/6)
  const tint=[248-7*sand-51*red,220-53*sand+crest*19-71*red,155-65*sand+crest*22-41*red]
  const colors=[...tint.map(c=>c*(.98+.047*g+.051*n)),22+24*ease((h+15)/15),77+129*ease((h+15)/15),139+63*ease((h+15)/15)]
  for(let j=0;j<6;j++)buf[p+4+j]=min(255,round(buf[p+4+j]*(1-blend)+colors[j]*blend))
  buf[p+12]=round(buf[p+12]+(255-buf[p+12])*blend)
  if(z< -300)buf[p+10]=255
 }
 // Filter across the join in one continuous buffer, preserving sandstone scarps.
 const all=Buffer.concat([north,land])
 for(let pass=0;pass<5;pass++){
  const src=Buffer.from(all)
  for(let z=-598;z<=-264;z++)for(let x=-398;x<=398;x++){
   const p=16*((z+600)*801+x+400),y=src.readFloatLE(p)
   let sum=0
   for(const d of [-16,16,-12816,12816]) sum+=src.readFloatLE(p+d)
   const t=ease((-z-264)/28)*ease((src[p+5]-107)/55)*ease((y+3)/8)
   all.writeFloatLE(y+(sum*.25-y)*.76*t,p)
  }
 }
 all.copy(north,0,0,north.length)
 all.copy(land,0,north.length)
 require('fs').writeFileSync('world/kanto/dunas.bin',north)
}
