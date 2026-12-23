shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never;
uniform bool dusk=false;
void vertex(){
 float phi=COLOR.b*74.+TIME*(3.4+COLOR.b);
 VERTEX.y+=.18*sin(phi)*sin(COLOR.g*3.14159);
 VERTEX.z+=.13*sin(phi*.5)*COLOR.g;
}
void fragment(){
 float phase=fract(TIME*(.87+COLOR.b*.6)+COLOR.b*28.);
 float t=COLOR.g;
 float edge=1.-abs(2.*COLOR.r-1.);
 ALPHA=.78*smoothstep(.0,.12,t)*(1.-smoothstep(.61,1.,t))*smoothstep(.0,.54,edge)*(1.-smoothstep(.025,.23,abs(t-phase)));
 ALBEDO=dusk?vec3(.21,.31,.48):vec3(.73,.89,.91);
}
