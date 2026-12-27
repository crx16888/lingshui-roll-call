shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D distance_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform float plane = 1.;
void vertex(){
 POSITION=vec4(VERTEX.xy,1.,1.);
}
float distance_at(vec2 uv,mat4 inv){
 float z=textureLod(distance_map,uv,0.).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 z=z*2.-1.;
#endif
 vec4 pos=inv*vec4(uv*2.-1.,z,1.);
 return -pos.z/pos.w;
}
void fragment(){
 float depth=distance_at(SCREEN_UV,INV_PROJECTION_MATRIX);
 float amount=smoothstep(.26,2.55,depth-plane);
 if(amount<.001)discard;
 // Blur behind the focal plane only. Ignore near samples at the silhouette.
 float radius=amount*clamp(12./plane,3.8,12.)*(VIEWPORT_SIZE.y/900.);
 float level=max(.0,log2(max(radius,.55))-.87);
 vec2 v=vec2(1.,0.);
 mat2 r=mat2(vec2(-.73737,.67549),vec2(-.67549,-.73737));
 vec3 col=vec3(.0);
 float norm=.0;
 for(int i=0;i<14;i++){
  v=r*v;
  vec2 q=SCREEN_UV+v*sqrt((float(i)+.52)/14.)*radius/VIEWPORT_SIZE;
  float ok=smoothstep(.23,.64,distance_at(q,INV_PROJECTION_MATRIX)-plane);
  vec3 sample_color=textureLod(scene,q,level).rgb;
  float weight=ok*(1.+dot(sample_color,vec3(.27,.41,.16)));
  col+=sample_color*weight;
  norm+=weight;
 }
 if(norm<.01)discard;
 ALBEDO=col/norm;
 ALPHA=amount;
}
