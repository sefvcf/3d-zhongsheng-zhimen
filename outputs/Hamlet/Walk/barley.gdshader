shader_type spatial;
render_mode cull_disabled;
varying vec3 pigment;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float wind=sin(.36*p.x+.28*p.z-TIME*2.2+.78*sin(.19*p.z+TIME));
 float h=max(0.,VERTEX.y);
 float sway=.12+.1*wind+.054*sin(TIME*3.8+p.x*1.7+p.z*1.3);
 VERTEX+=transpose(mat3(MODEL_MATRIX))*vec3(.51,0.,-.8)*sway*h*h;
 pigment=COLOR.rgb*(.52+.45*h+.18*wind);
}
void fragment(){
 ALBEDO=pigment;
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(0.,1.,0.));
 BACKLIGHT=.38*pigment;
 ROUGHNESS=.93;
}
