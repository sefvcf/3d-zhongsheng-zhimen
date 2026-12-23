shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform float clock = 0.;
uniform bool dust=false;
float hash21(vec2 p){
 vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float noise2(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),f.x),f.y);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float seed=COLOR.r*57.;
 float t=clock*(dust?.68:3.75)+seed;
 vec2 drift=vec2(q.x*1.6+seed,q.y*1.32-t);
 float a=noise2(drift);
 float n=.54*a+.30*noise2(drift*2.32+vec2(4.2*a,t*.32))+.16*noise2(drift*5.07+3.*a);
 if(dust){
  float mass=1.-length(q)+.54*(n-.55);
  ALBEDO=mix(vec3(.16,.095,.057),vec3(.78,.56,.33),n+.13*q.y);
  ALPHA=smoothstep(.02,.49,mass)*COLOR.a*(.25+n*.57);
 }else{
  q.x+=.7*(a-.5)*(q.y+1.);
  float d=1.-length(vec2(q.x*(1.04+q.y*.68),q.y+.06))+(n-.48)*(.99+.45*q.y);
  d-=.075*q.y;
  float fire=smoothstep(.04,.21,d);
  float core=smoothstep(.42,1.02,d+.46*(n-.5)+COLOR.g*.05);
  vec3 hue=mix(vec3(.83,.027,.002),vec3(1.8,.112,.004),smoothstep(.065,.35,d));
  hue=mix(hue,vec3(2.55,.71,.032),core);
  hue=mix(hue,vec3(3.,1.95,.54),smoothstep(.98,1.36,d+.13*COLOR.g));
  ALBEDO=hue;
  ALPHA=smoothstep(.0,.16,1.-max(abs(UV.x*2.-1.),abs(UV.y*2.-1.)))*COLOR.a*(fire*.69+.09*smoothstep(-.18,.2,d));
 }
}
