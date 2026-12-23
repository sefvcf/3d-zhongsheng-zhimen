shader_type spatial;
render_mode cull_disabled;
uniform vec4 base:source_color;
varying vec3 p;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=.042*sin(p.z*.9+p.y+TIME*1.56)+.017*sin(p.x*3.+TIME*2.63);
}
void fragment(){
 float t=.52+.26*sin(p.x*1.3+p.z)*cos(p.y*1.9)+.16*sin(dot(p,vec3(3.1,4.1,1.8)));
 vec3 c=base.rgb*mix(vec3(.46,.62,.86),vec3(1.21,1.18,.76),t);
 NORMAL=normalize(mix(FRONT_FACING?NORMAL:-NORMAL,VIEW_MATRIX[1].xyz,.62));
 ALBEDO=c;BACKLIGHT=c*.61;EMISSION=c*.09;ROUGHNESS=.95;SPECULAR=.08;
}
