shader_type spatial;
render_mode cull_disabled;
uniform sampler2D leaf : source_color, filter_linear_mipmap_anisotropic;
varying float snow;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 snow=smoothstep(1295.,1430.,p.z)*(.46+.32*sin(4.5*VERTEX.y+VERTEX.x)+.19*NORMAL.y);
 VERTEX.x+=.032*sin(p.z+TIME*1.5)*smoothstep(2.,7.,VERTEX.y);
}
void fragment(){
 vec4 c=texture(leaf,UV);
 ALPHA=c.a;ALPHA_SCISSOR_THRESHOLD=.23;
 ALBEDO=mix(c.rgb*vec3(.54,.82,1.),vec3(.71,.855,.975),smoothstep(.39,.77,snow+c.g*.16));
 ROUGHNESS=.88;
}

