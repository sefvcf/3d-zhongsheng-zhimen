shader_type spatial;
render_mode unshaded, cull_back,depth_draw_never,blend_add;
uniform float power=1.;
uniform float pulse=0.;
varying vec3 local;
void vertex(){ local=normalize(VERTEX); }
void fragment(){
 float fres=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.4);
 float angle=atan(local.z,local.x);
 float h=local.y;
 float arc=abs(abs(h)-(.23+.09*cos(angle*8.+TIME*2.)));
 float filigree=1.-smoothstep(.002,.016,arc);
 float facet=abs(sin(angle*6.+TIME*.8))+abs(h*5.);
 float mark=1.-smoothstep(.01,.06,abs(facet-.89));
 float sheen=pow(max(0.,1.-abs(h-.64*sin(TIME*3.))),14.);
 ALBEDO=mix(vec3(.99,.32,.03),vec3(1.9,1.25,.41),fres+.37*sheen);
 ALPHA=clamp((.04+fres*.73+filigree*.32+mark*.31+.13*sheen+pulse*.37)*power,0.,1.);
}
