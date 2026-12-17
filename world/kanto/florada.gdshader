shader_type spatial;
render_mode cull_disabled;
uniform sampler2D foliage : source_color, filter_linear_mipmap;
varying float hue;
void vertex(){
 hue=clamp(.45+.25*sin(VERTEX.x*1.9+VERTEX.z)+.22*sin(VERTEX.y*3.)+.12*(VERTEX.y-5.),0.,1.);
}
void fragment(){
 vec4 leaf=texture(foliage,UV);
 if(leaf.a<.43) discard;
 ALBEDO=mix(vec3(.53,.042,.16),vec3(1.,.44,.61),hue)*(.66+leaf.g*.55);
 EMISSION=ALBEDO*.16;
 ROUGHNESS=.93;
 if(!FRONT_FACING) NORMAL=-NORMAL;
}
