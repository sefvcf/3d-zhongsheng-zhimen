shader_type spatial;
render_mode cull_disabled;
varying vec3 worldpos;
uniform sampler2D map_wet:filter_linear,repeat_disable;
uniform sampler2D map_mill:filter_linear,repeat_disable;
uniform sampler2D roots:filter_linear_mipmap,repeat_disable;
float h(vec2 p){vec3 s=fract(p.xyx*vec3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
float n(vec2 p){vec2 a=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+vec2(1)),f.x),f.y);}
#include "res://pasture.gdshaderinc"
uniform sampler2D rock_albedo : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_arm : repeat_enable, filter_linear_mipmap;
float turf_zone(vec2 q){
 vec2 c=q.y> -1018.?vec2(-285.,-907.):(q.y> -1279.?vec2(264.,-1130.):vec2(-92.,-1430.));
 return 1.-smoothstep(85.,108.,distance(q,c));
}
float strand(vec2 p){
 vec2 cell=floor(p);
 vec2 uv=fract(p)-.5;
 float k=h(cell);
 uv.x+=uv.y*(k-.5)*1.46+.21*(k-.5);
 return (1.-smoothstep(.01,.17,abs(uv.x)+.1*uv.y))*(1.-smoothstep(.15,.51,abs(uv.y)))*(k-.43);
}
void vertex(){worldpos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float branch(vec2 q,vec2 c){
 float x=70.*sin((c.y-68.)*.016);
 float t=clamp((q.x-x)/(c.x-x),0.,1.);
 vec2 pt=vec2(mix(x,c.x,t),c.y-68.+68.*t+12.*sin(t*6.283185));
 return length(q-pt)+max(0.,68.-distance(c,q))*.42;
}
vec3 pine_slate(vec2 p,float grain,float near_factor){
 // Flagstones, longitudinal edging, and cross-laid shop aprons.
 float x=abs(p.x);
 float edge=max(x,abs(p.y));
 bool kerb=(x>=3.15 && x<3.54 && abs(p.y)>6.0) || (edge>=69.5 && edge<69.89);
 bool apron=x>=3.54 && abs(p.y)>6.;
 vec2 size=apron?vec2(.59,.98):vec2(1.05,.60);
 vec2 uv=apron?vec2(x-3.54,p.y):p+vec2(.525,0.);
 if(kerb){
  size=vec2(.39,1.15);
  uv=edge>=69.5?vec2(edge-69.5,abs(p.y)>x?p.x:p.y):vec2(x-3.15,p.y);
 }
 vec2 st=uv/size;
 if(!kerb){
  if(apron)st.y+=.5*mod(floor(st.x),2.);
  else st.x+=.5*mod(floor(st.y),2.);
 }
 vec2 key=floor(st);
 float tint=h(key+vec2(52.,11.));
 vec2 cell=fract(st);
 vec2 dist=min(cell,1.-cell)*size;
 float seam=min(dist.x,dist.y)+.009*(n(p*32.)-.5);
 float relief=smoothstep(.004,.023,seam);
 float wear=n(p*vec2(5.,12.)+key);
 vec3 base=mix(vec3(.178,.207,.211),vec3(.305,.314,.288),tint);
 if(apron)base=mix(base,vec3(.34,.31,.255),.31);
 if(kerb)base*=.66;
 float lip=(dist.x<dist.y?cell.x:cell.y)<.5?1.14:.87;
 float bevel=mix(.45,mix(lip,1.,smoothstep(.017,.041,seam)),relief);
 float veins=n(p*vec2(3.4,14.)+key+wear*.64);
 float flecks=n(p*97.);
 float patina=.82+.25*grain+.14*wear+.13*(veins-.5)+.125*(flecks-.5);
 patina-=.11*smoothstep(.77,.96,flecks)*near_factor;
 return base*patina*mix(.95,bevel,near_factor);
}
void fragment(){
 vec2 q=worldpos.xz;float g=n(q*.083)*.45+n(q*.56)*.25+n(q*3.)*.18+n(q*21.)*.12;
 vec3 c=mix(vec3(.047,.135,.027),vec3(.57,.62,.097),smoothstep(.22,.8,g));
 float path=min(abs(abs(q.x)-1.12*(-q.y-70.)),abs(q.x)+max(-q.y-70.,0.));
 float d=-q.y;
 if(q.x < -302. && d>338. && d<364.){
  float crossroad=length(vec2(q.x-clamp(q.x,-405.,-308.),d-345.));
  float entry=length(vec2(q.x+405.,d-clamp(d,345.,358.)));
  path=min(path,min(crossroad,entry));
 }
 float sway=-55.+32.*sin((d-118.)*.019)+13.*sin((d-118.)*.041);
 float spine=mix(sway,70.*sin(d*.016),smoothstep(578.,710.,d));
 if(d>1698.)spine=mix(spine,52.*sin((d-1698.)*.009),smoothstep(1698.,1818.,d));
 if(d>115.)path=min(path,abs(q.x-spine)+max(0.,118.-d));
 if(d>690.)path=abs(q.x-spine);
 if(q.y< -760.){
  vec2 v=vec2(q.x,-q.y);
  path=min(path,min(branch(v,vec2(-285.,907.)),min(branch(v,vec2(264.,1130.)),branch(v,vec2(-92.,1430.)))));
 }
 float stripe=n(q*.023)+.16*n(q*.17);
 c=mix(vec3(.044,.145,.026),vec3(.35,.48,.078),smoothstep(.18,.92,g*.65+stripe*.35));
 float blend_zone=smoothstep(610.,845.,d+95.*(n(q*.012)-.5));
 c=mix(c,vec3(.52,.41,.078)*(.42+g),blend_zone*smoothstep(.3,.87,stripe)*smoothstep(-300.,280.,q.x));
 float ruts=1.-smoothstep(.18,.55,abs(path-1.12));
 float verge=n(q*.62)*.86+n(q*3.1)*.38;
 float width=path+g*1.4+verge+.45*sin(q.x*.76+q.y*.48);
 c=mix(c,vec3(.51,.281,.094)*(.34+g+.13*verge-.13*ruts),1.-smoothstep(2.45,5.8,width));
 float apron=length(vec2(abs(q.x+92.)-31.,(q.y+1556.)*.79));
 c=mix(c,vec3(.16,.153,.094)*(.41+g),1.-smoothstep(7.,19.,apron+verge*3.));
 vec2 town=vec2(abs(q.x)-405.,d-432.);
 float border=max(abs(town.x),abs(town.y));
 if(q.x>0. && border<158.){
  float reach=length(town)+12.*sin(q.y*.073)*cos(q.x*.057)+13.*(verge-.65);
  c=mix(c,vec3(.73,.40,.159)*(.61+.65*g),1.-smoothstep(84.,144.,reach));
 }
 if(border<89. && q.x>0.){
  float rad=length(town);
  float road=abs(town.x+2.*sin(town.y*.116));
  float lane=min(road,abs(town.y));
  vec2 paving=q;
  vec3 dust;
  vec3 slab;
   lane=min(abs(town.x),min(abs(rad-13.),min(abs(rad-34.),abs(rad-54.))));
   dust=mix(vec3(.44,.211,.092),vec3(.94,.65,.29),g);
   slab=vec3(.62,.354,.17);
   if(rad<14.)slab=mix(vec3(.032,.242,.23),vec3(.82,.56,.26),step(.32,fract(rad*.58)));
  paving*=vec2(1.11,1.87);
  paving.x+=.5*mod(floor(paving.y),2.);
  vec2 joint=abs(fract(paving)-.5);
  float mortar=smoothstep(.434,.503,max(joint.x,joint.y)+.03*n(q*27.));
  slab*=.77+.36*h(floor(paving))+.27*(n(q*14.)-.5);
  slab*=1.-.43*mortar;
  float coverage=1.-smoothstep(2.1,4.1,lane+.94*verge);
  float center=1.-smoothstep(9.,12.,rad);
  vec3 town_color=mix(dust,slab,max(coverage,center))*(.73+.51*g);
  c=mix(c,town_color,1.-smoothstep(68.,85.,border+6.*verge));
 }
 if(blend_zone>0.){
  vec3 meadow=c;
  float hue=1.-smoothstep(-1390.,-1240.,q.y);
  c=mix(c,c*vec3(.38,.92,1.7),.9*hue);
  c=mix(c,c*vec3(.43,.87,1.42),smoothstep(-1060.,-885.,q.y));
  c*=.86+.24*n(q*.38);
  c=mix(meadow,c,blend_zone);
 }
 if(d<715. && path<6.){
  float stones=n(q*vec2(13.,22.));
  float wheel=1.-smoothstep(.09,.38,abs(path-1.04));
  c*=.76+.31*stones+.11*n(q*4.)-.13*wheel;
  c=mix(c,vec3(.16,.23,.033),.27*(1.-smoothstep(.1,.68,path))*smoothstep(.32,.71,n(q*.98)));
 }
 float closeup=1.-smoothstep(5.,28.,distance(worldpos,CAMERA_POSITION_WORLD));
 if(q.x<0. && border<76.){
  float threshold=69.89;
  float shoulder=border-threshold;
  if(shoulder>0.){
   float gate=1.-smoothstep(2.85,4.75,abs(town.x));
   float worn=1.-smoothstep(.08,1.58+3.9*gate,shoulder+.76*(n(q*1.3)-.55));
   vec3 earth=mix(vec3(.152,.116,.071),vec3(.44,.262,.111),gate)*(.49+.48*g+.43*n(q*18.));
   c=mix(c,earth,worn);
   if(town.y<0. && abs(town.x)<3.2){
    vec2 blocks=vec2(town.x/.905,shoulder/.55);
    blocks.x+=.5*mod(floor(blocks.y),2.);
    float rock=h(floor(blocks)+81.);
    float limit=1.25+rock*2.37-.13*abs(town.x);
    float rim=max(abs(fract(blocks.x)-.5),abs(fract(blocks.y)-.5));
    float exposed=1.-smoothstep(.41,.5,rim+.12*(n(q*9.)-.5)+.13*shoulder/limit);
    c=mix(c,mix(earth,vec3(.25,.24,.20)*(.65+.54*rock+.24*g),.78),exposed*(1.-smoothstep(limit-.63,limit,shoulder)));
   }
  }
  float fade=1.-smoothstep(21.,64.,distance(worldpos,CAMERA_POSITION_WORLD));
  vec3 blue_stone=pine_slate(town,g,fade);
  c=mix(c,blue_stone,1.-smoothstep(threshold-.025,threshold+.025,border));
 }
 if(closeup>0. && path>2. && max(abs(abs(q.x)-405.),abs(q.y+432.))>75.){
  vec2 grain=vec2(q.x+.31*q.y,q.y-.31*q.x);
  float litter=n(grain*vec2(52.,14.))*.42+n(grain.yx*vec2(33.,11.))*.23+n(q*5.3)*.35;
  c*=mix(1.,.34+.97*litter,closeup);
 }
 if(abs(q.x+285.)<110. && abs(q.y+1041.)<49.){
  float u=q.x+285.;
  float edge=max(abs(q.y+1041.+9.*sin(u*.071)+3.4*sin(u*.153))-14.-5.*cos(u*.079)-3.*sin(u*.128),abs(u)-92.);
  vec3 sand=mix(vec3(.051,.089,.067),vec3(.42,.319,.166),smoothstep(-.38,.14,worldpos.y+g*.097));
  c=mix(c,sand*(.56+.41*n(q*16.)+.28*n(q*.89)),1.-smoothstep(1.,8.,edge+verge*3.));
 }
 // Wind-swept meadow patches follow the valley rather than the arena boundaries.
 if(d>765.){
  vec2 origin=d<1018.?vec2(-285.,907.):(d<1279.?vec2(264.,1130.):vec2(-92.,1430.));
  vec2 delta=vec2(q.x,d)-origin;
  float weight=(1.-smoothstep(81.,110.,length(delta)))*smoothstep(1.4,4.8,path);
  if(weight>.0){
   vec3 sward=turf_color(field_pattern(q),d)*(.82+.25*g+.11*verge);
   c=mix(c,sward,weight*.73);
  }
 }
 float cloud=n(q*.009+vec2(TIME*.003,0.))*.68+n(q*.028)*.32;
 float grass=n(q*.72)*.48+n(q*.16)*.31+n(q*3.7)*.21;
 c*=mix(vec3(.54,.66,.81),vec3(1.09,1.05,.98),smoothstep(.28,.63,cloud));
 c*=.78+.39*grass;
 for(int i=0;i<3;i++){
  vec2 center=i==0?vec2(-330.,645.):(i==1?vec2(314.,817.):vec2(-334.,1282.));
  vec2 off=vec2(q.x,d)-center;
  float r=length(off/vec2(89.,103.));
  if(r>1.24)continue;
  float scallop=.20*(n(q*.128)-.5)+.13*(n(q*.037)-.5);
  float canopy=1.-smoothstep(.69,1.16,r+scallop);
  float t=abs(off.x-8.*sin(off.y*.044)-3.*sin(off.y*.095));
  float trail=1.-smoothstep(.67,2.48,t+.75*(n(q*1.03)-.5));
  float mulch=.29*n(q*2.6)+.31*n(q*12.)+.4*n(q*.33);
  vec3 soil=mix(vec3(.057,.025,.012),vec3(.186,.113,.042),mulch);
  vec3 moss=mix(vec3(.019,.048,.009),vec3(.131,.192,.027),mulch);
  vec3 understory=mix(soil,moss,smoothstep(.31,.68,n(q*.52)+.22*(mulch-.5)));
  vec2 grain=vec2(q.x+sin(t*.74)*.34,q.y);
  float grit=n(grain*51.)*.42+n(q*17.)*.36+n(q*5.)*.22;
  float pebbles=smoothstep(.73,.9,n(grain*10.))*(.54+.46*n(q*47.));
  float loam=1.-smoothstep(.04,.39,abs(t-.86+.25*sin(q.y*1.7)));
  soil*=mix(vec3(1.15,.88,.74),vec3(.58,.72,.69),n(q*1.72));
  vec3 mulchbed=mix(understory,soil*(1.24+.27*loam),trail)*(.61+.64*mulch);
  mulchbed=mix(mulchbed,vec3(.24,.189,.135)*(.5+.54*grit),pebbles*.63);
  mulchbed*=.42+1.08*grit;
  if(i==2)mulchbed*=vec3(.76,.93,1.15);
  float bank=t+.62*(mulch-.5)+.61*(n(q*1.49)-.5);
  float sod=smoothstep(.81,2.18,bank);
  vec3 turf=mix(vec3(.026,.064,.013),vec3(.16,.28,.052),smoothstep(.26,.72,mulch));
  mulchbed=mix(mulchbed,turf*(.65+.65*grit),sod*.85);
  if(closeup>0. && bank<2.6){
   // Broken stone chips and tapered fallen leaves, concentrated on the verge.
   vec2 grid=q*4.4;
   vec2 tile=floor(grid);
   float seed=h(tile);
   vec2 local=fract(grid)-.5+.36*(vec2(h(tile+19.),h(tile-11.))-.5);
   vec2 dir=normalize(vec2(h(tile+31.)-.499,h(tile-23.)-.502));
   vec2 uv=vec2(dot(local,dir),dot(local,vec2(-dir.y,dir.x)));
   float verge_mix=smoothstep(.28,1.38,bank);
   float leaf=step(.84-.24*verge_mix,seed);
   vec2 shape=uv*mix(vec2(6.4,9.5),vec2(3.8,9.2),leaf);
   shape.y+=leaf*.26*shape.x*shape.x;
   float outline=length(shape)+leaf*.25*abs(shape.x*shape.y)+.22*(grit-.5);
   float density=closeup*smoothstep(.26,.57,h(tile+8.)+.18*verge_mix)*trail;
   float bevel=1.-smoothstep(.63,1.12,outline);
   vec3 chip=mix(vec3(.108,.089,.064),vec3(.28,.248,.178),seed);
   vec3 litter=mix(vec3(.22,.083,.012),vec3(.51,.285,.051),h(tile-71.));
   vec3 piece=mix(chip,litter,leaf)*(.84+.38*grit+.21*shape.y);
   mulchbed*=1.-.38*density*(1.-smoothstep(.94,1.39,outline));
   mulchbed=mix(mulchbed,piece,bevel*density);
  }
  c=mix(c,mulchbed,canopy);
 }
 float mask=max(turf_zone(q),smoothstep(1570.,1660.,d))*smoothstep(1.7,4.6,path)*smoothstep(-.04,.035,worldpos.y+.034);
 if(mask>.0){
  float r=distance(worldpos,CAMERA_POSITION_WORLD);
  vec3 shade=turf_color(field_pattern(q),d);
  float flecks=0.;
  if(r<23.){
   vec2 flow=vec2(q.x*.79+q.y*.61,q.y*.79-q.x*.61);
   flow.x+=.22*n(q*1.6);
   flecks=(strand(flow*vec2(17.,6.))+strand((flow.yx+.25)*vec2(21.,8.))+.65*strand(q*vec2(32.,9.)))*(1.-smoothstep(7.,23.,r));
  }
  float light=mix(.43,.92,smoothstep(1.8,43.,r));
  shade*=light*(.62+.49*grass+.27*n(q*15.)+.53*flecks);
  c=mix(c,shade,mask);
 }
 if(d>1480. && d<1534. && abs(q.x+92.)<38.){
  float rim=min(length((q-vec2(-94.,-1502.))/vec2(17.,10.5)),length((q-vec2(-76.,-1512.))/vec2(8.,6.5)));
  float wet=1.-smoothstep(.81,1.58,rim+.32*(verge-.54));
  c=mix(c,mix(vec3(.052,.093,.046),vec3(.31,.238,.126),g)*(.5+.76*n(q*14.)),wet);
 }
 if(d>1594.){
  if(path<5.5){
   float grain=n(q*vec2(22.,17.));
   float rut=1.-smoothstep(.10,.45,abs(path-1.05+.24*(verge-.6)));
   float earth=smoothstep(1594.,1652.,d)*(1.-smoothstep(1.42,3.25,path+.34*verge));
   vec3 gravel=mix(vec3(.208,.129,.069),vec3(.476,.342,.185),.51*g+.32*grain+.17*n(q*3.7));
   gravel*=.81+.35*grain+.16*n(q*.61)-.16*rut;
   gravel=mix(gravel,vec3(.095,.163,.033),.4*(1.-smoothstep(.08,.59,path))*smoothstep(.23,.74,n(q*1.3)));
   c=mix(c,gravel,earth*.75);
  }
  float slope=1.-abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
  float rock=smoothstep(.055,.32,slope+.086*(stripe-.5));
  float band=n(q*vec2(.11,.06)+worldpos.y*.24+stripe);
  vec3 slate=mix(vec3(.076,.114,.114),vec3(.35,.34,.248),.48*band+.52*g);
  float shelf=n(q*.028+vec2(.17,-.08)*worldpos.y+stripe);
  float scree=smoothstep(.1,.38,slope+.24*(shelf-.47)+.1*(band-.5));
  float uplands=smoothstep(20.,59.,worldpos.y);
  float mass=smoothstep(1670.,1860.,d)*uplands;
  rock=mix(rock,scree,mass);
  c*=mix(vec3(1.),vec3(.65,.86,.94)*(.73+.49*shelf),mass);
  c=mix(c,slate,rock*smoothstep(1594.,1670.,d));
 }
 if(q.x< -552.){
  float u=-q.x;
  float z=d-1200.-smoothstep(830.,1060.,u)*(21.*sin((u-830.)*.012)+7.*sin(u*.027));
  float trail=abs(z)+.84*(verge-.58);
  float cliffs=1.-abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
  float stone=smoothstep(.048,.24,cliffs+.12*(stripe-.5));
  vec3 meadow=turf_color(field_pattern(q),1650.)*vec3(1.28,1.13,.74)*(.58+.76*g);
  vec3 land=meadow;
  vec3 limestone=vec3(.32,.33,.30);
  // Conditional triplanar rock texture sampling matching sculpted cliffs (zero cost on flat meadows).
  if(stone>.001){
   vec3 wn_t=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
   vec3 aw_t=abs(wn_t);
   vec3 tw_t=aw_t*aw_t*aw_t;
   tw_t*=tw_t;
   tw_t/=max(tw_t.x+tw_t.y+tw_t.z,.0001);
   float dip_t=(q.x*.052-q.y*.044);
   vec3 lc=vec3(0.);
   float r_ao=0.;
   float ws=0.;
   if(tw_t.x>.06){
    vec2 ruv=vec2(q.y,-(worldpos.y+dip_t))*.052;
    lc+=texture(rock_albedo,ruv).rgb*tw_t.x;
    r_ao+=texture(rock_arm,ruv).r*tw_t.x;
    ws+=tw_t.x;
   }
   if(tw_t.z>.06){
    vec2 ruv=vec2(q.x,-(worldpos.y+dip_t))*.052;
    lc+=texture(rock_albedo,ruv).rgb*tw_t.z;
    r_ao+=texture(rock_arm,ruv).r*tw_t.z;
    ws+=tw_t.z;
   }
   if(tw_t.y>.06){
    float mt=dot(texture(rock_albedo,q*.028).rgb,vec3(.333));
    lc+=mix(vec3(.30,.33,.35),vec3(.53,.51,.45),smoothstep(.26,.72,mt))*tw_t.y;
    r_ao+=.9*tw_t.y;
    ws+=tw_t.y;
   }
   float iw=1./max(ws,.0001);
   limestone=lc*iw;
   r_ao*=iw;
   float r_mac=dot(texture(rock_albedo,vec2(q.x*.7+q.y*.7,-worldpos.y)*.011).rgb,vec3(.333));
   limestone*=mix(.86,1.14,smoothstep(.18,.68,r_mac))*mix(vec3(.66,.74,.85),vec3(1.),smoothstep(.20,.96,r_ao));
   float ledge_moss=smoothstep(.12,.36,1.-cliffs)*smoothstep(.35,.76,n(q*.085+vec2(2.1,-1.3)))*smoothstep(10.,26.,worldpos.y);
   limestone=mix(limestone,vec3(.090,.184,.042)*(.78+.36*g),ledge_moss*.52);
   land=mix(meadow,limestone,stone);
  }
  // Curving wet riverbank & guarded waterfall wet backwall.
  if(u>837. && abs(d-1039.)<112.){
   float rcent=1039.+11.*sin((u-1194.)*.023)+6.*sin((u-1194.)*.051);
   float rwid=26.+5.*sin((u-1194.)*.03)+3.*sin(u*.058);
   float rdist=abs(d-rcent)-rwid;
   if(rdist<16. && worldpos.y<6.8){
    float wet_bank=1.-smoothstep(2.9,6.2,worldpos.y+.72*verge);
    vec3 pebble=mix(vec3(.11,.128,.112),vec3(.26,.24,.19),g)*(.72+.48*verge);
    land=mix(land,pebble,wet_bank*(1.-smoothstep(4.,15.,rdist)));
   }
   if(abs(u-1194.)<46. && d>934. && d<1030.){
    float wf_m=1.-smoothstep(.42,1.28,length(vec2((u-1194.)/29.,(d-984.)/44.)));
    float seep=smoothstep(.24,.78,n(vec2(u*.38,worldpos.y*.035)+stripe*.6));
    float wf_wet=wf_m*(.58+.52*seep);
    land*=mix(vec3(1.),vec3(.41,.47,.46),wf_wet*.78);
    land=mix(land,vec3(.048,.122,.038)*(.75+.4*g),wf_wet*smoothstep(.48,.84,seep)*.35);
   }
  }
  float cave=0.;
  if(u>715. && u<838. && abs(z)<22.){
   cave=smoothstep(717.,742.,u)*(1.-smoothstep(810.,836.,u))*(1.-smoothstep(12.,20.,abs(z)));
   land=mix(land,limestone*(.24+.28*g),cave);
  }
  if(u>800. && u<1250. && d>480. && d<920.){
   float wood=(1.-smoothstep(126.,216.,length((vec2(u,d)-vec2(1025.,695.))*vec2(.84,1.15))));
   if(wood>.001){
    float loam=n(q*.62)*.55+n(q*3.4)*.45;
    float wmoss_p=n(q*.21+vec2(2.3,-1.4))*.6+loam*.4;
    vec3 wsoil=mix(vec3(.062,.042,.020),vec3(.188,.128,.056),smoothstep(.28,.82,loam));
    vec3 wmoss=mix(vec3(.036,.086,.018),vec3(.152,.225,.040),smoothstep(.25,.78,wmoss_p));
    vec3 wfloor=mix(wsoil,wmoss,smoothstep(.32,.72,wmoss_p+.15*(loam-.5)))*(.68+.52*g);
    land=mix(land,wfloor,wood*.78);
   }
  }
  vec3 dirt=mix(vec3(.176,.116,.066),vec3(.44,.325,.188),.37*verge+.63*g);
  land=mix(land,dirt*(1.-.5*cave),1.-smoothstep(1.61,3.95,trail));
  c=mix(c,land,smoothstep(552.,639.,u));
 }
 float ext=max(max(q.x-630.,-1710.-q.x),max(d-2298.,-30.-d));
 if(ext>0.){
  float up=abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
  float grain=.58*g+.27*stripe+.15*n(q*.011);
  vec3 grass=mix(vec3(.043,.122,.036),vec3(.41,.53,.113),smoothstep(.23,.87,grain));
  vec3 clay=mix(vec3(.34,.12,.05),vec3(.86,.53,.23),grain);
  vec3 rock=texture(rock_albedo,vec2(q.x+.61*q.y,worldpos.y+.23*q.y)*.042).rgb;
  vec3 mottled=field_pattern(q);
  float band=n(q*.033+2.*mottled.gb);
  grass=mix(grass,turf_color(mottled,900.)*(.72+.53*g),.53);
  float wind=n(q*vec2(.019,.075)+mottled.rg*.84);
  float ripple=sin(q.x*4.+q.y*12.+wind*17.)*(1.-smoothstep(4.,27.,distance(worldpos,CAMERA_POSITION_WORLD)));
  clay*=.73+.35*wind+.17*band+.045*ripple;
  float growth=dot(mottled,vec3(.41,.35,.24));
  vec3 carpet=mix(vec3(.039,.131,.047),vec3(.36,.53,.082),smoothstep(.19,.78,growth));
  float swale=texture(pasture_map,q/67.).b;
  vec3 straw=mix(vec3(.102,.106,.026),vec3(.54,.334,.067),smoothstep(.15,.87,.48*swale+.52*mottled.r));
  carpet=mix(carpet,straw,smoothstep(.15,.95,COLOR.r));
  float meadow=1.-smoothstep(.70,.84,COLOR.r+.064*(band-.5));
  vec3 base=mix(mix(grass,clay,COLOR.r),carpet*(.61+.52*grain+.13*band),.78*meadow);
  rock*=mix(vec3(1.),vec3(.62,.75,.96),COLOR.g)*(.73+.42*band);
  base=mix(base,rock*mix(vec3(.67,.78,.84),vec3(1.4,.61,.33),COLOR.r),1.-smoothstep(.62,.93,up+.13*(grain-.5)));
  base=mix(base,mix(vec3(.28,.46,.71),vec3(.91,.97,1.),smoothstep(.1,.8,.38*band+.32*wind+.3*g)),COLOR.g*smoothstep(.24,.67,up+.19*(grain-.5)));
  base=mix(base,vec3(.39,.264,.14)*(.48+g),1.-smoothstep(2.8,5.6,UV.x+.83*verge));
  if(d< -238. || q.x>820. || (q.x< -1710. && abs(d-1039.)<278.))base=mix(vec3(.27,.235,.149)*(.5+g),base,smoothstep(3.,5.2,worldpos.y+.6*verge));
  if(q.x>1280. && q.x<1420. && abs(d-1141.)<95.){
   vec2 parcel=vec2(q.x-1343.,d-1141.);
   float track=abs(parcel.y-.22*parcel.x-1.7*sin(parcel.x*.14));
   float border=max(abs(parcel.x+7.)*.82,abs(parcel.y)*.63);
   float verge2=1.-smoothstep(23.,42.,border+wind*5.);
   vec3 bed=mix(vec3(.21,.15,.032),vec3(.53,.36,.066),growth)*(.54+.71*g);
   float dust=1.-smoothstep(1.5,4.1,min(track,length(parcel)-8.)+1.6*verge);
   base=mix(base,mix(bed,vec3(.42,.26,.11)*(.65+.5*g),dust),verge2);
  }
  if(abs(q.x+1062.2)<42. && abs(d+918.)<64.){
   vec2 b=vec2(q.x+1062.2,d+918.);
   float along=abs(dot(b,vec2(.41791,.90849)));
   float side=abs(dot(b,vec2(.90849,-.41791)));
   float approach=smoothstep(31.,38.,along)*(1.-smoothstep(43.,55.,along));
   base=mix(base,vec3(.23,.128,.054)*(.61+.81*g),approach*(1.-smoothstep(1.7,3.3,side+.68*verge)));
  }
  float near_detail=1.-smoothstep(7.,56.,distance(worldpos,CAMERA_POSITION_WORLD));
  float grit=n(q*4.8)*.52+n(q*21.)*.32+n(q*88.)*.16;
  float fissure=n(q*vec2(.56,1.17)+2.*mottled.rg);
  base*=1.+near_detail*((grit-.5)*.48+(fissure-.5)*.19);
  base*=1.-.24*near_detail*smoothstep(.76,.84,grit);
  float mulch=texture(roots,(vec2(q.x,d)+vec2(2520.625,1722.625))/5040.).r;
  vec3 loam=mix(vec3(.089,.042,.016),vec3(.119,.18,.041),smoothstep(.27,.70,fissure))*(.55+.83*grit);
  base=mix(base,loam,smoothstep(.09,.91,mulch+.24*(band-.5))*(1.-.74*COLOR.g));
  base*=1.-mulch*.24;
  // Local terrain wear. The same half-metre mask also governs only the path's grass.
  vec2 pos_xd=vec2(q.x,d);
  bool fen=all(greaterThanEqual(pos_xd,vec2(-1088.,-970.)))&&all(lessThanEqual(pos_xd,vec2(-910.,-755.)));
  bool farm=all(greaterThanEqual(pos_xd,vec2(1205.,1121.)))&&all(lessThanEqual(pos_xd,vec2(1344.,1148.)));
  if(fen||farm){
   float md=fen?texture(map_wet,(2.*(pos_xd-vec2(-1088.,-970.))+.5)/vec2(357.,431.)).r*6.:texture(map_mill,(2.*(pos_xd-vec2(1205.,1121.))+.5)/vec2(279.,55.)).r*6.;
   if(md<3.7){
   float edge=n(q*.78)*.36+n(q*2.9)*.23-.28;
   float shoulder=1.-smoothstep(fen?1.38:1.77,fen?2.78:3.08,md+edge);
   float wear=1.-smoothstep(fen?.72:1.04,fen?1.84:2.19,md+edge);
   float gritlocal=.44*n(q*3.6)+.36*n(q*10.7)+.20*n(q*24.);
   vec3 gravel=mix(vec3(.16,.106,.059),vec3(.506,.398,.26),gritlocal);
   vec3 mud=mix(vec3(.089,.07,.043),vec3(.347,.26,.145),.24*band+.76*gritlocal);
   float damp=1.-smoothstep(3.7,6.0,worldpos.y+.46*band);
   vec3 trail=mix(gravel,mud,.43+.47*damp);
   if(farm){
    float pair=1.-smoothstep(.13,.52,abs(md-1.04)+.15*(n(q*1.4)-.5));
    trail=mix(vec3(.351,.237,.135)*(.73+.50*gritlocal),vec3(.159,.107,.057)*(.69+.72*gritlocal),pair*.78);
    float median=(1.-smoothstep(.23,.71,md))*.48*smoothstep(.39,.72,n(q*.81));
    trail=mix(trail,vec3(.296,.285,.109)*(.67+.43*gritlocal),median);
    float paving=(1.-smoothstep(5.,8.8,length((pos_xd-vec2(1337.4,1141.))*vec2(.72,1.29))))*(1.-smoothstep(2.22,3.08,md));
    vec2 stones=vec2(q.x*.78,q.y*1.35);stones.x+=floor(stones.y)*.43;
    vec2 seam=min(fract(stones),1.-fract(stones));
    float mortar=1.-smoothstep(.026,.086,min(seam.x,seam.y)+.03*(n(q*4.)-.5));
    vec3 slab=mix(vec3(.28,.232,.156),vec3(.51,.405,.281),n(floor(stones)*.39))*(.77+.44*gritlocal);
    trail=mix(trail,mix(slab,slab*.57,mortar),paving);
   }
   vec3 verge_ground=mix(base,trail,fen?.47:.54);
   base=mix(base,mix(verge_ground,trail,wear),shoulder);
   }
  }
  // North saddle only. Snow survives on the sheltered facets; leave the
  // heavily travelled spine identifiable through a saddle of pale windpack.
  if(d>2615.&&d<3153.&&q.x> -548.&&q.x<11.){
   vec2 pp=(vec2(q.x,d)-vec2(-277.,2885.))/vec2(247.,222.);
   float pass=(1.-smoothstep(.80,1.16,length(pp)))*smoothstep(.38,.87,COLOR.g);
   if(pass>.002){
    vec3 wn=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
    float steep=1.-clamp(wn.y,0.,1.);
    vec2 flow=vec2(.887*q.x+.462*d,-.462*q.x+.887*d);
    float runs=n(flow*vec2(.021,.115)+band*.62);
    float drift=n(flow*vec2(.038,.21)+2.2*band);
    float facing=dot(wn,normalize(vec3(.84,.02,.54)));
    float windward=clamp(.47+1.08*facing,0.,1.);
    float exposure=smoothstep(.070,.37,steep+.10*(runs-.45)+windward*.053);
    float facet=n(vec2((q.x+.27*d)*.089,worldpos.y*.32+d*.021)+1.26*band);
    float seam=smoothstep(.59,.80,facet)*(.45+.55*band);
    vec3 slate=mix(vec3(.116,.145,.178),vec3(.328,.355,.37),.42*g+.32*band+.26*facet);
    // Snow catches on tilted ledges; the exposed face is broken, not an unlit grey wall.
    vec2 plate_uv=vec2((q.x*.78+.47*d)*.069,(worldpos.y+.085*q.x-.062*d)*.108);
    vec3 plate=texture(rock_albedo,plate_uv).rgb;
    float weather=texture(rock_arm,plate_uv*.54).r;
    float flake=dot(plate,vec3(.28,.49,.23));
    slate=mix(vec3(.224,.267,.313),vec3(.473,.493,.492),.26*facet+.30*band+.44*clamp(flake*1.6,0.,1.));
    slate*=.89+.19*weather-.11*seam;
    float lamina=worldpos.y*.69+q.x*.058+d*.021+2.6*band+1.14*n(q*.17)+3.7*n(q*.037)+2.65*sin(d*.035);
    float shelfgrain=.5+.5*cos(lamina);
    float shelf=smoothstep(.53,.88,shelfgrain+.25*(runs-.5))*smoothstep(.31,.72,.50*band+.28*drift+.22*g+.14);
    float snowtongue=smoothstep(.44,.68,.47*runs+.36*band+.17*drift+.055*(1.-windward));
    exposure*=clamp(.93-.51*shelf-.24*snowtongue,.24,.97);
    vec3 ice=mix(vec3(.331,.463,.554),vec3(.72,.79,.80),.26*drift+.22*g+.52*runs);
    vec3 powder=mix(vec3(.532,.665,.749),vec3(.826,.872,.86),.42*runs+.31*drift+.27*g);
    vec3 winter=mix(powder,ice,.39*windward+.18*steep);
    winter=mix(winter,slate,exposure);
    float gritroad=.54*g+.30*runs+.16*facet;
    vec3 pathstone=mix(vec3(.175,.192,.194),vec3(.403,.371,.31),gritroad);
    float weave=(runs-.5)*.88+(drift-.5)*.44;
    float tread=1.-smoothstep(2.55,5.65,UV.x+weave+.61*verge);
    float spine=(1.-smoothstep(.28,1.15,abs(UV.x-1.05)+weave*.27));
    vec3 treadcol=mix(pathstone,ice*.88,.18+.19*smoothstep(.44,.69,drift)-.15*spine);
    winter*=.83+.14*band+.09*drift+.11*(grit-.5);
    winter=mix(winter,treadcol,tread);
    base=mix(base,winter,pass*(.71+.19*exposure-.22*tread));
   }
  }

  c=mix(c,base,smoothstep(0.,48.,ext));
 }
 ALBEDO=c;ROUGHNESS=.95;
}

