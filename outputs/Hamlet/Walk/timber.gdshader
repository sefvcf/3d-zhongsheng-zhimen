shader_type spatial;
varying vec3 p;
varying vec3 world;
uniform vec3 tint;
uniform bool dusk=false;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){p=VERTEX;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 q=abs(NORMAL.y)>.7?p.yxz:p;
 float n=noise(q*vec3(14.,1.6,14.))*.6+noise(q*vec3(44.,4.,44.))*.4;
 float w=sin(q.x*125.+q.z*120.+n*13.);
 ALBEDO=tint*(.75+.48*n+.084*w);
 if(tint.b>.12 && tint.r>.17){
  vec2 uv=vec2(abs(NORMAL.x)>.71?p.z:p.x,p.y);
  float row=floor(uv.y*2.7);
  uv=vec2(uv.x*.94+floor(row)*.49,uv.y*2.7);
  vec2 q2=abs(fract(uv)-.5);
  float m=smoothstep(.438,.49,max(q2.x,q2.y));
  ALBEDO=mix(vec3(.28,.253,.198),vec3(.51,.469,.365),.3*hash(vec3(floor(uv),0.))+.47*noise(p*5.)+.23*noise(p*19.))*(1.-m*.46);
 }
 if(abs(world.x)<3.45 && abs(world.z-51.)<37.){
  vec3 norm=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
  float t=world.z-51.;
  float h=world.y-3.24+t*t/432.;
  float r=noise(world*.95)*.42+noise(world*6.)*.36+noise(world*37.)*.22;
  if(h>2.65 && norm.y<-.32){
   float board=fract(world.x*4.);
   ALBEDO=vec3(.136,.057,.026)*(.66+r*.68+.1*sin(world.x*94.+r*8.))*(.5+.5*smoothstep(.0,.067,board));
  }else if(h<.14 || (tint.g>tint.r*.61 && tint.b>tint.r*.44)){
   vec2 uv=abs(norm.y)>.62?world.xz*vec2(1.39,.79):vec2(t*.81,h*2.29);
   uv.x+=floor(uv.y)*.5;
   // Foot traffic polishes the crown. Damp joints survive beneath the rail.
   float shoulder=smoothstep(1.1,2.74,abs(world.x)+.38*(r-.5));
   vec2 tile=uv+.021*(noise(world*11.)-.5)+.009*(noise(world*32.)-.5);
   vec2 coord=fract(tile)-.5;
   float edge=max(abs(coord.x),abs(coord.y));
   float aa=min(.05,.55*max(fwidth(tile.x),fwidth(tile.y)));
   float gap=smoothstep(.475-aa,.499+aa,edge);
   float bevel=smoothstep(.444-aa,.481+aa,edge)*(1.-gap);
   float seed=hash(vec3(floor(tile),.71));
   float grit=noise(world*vec3(29.,24.,47.)+seed*7.);
   float strata=noise(world*vec3(2.7,8.,13.)+r*1.7+seed*5.);
   float moss=smoothstep(.57,.84,r+.19*gap+.18*shoulder+.08*(grit-.5));
   vec3 rock=mix(vec3(.122,.154,.17),vec3(.46,.415,.337),.41*seed+.42*r+.17*strata);
   rock*=.84+.27*grit+.13*strata-.11*shoulder;
   rock+=vec3(.035,.032,.026)*bevel;
   if(abs(norm.y)>.62){
    vec2 slope=abs(coord.x)>abs(coord.y)?vec2(sign(coord.x),0.):vec2(0.,sign(coord.y));
    NORMAL=normalize(mat3(VIEW_MATRIX)*(norm+vec3(slope.x,0.,slope.y)*bevel*.38));
   }
   ALBEDO=mix(rock,vec3(.063,.103,.031),moss*.72)*(1.-gap*.59);
  }
 }
 if(abs(world.z)<3.95 && abs(world.x)<16. && abs(mod(world.x+6.,12.)-6.)<3.98){
  float u=mod(world.x+6.,12.)-6.;
  float h=mod(world.y+.03,3.4);
  float lit=abs(mod(world.z+.32*u+1.,2.)-1.);
  float patch=(1.-smoothstep(.46,.76,lit))*(1.-smoothstep(.73,1.29,abs(h+(u+4.)*.5-1.65)));
  ALBEDO*=vec3(.81,.85,.87)*(.64+.36*smoothstep(.0,1.,4.-abs(u)))*(1.+patch*(.31+1.55*smoothstep(.02,.17,abs(fract(lit*4.)-.5))));
 }
 if(dusk && tint.r>.56 && tint.g<.048 && tint.b<.012)EMISSION=vec3(2.9,.46,.043)*(.89+.11*sin(world.y*31.));
 ROUGHNESS=.79;
}




