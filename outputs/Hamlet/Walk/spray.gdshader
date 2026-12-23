shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never;
uniform bool dusk=false;
varying vec3 pos;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){
 float phase=COLOR.b*6.28+TIME*.73;
 VERTEX.x+=sin(phase)*.74;
 VERTEX.y+=.33*sin(phase*1.27);
 VERTEX.z+=.55*cos(phase);
 pos=VERTEX;
}
void fragment(){
 vec2 uv=COLOR.rg*2.-1.;
 float phase=COLOR.b*47.;
 float d=noise(pos*.62+vec3(.7,-1.25,.21)*TIME+phase)*.68+noise(pos*1.48-TIME*.81+phase)*.32;
 float fade=1.-smoothstep(.23,1.,length(uv));
 ALPHA=fade*smoothstep(.22,.78,d)*.27;
 ALBEDO=dusk?vec3(.091,.175,.29):vec3(.43,.68,.76);
}

