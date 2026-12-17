shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D ground : filter_nearest, repeat_disable;
uniform sampler2D roads : filter_linear, repeat_disable;
uniform sampler2D elevation : filter_nearest, repeat_disable;
uniform vec2 grid_axis=vec2(0.);
uniform float period=100.;
varying vec3 tint;
float hash(vec2 p){
 vec3 q=fract(p.xyx*.1031);
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
void vertex(){
 vec2 camera=CAMERA_POSITION_WORLD.xz;
 vec2 seed=MODEL_MATRIX[3].xz;
 if(grid_axis!=vec2(0.)){
    float side=period>150.?136.:175.;
    vec2 offset=grid_axis*seed.y+vec2(grid_axis.y,-grid_axis.x)*seed.x;
    vec2 id=round(mod(offset+round(camera*side/period),side));
    seed=(id*period)/side;
 }
 vec2 cell=seed+floor((camera-seed)/period+.5)*period;
 float r=hash(cell);
 vec2 p=cell+vec2(r,hash(cell.yx+3.))*(period>150.?1.92:.54);
 float radius=period>150.?135.:49.;
 // Conservative horizontal cone for the exploration camera. Keep a
 // margin for wind and the wider grass tufts. Bypass for steep views.
 vec3 gaze=-INV_VIEW_MATRIX[2].xyz;
 vec2 delta=p-camera;
 float r2=dot(delta,delta);
 bool outside=abs(gaze.y)<.42 && PROJECTION_MATRIX[0][0]>1.2 && PROJECTION_MATRIX[1][1]>2.0 && dot(delta,gaze.xz)<.47*sqrt(r2)-4.;
 if(outside || r2>=radius*radius || distance(p,vec2(0.,710.))<59. || abs(p.x)>1999. || abs(p.y)>1499.){
    VERTEX=vec3(0.);
    tint=vec3(0.);
 }else{
 vec2 grid=p/5.+vec2(400.,300.);
 ivec2 i=ivec2(clamp(floor(grid),vec2(0.),vec2(799.,599.)));
 vec2 f=fract(grid);
 vec4 base=texelFetch(ground,i,0);
 vec2 uv=clamp(grid*4.,vec2(0.),vec2(3199.99,2399.99));
 i=ivec2(floor(uv));
 f=fract(uv);
 float a=texelFetch(elevation,i,0).r;
 float b=texelFetch(elevation,i+ivec2(1,0),0).r;
 float c=texelFetch(elevation,i+ivec2(0,1),0).r;
 float d=texelFetch(elevation,i+ivec2(1,1),0).r;
 float h=f.x+f.y<1.?a*(1.-f.x-f.y)+b*f.x+c*f.y:d*(f.x+f.y-1.)+b*(1.-f.y)+c*(1.-f.x);
 float road=textureLod(roads,(p+vec2(2000.5,1500.5))/vec2(4001.,3001.),0.).r;
 float patchiness=sin(p.x*.51+sin(p.y*.86))+cos(p.y*.57+p.x*.21);
 float dist=distance(CAMERA_POSITION_WORLD,vec3(p.x,h,p.y));
 bool far_field=period>150.;
 float growth=(far_field?smoothstep(18.,42.,dist)*(1.-smoothstep(72.,135.,dist)):1.-smoothstep(34.,49.,dist))*smoothstep(.415,.63,road);
 growth*=step(2.6,h)*(1.-smoothstep(1.95,4.15,4.*length(f.x+f.y<1.?vec2(b-a,c-a):vec2(d-c,d-b))+.29*patchiness))*step(0.08,base.a);

 vec3 v=VERTEX*growth*(.8+r*.52+.31*patchiness);
 if(far_field) v*=vec3(2.4,1.14,2.4);
 v.x+=sin(TIME*1.7+p.x*.65+p.y*.36)*max(v.y,0.)*.23;
 float gold=base.b;
 tint=mix(mix(vec3(.073,.207,.028),vec3(.345,.59,.095),smoothstep(.0,.26,VERTEX.y)),mix(vec3(.45,.23,.035),vec3(.97,.74,.19),smoothstep(.0,.26,VERTEX.y)),gold);
 tint*=mix(.68,1.05,base.g)*(.83+.24*r+.065*patchiness);
 VERTEX=vec3(p.x,h,p.y)-MODEL_MATRIX[3].xyz+v;
 }
}
void fragment(){ ALBEDO=tint; }
