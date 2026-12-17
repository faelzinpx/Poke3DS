shader_type spatial;
render_mode unshaded, fog_disabled, cull_back, depth_draw_never;
uniform float reach;
varying vec4 tint;

void vertex(){
	vec3 v=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	float z=-v.z;
	float height=smoothstep(18.,80.,VERTEX.y);
	float fade=smoothstep(.69,.98,z/reach)*(1.-smoothstep(4500.,5700.,reach));
	float distance_fade=1.-.46*smoothstep(1200.,4800.,length(v));
	tint=vec4(mix(vec3(.075,.34,.62),mix(vec3(.29,.60,.83),vec3(.68,.87,1.),UV.y*smoothstep(235.,340.,VERTEX.y)),smoothstep(110.,410.,VERTEX.y)),height*fade*distance_fade*(.72+.14*UV.x));
	// Scale along the viewing ray only, keeping the true direction and parallax.
	v*=min(1.,reach*.66/max(z,1.));
	POSITION=PROJECTION_MATRIX*vec4(v,1.);
	if(z<reach*.62){ POSITION.z=-1.; }
}
void fragment(){
	ALBEDO=tint.rgb;
	ALPHA=tint.a;
}

