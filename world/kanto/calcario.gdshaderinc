// Two oblique projections keep the fracture field continuous across corners.
vec3 limestone(vec3 p,vec3 n,out float relief){
 vec2 q=vec2(.78*p.x+.62*p.z+.12*p.y,.7*p.y-.14*p.x);
 vec2 w=vec2(.65*p.x-.76*p.z-.19*p.y,p.y+.09*p.z);
 float wash=grain(q*.21)+.55*grain(w*.48)+.24*grain(q*1.65);
 float chip=grain(w*.75)+.36*grain(q*1.3);
 float warp=(wash-.88)*.43+(chip-.68)*.17;
 vec2 r=vec2(w.x*.153,q.y*.085)+vec2(warp,warp*.7);
 float joint=grain(r)+.44*grain(q*vec2(.22,.054))+.16*grain(vec2(q.x*.37,w.y*.12));
 float bed=grain(vec2(q.x*.064,w.y*.224)+warp*.55)+.29*grain(w*.095);
 float broken=smoothstep(.26,.66,bed);
 float cleft=1.-smoothstep(.003,.083,abs(joint-.689));
 float lip=1.-smoothstep(.002,.055,abs(bed-.68));
 float line=cleft*(.11+.81*broken)+.57*lip*smoothstep(.68,1.04,joint);
 // Sheared planes intersect at irregular angles in world space.
 float a=.74*grain(vec2(w.x*.34+p.y*.029,q.y*.113)+warp*.48)+.26*grain(q*.19);
 float b=.65*grain(vec2(q.x*.39,w.y*.104)-warp*.31)+.35*grain(w*.26);
 float ridge=min(abs(a-.46),abs(b-.55));
 float split=smoothstep(.009,.075,ridge);
 float flakes=smoothstep(.43,.52,a)*.52+.48*smoothstep(.45,.56,b);
 float chipped=(1.-split)*smoothstep(.38,.79,chip);
 float plane=.48*joint+.27*bed+.25*wash;
 plane=.68*plane+.32*flakes;
 relief=.45*plane-.056*line+.123*smoothstep(.62,.74,joint)+.069*chip+.35*min(ridge,.18)-.112*chipped;
 vec3 blue=vec3(.073,.151,.28);
 vec3 ivory=vec3(.49,.565,.6);
 vec3 body=mix(blue,ivory,smoothstep(.34,1.2,plane+.16*n.y));
 return body*(.82+.16*wash+.09*chip)*(1.-.26*min(line,1.)-.28*chipped);
}
