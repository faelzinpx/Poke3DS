shader_type spatial;
render_mode unshaded;
uniform float phase=0.;
float stroke(float d,float w){return 1.-smoothstep(w,w+.009,abs(d));}
void fragment(){
 vec2 p=UV;
 float grid=step(.95,fract(p.x*16.))+step(.94,fract(p.y*9.));
 vec3 col=vec3(.005,.036,.067)+.015*grid;
 float cursor=fract(TIME*.35+phase);
 float q=fract(2.35*p.x+phase);
 float line=.49+.065*exp(-pow(abs(q-.18)*25.,2.))-.255*exp(-pow(abs(q-.34)*38.,2.))+.162*exp(-pow(abs(q-.39)*36.,2.))-.09*exp(-pow(abs(q-.64)*13.,2.));
 float wave=stroke(p.y-line,.011)*(.4+.85*exp(-fract(cursor-p.x)*3.));
 col+=wave*vec3(.09,1.,.68);
 col+=stroke(p.x-cursor,.002)*vec3(.024,.156,.149);
 if(p.y<.136) col=vec3(.01,.13,.18);
 if(p.x>.07 && p.x<.48 && p.y>.061 && p.y<.096) col=vec3(.11,.72,.89);
 if(p.y>.831 && p.y<.91 && p.x>.06 && p.x<.94 && fract(p.x*13.)>.16)
  col=p.x<.7+.07*sin(TIME+phase)?vec3(.09,.74,.62):vec3(.035,.14,.17);
 if(length((p-vec2(.91,.07))*vec2(1.7,1.))<.037)col=vec3(1.,.15,.078);
 ALBEDO=col;
}
