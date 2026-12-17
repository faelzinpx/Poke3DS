shader_type spatial;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 float r=length(p.xz);
 float wave=sin(r*8.0-TIME*3.0+0.7*sin(p.z*5.0+TIME))+0.42*cos(p.x*6.0+TIME*2.0);
 float glint=smoothstep(0.85,1.35,wave);
 ALBEDO=mix(vec3(0.015,0.48,0.63),vec3(0.53,0.95,1.0),glint*0.72+0.19*smoothstep(1.2,2.0,p.y));
 EMISSION=vec3(0.08,0.24,0.31)*(glint+0.33);
 ROUGHNESS=0.28;
}
