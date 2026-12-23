shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D back : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float frozen=0.;
uniform float clock=0.;
varying vec3 place;
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 p=place;
 float t=clock*(1.-frozen*.94);
 vec3 wave=sin(p.zxy*vec3(7.,11.,5.)+p.yzx*4.+sin(p*6.+t*2.)-t*4.);
 vec3 n=normalize(NORMAL+wave*mix(.073,.19,frozen));
 if(dot(n,VIEW)<0.) n=-n;
 float rim=pow(1.-clamp(dot(n,VIEW),0.,1.),2.3);
 vec3 ref=(INV_VIEW_MATRIX*vec4(reflect(-VIEW,n),0.)).xyz;
 vec3 sky=mix(vec3(.015,.12,.19),vec3(.48,.86,1.),smoothstep(-.21,.84,ref.y));
 vec2 d=(n.xy*.026+wave.xy*.003)*(1.-frozen*.5);
 vec3 behind=textureLod(back,clamp(SCREEN_UV+d,vec2(.002),vec2(.998)),.6+frozen*1.6).rgb;
 vec3 body=mix(behind*vec3(.32,.88,.92),vec3(.004,.22,.27),.36);
 float glint=pow(max(0.,dot(ref,normalize(vec3(.34,.86,.39)))),42.);
 float rip=sin(12.*p.x+7.*p.z+5.*p.y+wave.x+wave.z-t*6.)*.5+.5;
 float foam=smoothstep(.86,1.,rip)*smoothstep(.35,1.,wave.y)*.66;
 vec3 water=mix(body,sky,.055+.59*rim)+vec3(.002,.019,.025);
 water+=vec3(.79,.98,1.)*(foam*.22+rim*.19+glint*1.18);
 float vein=1.-smoothstep(.0,.09,abs(sin(dot(p,vec3(6.,7.,3.))+wave.x*1.9)));
 vec3 ice=mix(vec3(.075,.40,.64),vec3(.80,1.,1.),.22+.43*rim+.25*wave.z+.21*vein);
 float froth=clamp(COLOR.r,0.,.72)*smoothstep(.16,.84,.64+.26*wave.z+.22*rip);
 ALBEDO=mix(mix(water,vec3(.73,.985,1.),froth),ice,frozen);
 ALPHA=mix(.58+.18*rim+.16*froth,.96,frozen);
}
