shader_type spatial;
render_mode cull_back;
varying vec3 wpos;
varying vec3 wn;
uniform sampler2D strata_map : source_color,filter_linear_mipmap,repeat_enable;
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec3 nrm=normalize(wn);vec2 uv=vec2(wpos.x*.76+wpos.z*.56,wpos.y+.084*wpos.x-.11*wpos.z);
 vec3 stone=texture(strata_map,uv*.073).rgb;float bed=dot(stone,vec3(.36,.47,.17));
 float dust=texture(strata_map,wpos.xz*.085).g;float cool=clamp((COLOR.r+.3*bed)*1.3,0.,1.);
 vec3 slate=mix(vec3(.19,.22,.255),vec3(.435,.446,.443),clamp(.39*cool+.90*bed,0.,1.));
 float wrap=clamp(.77*nrm.y+.13*dust-.16*dot(nrm,vec3(.84,0.,.54)),0.,1.);
 float snow=smoothstep(.38,.66,wrap+.11*(bed-.5));
 vec3 powder=mix(vec3(.456,.580,.661),vec3(.825,.847,.837),dust*.61+.39*bed);
 ALBEDO=mix(slate,powder,snow);ROUGHNESS=mix(.88,.96,snow);
}
