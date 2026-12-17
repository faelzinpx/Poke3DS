shader_type spatial;
render_mode unshaded,cull_disabled;
void vertex(){
 VERTEX.xz+=NORMAL.xz*.022*sin(31.*UV.y-TIME*9.+UV.x*6.)*UV.y;
}
void fragment(){
 float u=UV.x;
 float v=UV.y;
 float flow=v-TIME*.91;
 u+=.031*sin(13.*flow+u*3.)+.015*sin(32.*flow+u*4.);
 float stripe=sin(u*29.+sin(flow*12.)*.7)+sin(u*54.+flow*6.);
 float edge=smoothstep(.77,1.,abs(u*2.-1.)+.08*sin(flow*22.));
 float white=clamp(.65*edge+.42*smoothstep(1.,1.89,stripe)+smoothstep(.81,1.,v+.046*stripe)+.17*sin(flow*24.+u*11.),0.,1.);
 ALBEDO=mix(vec3(.075,.62,.78),vec3(.92,1.,1.),white);
 ALPHA=.59+.41*white;
}


