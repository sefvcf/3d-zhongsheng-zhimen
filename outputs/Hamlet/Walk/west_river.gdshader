shader_type spatial;
render_mode cull_disabled;
varying vec3 wp;
varying float bank;
uniform bool cascade=false;
float hash(vec2 a){vec3 p=fract(a.xyx*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
float n(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 bank=UV.x;
 if(!cascade){
  float plunge=1.-smoothstep(6.,28.,length(wp.xz-vec2(-1194.,-1015.)));
  VERTEX.y+=(.055+.085*plunge)*sin(wp.x*1.15+TIME*2.2+wp.z*.42);
 }
}
void fragment(){
 vec2 p=wp.xz;
 float a=n(p*vec2(.41,1.25)+vec2(TIME*.85,0.));
 float b=n(p*.21+vec2(TIME*.38,.2));
 float fine=n(p*vec2(1.4,3.6)+vec2(TIME*1.7,-TIME*.3));
 float rim=smoothstep(.54,1.,abs(bank)+.28*(b-.5));
 // Plunge basin boiling whitewater & radiating concentric ripples around falls landing.
 vec2 rel=(p-vec2(-1194.,-1015.))*vec2(.56,1.15);
 float rdist=length(rel);
 float spray=1.-smoothstep(5.,22.,rdist+a*4.5);
 float core_boil=1.-smoothstep(2.5,11.5,length((p-vec2(-1194.,-1015.))*vec2(.44,1.35))+fine*3.2);
 float streak=n(p*vec2(.72,3.1)+vec2(TIME*1.45,b));
 vec3 deep=vec3(.012,.152,.178);
 vec3 shallow=vec3(.048,.318,.256);
 vec3 col=mix(deep,shallow,rim*.58+.32*b+.18*a+.28*spray);
 float froth=smoothstep(.58,.88,.52*streak+.26*a+.26*rim+.62*spray);
 float ring=length((p-vec2(-1194.,-1015.))*vec2(.52,1.05));
 float crest=sin(2.1*ring-4.9*TIME+2.6*a);
 froth=max(froth,smoothstep(.56,.95,crest)*spray*.88);
 froth=max(froth,smoothstep(.25,.78,core_boil+.35*fine-.2));
 // Upper feeder stream above falls is faster and frothier.
 if(wp.y>40.){
  float rush=n(vec2(p.x*1.4,p.y*.55-TIME*5.5));
  col=mix(vec3(.028,.21,.22),vec3(.24,.49,.48),rush);
  froth=max(froth,smoothstep(.42,.82,rush+.35*abs(bank)));
 }
 col*=.62+.38*b+.24*a;
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.18*(a-.5),1.,.14*(streak-.5)));
 ALBEDO=mix(col,vec3(.82,.97,.96),clamp(froth,0.,1.));
 EMISSION=ALBEDO*(.16+.12*core_boil);
 ROUGHNESS=mix(.17,.48,clamp(froth,0.,1.));
}
