shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
varying float v_phase;
varying float v_alpha;
varying float v_speed;
void vertex(){
 v_phase=INSTANCE_CUSTOM.x;
 v_alpha=max(.01,INSTANCE_CUSTOM.y);
 v_speed=max(.15,INSTANCE_CUSTOM.z);
 float sx=length(MODEL_MATRIX[0].xyz);
 float sy=length(MODEL_MATRIX[1].xyz);
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(
  vec4(INV_VIEW_MATRIX[0].xyz*sx,0.),
  vec4(INV_VIEW_MATRIX[1].xyz*sy,0.),
  vec4(INV_VIEW_MATRIX[2].xyz,0.),
  MODEL_MATRIX[3]
 );
 VERTEX.x+=sin(TIME*.65+v_phase)*.09;
 VERTEX.y+=cos(TIME*.52+v_phase*1.3)*.04;
}
float h(vec2 p){vec3 s=fract(p.xyx*.1031);s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p){vec2 a=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1.,0.)),f.x),mix(h(a+vec2(0.,1.)),h(a+vec2(1.,1.)),f.x),f.y);}
void fragment(){
 vec2 q=UV*2.-1.;
 float r=length(q);
 // Airy rising canyon mist with invisible outer boundary.
 vec2 p=UV*2.7+vec2(v_phase*.37,-TIME*v_speed);
 float w1=n(p);
 float w2=n(p*2.15+vec2(w1*.85,-TIME*v_speed*.55));
 float fog=.62*w1+.38*w2;
 float mask=smoothstep(1.,.12,r);
 float wisp=smoothstep(.18,.78,fog+.16*(1.-r));
 ALPHA=clamp(v_alpha*mask*mask*wisp,0.,.54);
 ALBEDO=mix(vec3(.76,.89,.93),vec3(.92,.96,.98),clamp(UV.y*.75+.25*fog,0.,1.));
}
