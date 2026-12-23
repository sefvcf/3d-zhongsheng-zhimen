shader_type spatial;
varying vec3 p;
uniform vec3 tint;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){p=VERTEX;vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float dist=max(abs(wp.x)-43.,min(abs(wp.z),abs(wp.z-102.))-24.);VERTEX.y-=max(0.,wp.y+.085)*(1.-smoothstep(0.,9.,dist));}
void fragment(){
 float n=noise(p*1.3)*.5+noise(p*5.)*.32+noise(p*14.)*.18;
 ALBEDO=tint*(.45+1.15*smoothstep(.27,.71,n))*(.75+.5*noise(p*.18));
 ROUGHNESS=1.;SPECULAR=.06;
}

