shader_type spatial;
render_mode cull_disabled;
uniform float fade_end=0.;
varying vec3 tint;
void vertex(){
 vec3 center=MODEL_MATRIX[3].xyz;
 if(fade_end>0.){
  VERTEX*=1.-smoothstep(fade_end*.65,fade_end,distance(center,CAMERA_POSITION_WORLD));
 }
 float k=sin(center.x*1.58+sin(center.z*2.15))+sin(center.z*3.14-center.x*.93);
 tint=COLOR.rgb*(.95+.085*k)*INSTANCE_CUSTOM.rgb;
 float wind=sin(center.x*.64+center.z*1.39-TIME*1.56)+.53*sin(center.x*2.3-center.z*.91-TIME*2.44);
 VERTEX.x+=wind*VERTEX.y*VERTEX.y*.29;
 VERTEX.z+=.12*VERTEX.y*VERTEX.y*cos(TIME+center.z);
 NORMAL=vec3(0.,1.,0.);
}
void fragment(){
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(0.,1.,0.));
 ALBEDO=mix(tint,vec3(dot(tint,vec3(.21,.71,.08))),.127)*.946;
 EMISSION=tint*.065;
 SPECULAR=.025;
 ROUGHNESS=.95;
}

