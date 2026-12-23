uniform sampler2D pasture_map : repeat_enable, filter_linear_mipmap;
vec3 field_pattern(vec2 q){
 return textureLod(pasture_map,q/283.,0.).rgb;
}
vec3 turf_color(vec3 pattern,float d){
 float palette=clamp(dot(pattern,vec3(.63,.29,.15))-.028,.0,1.);
 vec3 deep=d<1018.?vec3(.036,.147,.053):(d<1279.?vec3(.166,.146,.039):vec3(.023,.141,.086));
 vec3 light=d<1018.?vec3(.307,.505,.082):(d<1279.?vec3(.623,.438,.083):vec3(.238,.458,.148));
 return mix(deep,light,smoothstep(.045,.965,palette));
}
