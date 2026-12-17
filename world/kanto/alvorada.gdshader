shader_type spatial;
varying vec3 p;
varying vec3 up;
uniform sampler2D snow_tex : source_color,repeat_enable,filter_linear_mipmap;
float hash(vec2 q){
 vec3 a=fract(q.xyx*vec3(.1031,.103,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
float noise2(vec2 v){
 vec2 i=floor(v),f=fract(v);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void vertex(){p=VERTEX;up=NORMAL;}
void fragment(){
 vec2 q=p.xz;
 vec3 norm=normalize(up);
 float h=p.y;
 float grain=noise2(q*.34);
 float fine=noise2(q*3.4);
 float broad=noise2(q*.038);
 float frost=smoothstep(1290.,1430.,p.z+36.*broad);
 float summit=smoothstep(245.,301.,h+broad*28.);
 float wooded=1.-smoothstep(1654.,1825.,p.z+47.*broad);
 float cover=frost*max(wooded,summit);
 float face=norm.y+.09*(grain-.5)+.1*(broad-.5);
 float cap=smoothstep(.70-.39*summit,.89-.35*summit,face);
 vec2 wall=vec2(p.x+p.z*.76+h*.18,h+.28*p.x);
 float fissure=noise2(wall*vec2(.174,.061));
 float stone=noise2(wall*vec2(.062,.125)+.23*fissure);
 float seam=smoothstep(.38,.57,stone);
 float planes=noise2((q+vec2(h*.23,h*.06))*.095);
 float cleft=(1.-smoothstep(.0,.06,abs(planes-.42)))*smoothstep(.26,.64,stone);
 vec3 rock=mix(vec3(.089,.139,.219),vec3(.32,.386,.467),.47*broad+.35*stone+.18*seam);
 rock*=.78+.34*planes+.16*smoothstep(.46,.54,planes)-.24*cleft;
 rock*=.79+.31*smoothstep(.32,.54,fissure)+.1*noise2(wall*.68);
 float tex=texture(snow_tex,q*.105).r;
 vec3 neve=mix(vec3(.29,.53,.74),vec3(.89,.951,1.),.24+.28*broad+.13*grain+.27*tex);
 vec3 ground=mix(vec3(.22,.37,.143),vec3(.057,.194,.168),frost);
 ground*=.8+.27*broad+.18*grain;
 vec3 col=mix(rock,mix(ground,neve,cover),cap);
 float path=smoothstep(.24,.87,UV.x+.48*(grain-.5)+.19*(broad-.5));
 col=mix(col,mix(vec3(.55,.36,.193),vec3(.39,.57,.69),cover)*(.85+.14*grain+.11*broad),path*(.77+.13*grain));
 col=mix(vec3(.87,.67,.356),col,smoothstep(.2,5.8,h));
 float crack=abs(noise2(q*.16+.17*grain)-.48);
 float ice=max(UV.y,summit*(1.-cap)*.82*smoothstep(.74,.86,planes)*smoothstep(.5,.65,broad));
 col=mix(col,mix(vec3(.043,.325,.463),vec3(.43,.87,.91),.52*broad+.21*grain+.23*(1.-smoothstep(.0,.022,crack))),ice);
 ALBEDO=col*(.93+.11*fine+.045*grain);
 ROUGHNESS=mix(.91,.41,ice);
 SPECULAR=mix(.19,.31,ice);
}



