shader_type spatial;
render_mode cull_disabled;

uniform sampler2D rock_albedo : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_arm : repeat_enable, filter_linear_mipmap;
uniform bool has_vcol = false;
uniform float tex_scale = 0.052;
uniform float normal_strength = 1.25;
uniform float warm_lift = 1.0;

varying vec3 w;
varying vec3 wn_smooth;

float hash(vec2 v){vec3 s=fract(v.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p){vec2 q=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(q),hash(q+vec2(1.,0.)),f.x),mix(hash(q+vec2(0.,1.)),hash(q+vec2(1.,1.)),f.x),f.y);}

void vertex(){
 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 // Exact inverse-transpose world normal for non-uniformly scaled MultiMesh instances.
 mat3 nm=transpose(inverse(mat3(MODEL_MATRIX)));
 wn_smooth=normalize(nm*NORMAL);
}

void fragment(){
 vec3 smooth_w=normalize(FRONT_FACING?wn_smooth:-wn_smooth);
 vec3 aw=abs(smooth_w);

 float dip=(w.x*.052-w.z*.044);
 vec2 uv_x=vec2(w.z,-(w.y+dip))*tex_scale;
 vec2 uv_z=vec2(w.x,-(w.y+dip))*tex_scale;

 float dist=distance(CAMERA_POSITION_WORLD,w);

 vec3 col=vec3(0.);
 vec3 arm=vec3(0.);
 vec3 world_n=smooth_w;

 if(dist<95.){
  float nrm_fade=1.-smoothstep(75.,95.,dist);
  bool do_nrm=nrm_fade>.005;
  vec3 tw=aw*aw*aw;
  tw*=tw;
  tw/=max(tw.x+tw.y+tw.z,.0001);
  vec3 wn_acc=vec3(0.);
  float w_sum=0.;

  if(tw.x>.05){
   col+=texture(rock_albedo,uv_x).rgb*tw.x;
   arm+=texture(rock_arm,uv_x).rgb*tw.x;
   if(do_nrm){
    vec3 tn=texture(rock_normal,uv_x).rgb*2.-1.;
    tn.xy*=normal_strength*nrm_fade;
    wn_acc+=normalize(vec3(smooth_w.x*max(.05,tn.z),smooth_w.y-tn.y,smooth_w.z+tn.x))*tw.x;
   }
   w_sum+=tw.x;
  }
  if(tw.z>.05){
   col+=texture(rock_albedo,uv_z).rgb*tw.z;
   arm+=texture(rock_arm,uv_z).rgb*tw.z;
   if(do_nrm){
    vec3 tn=texture(rock_normal,uv_z).rgb*2.-1.;
    tn.xy*=normal_strength*nrm_fade;
    wn_acc+=normalize(vec3(smooth_w.x+tn.x,smooth_w.y-tn.y,smooth_w.z*max(.05,tn.z)))*tw.z;
   }
   w_sum+=tw.z;
  }
  if(tw.y>.05){
   // Two 45-degree rotated orthogonal samples preserve limestone mineral grain without zebra stripes or flat grey paint.
   vec2 r1=vec2(w.x*.707+w.z*.707,w.z*.707-w.x*.707)*tex_scale*.58;
   vec2 r2=vec2(w.x*.707-w.z*.707,w.x*.707+w.z*.707)*tex_scale*.38;
   col+=(texture(rock_albedo,r1).rgb*.55+texture(rock_albedo,r2).rgb*.45)*tw.y;
   arm+=(texture(rock_arm,r1).rgb*.55+texture(rock_arm,r2).rgb*.45)*tw.y;
   if(do_nrm){
    vec3 tn=texture(rock_normal,r1).rgb*2.-1.;
    tn.xy*=normal_strength*.52*nrm_fade;
    wn_acc+=normalize(vec3(smooth_w.x+tn.x,smooth_w.y*max(.05,tn.z),smooth_w.z+tn.y))*tw.y;
   }
   w_sum+=tw.y;
  }
  float inv_w=1./max(w_sum,.0001);
  col*=inv_w;
  arm*=inv_w;
  if(do_nrm)world_n=normalize(wn_acc);
 }else{
  // Fast 1-tap dominant-axis path for distant canyon cliffs (>95m).
  vec2 dom_uv=aw.y>=max(aw.x,aw.z)?vec2(w.x*.707+w.z*.707,w.z*.707-w.x*.707)*tex_scale*.58:(aw.x>aw.z?uv_x:uv_z);
  col=texture(rock_albedo,dom_uv).rgb;
  arm=texture(rock_arm,dom_uv).rgb;
 }

 // Ultra-cheap cached mip-4 macro breakup avoids repetition across massive canyon cliffs.
 float macro_t=dot(textureLod(rock_albedo,vec2(w.x*.7+w.z*.7,-w.y)*(tex_scale*.21),4.).rgb,vec3(.333));
 col*=mix(.86,1.14,smoothstep(.18,.68,macro_t))*warm_lift;

 // Cool crevice AO & warm chipped lip pop from texture ARM.
 col*=mix(vec3(.66,.74,.85),vec3(1.),smoothstep(.20,.96,arm.r));
 col=mix(col,vec3(.72,.67,.56),clamp(arm.b*.22,0.,.22));

 // Blender-baked 3D vertex colors (R=convex edge highlight, G=BVH crevice AO, A=ground AO).
 // COLOR.b is intentionally excluded from moss so tall-scaled cliffs never get vertical moss smears.
 if(has_vcol){
  col*=mix(vec3(.36,.46,.58),vec3(1.),smoothstep(.15,.92,COLOR.g));
  col=mix(col,vec3(.78,.73,.60),clamp(COLOR.r*.36,0.,.36));
  col*=mix(.70,1.,COLOR.a);
 }

 // Bounded cave zone (suppresses moss inside/on cave mouth lip).
 float cave_zone=0.;
 float interior=0.;
 float damp=0.;
 if(abs(w.x+773.)<76. && abs(w.z+1200.)<54.){
  cave_zone=(1.-smoothstep(32.,72.,abs(w.x+773.)))*(1.-smoothstep(22.,48.,abs(w.z+1200.)));
  interior=(1.-smoothstep(24.,56.,abs(w.x+773.)))*(1.-smoothstep(16.,36.,abs(w.z+1200.)));
  damp=1.-smoothstep(13.,24.,w.y);
 }

 // Crisp stylized moss/turf ledge caps strictly from true world-space upward normals.
 if(smooth_w.y>.42 && cave_zone<.9 && w.y>4.6){
  float mpatch=n(w.xz*.075+vec2(2.7,-1.9))*.65+n(w.xz*.28)*.35;
  float moss=smoothstep(.66,.80,world_n.y*.55+smooth_w.y*.45+(mpatch-.48)*.30);
  moss*=(1.-smoothstep(.10,.52,cave_zone))*smoothstep(4.6,9.5,w.y);
  vec3 moss_col=mix(vec3(.076,.182,.032),vec3(.248,.348,.066),smoothstep(.22,.78,mpatch));
  moss_col*=.82+.28*arm.r;
  col=mix(col,moss_col,moss*.90);
  ROUGHNESS=mix(clamp(arm.g,.58,.96),.94,moss*.7);
 }else{
  ROUGHNESS=clamp(arm.g,.58,.96);
 }

 // Waterfall wet glossy slate zone & river waterline dampness.
 float wet=0.;
 float seep=.5;
 if(abs(w.x+1194.)<48. && w.z>-1042. && w.z<-932.){
  vec2 wf=vec2((w.x+1194.)/30.,(w.z+984.)/44.);
  float wf_zone=(1.-smoothstep(.45,1.32,length(wf)))*(1.-smoothstep(93.,105.,w.y));
  seep=smoothstep(.26,.76,n(vec2(w.x*.39,w.y*.035)+macro_t*.55));
  wet=wf_zone*(.56+.54*seep);
 }
 if(w.y<6.0 && w.x<-840. && abs(w.z+1039.)<58.){
  float bank_wet=(1.-smoothstep(2.8,5.8,w.y+.45*macro_t))*(1.-smoothstep(26.,56.,abs(w.z+1039.)));
  wet=max(wet,bank_wet*.85);
 }
 if(wet>.001){
  col*=mix(vec3(1.),vec3(.38,.44,.46),wet*.76);
  col=mix(col,vec3(.048,.124,.038)*(.76+.35*arm.r),wet*smoothstep(.48,.86,seep)*.36);
 }
 if(interior>.001){
  col*=mix(vec3(1.),vec3(.68,.77,.83)*(.80+.20*arm.r),interior);
  col*=1.-.18*interior*damp;
 }

 NORMAL=normalize(mat3(VIEW_MATRIX)*world_n);
 if(w.x>630. || w.x< -1710. || -w.z>2298. || w.z>30.){
  float dry=smoothstep(741.,1350.,w.x)*(1.-smoothstep(1340.,2080.,-w.z))*smoothstep(-1290.,-510.,-w.z);
  float ridge=n(w.xz*.12+vec2(0.,w.y*.52));
  col=mix(col,vec3(.55,.214,.084)*(.41+dot(col,vec3(.6)))*(.7+.53*ridge),dry*smoothstep(4.,13.,w.y));
  col=mix(col,vec3(.72,.84,.98)*(.72+.42*ridge),smoothstep(2390.,2860.,-w.z)*smoothstep(.12,.64,smooth_w.y+.23*ridge));
  col*=.68+.32*smoothstep(3.,4.3,w.y);
 }
 ALBEDO=col;
 ROUGHNESS=mix(ROUGHNESS,mix(.26,.44,1.-seep),max(wet*.88,interior*damp*.50));
}
