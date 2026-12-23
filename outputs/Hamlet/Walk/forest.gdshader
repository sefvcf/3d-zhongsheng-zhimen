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
 if(d>=boundary)VERTEX=vec3(0.);
 // end_transition
 bool bark=abs(UV2.y-.5)>.25;
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(!bark)VERTEX.x+=.047*sin(world.x*1.2+world.y*.72+TIME*1.56)*smoothstep(1.,6.,rest.y);
 if(!bark){
  float reach=1.-UV.y;
  float tip=reach*reach;
  float arch=reach*(1.-reach);
  float ripple=sin(TIME*2.32+world.x*2.25+world.z*1.83+UV2.x*6.28);
  VERTEX.y+=arch*(curved?.123:.089)-tip*(.028+.018*ripple);
  VERTEX.z+=tip*.026*ripple;
 }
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

 vec3 axis=focus-CAMERA_POSITION_WORLD;
 float k=clamp(dot(p-CAMERA_POSITION_WORLD,axis)/max(.01,dot(axis,axis)),0.,1.);
 float clearance=length(p-CAMERA_POSITION_WORLD-axis*k);
 if(length(axis)<9. && clearance<1.94 && !IN_SHADOW_PASS){
  // Keep the near plane clear across the full FOV; feather thin twigs further down the sightline.
  float twig=step(.05,UV2.x);
  float radius=mix(1.42,.62,k)*(bark?mix(.54,.94,twig):1.);
  radius=max(radius,1.24*(1.-smoothstep(.62,1.65,length(p-CAMERA_POSITION_WORLD))));
  if(clearance<radius+.44*h(floor(FRAGCOORD.xy)))discard;
 }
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
  if(!curved && dist<16. && UV.x>.0001){
   float v=1.-UV.y;
   float u=abs(UV.x*2.-1.);
   float w=max(.01,min(v/.44,(1.-v)/.56));
   float side=u/w;
   float strand=v*10.5-u*1.82+UV2.x*5.4+step(.5,UV.x)*.32;
   float band=abs(fract(strand)-.5);
   float weight=(1.-smoothstep(9.,16.,dist))*(1.-smoothstep(.21,.52,fwidth(strand)));
   float cut=1.-weight*(.11+.60*smoothstep(.26,.49,band));
   if(side>cut+.016)discard;
   float spine=1.-smoothstep(.012,.07,u);
   col*=mix(vec3(.62,.74,.8),vec3(1.33,1.22,.88),v);
   col*=1.+weight*(.14*spine-.19*band+.17*side);
  }
  if(curved && dist<16.){
   float u=abs(UV.x*2.-1.);
   float z=1.-UV.y;
   float ribs=abs(fract(z*7.-u*(.62+.38*z)-.21*u*u)-.5);
   float veins=.28*(1.-smoothstep(.012,.06,u))+.17*(1.-smoothstep(.01,.095,ribs))*(1.-smoothstep(.018,.10,fwidth(z)))*(1.-u);
   float fade=1.-smoothstep(10.,16.,dist);
   float serration=.038*(.5+.5*sin(78.*z+UV2.x*35.));
   if(u>1.-fade*(serration+.085*abs(z-.46)))discard;
   float mottling=.91+.18*n(UV*vec2(7.,13.)+UV2.x*31.);
   vec3 leaf=mix(vec3(.78,.84,.91),vec3(1.27,1.14,.72),z)*mottling+veins*vec3(1.23,1.,.58);
   col*=mix(vec3(1.),leaf,fade);
   float rim=smoothstep(.73,1.,u)*(1.-smoothstep(.05,.26,fwidth(u)));
   col*=1.+fade*rim*vec3(.23,.18,.09);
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

