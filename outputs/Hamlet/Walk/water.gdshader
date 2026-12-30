shader_type spatial;
uniform bool dusk=false;
render_mode cull_disabled;
uniform sampler2D reflection:filter_linear;
uniform bool live_reflection=true;
varying vec3 p;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=p.xz;
 float t=TIME*.47;
 float bend=noise(vec3(uv*.071,t*.19));
 vec3 q=vec3(uv*vec2(.72,2.68)+vec2(-t*.77,bend*3.8),t*.43);
 float a=noise(q)+.39*noise(q*2.4+t*.4)-.695;
 float b=noise(vec3(uv*.59,t*.35))-.5;
 float dist=length(CAMERA_POSITION_WORLD-p);
 float fine=1.-smoothstep(34.,126.,dist);
 vec2 offset=vec2(b*.008,a*.025)*(.34+.66*fine);
 vec3 refl=dusk?vec3(.035,.055,.11):mix(vec3(.16,.34,.26),vec3(.49,.72,.96),.60+.28*bend+.12*a);
 if(live_reflection){
  refl=texture(reflection,clamp(vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+offset,.001,.999)).rgb;
 }
 float fres=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 float depth=abs(p.z-51.)+bend*5.;
 float shallow=smoothstep(17.,37.,depth);
 vec3 base=mix(vec3(.002,.084,.144),vec3(.003,.289,.224),shallow);
 float streak=abs(noise(vec3(uv*.87,t*.51))-.53+.14*b);
 base+=vec3(.08,.31,.19)*(1.-smoothstep(.0,.07,streak))*.24*shallow*fine;
 float glint=smoothstep(.38,.62,a+.24*b)*smoothstep(.37,.68,bend);
 ALBEDO=base*(.64+a*.18+b*.17)*(1.-fres*.38);
 EMISSION=vec3(.0,.029,.041)+base*(.17+.21*bend)+refl*vec3(.076,.136,.148)*(.86+fres*.85)+vec3(.91,.99,1.)*glint*(.26+.53*fine);
 if(dusk){
  float glimmer=exp(-.09*pow(abs(p.z-51.+b*8.),2.));
  EMISSION=refl*vec3(.211,.264,.31)+vec3(.005,.018,.036)+vec3(.38,.57,.78)*glint*glimmer;
 }
 if(p.x>126. && p.x<173.){
  float lip=169.+4.2*sin(.13*p.z+176.)+1.7*sin(.38*p.z+.23*176.);
  float dx=lip-10.-p.x;
  float dy=min(abs(p.z-37.)*.48,min(abs(p.z-14.),abs(p.z-54.)*1.56));
  float radius=length(vec2(dx*.66,dy))+.75*a+1.33*b;
  float front=smoothstep(.64,.87,.55+.24*cos(radius*4.12-TIME*3.45)+.35*a+.31*b);
  float rim=(1.-smoothstep(1.7,12.,radius))*(.17+front*.79)+.74*(1.-smoothstep(.4,2.74,radius+b*1.32));
  float fizz=smoothstep(.25,.72,noise(vec3(p.xz*2.94,TIME*.79)));
  ALBEDO=mix(ALBEDO,vec3(.31,.59,.62),min(.98,rim*(.22+.67*fizz)));
  EMISSION+=rim*fizz*(dusk?vec3(.044,.073,.102):vec3(.36,.56,.57));
 }
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(b*.079,1.,a*.12));
 SPECULAR=.009;ROUGHNESS=.57;
}






