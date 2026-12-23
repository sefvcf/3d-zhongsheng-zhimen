shader_type spatial;
uniform sampler2D relief:filter_linear,repeat_disable;
uniform sampler2D flow:filter_linear_mipmap,repeat_enable;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 if(!(w.z>238. || w.x>820. || (w.x< -1714. && abs(w.z+1039.)<278.)))discard;
 vec2 p=w.xz;
 float depth=max(0.,3.-texture(relief,(vec2(p.x,-p.y)+vec2(2523.,1725.))/5046.).r);
 vec3 a=texture(flow,(p+vec2(.95,-.67)*TIME)/87.).rgb-.5;
 vec3 b=texture(flow,(p.yx*vec2(1.,.31)+vec2(.47,.12)*TIME+a.xy*.75)/8.).rgb-.5;
 float far_wave=smoothstep(35.,285.,distance(w,CAMERA_POSITION_WORLD));
 vec2 rip=a.xy*.18+b.yz*mix(.18,.036,far_wave);
 vec3 norm=normalize(vec3(rip.x,1.,rip.y));
 vec3 ray=reflect(normalize(w-CAMERA_POSITION_WORLD),norm);
 float edge=depth+.11*b.y+.09*a.z;
 float basin=texture(flow,p/563.).r;
 float deep=smoothstep(.06,1.35,edge+.36*(basin-.5));
 vec3 water=mix(vec3(.24,.51,.32),mix(vec3(.006,.073,.135),vec3(.005,.268,.244),basin),deep);
 float sky=pow(1.-clamp(dot(norm,normalize(CAMERA_POSITION_WORLD-w)),0.,1.),3.);
 float clouds=smoothstep(.46,.64,texture(flow,ray.xz*1.35+TIME*.001).r);
 vec3 reflection=mix(vec3(.17,.52,.82),vec3(.79,.89,.94),clouds);
 float bank=texture(relief,(vec2(p.x,-p.y)+vec2(2523.,1725.)+ray.xz*vec2(62.,-62.))/5046.).r;
 reflection=mix(reflection,vec3(.033,.129,.095),smoothstep(3.,14.,bank-48.*ray.y));
 float foam=(1.-smoothstep(.016,.11,abs(edge-.082-.035*sin(TIME*1.4+a.x*13.))))*smoothstep(-.24,.22,b.x+a.y);
 ALBEDO=mix(water*(.97+.34*a.z+.18*b.y),reflection,.12+.74*sky)+.27*foam+mix(.23,.035,far_wave)*smoothstep(.36,.61,b.z+a.x);
 ROUGHNESS=.31+.14*far_wave;
 NORMAL=normalize(mat3(VIEW_MATRIX)*norm);
}
