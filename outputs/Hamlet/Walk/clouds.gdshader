shader_type sky;
uniform bool dusk=false;
uniform float cloud_cover=0.;
uniform float night_mix=0.;
float hash(vec2 p){vec3 s=fract(p.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p){vec2 a=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1)),f.x),f.y);}
void sky(){
 vec3 d=EYEDIR;
 vec2 p=d.xz/max(.038,d.y)*1.24;
 float f=.51*n(p)+.26*n(p*2.33)+.13*n(p*5.2)+.065*n(p*11.)+.035*n(p*23.);
 vec3 c=mix(vec3(.56,.82,1.),vec3(.035,.29,.79),smoothstep(.01,.46,d.y));
 COLOR=mix(c,mix(vec3(.69,.84,.99),vec3(1.33),smoothstep(.49,.74,f)),smoothstep(.5,.63,f)*smoothstep(0.,.13,d.y));
 COLOR=mix(COLOR,vec3(.28,.35,.43)*(.77+f*.65),cloud_cover*.92);
 if(dusk || night_mix>0.){
  float elevation=smoothstep(-.012,.49,d.y);
  vec3 night=mix(vec3(.148,.134,.232),vec3(.005,.018,.077),elevation);
  vec3 m=normalize(vec3(.81,.42,.36));
  float sep=length(d-m);
  vec2 star=d.xz/max(.04,d.y+.32)*167.;
  float dotstar=(1.-smoothstep(.011,.085,length(fract(star)-.5)))*step(.991,hash(floor(star)));
  night+=vec3(.41,.57,.92)*dotstar*elevation;
  night+=vec3(.21,.31,.53)*exp(-sep*9.6)+vec3(2.3,2.11,1.84)*(1.-smoothstep(.027,.029,sep));
  COLOR=mix(COLOR,mix(night,vec3(.085,.132,.23),smoothstep(.54,.78,f)*.65),dusk?1.:night_mix);
 }
}


