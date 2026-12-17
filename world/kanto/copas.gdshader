shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D views : source_color, filter_linear_mipmap, repeat_disable;
varying float coverage;
void vertex(){
 float d=distance(CAMERA_POSITION_WORLD,INSTANCE_CUSTOM.xyz);
 coverage=smoothstep(72.,88.,d);
 if(d<72.) VERTEX=vec3(0.);
}
void fragment(){
 vec4 leaf=texture(views,UV);
 float noise=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
 if(leaf.a<.28 || noise>=coverage) discard;
 ALBEDO=leaf.rgb*COLOR.rgb;
}
