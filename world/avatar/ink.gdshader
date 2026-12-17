shader_type spatial;
render_mode cull_front, unshaded;
uniform float width=.0015;
void vertex(){VERTEX+=NORMAL*width;}
void fragment(){ALBEDO=vec3(.035,.016,.027);}
