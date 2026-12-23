shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
varying vec3 up;
float h(vec2 a){vec3 s=fract(a.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+vec2(1)),f.x),f.y);}
void vertex(){p=VERTEX;up=NORMAL;}
void fragment(){
 vec2 uv=vec2(p.x+p.z*.68,p.y-.14*p.x);
 float g=n(uv*.22)*.53+n(uv*.65)*.25+n(uv*2.)*.17+n(uv*9.)*.05;
 float ledge=n(vec2(uv.x*.163,uv.y*1.27+g*1.37));
 vec3 rock=mix(vec3(.17,.063,.033),vec3(.64,.389,.18),smoothstep(.26,.89,g*.73+ledge*.27));
 float top=smoothstep(.49,.84,up.y*.8+g*.52);
 rock*=.84+.25*smoothstep(.41,.61,sin(uv.y*2.4+g*.6));
 ALBEDO=mix(rock,mix(vec3(.028,.122,.025),vec3(.275,.367,.053),g),top)*(.68+.38*ledge)*(.68+.49*n(uv*2.7)+.17*n(uv*12.));
 ROUGHNESS=.95;
}


