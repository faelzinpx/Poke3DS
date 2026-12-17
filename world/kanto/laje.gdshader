shader_type spatial;
varying vec3 pos;
varying vec3 up;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float rand2(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float grain(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(rand2(i),rand2(i+vec2(1.,0.)),f.x),mix(rand2(i+vec2(0.,1.)),rand2(i+1.),f.x),f.y);
}
#include "calcario.gdshaderinc"
void fragment(){
 float flecks=grain(pos.xz*.38)+.38*grain(pos.xz*1.7);
 float moss=smoothstep(.69,.93,normalize(up).y+.16*(flecks-.74));
 float relief;
 ALBEDO=mix(limestone(pos,normalize(up),relief),mix(vec3(.115,.29,.055),vec3(.35,.51,.11),flecks*.7),moss);
 vec3 facet=normalize(cross(dFdx(pos),dFdy(pos)));
 if(dot(facet,up)<0.) facet=-facet;
 NORMAL=normalize(mat3(VIEW_MATRIX)*mix(normalize(up),facet,.39));
 ALBEDO*=mix(.84,1.02,COLOR.r)*mix(.83,1.,COLOR.g)*mix(.87,1.,COLOR.b);
 ROUGHNESS=.93;
}
