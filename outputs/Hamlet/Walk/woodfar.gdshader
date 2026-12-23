shader_type spatial;
render_mode cull_disabled;
varying flat float wood;
varying vec3 tint;
uniform bool curved;
uniform vec3 focus;
varying vec3 p;
varying vec3 local;
void vertex(){
 local=VERTEX;
 wood=abs(UV2.y-.5)>.25?1.:0.;
 bool bark=wood>.5;
 tint=COLOR.rgb;


 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(!bark)VERTEX.x+=.047*sin(p.x*1.2+p.y*.72+TIME*1.56)*smoothstep(1.,6.,local.y);
}
float h(vec2 p0){vec3 s=fract(p0.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+1.),f.x),f.y);}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 bool bark=wood>.5;
 vec3 col=tint;
 if(bark){
  vec2 uv=vec2(atan(local.z,local.x)*2.,local.y);
  float grain=n(uv*vec2(10.,.86)+n(uv*2.)*.54);
  float split=n(uv*vec2(32.,2.5)+grain);
  col*=.42+.88*grain+.64*split;
  col=mix(col,vec3(.048,.103,.013),.73*(1.-smoothstep(.15,1.7,local.y+.6*grain)));
 }else{
  float light=.68+.43*sin(p.x*.66+p.y*.35)*cos(p.z*.72)+.17*sin(p.z*2.6+p.x);
  col*=.68+.54*light;
  float hue=n(p.xz*.085);
  if(p.z> -746.)col*=mix(vec3(1.05,1.03,.74),vec3(1.68,1.07,.57),hue);
  else if(p.z< -1120.)col*=mix(vec3(.61,.85,1.23),vec3(.82,.94,1.18),hue);
  else col*=vec3(.87,1.09,.95);
  col*=.81+.33*n(p.xz*6.);
  EMISSION=col*.125; BACKLIGHT=col*vec3(.81,.67,.26);
 }
 ALBEDO=col;ROUGHNESS=.93;
}

