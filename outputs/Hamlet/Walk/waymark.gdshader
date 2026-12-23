shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 a){vec3 k=fract(a.xyx*vec3(.1031,.103,.0973));k+=dot(k,k.yzx+33.33);return fract((k.x+k.y)*k.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+1.),f.x),f.y);}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 vec2 uv=UV;
 float k=n(uv*vec2(3.,11.));
 float grain=n(uv*vec2(6.,103.)+vec2(0.,k*4.));
 float fleck=n(uv*100.);
 vec3 c=COLOR.rgb;
 if(COLOR.a>.92){
  c*=.68+.35*k+.33*grain+.16*fleck;
  c*=1.-.26*smoothstep(.72,.91,grain+.13*fleck);
  float wet=1.-smoothstep(3.07,3.98,p.y+k*.24);
  c=mix(c,vec3(.033,.068,.021),wet*.76);
 }else if(COLOR.a<.14){
  EMISSION=c*vec3(2.7,1.9,1.2);
 }else if(COLOR.a>.5 && COLOR.a<.59){
  vec2 st=p.xz*vec2(.41,3.2);
  st.x+=floor(st.y)*.43;
  vec2 side=min(fract(st),1.-fract(st));
  float bevel=smoothstep(.006,.056,min(side.x*5.,side.y));
  float lines=n(p.xz*vec2(1.9,39.)+n(st)*.8);
  c*=mix(.37,1.,bevel)*(.49+.38*hash(floor(st))+.41*lines);
 }else if(COLOR.a<.48){
  c*=.77+.25*fleck+.17*k;
  BACKLIGHT=c*.64;
 }else{
  c*=.62+.45*k+.18*fleck;
 }
 ALBEDO=c;
 ROUGHNESS=COLOR.a>.6 && COLOR.a<.8?.42:.86;
}
