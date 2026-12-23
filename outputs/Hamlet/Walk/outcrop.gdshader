shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
varying vec3 up;
float h(vec2 a){vec3 s=fract(a.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+vec2(1)),f.x),f.y);}
uniform bool ochre=false;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;up=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec3 w=abs(normalize(up));w*=w;w/=w.x+w.y+w.z;
 float stain=n(p.xy*.41)*w.z+n(p.zy*.41)*w.x+n(p.xz*.41)*w.y;
 float grain=n(p.xy*8.)*w.z+n(p.zy*8.)*w.x+n(p.xz*8.)*w.y;
 float drift=n(p.xz*.14);
 float seam=p.y+.115*p.x-.055*p.z+stain*.43+.72*drift+.034*grain;
 float bed=n(vec2(seam*1.62,drift));
 float slit=1.-smoothstep(.008,.056,abs(fract(seam*.82)-.5));
 float weather=n(p.xz*.29+p.y*.047+stain*.16);
 float strata=smoothstep(.17,.86,.43*stain+.14*bed+.17*grain+.26*weather);
 vec3 slate=mix(vec3(.057,.078,.10),vec3(.42,.43,.39),strata);
 vec3 clay=mix(vec3(.19,.061,.032),vec3(.73,.455,.233),strata);
 vec3 base=mix(slate,clay,ochre?1.:0.);
 float moss=smoothstep(.69,1.03,up.y+(stain-.58)*.88+grain*.17-.1);
 vec3 cap=mix(vec3(.087,.17,.038),vec3(.42,.46,.126),stain);
 float grit=n(p.xy*47.)*w.z+n(p.zy*47.)*w.x+n(p.xz*47.)*w.y;
 vec2 uv=vec2(p.x*.81+p.z*.63,p.y+.21*p.x-.16*p.z);
 float flakes=n(uv*vec2(4.2,19.)+grain*.87);
 float layer=seam*.74+.26*n(uv*1.84)+.08*grain+.018*grit;
 float width=max(.004,fwidth(layer));
 float line=1.-smoothstep(.006,.023+width,abs(fract(layer)-.5));
 float crack=line*smoothstep(.28,.67,n(uv*1.3))*(1.-smoothstep(.04,.21,width));
 float close=1.-smoothstep(10.,42.,length(CAMERA_POSITION_WORLD-p));
 vec3 lit=mix(base*(.72+.21*bed-.16*slit+.26*grain+.14*weather),cap,moss*(ochre?.34:.91));
 lit*=mix(1.,.53+.49*grit+.45*flakes-.46*crack,close);
 vec2 stone_uv=vec2(p.x-.36*p.z,.26*p.x+.81*p.z+p.y);
 float fault=n(stone_uv*vec2(2.6,1.06)+.16*grain);
 float split=abs(fault-.42);
 float step_edge=1.-smoothstep(.0,.019+fwidth(fault),split);
 float vein=step_edge*smoothstep(.31,.72,weather);
 float fleck=n(uv*87.+.42*grit);
 float sheet=smoothstep(.24,.67,n(vec2(uv.x*2.72,layer*13.9)));
 float micro=1.-smoothstep(.008,.038,length(fwidth(uv)));
 lit*=mix(1.,.64+.35*sheet+.37*grit-.47*vein+.4*micro*(fleck-.5),close);
 lit+=vec3(.13,.116,.081)*smoothstep(.7,.87,fleck)*micro;
 float bump=.031*flakes+.014*grit-.065*crack+.019*sheet-.028*vein+.006*fleck*micro;
 vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
 vec3 rx=cross(dy,NORMAL),ry=cross(NORMAL,dx);
 float det=dot(dx,rx);
 vec3 grad=(rx*dFdx(bump)+ry*dFdy(bump))*sign(det);
 NORMAL=normalize(max(abs(det),.000001)*NORMAL-grad*.63*close);
 ALBEDO=lit;
 ROUGHNESS=mix(.95,.72+.22*grit,close);
}

