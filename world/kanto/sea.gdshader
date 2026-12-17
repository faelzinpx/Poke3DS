shader_type spatial;
varying vec3 pos;
varying float depth;
void vertex(){
 pos=VERTEX;
 depth=UV.x;
 if(depth<24.) VERTEX.y+=.075*sin(pos.x*.6+TIME*1.3+sin(pos.z*.82))+.055*cos(pos.z*.83+TIME);
}
void fragment(){
 float wave=sin(pos.z*3.+sin(pos.x*.83+TIME)+TIME*1.7+sin(pos.x*1.47-pos.z));
 float crest=smoothstep(.87,1.,wave)*smoothstep(.52,1.,sin(pos.x*.97+sin(pos.z*1.2)+TIME));
 float fade=1.-smoothstep(260.,300.,max(max(pos.z,-pos.z-1000.)/5.,abs(pos.x)/5.-100.)); crest*=fade*step(depth,18.); float shore=1.-smoothstep(.1,.76+.17*wave,depth);
 float rim=smoothstep(.83,1.,sin(depth*4.-TIME*1.6+wave*.47))*(1.-smoothstep(1.,3.,depth));
 vec3 base=pow(COLOR.rgb,vec3(2.2))*(.95+fade*(.05*wave+.07*sin(pos.x*.21+sin(pos.z*.36))));
 base=mix(base,pow(vec3(22.,77.,139.)/255.,vec3(2.2))*.95,max(smoothstep(2150.,2380.,-pos.z),smoothstep(1400.,1500.,-pos.z)*(1.-smoothstep(0.,100.,-pos.z-1500.))*smoothstep(9.,20.,depth)));
 ALBEDO=mix(base,vec3(.86,1.,1.),min(.95,(shore*.85+rim*.35)*(pos.x<0.? .18:1.)+crest*.28));
 ROUGHNESS=.4;
 SPECULAR=.22;
}
