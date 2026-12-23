shader_type spatial;
render_mode cull_disabled;
uniform bool leafy=true;
varying vec3 spot;
void vertex(){
 spot=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(leafy){
  float v=smoothstep(.82,4.4,VERTEX.y);
  VERTEX.x+=v*(.066*sin(spot.z*.62+TIME*1.32)+.024*sin(spot.x*2.8+TIME*2.84));
  VERTEX.z+=v*.035*sin(spot.y+spot.x*.9+TIME*.94);
 }
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 norm=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
 if(dot(NORMAL,VIEW)<0.)norm=-norm;
 if(leafy && (c.g>c.r||c.r>.28)){
  vec3 wrapped=normalize(vec3(norm.x*.35,.85+norm.y*.36,norm.z*.35));
  NORMAL=normalize(mat3(VIEW_MATRIX)*wrapped);
  float canopy=.83+.16*sin(spot.x*2.33+spot.z)+.096*cos(spot.y*4.06+spot.x*.37);
  c*=canopy*mix(vec3(.61,.72,.89),vec3(1.24,1.12,.71),smoothstep(.53,1.11,canopy));BACKLIGHT=c*.54;
  EMISSION=c*.093;
 }else{
  NORMAL=normalize(mat3(VIEW_MATRIX)*norm);
  c*=.74+.22*smoothstep(-4.52,-3.84,spot.y);
 }
 ALBEDO=c;SPECULAR=.056;ROUGHNESS=.91;
}
