shader_type spatial;
render_mode cull_disabled;
varying flat float wood;
varying vec3 tint;
uniform bool curved;
uniform vec3 focus;
varying vec3 p;
varying vec3 local;
void vertex(){
 vec3 rest=VERTEX;
// transition
 float d=distance(MODEL_MATRIX[3].xyz,MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
 float token=UV2.x;
 float boundary=token<.05?20.:16.+5.*token;
 if(d<boundary)VERTEX=vec3(0.);
 // end_transition
 bool bark=abs(UV2.y-.5)>.25;
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(!bark)VERTEX.x+=.047*sin(world.x*1.2+world.y*.72+TIME*1.56)*smoothstep(1.,6.,rest.y);
 wood=bark?1.:0.;
 tint=COLOR.rgb;
 local=rest;
 p=world;
}
float h(vec2 p0){vec3 s=fract(p0.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p0){vec2 a=floor(p0),f=fract(p0);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+1.),f.x),f.y);}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 bool bark=wood>.5;
 vec3 col=tint;
 if(bark){
  vec2 uv=vec2(atan(local.z,local.x)*2.,local.y);
  float grain=n(uv*vec2(10.,.86)+n(uv*2.)*.54);
  float split=n(uv*vec2(32.,2.5)+grain);
  col*=.42+.88*grain+.64*split;
  float near_bark=1.-smoothstep(14.,48.,distance(p,CAMERA_POSITION_WORLD));
  if(near_bark>.001){
   // Continuous around the trunk and its forks, with no cylindrical seam.
   vec2 st=vec2(p.x*.81+p.z*.58,p.y);
   vec2 shear=vec2(n(st*vec2(3.1,1.52)),n(p.zy*vec2(4.1,1.3)));
   vec2 bent=vec2(st.x+.68*p.z+.096*shear.y,st.y+.068*shear.x);
   float flake=n(bent*vec2(18.,5.1)+shear*1.4);
   float fine=n(vec2(p.x-p.z,p.y)*vec2(47.,16.)+shear*3.);
   float groove=1.-smoothstep(.03,.116,abs(flake-.41)+.095*fine);
   float lichen=smoothstep(.55,.78,.52*shear.x+.32*shear.y+.16*fine);
   float foot=(1.-smoothstep(.28,2.06,local.y+.62*(shear.x-.58)));
   vec3 barktone=mix(vec3(.052,.024,.018),vec3(.29,.155,.079),.33*grain+.41*flake+.26*fine);
   barktone*=.78+.39*shear.y-.32*groove;
   barktone=mix(barktone,vec3(.166,.206,.091)*(.43+.82*fine),lichen*(.33+.52*foot));
   col=mix(col,barktone,.78*near_bark);
  }
  col=mix(col,vec3(.036,.068,.019)*(.54+.82*grain),.69*(1.-smoothstep(.12,1.34,local.y+.4*grain)));
 }else{
  float dist=distance(p,CAMERA_POSITION_WORLD);
  if(UV.x>.00001 && dist<24.){
   float z=1.-UV.y;
   float u=abs(2.*UV.x-1.);
   float edge=u/max(.001,1.-abs(z*2.-1.));
   float fade=1.-smoothstep(11.,24.,dist);
   float margin=.31*exp(-abs(z-.5)*6.)+.044*sin(62.*z);
   if(edge>1.-fade*margin)discard;
   float rib=abs(fract(7.*z-u*.94)-.5);
   float vein=.38*(1.-smoothstep(.012,.055,u))+.16*(1.-smoothstep(.01,.10,rib))*(1.-smoothstep(.01,.072,fwidth(z)));
   col*=mix(vec3(1.),mix(vec3(.54,.68,.81),vec3(1.22,1.16,.78),z)*(.9+.23*edge+vein),fade);
  }
  float light=.68+.43*sin(p.x*.66+p.y*.35)*cos(p.z*.72)+.17*sin(p.z*2.6+p.x);
  col*=.68+.54*light;
  float hue=n(p.xz*.085);
  if(p.z> -746.)col*=mix(vec3(1.05,1.03,.74),vec3(1.68,1.07,.57),hue);
  else if(p.z< -1120.)col*=mix(vec3(.61,.85,1.23),vec3(.82,.94,1.18),hue);
  else col*=vec3(.87,1.09,.95);
  float cluster=n(p.xz*.78+vec2(.33,-.49)*p.y);
  float outer=smoothstep(.75,3.55,length(local.xz));
  float sun=smoothstep(.18,.88,.61*cluster+.22*outer+.22*smoothstep(1.,8.5,local.y));
  vec3 green=mix(vec3(.49,.64,.72),vec3(1.28,1.18,.81),sun);
  col=mix(col,vec3(.076,.197,.058),.18)*green*(.88+.21*n(p.xz*6.));
  vec3 crown_normal=normalize(vec3(local.x*.36,.86+cluster,local.z*.36));
  vec3 lifted=normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*crown_normal);
  NORMAL=normalize(mix(NORMAL,lifted,.68));
  float snow=smoothstep(2390.,2860.,-p.z+53.*cluster);
  col=mix(col,vec3(.61,.78,.94)*(.76+.39*sun),snow*smoothstep(.52,.83,.58*cluster+.44*sun));
  EMISSION=col*(.055+.076*sun); BACKLIGHT=col*vec3(.66,.55,.24);
 }
 ALBEDO=col;ROUGHNESS=.93;
}

