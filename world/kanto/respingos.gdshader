shader_type spatial;
render_mode unshaded;
void vertex(){
 float id=float(INSTANCE_ID);
 float h=fract(sin(id*13.45)*317.31);
 float t=fract(TIME*(1.45+h)+id*.618);
 float a=id*2.4;
 VERTEX*=.4+h;
 VERTEX+=vec3(cos(a)*(.22+t*.56),t*(1.-t)*(.36+h*1.4)-.025,sin(a)*(.24+t*.49));
}
void fragment(){ALBEDO=vec3(.72,.98,1.);}
