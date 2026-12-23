shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
varying vec3 up;
float h(vec2 a){vec3 s=fract(a.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+vec2(1)),f.x),f.y);}
uniform vec4 tone:source_color;
uniform bool bark;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;up=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec2 uv=vec2(p.x+.74*p.z,p.y+.08*p.z);
 float cloud=n(uv*1.6);
 float grain=n(uv*29.);
 float fibre=n(vec2(uv.x*16.+cloud*3.,uv.y*1.9));
 float band=n(vec2(uv.x*.87,uv.y*14.+1.9*cloud));
 float wear=smoothstep(.52,.92,cloud*.47+grain*.39+.14*band);
 vec3 c=tone.rgb*(.64+grain*.29+.31*cloud+.21*band);
 if(bark)c*=.62+fibre*.72;
 else c=mix(c,vec3(.24,.135,.068),.73*wear);
 ALBEDO=c;
 ROUGHNESS=.94;
}

