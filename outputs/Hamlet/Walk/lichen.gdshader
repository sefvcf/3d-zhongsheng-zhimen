shader_type spatial;
varying vec3 w;
varying vec3 local;
varying vec3 norm;
float h(vec2 p){vec3 s=fract(p.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p){vec2 a=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+1.),f.x),f.y);}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;local=VERTEX;norm=MODEL_NORMAL_MATRIX*NORMAL;}
void fragment(){
 vec2 uv=vec2(w.x+w.z*.7,w.y-.21*w.x+.32*w.z);
 float ridge=.58*n(uv*.74)+.26*n(uv*2.8)+.16*n(uv*9.);
 float strata=n(vec2(uv.x*.49,uv.y*4.7+ridge*1.8));
 vec3 c=mix(vec3(.083,.091,.085),vec3(.371,.342,.241),ridge)*(.57+.62*strata);
 float moss=smoothstep(.48,.79,.38*max(0.,normalize(norm).y)+.62*ridge+.18*n(uv*6.));
 c=mix(c,vec3(.081,.155,.021)*(.66+.42*n(uv*18.)),moss*.83);
 float split=abs(fract(uv.y*1.69+.18*ridge+.041*n(uv*6.))-.5);
 c*=.7+.46*n(uv*22.);
 c*=.65+.35*smoothstep(.0,.043,split);
 ALBEDO=c*(.58+.42*smoothstep(-.02,.56,local.y));
 ROUGHNESS=.92;
}

