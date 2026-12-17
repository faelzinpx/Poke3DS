shader_type spatial;
render_mode unshaded, cull_back;
uniform vec3 dye = vec3(1.);
uniform bool hair=false;
uniform vec3 pigment : source_color;
uniform bool recolor=false;
uniform vec3 iris : source_color;
void fragment(){
	vec3 n=normalize(NORMAL);
	float d=dot(n,normalize(vec3(-.48,.78,.42)));
	float softness=smoothstep(-.10,-.035,d);
	vec3 shade=mix(vec3(.67,.55,.63),vec3(1.,.985,.98),softness);
	vec3 base=COLOR.rgb*dye;
	if(hair){
		float key=dot(COLOR.rgb,vec3(.28,.56,.16));
		base=pigment*(.6+.48*smoothstep(.0,.18,key)+.21*key);
	}
	if(recolor && base.b<.72 && base.r>.075){
		base=mix(vec3(.012,.006,.025),iris,base.r)+vec3(.28)*smoothstep(.55,.8,base.g);
	}
	float skin=step(.85,base.r)*step(.40,base.g);
	shade=mix(shade,vec3(1.,.96,.93),skin*.36);
	float band=smoothstep(.58,.65,d)*(1.-smoothstep(.84,.93,d));
	ALBEDO=base*shade*(.94+.08*clamp(d,0.,1.))+band*.021*step(.065,base.b)*(1.-smoothstep(.21,.33,base.r));
}
