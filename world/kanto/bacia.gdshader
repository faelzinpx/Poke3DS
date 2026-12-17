shader_type spatial;
render_mode cull_disabled,unshaded;
varying vec2 p;
void vertex(){
 p=VERTEX.xz;
 VERTEX.y+=.012*sin(3.*p.x+TIME*2.)+.008*cos(p.y*5.-TIME);
}
void fragment(){
 float r=length(p);
 float a=mod(atan(p.y,p.x)+.392699,.785398)-.392699;
 vec2 q=vec2(r*cos(a)-mix(4.1,1.74,UV.x),r*sin(a));
 float d=length(q*vec2(1.28,.91));
 float t=TIME;
 float n=sin(p.x*6.+sin(p.y*4.+t)+t)+cos(p.y*7.+sin(p.x*4.-t)-t*1.3);
 float ring=sin(18.*d-6.4*t+.63*n);
 float foam=(1.-smoothstep(.23,.65,d+.09*n))*.86+smoothstep(.78,1.,ring)*.68*exp(-d*1.32);
 foam+=.72*smoothstep(7.21,7.34,r+.045*n)+.56*(1.-smoothstep(2.30,2.42,r+.04*n))*(1.-UV.x);
 float sun=smoothstep(1.69,1.98,n)*.63;
 float sky=pow(1.-abs(dot(normalize(NORMAL),VIEW)),3.);
 vec3 water=mix(vec3(.012,.29,.42),vec3(.058,.66,.74),smoothstep(2.1,7.4,r)+n*.05);
 float caustic=abs(sin(p.x*4.+n*.93+t*.65)+sin(p.y*4.8+n*.39-t*.83));
 water+=vec3(.045,.088,.083)*(1.-smoothstep(.02,.17,caustic));
 float gleam=clamp(foam+sun+sky*.46,0.,1.);
 ALBEDO=mix(water,vec3(.84,1.,1.),gleam);
 ALPHA=.53+.47*gleam;
}

