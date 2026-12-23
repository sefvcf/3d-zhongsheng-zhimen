shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
float h(vec2 a){vec3 s=fract(a.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+vec2(1)),f.x),f.y);}
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float west=1090.*smoothstep(385.,677.,-p.x);
 VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(-west,0.,0.);
 p.x-=west;
 float shift=704.*smoothstep(1180.,1730.,-p.z);
 VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(0.,0.,-shift);
 p.z-=shift;
 float t=smoothstep(1810.,2450.,-p.z)*smoothstep(0.,88.,p.y);
 vec2 axis=vec2(p.x+.31*p.z,p.z-.2*p.x);
 float crest=88.*(n(axis*.0043)-.45)+46.*(n(axis*.012)-.42)+18.*(n(axis*.031)-.5);
 float raise=t*(26.+crest);
 VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(0.,raise,0.);
 p.y+=raise;
}
void fragment(){
 vec2 u=vec2(p.x+p.z,p.y);
 u+=vec2(13.,23.)*(n(u*.023)-.5)+vec2(5.,7.)*n(u*.068);
 float folds=n(u*vec2(.061,.019))*.48+n(u*vec2(.19,.053))*.24+n(u*.37)*.15+n(u*1.4)*.13;
 float ledge=n(vec2(u.x*.029,u.y*.113+folds*1.51));
 float mist=exp(-.0012*(p.y-29.)*(p.y-29.));
 vec3 rock=mix(vec3(.056,.112,.157),vec3(.322,.383,.383),smoothstep(.22,.84,folds+.1*ledge));
 vec3 forest=mix(vec3(.024,.098,.062),vec3(.13,.29,.067),smoothstep(.22,.78,folds));
 float slope=abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
 float canopy=smoothstep(.44,.84,slope*.49+folds*.42+.34*(1.-smoothstep(5.,114.,p.y)));
 float faraway=smoothstep(210.,920.,distance(CAMERA_POSITION_WORLD,p));
 ALBEDO=mix(mix(rock,forest,canopy)*(.72+.38*ledge),vec3(.132,.228,.295),faraway*.62);
 EMISSION=vec3(.104,.196,.254)*(.15+mist*.48*folds);
 ROUGHNESS=.95;
}


