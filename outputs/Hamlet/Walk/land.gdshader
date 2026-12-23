shader_type spatial;
render_mode cull_disabled;
uniform int kind;
uniform bool dusk=false;
uniform int zone;
varying vec3 p;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){
 p=VERTEX;
 float edge=max(abs(p.x)-68.,min(abs(p.z)-21.,abs(p.z-102.)-21.));
 edge=min(edge,max(abs(p.x+30.)-7.,abs(p.z+31.)-11.));
 if(zone==4)VERTEX.y-=max(0.,p.y+.095)*(1.-smoothstep(0.,4.,edge));
 if(kind==2 && abs(p.x)<44.0 && (abs(p.z)<17. || abs(p.z-102.)<17.))VERTEX.y-=16.;
 if(kind==7 && p.z>0.)VERTEX.y-=5.;
 if(kind==3 && COLOR.r>.1 && COLOR.r<.5){
  VERTEX.x+=COLOR.g*.11*sin(TIME*3.4+p.z*2.1+p.y*.47);
  VERTEX.z+=.12*COLOR.g*sin(p.y*.57+TIME*3.);
 }
 if(kind==1 || kind==2 || kind==7){VERTEX.x+=sin(p.x*.7+p.z*.4+TIME*2.)*(kind==1?.056:.12)*COLOR.g;}
}
void fragment(){
 vec3 col=COLOR.rgb;
 if(zone==1 && p.x>49. && p.x<105. && p.z<24. && p.z> -22. && COLOR.g>1.19*COLOR.r && p.y>.18)discard;
 if(zone==1 && p.x>53. && p.x<172. && p.z>0. && p.z<113.)discard;
 if(zone==1 && p.x>38. && p.z>-.3 && p.z<20.7 && p.y>-.95)discard;
 if(zone==7 && p.x>43. && p.z<28.)discard;
 if((kind==4||kind==7) && abs(p.x+30.)<7. && abs(p.z+31.)<11.)discard;
 if((zone==1||zone==3||zone==6) && abs(p.x)<68. && (abs(p.z)<12. || abs(p.z-102.)<12. || (p.z<0. && p.z> -21.) || (p.z>102.&&p.z<122.) || (abs(p.x+30.)<7.&&abs(p.z+31.)<11.)))discard;
 float n=noise(p*.51)*.36+noise(p*2.1)*.22+noise(p*.081)*.42;
 if(dot(NORMAL,VIEW)<0.)NORMAL=-NORMAL;
 if(kind==0||kind==5)NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(0.,1.,0.));
 if(kind==5){col=mix(vec3(.16,.18,.022),vec3(.94,.61,.016),COLOR.r)*(.68+.56*noise(p*vec3(1.,.2,3.)));EMISSION=col*(dusk?.008:.21);}
 if(kind==3){
  float travel=COLOR.g;
  float grain=p.z+.057*sin(p.y*1.23+p.x);
  float a=noise(vec3(grain*2.14,travel*11.-TIME*5.38,p.x*.048));
  float b=noise(vec3(grain*6.12,travel*23.-TIME*11.6,p.x*.054));
  float h=noise(vec3(grain*.63,p.x*.17,travel*5.-TIME*2.3));
  float foam=smoothstep(.29,.82,.49*a+.27*b+.24*h+.22*travel*travel);
  col=mix(vec3(.018,.226,.298),vec3(.55,.81,.87),foam);
  col*=.53+.53*noise(vec3(grain*.52,p.x*.12,.5));
  if(COLOR.r<.08)col=vec3(.018,.21,.24)*(.91+.12*a);
  if(COLOR.r>.6)col=vec3(.67,.91,.96)*(.74+.45*noise(p*1.96+TIME*1.7));
  EMISSION=col*(dusk?.026:.166);
 }else if(kind==9){
  vec3 wn=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
  float strata=noise(p*vec3(.59,2.8,.76)+n*1.47);
  float green=smoothstep(.41,.98,wn.y*.65+n*.5);
  col=mix(mix(vec3(.043,.066,.071),vec3(.27,.246,.177),strata),vec3(.061,.183,.023),green)*(.73+.59*n);
  col*=.55+.45*smoothstep(-4.8,-3.,p.y);
 }else if(kind==8){
  if(COLOR.r>.6){
   col=vec3(.42,.67,.77)*(.69+.48*noise(p*1.46+TIME*1.62));
   EMISSION=col*(dusk?.023:.23);
  }else{col*=.41+.73*noise(p*1.54);}
 }else if(kind==4){
  float s=noise(p*vec3(.48,.043,.48));
  col*=.27+s*.76+n*.29;
  col=mix(col,vec3(.045,.195,.052),smoothstep(.36,.88,abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y))*.67);
  col*=.78+.49*noise(p*vec3(.6,.09,.57));
  col=mix(col,vec3(.39,.62,.84),smoothstep(180.,470.,length(p.xz))*.44);
  col*=.78+.43*noise(p*vec3(.14,.36,.13))+.18*noise(p*1.15);
  col=mix(col,vec3(.056,.20,.032),.65*smoothstep(.53,.8,s*.48+n*.52));
  col=mix(col,vec3(.56,.77,.91),.44*exp(-.005*(p.y-27.)*(p.y-27.))*noise(p*.039));
 }else{
  col*=.44+n*.99;
  if(kind==2){col*=vec3(.35,.57,.83)*(.69+.29*sin(p.y*1.2));col*=1.-.45*smoothstep(.88,.96,fract(p.y*2.1));}
  if(kind==1||kind==2)EMISSION=col*.19;
  if(kind==6)col*=.45+.47*noise(p*4.)+.42*noise(p*25.);
  if(kind==0 && p.z< -25.)col*=.6+.52*noise(p*1.8)+.28*noise(p*12.);
 }
 if(kind==0 && p.y<.09 && (abs(p.z)<18.||abs(p.z-102.)<18.)){
  float g=noise(p*.34)*.5+.23*noise(p*13.)+.27*noise(p*3.);
  col=mix(vec3(.036,.072,.012),vec3(.203,.265,.066),smoothstep(.28,.71,g));
  col*=.54+.69*n;
 }
 if(zone==4 && p.x>58. && p.z>0. && p.z<114.){
  float moist=noise(p*.18)*.36+noise(p*3.4)*.28+noise(p*.78)*.36;
  col=mix(col,mix(vec3(.14,.125,.078),vec3(.45,.38,.213),moist),.77*(1.-smoothstep(-3.92,-.3,p.y+moist)));
  col*=.53+.54*moist;
 }
 if((zone==1||zone==3||kind==2)&&COLOR.g>COLOR.r*1.1){
  col*=mix(vec3(.58,.74,.92),vec3(1.25,1.15,.76),noise(p*1.37));
  BACKLIGHT=col*.55;
 }
 ALBEDO=col;
 SPECULAR=.08;ROUGHNESS=.93;
}





















