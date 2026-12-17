shader_type spatial;
uniform sampler2D roads : filter_linear_mipmap, repeat_disable;
uniform sampler2D magma : filter_linear_mipmap, repeat_disable;
varying vec3 pos;
varying vec3 up;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 up=NORMAL;
}
float rand2(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float grain(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(rand2(i),rand2(i+vec2(1.,0.)),f.x),mix(rand2(i+vec2(0.,1.)),rand2(i+1.),f.x),f.y);
}
#include "calcario.gdshaderinc"
void fragment(){
 if(pos.y<-.07){
    ALBEDO=pow(COLOR.rgb,vec3(2.2))*(.91+.17*grain(pos.xz*.75));
 }else if(distance(pos.xz,vec2(-28.,464.))<100. && up.y>.995 && UV.y==0. && abs(normalize(cross(dFdx(pos),dFdy(pos))).y)>.83){
    // Flat meadow around the orchard: the same soil and trail without
    // the rock, dune, lava or paving calculations.
    float soil=grain(pos.xz*.75)+.45*grain(pos.xz*3.8);
    float brush=grain(pos.xz*vec2(3.,1.5))+.48*grain(pos.xz*9.);
    float dist=texture(roads,(pos.xz+vec2(2000.5,1500.5))/vec2(4001.,3001.)).r*8.;
    ALBEDO=pow(COLOR.rgb,vec3(2.2))*(.84+.21*soil)*(.87+.16*brush+.08*grain(pos.xz*.16));
    if(dist<5.){
        float verge=dist+.76*(soil-.7)+.52*(brush-.7);
        float path=(1.-smoothstep(2.55,3.93,verge))*smoothstep(.8,2.,pos.y);
        float tracks=smoothstep(.25,.58,abs(dist-1.26));
        vec3 dirt=mix(vec3(.49,.275,.122),vec3(.88,.64,.32),.36*soil+.34*brush);
        dirt*=.9+.1*tracks+.12*smoothstep(.93,1.1,brush);
        ALBEDO=mix(ALBEDO,dirt,path);
    }
 }else{
 float soil=grain(pos.xz*.75)+.45*grain(pos.xz*3.8);

 vec2 cone=pos.xz-vec2(-30.,-1085.);
 float radius=length(cone);
 float basalt=1.-smoothstep(276.,486.,radius+63.*(grain(pos.xz*.009)-.5)+22.*(soil-.7));
 float arid=(1.-smoothstep(385.,599.,pos.z+1085.))*smoothstep(.48,.71,COLOR.r)*(1.-smoothstep(.57,.77,COLOR.b));
 vec3 face=normalize(cross(dFdx(pos),dFdy(pos)));
 if(face.y<0.) face=-face;
 float steep=1.-smoothstep(.75,.88,min(normalize(up).y,face.y+.24)+.11*(soil-.72)+.095*(grain(pos.xz*.28)-.5));
 steep=max(steep,smoothstep(.24,.65,UV.y));
 float dune=smoothstep(1310.,1470.,-pos.z)*smoothstep(.54,.67,COLOR.g)*smoothstep(.77,.90,COLOR.r);
 steep*=1.-dune;
 vec3 stone=vec3(0.);
 vec3 grad=vec3(0.);
 if(steep+fwidth(steep)>0.){
 float relief;
 float reduce=smoothstep(390.,760.,distance(pos,CAMERA_POSITION_WORLD));
 relief=0.;
 stone=vec3(.24,.31,.39);
 if(reduce<1.) stone=mix(limestone(pos,up,relief),stone,reduce);
 relief*=1.-reduce;
 vec3 dx=dFdx(pos),dy=dFdy(pos);
 vec3 tx=cross(dy,up),ty=cross(up,dx);
 float det=dot(dx,tx);
 grad=sign(det)*(dFdx(relief)*tx+dFdy(relief)*ty)/max(.000001,abs(det));
 stone=mix(stone,vec3(.49,.187,.07)*(.68+.55*grain(pos.xz*.09+pos.y*.032)),arid);
 stone=mix(stone,vec3(.085,.051,.072)*(.44+1.35*grain(pos.xz*.046+pos.y*.018))+.12*stone,basalt);
 }
 vec3 rock=normalize(mix(up,face,.39)-grad*.94);
 NORMAL=normalize(mat3(VIEW_MATRIX)*mix(up,rock,steep));
 float pulse=0.;
 float hot=0.;
 float ember=0.;
 if(radius<520.){
 float flow=texture(magma,(cone+512.5)/1024.).r;
 float rim=length(vec2(cone.x,cone.y*1.1))+7.*(grain(pos.xz*.04)-.5);
 float molten=max(flow,1.-smoothstep(57.,68.,rim));
 vec2 stream=vec2(radius-.58*pos.y,dot(cone,vec2(.72,-.69)));
 pulse=grain(stream*vec2(.13,.29)-vec2(TIME*.64,0.))+.48*grain(stream*.65-vec2(TIME*1.6,0.));
 float slag=grain(stream*.25+vec2(-TIME*.24,.23))+.47*grain(stream*.9);
 float crust=smoothstep(.91,1.18,slag)*(1.-smoothstep(.84,1.06,molten)*.64);
 hot=smoothstep(.36,.78,molten+.23*(pulse-.72))*smoothstep(3.,10.,pos.y);
 hot*=1.-.84*crust;
 ember=smoothstep(.04,.58,molten)*smoothstep(2.,10.,pos.y);
 }
 ALBEDO=mix(pow(COLOR.rgb,vec3(2.2))*(.84+.21*soil),stone,steep*(1.-hot));
 ALBEDO=mix(ALBEDO,vec3(.066,.039,.047)*(.56+.86*soil),basalt*(.39+.36*steep));
 float ripple=sin(dot(pos.xz,vec2(2.24,.83))+4.*grain(pos.xz*.13));
 ALBEDO*=1.+arid*(1.-basalt)*.066*ripple*(1.-smoothstep(40.,145.,distance(pos,CAMERA_POSITION_WORLD)));
 float dist=texture(roads,(pos.xz+vec2(2000.5,1500.5))/vec2(4001.,3001.)).r*8.;
 float brush=grain(pos.xz*vec2(3.,1.5))+.48*grain(pos.xz*9.);
 float verge=dist+.76*(soil-.7)+.52*(brush-.7);
 float path=(1.-smoothstep(2.55,3.93,verge))*smoothstep(.8,2.,pos.y)*(1.-steep);
 float tracks=smoothstep(.25,.58,abs(dist-1.26));
 vec3 dirt=mix(vec3(.49,.275,.122),vec3(.88,.64,.32),.36*soil+.34*brush);
 dirt*=.9+.1*tracks+.12*smoothstep(.93,1.1,brush);
 ALBEDO*=mix(.87+.16*brush+.08*grain(pos.xz*.16),.91,steep);
 ALBEDO=mix(ALBEDO,dirt,path);
 ALBEDO=mix(ALBEDO,vec3(.63,.076,.008),hot);
 EMISSION=steep*(1.-basalt)*(1.-arid)*vec3(.017,.034,.059)+ember*vec3(.21,.012,.001)+hot*mix(vec3(.93,.059,.002),vec3(2.3,.55,.027),smoothstep(.32,1.27,pulse));

 vec2 plaza=pos.xz-vec2(0.,710.);
 float rad=length(plaza);
 if(rad<54.){
    float lane=min(abs(plaza.x),abs(plaza.y));
    float axis=1.-smoothstep(3.6,3.71,lane);
    float road=max(axis,1.-smoothstep(2.26,2.36,abs(rad-26.9)));
    float garden=smoothstep(18.95,19.06,rad)*(1.-smoothstep(24.1,24.2,rad))*smoothstep(4.4,4.55,lane)*smoothstep(3.4,3.6,abs(plaza.x-plaza.y));
    vec2 p=plaza/mix(vec2(1.22,.84),vec2(.82,.43),road);
    p.x+=mod(floor(p.y),2.)*.5;
    vec2 seam=abs(fract(p)-.5);
    float joint=smoothstep(.462,.5,max(seam.x,seam.y))*(1.-smoothstep(17.,53.,distance(pos,CAMERA_POSITION_WORLD)));
    vec3 tile=mix(vec3(.78,.68,.51),vec3(.36,.41,.45),road);
    tile=mix(tile,vec3(.57,.31,.2),1.-smoothstep(.67,.75,abs(rad-30.)));
    tile=mix(tile,vec3(.25,.48,.58),1.-smoothstep(.36,.43,min(abs(rad-11.2),abs(rad-18.1))));
    float trim=min(abs(abs(rad-26.9)-2.36)+axis,abs(lane-3.72)+1.-axis*.5-.5*smoothstep(25.,30.,rad));
    tile=mix(tile,vec3(.97,.88,.71),1.-smoothstep(.09,.16,trim));
    float crossing=step(.24,fract(lane*1.27))*(1.-smoothstep(1.32,1.41,abs(rad-26.9)))*(1.-smoothstep(3.,3.06,lane));
    tile=mix(tile,vec3(.99,.94,.81),crossing);
    tile*=.91+.115*rand2(floor(p))+.045*brush-.23*joint;
    tile=mix(tile,vec3(.21,.43,.103)*(.78+.35*soil),smoothstep(40.3,41.25,rad)*(1.-axis));
    tile=mix(tile,vec3(.19,.46,.095)*(.75+.38*soil),garden);
    float trail_merge=smoothstep(40.,49.,rad)*path;
    tile=mix(tile,dirt,trail_merge);
    ALBEDO=mix(ALBEDO,tile,1.-smoothstep(49.,53.,rad));
 }
 }
 ROUGHNESS=.92;
}
