shader_type spatial;
render_mode cull_disabled;
instance uniform float sparse_end=9999.;
uniform sampler2D roots:filter_linear_mipmap,repeat_disable;
uniform sampler2D biome:filter_linear,repeat_disable;
varying float tip;
varying float petal;
varying vec3 bouquet;
varying float tint;
varying vec3 meadow;
#include "res://pasture.gdshaderinc"
float turf_zone(vec2 q){
 vec2 c=q.y> -1018.?vec2(-285.,-907.):(q.y> -1279.?vec2(264.,-1130.):vec2(-92.,-1430.));
 return 1.-smoothstep(85.,108.,distance(q,c));
}
varying vec4 pasture;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 float dist=distance(p,CAMERA_POSITION_WORLD);
 float lod=float(INSTANCE_ID)>=sparse_end ? 1.-smoothstep(21.,36.,dist) : 1.-smoothstep(43.,61.,dist);
 if(COLOR.a<.6)lod*=1.-smoothstep(14.,26.,dist);
 pasture=vec4(0.);
 if(lod>0.){
 vec2 origin=p.z> -1018.?vec2(-285.,-907.):(p.z> -1279.?vec2(264.,-1130.):vec2(-92.,-1430.));
 float field=1.-smoothstep(81.,110.,distance(origin,p.xz));
 vec3 accent=p.z> -1018.?vec3(.86,1.03,1.17):(p.z> -1279.?vec3(1.42,.95,.74):vec3(.73,.99,1.63));
 meadow=mix(vec3(1.),accent,field);
 bool outside=p.x>630.||p.x< -1710.||p.z>30.||p.z< -2298.;
 if(outside){
  float dry=textureLod(biome,(vec2(p.x,-p.z)+vec2(2523.,1725.))/5046.,0.).g;
  float frost=smoothstep(2420.,2930.,-p.z);
  vec3 climate=field_pattern(p.xz);
  float vigor=dot(climate,vec3(.41,.35,.24));
  vec3 leaf=mix(vec3(.039,.131,.047),vec3(.36,.53,.082),smoothstep(.19,.78,vigor));
  float swale=textureLod(pasture_map,p.xz/67.,0.).b;
  vec3 straw=mix(vec3(.102,.106,.026),vec3(.54,.334,.067),smoothstep(.15,.87,.48*swale+.52*climate.r));
  float seed=fract(52.982*fract(dot(p.xz,vec2(.06711,.005837)))+COLOR.g*.774);
  VERTEX.xz*=1.12+.28*seed;
  VERTEX.y*=.74+.39*vigor+.23*seed;
  VERTEX.xz+=vec2(.039,-.028)*COLOR.r*COLOR.r*(1.+seed);
  float shade=textureLod(roots,(vec2(p.x,-p.z)+vec2(2520.625,1722.625))/5040.,0.).r;
  VERTEX*=1.-.76*shade;
  leaf*=mix(vec3(1.),vec3(.45,.64,.58),shade);
  float ramp=mix(.27,1.27,smoothstep(.02,.97,COLOR.r));
  dry+=.16*(seed-.5)+.25*(swale-.53);
  leaf*=mix(vec3(.71,.83,1.06),vec3(1.14,1.05,.73),seed);
  vec3 lit=mix(leaf,straw,smoothstep(.15,.95,dry));
  lit=mix(lit,vec3(.165,.165,.106),frost);
  vec3 rim=mix(vec3(.064,.084,.028),vec3(.166,.117,.024),dry);
  pasture=vec4(lit*(ramp*(.66+.59*seed))+rim*COLOR.r*COLOR.r*(.34+.64*seed),1.);
  meadow=mix(vec3(1.),vec3(2.3,.91,.53),dry);
  meadow=mix(meadow,vec3(1.6,1.14,2.4),frost);
 }
 tip=COLOR.r;
 petal=COLOR.b;
 bouquet=p.z< -1290.?vec3(.52,.25,.96):(p.z< -1020.?vec3(1.,.51,.018):vec3(1.,.93,.63));
 tint=.41+.21*sin(p.x*.31+p.z*.1)+.15*sin(p.z*.55)+.12*COLOR.g+.065*sin(p.z*2.11+p.x*.78);
 if(field>.001){
  vec3 pattern=field_pattern(p.xz);
  vec3 pigment=turf_color(pattern,-p.z);
  float patchiness=.48*(pattern.b-.5)+.19*(pattern.g-.5);
  float seed=fract(52.982*fract(dot(p.xz,vec2(.06711,.005837)))+COLOR.g*.774);
  float vigour=clamp(1.+patchiness+.36*(seed-.5),.52,1.45);
  VERTEX.y*=mix(1.,vigour,field);
  float falloff=smoothstep(5.,49.,dist);
  float value=mix(.35,1.2,smoothstep(.09,.94,tip))*(.74+.38*seed+.13*COLOR.g);
  vec3 lit=pigment*mix(value,.86,falloff*.79);
  lit+=vec3(.052,.066,.012)*tip*tip*(1.-falloff);
  pasture=vec4(lit,field);
 }
 // Advect an irregular wind field, with finer motion towards the blade tip.
 vec3 breeze=textureLod(pasture_map,(p.xz-vec2(3.6,1.28)*TIME)/161.,0.).rgb;
 float swell=smoothstep(.29,.76,breeze.r*.71+breeze.g*.29);
 float seed_phase=COLOR.g*5.17+dot(p.xz,vec2(3.81,2.15));
 float flutter=sin(seed_phase+TIME*4.7+4.2*breeze.b-tip*.86);
 float bend=tip*tip*(1.33-.33*tip);
 vec2 wind=vec2(.024,.008)+swell*vec2(.124,.046)+vec2(-.066,.154)*(breeze.g-.5);
 wind+=vec2(.017,-.012)*(flutter+1.05*(breeze.b-.5))*tip*(.24+swell);
 vec2 lean=vec2(dot(MODEL_MATRIX[0].xz,wind),dot(MODEL_MATRIX[2].xz,wind));
 float response=(.64+.61*COLOR.g)*(COLOR.a<.6?.70:1.);
 VERTEX.xz+=lean*bend*response+vec2(-lean.y,lean.x)*(breeze.b-.5)*tip*bend*.56;
 VERTEX.y-=bend*(.005+.046*swell*swell+.008*flutter)*response;
 pasture.rgb*=1.+.12*(swell-.45)*tip;
 }else{
  tip=0.;petal=0.;tint=0.;bouquet=vec3(0.);meadow=vec3(1.);
 }
 VERTEX*=lod;
 VERTEX.y-=.049*(1.-lod);
}
void fragment(){
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(0.,1.,0.));
 ALBEDO=mix(vec3(.031,.095,.021),mix(vec3(.083,.35,.055),vec3(.44,.63,.083),tint),smoothstep(.0,1.,tip));
 ALBEDO=mix(mix(ALBEDO*meadow,pasture.rgb,pasture.a),bouquet,petal);
 EMISSION=ALBEDO*mix(.14,.014+.028*tip,pasture.a);
 ROUGHNESS=.89;
}





