shader_type spatial;
render_mode cull_disabled;
uniform bool fronds;
varying vec3 wp;
varying vec3 tone;
float hash2(vec2 x){vec3 t=fract(x.xyx*vec3(.1031,.11369,.13787));t+=dot(t,t.yzx+19.19);return fract((t.x+t.y)*t.z);}
float grain(vec2 p){vec2 i=floor(p),s=fract(p);s=s*s*(3.-2.*s);return mix(mix(hash2(i),hash2(i+vec2(1,0)),s.x),mix(hash2(i+vec2(0,1)),hash2(i+1.),s.x),s.y);}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;tone=COLOR.rgb;}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 vec2 uv=vec2(wp.x+wp.z*.73,wp.y+.27*wp.z);
 vec3 c=tone;
 float stain=grain(uv*.71), speck=grain(uv*31.);
 float edge=smoothstep(-.07,.93,wp.y+.18*stain);
 c*=.82+.26*stain+.14*speck;
 c*=mix(vec3(.56,.46,.41),vec3(1),edge);
 if(tone.r>tone.g*1.46 && tone.r<.42){
  float fiber=grain(uv*vec2(4.,34.)+stain*1.6);
  c*=.75+fiber*.41;
 }
 if(tone.r>.87 && tone.g>.4 && tone.g<.61 && tone.b<.19)EMISSION=tone*.83;
 if(fronds && tone.g>tone.r*1.05){
  float t=.5+.3*sin(wp.x*2.+wp.z)*cos(wp.y*2.)+.14*sin(wp.y*14.+wp.x*6.);
  c*=mix(vec3(.41,.61,.75),vec3(1.34,1.21,.74),t);
  BACKLIGHT=c*.57;
  NORMAL=normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,.52));
 }
 ALBEDO=c;
 ROUGHNESS=.83;
}
