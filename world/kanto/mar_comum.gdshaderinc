// Mesma curva de absorção de ondas.gdshader, sem leitura da tela.
vec3 distant_color(vec2 input_uv,vec4 input_color,vec3 input_normal,vec3 input_view){
 float depth=max(0.,input_uv.x);
 float power=1.-exp(-depth*.39);
 vec3 color=mix(vec3(.014,.655,.605),vec3(.009,.087,.254),pow(power,2.5));
 color=mix(color,pow(input_color.rgb,vec3(2.2)),.24*(1.-smoothstep(9.,18.,depth)));
 float pond=1.-smoothstep(.17,.35,input_color.g);
 vec3 bed=mix(vec3(.65,.71,.43),vec3(.15,.21,.17),pond);
 color=mix(bed,color,.28+.72*power);
 float fr=pow(1.-clamp(dot(input_normal,input_view),0.,1.),4.);
 color=mix(color,vec3(.32,.68,.89),fr*.46);
 return mix(color,vec3(.88,1.,1.),1.-smoothstep(.04,.43,depth));
}
