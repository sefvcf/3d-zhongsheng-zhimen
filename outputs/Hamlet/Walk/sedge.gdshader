shader_type spatial;
render_mode cull_disabled;
varying float height;
void vertex(){
 height=clamp((COLOR.r-.064)/.35,0.,1.);
 float bend=.62*sin(TIME*1.78+VERTEX.x*.51+VERTEX.z*.32)+.31*cos(TIME*2.64+VERTEX.z*.82);
 VERTEX.xz+=height*height*vec2(.21,.11)*(bend+.38);
 VERTEX.y-=abs(bend)*.046*height;
}
void fragment(){
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.0,1.,.0));
 ALBEDO=mix(vec3(.036,.088,.022),vec3(.36,.47,.078),height);
 ROUGHNESS=.93;
}
