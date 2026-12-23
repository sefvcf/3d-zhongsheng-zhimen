shader_type spatial;
uniform bool dusk=false;
varying vec3 p;
uniform vec3 tint;
uniform vec4 room=vec4(0.);
uniform float seed_id=0.;
uniform int wick=0;
uniform bool kiln=false;
float hash(vec3 a){a=fract(a*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec3 a){
 vec3 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void vertex(){p=VERTEX;}
void fragment(){
 vec3 q=p;
 float rough=noise(q*12.)*.25+noise(q*2.)*.35+.4*noise(q*.53);
 vec3 a=tint;
 if(tint.r>.75 && tint.b>.39){
  float wash=smoothstep(0.,.94,p.y+.38*rough);
  a*=mix(vec3(.49,.43,.33),vec3(.98,.956,.91),wash)*(.8+.33*rough);
 }else if(tint.b>tint.r && tint.b>.047){
  a*=.72+.52*rough+.18*sin(p.x*28.);
 }else if(tint.g>tint.r*.54 && tint.r<.65 && tint.b<tint.r){
  float n=noise(q*8.)*.25+noise(q*2.)*.32+.43*noise(q*.26);
  float seam=hash(floor(q*vec3(.81,1.,1.39)));
  a=mix(vec3(.115,.135,.14),vec3(.406,.364,.296),.58*n+.21*seam);
  a*=.67+.61*rough;
 }else{
  a*=.73+.46*rough+.087*sin((p.x+p.z)*82.+noise(q*vec3(11.,1.,11.))*13.);
 }
 if(kiln && tint.r>.205 && tint.r<.35 && tint.g<.10){
  vec3 norm=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
  vec2 u=vec2(abs(norm.x)>.71?p.z:p.x,p.y)*vec2(2.45,5.6);
  u.x+=.5*floor(u.y);u+=.043*noise(q*16.);
  vec2 brick=abs(fract(u)-.5);
  float joint=smoothstep(.425,.487,max(brick.x,brick.y));
  a=mix(vec3(.164,.042,.021),vec3(.52,.157,.054),hash(vec3(floor(u),1.))*.65+rough*.31);
  a=mix(a,vec3(.109,.063,.034),joint*.76)*(.71+rough*.56);
  a*=mix(.48,1.,smoothstep(.06,1.8,p.y));
 }
 if(p.y<.057 && tint.r>.11 && tint.g>.095){
  vec2 u=p.xz*vec2(.80645,1.38889);
  u.x+=floor(u.y+.5)*.5;
  float grime=noise(q*1.7)*.48+noise(q*.22)*.34+.18*noise(q*19.);
  float stone=hash(vec3(floor(u+.5),.2));
  a=mix(vec3(.14,.153,.15),vec3(.425,.411,.37),stone*.31+grime*.58);
  a*=.77+rough*.42;
 }
 if(room.z>0.){
  vec2 q0=p.xz-room.xy;
  vec2 edge=room.zw-abs(q0);
  if(min(edge.x,edge.y)>-.02 && p.y>-.03){
   float floorid=floor((p.y+.04)/3.13);
   float h=p.y-floorid*3.13;
   float f=hash(vec3(seed_id,floorid,8.));
   float lightSide=f>.46?1.:-1.;
   float wx=room.z-lightSide*q0.x;
   float wy=q0.y+lightSide*.31*wx;
   float win=abs(abs(wy)-room.w*.35);
   float patch=(1.-smoothstep(.4,.79,win))*(1.-smoothstep(.67,1.46,abs(h+wx*.64-1.63)));
   float bars=smoothstep(.06,.2,abs(fract(wy*4.9)-.5));
   float occl=.53+.47*smoothstep(.0,.78,min(edge.x,edge.y));
   occl*=.69+.31*smoothstep(.0,.55,min(h,3.13-h)+.14);
   if(h<.036 && tint.r>tint.g*1.45){
    vec2 board=vec2(q0.x/.27,q0.y*.47);
    board.y+=hash(vec3(floor(board.x),f,2.));
    float grain=noise(vec3(board*vec2(5.4,1.42),f));
    float line=sin(board.x*37.+grain*9.);
    a=mix(vec3(.124,.041,.017),vec3(.31,.16,.077),f*.59+.24*hash(vec3(floor(board),f))+.18*line);
    a*=.63+.36*smoothstep(.002,.018,abs(fract(board.y)-.5));
   }
   vec3 scheme=mix(vec3(.59,.76,.86),vec3(.94,.75,.65),f);
   if(tint.r>.76 && tint.b>.42) a*=mix(vec3(.46,.73,.71),vec3(.96,.79,.57),f);
   a*=scheme*occl*(.72+.29*rough);
   a*=1.+(dusk?.05:1.)*patch*(.43+bars*1.68)*vec3(1.,.88,.52);
   if(edge.x<.26 && h>.92 && h<2.33 && win<.64 && tint.r>.35) EMISSION=a*vec3(.94,.87,.53);
  }
 }else if(p.y<.06){
  vec2 u=p.xz*vec2(.83,1.34);
  u.x+=floor(u.y)*.5;
  vec2 cell=abs(fract(u+noise(q*14.)*.019)-.5);
  float crack=smoothstep(.466,.499,max(cell.x,cell.y));
  float moss=smoothstep(.45,.74,rough+.14*noise(q*.51));
  a=mix(a*vec3(.82,.89,.98),vec3(.048,.086,.027),moss*(.14+.79*crack));
  a*=1.-.31*crack;
 }
 if(dusk && room.z>0.){
  vec2 off=abs(p.xz-room.xy);
  float h0=mod(p.y,3.13);
  if(h0>.97 && h0<2.36 && abs(off.y-room.w)<.23 && abs(off.x-room.z*.62)<room.z*.213 && (tint.r>.42 || tint.b>tint.r*1.32) && (p.z-room.y)*(room.y<60.?1.:-1.)>0.){
   float lit=hash(vec3(seed_id,sign(p.x-room.x),floor(p.y/3.13)));
   float falloff=.48+.52*smoothstep(.0,.7,1.-abs(h0-1.66));
   EMISSION=vec3(1.16,.49,.136)*(.43+.49*lit)*falloff*(.9+.18*rough);
  }

  if(seed_id==6. && h0>.95 && h0<2.37 && off.y>2.78 && tint.r>.55)EMISSION=vec3(.76,.345,.084);
  if(h0<.036)EMISSION=vec3(.0);
 }
 if(wick>0){
  vec3 hue=wick==2?vec3(1.42,.105,.012):vec3(1.56,.638,.155);
  float center=wick==1?2.26:2.34;
  float g=1.-smoothstep(.0,.33,abs(mod(p.y,3.13)-center));
  EMISSION=hue*(dusk?1.42:.42)*(.41+.59*g)*(.94+.06*cos(p.y*146.));
 }
 ALBEDO=a;
 SPECULAR=.18;
 ROUGHNESS=.81;
}








