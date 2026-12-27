shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform sampler2D image:filter_linear,repeat_disable;
uniform sampler2D pattern:filter_linear_mipmap,repeat_enable;
uniform sampler2D light_map:repeat_disable,filter_linear_mipmap;
uniform float daytime=0.;
uniform float mirror_y=0.;
varying vec3 p;
varying vec4 code;
void vertex(){
 p=VERTEX;code=CUSTOM0;
}
void fragment(){
 vec3 view=normalize(CAMERA_POSITION_WORLD-p);
 bool basin=int(round(code.a*255.))==11;
 float inside=step(3.5,mirror_y);
 float enabled=basin?1.-inside:inside;
 vec4 pool=texture(pattern,p.xz*vec2(.15,.34)+TIME*vec2(.003,.036));
 vec4 ripple=texture(pattern,p.zx*vec2(.24,.46)-TIME*vec2(.003,.039));
 vec4 flecks=texture(pattern,p.xz*1.75);
 vec4 fine=texture(pattern,p.xz*vec2(.278,.58));
 vec3 lamps=texture(light_map,p.xz/vec2(128.,192.)+.5).rgb;
 vec2 drift=(vec2(pool.a+ripple.r,ripple.a+pool.r)-vec2(1.))*vec2(.0085,.014)+.00063*sin(p.z*37.+TIME*2.6)*vec2(.54,1.);
 vec2 u=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+(basin?drift:(flecks.ag-.5)*.0011);
 vec3 image_color=texture(image,u).rgb;
 image_color*=image_color;
 float fres=pow(1.-clamp(view.y,.0,1.),2.4);
 vec3 base=code.rgb*code.rgb;
 vec3 glow=vec3(.0);
 float metal=.0;
 if(basin){
  base=vec3(.007,.029,.041)*(.47+pool.r*.54);
  glow=vec3(.006,.026,.032)+daytime*.028;
  glow+=image_color*enabled*vec3(.88,.953,1.04)*(.35+fres*.43);
  ROUGHNESS=.236;
  SPECULAR=.142;
 }else{
  float filigree=abs(sin(11.*fine.g+flecks.r*.265+fine.a*3.34+p.z*1.34+p.x*.31));
  float vein=1.-.14*smoothstep(.75,.97,filigree);
  float rim=max(abs(fract((p.x+.004)*1.25)-.5),abs(fract((p.z+.193)*1.25)-.5));
  base*=vec3(.39,.407,.45)*(.68+fine.r*.32)*vein;
  base*=1.-.23*smoothstep(.489,.499,rim)*(1.-smoothstep(4.,16.,length(CAMERA_POSITION_WORLD-p)));
  glow=base*vec3(.106,.098,.093);
  glow+=vec3(.94,.43,.17)*lamps.g*.066;
  glow+=image_color*enabled*vec3(.98,.93,.91)*(.194+fres*.59);
  glow*=1.-lamps.r*.78;
  ROUGHNESS=.341+.135*fine.g;
  SPECULAR=.26;
  metal=.12;
 }
 ALBEDO=base;METALLIC=metal;EMISSION=glow;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.665));
#endif
}
