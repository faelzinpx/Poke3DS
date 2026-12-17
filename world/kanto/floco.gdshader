shader_type spatial;
render_mode unshaded,cull_disabled;
void vertex(){
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
 VERTEX.xy*=length(MODEL_MATRIX[0].xyz);
}
void fragment(){
 ALBEDO=vec3(.88,.96,1.);
 ALPHA=.76*(1.-smoothstep(.15,.5,length(UV-.5)))*smoothstep(.75,2.4,-VERTEX.z)*(1.-smoothstep(9.,13.,-VERTEX.z));
}
