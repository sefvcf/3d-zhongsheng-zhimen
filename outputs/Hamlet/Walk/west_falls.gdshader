shader_type spatial;
render_mode cull_disabled,depth_draw_never;
varying vec3 wp;
varying vec2 v_uv;
varying vec4 v_col;
float hash(vec2 a){vec3 p=fract(a.xyx*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
float n(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 v_uv=UV;
 v_col=COLOR;
 float sway=sin(UV.y*12.-TIME*5.2+COLOR.r*6.28)*.15*sin(UV.y*3.14159);
 VERTEX.x+=sway;
}
void fragment(){
 float edge=abs(v_uv.x);
 float prog=v_uv.y;
 float seed=v_col.r*19.3;
 float impact=v_col.g;
 float thick=v_col.b;
 // Crisp layered turquoise-to-whitewater streaks without blowout at plunge base.
 float warp=.48*sin(prog*13.+TIME*2.0+wp.x*.38+seed);
 vec2 flow1=vec2(v_uv.x*3.1+wp.x*.16+warp,prog*5.4-TIME*1.45+seed);
 vec2 flow2=vec2(v_uv.x*7.2-warp*.55+seed,prog*12.5-TIME*2.35);
 vec2 flow3=vec2(v_uv.x*13.+wp.x*.35,prog*24.-TIME*3.4+seed*.5);
 float jet=n(flow1)*.48+n(flow2)*.35+n(flow3)*.17;
 float plume=n(vec2(v_uv.x*2.4+seed*.3,prog*4.2-TIME*1.05));
 float edge_soft=1.-smoothstep(.38+.36*jet,.99,edge+.18*(1.-plume));
 float top_fade=smoothstep(0.,.035,prog);
 float bot_foam=smoothstep(.84,.99,prog);
 float lip_foam=1.-smoothstep(0.,.11,prog);
 float foam=smoothstep(.44,.86,jet*.78+plume*.24+.22*impact+.19*bot_foam+.16*lip_foam);
 float streak=smoothstep(.54,.88,n(flow2*1.45+jet*.85));
 vec3 deep_aqua=vec3(.072,.275,.355);
 vec3 mid_aqua=vec3(.29,.59,.68);
 vec3 core=mix(deep_aqua,mid_aqua,smoothstep(.18,.82,jet));
 vec3 white=vec3(.74,.86,.89);
 vec3 col=mix(core,white,clamp(foam*.70+streak*.36,0.,1.));
 col*=.82+.18*(1.-edge*edge);
 ALBEDO=col;
 EMISSION=col*(.08+.07*foam+.04*impact);
 ALPHA=clamp(edge_soft*top_fade*thick*(.46+.42*foam+.16*impact),0.,.88);
 ROUGHNESS=.36;
}
