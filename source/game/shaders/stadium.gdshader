shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform sampler2D pattern : repeat_enable,filter_linear_mipmap;
uniform sampler2D light_map : repeat_disable,filter_linear_mipmap;
uniform sampler2D facades;
uniform float daytime=0.;
uniform float pulse=0.;
uniform float wet=0.;
varying vec3 world;
varying vec3 norm;
varying vec4 verts;
void vertex(){
 verts=CUSTOM0;
 world=VERTEX;
 norm=NORMAL;
}
void fragment(){
 vec3 n=normalize(norm);
 int k=int(round(verts.a*255.));
 vec3 base=verts.rgb*verts.rgb;
 vec3 a=abs(n);
 vec2 xy=a.y>.728?world.xz:(a.x>a.z?world.zy:world.xy);
 vec4 fx=texture(pattern,xy*.218);
 vec4 hi=texture(pattern,xy*1.94);
 vec3 bake=texture(light_map,world.xz/vec2(128.,192.)+.5).rgb;
 float ao=1.-.8*bake.r*(1.-smoothstep(.08,2.56,world.y));
 float grit=.82+.11*hi.g+.23*fx.a;
 float rough=.71;
 float metal=.025;
 vec3 glow=vec3(.0);
 vec3 view=normalize(CAMERA_POSITION_WORLD-world);
 float f=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 if(k==2) {
  rough=.21;metal=.46;
  base*=.48;glow=vec3(.012,.029,.072)*(.33+f);
 } else if(k==4||k==5) {
  glow=base*(k==5?3.6:.81)*(1.-daytime*.97);
  base*=.45;rough=.18;
 } else if(k==7) {
  rough=.28;metal=.41;
 } else if(k==12) {
  vec4 fiber=texture(pattern,xy*vec2(4.35,1.82));
  rough=.84;
  base*=.72+.34*fx.b+.24*fiber.g;
  base+=vec3(.028,.045,.015)*f;
  NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(hi.b-.5,.0,fiber.a-.5)*.37);
 } else if(k==13) {
  float rubber=.92+.22*(hi.a-.5)+.36*(fx.a-.5);
  base*=rubber;rough=.64+.12*hi.b;
  NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(hi.b-.5,.0,hi.a-.5)*.25);
 } else if(k==14) {
  rough=.35;
  base*=.77+(.42*fx.g);
 } else if(k==15){
  base*=.67+.43*hi.g;
  rough=.51;
 } else if(k==16){
  rough=.29;
 }
 base*=grit;
 vec3 extent=world-vec3(sign(world.x)*51.,23.45,sign(world.z)*65.);
 vec3 dir=normalize(-extent);
 float wash=(.29+.77*bake.g)*(.38+.69*max(dot(n,dir),0.));
 if(abs(world.x)<68. && abs(world.z)<105.){
  glow+=base*vec3(.47,.65,.91)*wash*(1.-daytime);
  float beam=max(.0,dot(reflect(-view,vec3(.0,1.,.0)),dir));
  glow+=vec3(.124,.195,.29)*pow(beam,37.)*(1.-daytime)*a.y*(k==12?.25:.91);
 }
 ROUGHNESS=rough;
 METALLIC=metal;
 ALBEDO=base*ao;
 EMISSION=glow*ao;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.665));
#endif
}
