shader_type spatial;
render_mode cull_disabled;
// The detailed material remains on every grove within the 65 m guard band.
// At distance, size-matched foliage clusters carry their own original leaf colour.
varying vec3 tint;
varying float leaf;
float noise_cell(vec3 p) {
 return .5+.5*sin(dot(p,vec3(.73,.18,.61))+.74*sin(dot(p,vec3(.13,.41,-.53))));
}
void vertex(){
 vec3 rest=VERTEX;
 vec3 w=(MODEL_MATRIX*vec4(rest,1.)).xyz;
 leaf=1.0-step(.5,COLOR.a);
 tint=COLOR.rgb;
 if(leaf>.5){
  VERTEX.x+=.047*sin(w.x*1.2+w.y*.72+TIME*1.56)*smoothstep(1.,6.,rest.y);
  float patch=noise_cell(w*.22);
  float lip=smoothstep(1.,4.,length(rest.xz));
  float sun=smoothstep(.16,.9,.46*patch+.24*lip+.30*smoothstep(1.,9.,rest.y));
  vec3 season=w.z> -746.?mix(vec3(1.05,1.03,.74),vec3(1.68,1.07,.57),patch):(w.z< -1120.?mix(vec3(.61,.85,1.23),vec3(.82,.94,1.18),patch):vec3(.87,1.09,.95));
  tint=mix(tint*season,vec3(.076,.197,.058),.18)*mix(vec3(.58,.72,.75),vec3(1.26,1.15,.83),sun);
  tint=mix(tint,vec3(.64,.79,.94),smoothstep(2390.,2860.,-w.z)*smoothstep(.22,.83,.6*patch+.4*sun));
  NORMAL=normalize(mix(NORMAL,normalize(vec3(rest.x*.36,1.3,rest.z*.36)),.67));
 }else{
  tint*=.92+.32*noise_cell(w*vec3(1.8,.19,1.8));
  tint=mix(vec3(.044,.079,.026),tint,smoothstep(.1,1.45,rest.y));
 }
}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 ALBEDO=tint; ROUGHNESS=.93;
 EMISSION=tint*leaf*.10;
 BACKLIGHT=tint*leaf*vec3(.66,.55,.24);
}
