shader_type spatial;
render_mode cull_disabled, depth_draw_never;
varying vec3 p;
uniform vec4 rings[7];
uniform vec4 canopy[16];
float hash(vec2 a){vec3 s=fract(a.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=p.xz;
 float glint=n(uv*vec2(3.8,6.2)+vec2(TIME*.62,TIME*.87)+2.8*n(uv*.43-TIME*.17));
 float wave=n(uv*vec2(.97,2.6)+vec2(.31,-.58)*TIME);
 float sky=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
 float cloud=n(uv*vec2(.18,.33)+wave*.19+glint*.08);
 float u=uv.x+285.;
 float inward=14.+5.*cos(u*.079)+3.*sin(u*.128)-abs(uv.y+1041.+9.*sin(u*.071)+3.4*sin(u*.153));
 float shore=smoothstep(1.,12.,inward+glint*2.);
 if(uv.y< -1450.) {
  float edge=min(length((uv-vec2(-94.,-1502.))/vec2(17.,10.5)),length((uv-vec2(-76.,-1512.))/vec2(8.,6.5)));
  shore=.43+.57*(1.-smoothstep(.56,1.24,edge+.12*wave));
 }
 vec3 base=mix(vec3(.061,.212,.118),vec3(.008,.125,.162),shore);
 base+=vec3(.113,.193,.231)*sky*cloud;
 base*=.71+.46*wave;
  vec3 ray=normalize(p-CAMERA_POSITION_WORLD);
 ray.y=abs(ray.y);
 ray.xz+=vec2(glint-.5,wave-.5)*.067;
 float reflection=0.;
 for(int i=0;i<16;i++){
  vec4 tree=canopy[i];
  vec3 delta=tree.xyz-p;
  float depth=dot(ray,delta);
  if(depth>0. && tree.w>.1){
   float edge=length(delta-ray*depth)/tree.w;
   reflection=max(reflection,1.-smoothstep(.52,1.16,edge+.19*(glint-.5)));
  }
 }
 base=mix(base,vec3(.019,.074,.042)*(.66+cloud),reflection*(.29+sky*.64));
 float crest=0.;
 float hollow=0.;
 for(int i=0;i<7;i++){
  vec4 tap=rings[i];
  if(tap.z<1.65 && tap.w>0.){
   float d=distance(uv,tap.xy);
   float radius=.13+1.56*tap.z;
   float age=1.-smoothstep(.07,1.65,tap.z);
   float r=d-radius+.16*(glint-.5)+.084*(wave-.5);
   float broken=smoothstep(.17,.72,glint*.47+wave*.36+.17*n(uv*17.+TIME*1.7));
   float envelope=tap.w*age*(.17+.83*broken);
   crest+=envelope*(exp(-r*r*355.)+.22*exp(-pow(abs(r+.26),2.)*359.));
   hollow+=envelope*exp(-pow(abs(r+.13),2.)*183.);
  }
 }
 base*=1.-.49*clamp(hollow,0.,1.);
 float foam=.46*smoothstep(.78,.95,glint*.61+wave*.39)+min(.47,crest*.54);
 ALBEDO=base;
 ROUGHNESS=.31;
 SPECULAR=.19;
 EMISSION=vec3(.033,.067,.081)*cloud+vec3(.59,.92,.94)*foam;
 ALPHA=.36+shore*.39+sky*.14+.12*foam;
 if(uv.y< -1450.){
  ALBEDO=mix(vec3(.058,.27,.23),vec3(.034,.24,.37),shore)*(.66+wave*.44+glint*.15);
  EMISSION+=vec3(.58,.85,.94)*(smoothstep(.66,.86,glint)*.36+.38*sky);
  float rim=min(length((uv-vec2(-94.,-1502.))/vec2(17.,10.5)),length((uv-vec2(-76.,-1512.))/vec2(8.,6.5)));
  ALPHA=(.61+.19*shore)*(1.-smoothstep(.72,1.21,rim+.12*cloud+.07*glint));
 }
}



