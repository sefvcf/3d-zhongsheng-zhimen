shader_type spatial;
varying vec3 p;
uniform vec3 tint;
uniform vec4 room=vec4(0.);
uniform float seed_id=0.;
uniform bool kiln=false;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){p=VERTEX;}
void fragment(){
 vec3 norm=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
 float d=noise(p*.31)*.36+noise(p*vec3(.92,1.71,.93))*.34+noise(p*3.12)*.2+noise(p*11.)*.10;
 if(p.x<69.4 && p.z>4.2 && p.z<11.2 && p.y<6.1)discard;
 vec3 base=tint;
 if(tint.g>tint.r*1.23 && tint.b<tint.g*1.15){
   float lit=smoothstep(-.18,.79,norm.y+d*.41);
   base=mix(vec3(.012,.055,.041),mix(vec3(.031,.173,.077),vec3(.28,.41,.064),d*d),lit);
   base*=.69+.76*d;
 }else if(tint.b>.04){
   float bands=noise(p*vec3(.47,2.37,.61)+vec3(0.,.56*p.z+.46*p.x,0.)+.58*d);
   base=mix(vec3(.067,.096,.128),vec3(.392,.354,.262),smoothstep(.28,.79,d*.75+.25*bands));
   base=mix(base,vec3(.086,.198,.045),smoothstep(.54,.88,norm.y*.41+d*.65));
   base*=.62+.55*bands;
   base*=.76+.24*smoothstep(.09,.21,abs(bands-.36));
 }
 ALBEDO=base;ROUGHNESS=.93;SPECULAR=.09;
}


