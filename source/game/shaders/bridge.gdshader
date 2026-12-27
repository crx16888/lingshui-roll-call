shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform sampler2D pattern:repeat_enable,filter_linear_mipmap;
uniform sampler2D light_map:repeat_disable,filter_linear_mipmap;
uniform sampler2D facades;
uniform float wet=1.0;
uniform float daytime=0.;
uniform float pulse=0.;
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
 vec3 an=abs(n);
 bool up=an.y>.77;
 int k=int(round(verts.a*255.));
 vec3 base=verts.rgb*verts.rgb;
 vec2 uv=up?world.xz:(an.x>an.z?world.zy:world.xy);
 vec4 a=texture(pattern,uv*.58);
 vec4 b=texture(pattern,uv*.106);
 vec4 c=texture(pattern,uv*.028);
 vec3 bake=texture(light_map,world.xz/vec2(128.,192.)+.5).rgb;
 float ao=1.-.77*bake.r*(1.-smoothstep(.24,.87,world.y));
 vec3 view=normalize(CAMERA_POSITION_WORLD-world);
 vec3 sun=normalize(vec3(-.176,.131,-.97));
 float grit=(a.b-.5)*.36+(a.g-.5)*.31+(b.a-.5)*.16;
 float rough=.69;
 float metal=.04;
 vec3 glow=vec3(0.);
 base*=1.+grit;
 if(k==10){
  vec4 rip=texture(pattern,world.xz*.056+vec2(.002,.008)*TIME);
  vec4 rip2=texture(pattern,world.xz*.097-vec2(.006,.012)*TIME);
  vec3 wk=vec3(rip.a-.5,0.,rip2.b-.5);
  NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*wk*.17);
  float gleam=pow(max(.0,dot(reflect(-view,normalize(vec3(0.,1.,0.)+wk*.18)),sun)),98.);
  base*=.46+.27*rip.a;
  rough=.14;
  metal=.36;
  glow+=vec3(1.,.63,.193)*gleam*1.91;
 } else if(k==9){
  // Vermilion arch girders
  rough=.31+grit*.14;metal=.24;
  base*=.83+.17*c.a;
  glow=base*vec3(.46,.33,.27)*(.72+.43*b.g);
 } else if(k==2){
  base+=vec3(.036,.072,.105);
  metal=.49;rough=.17;
 } else if(k==4||k==5) {
  glow=base*(k==5?4.:.45)*(1.-.98*daytime);
  rough=.28;metal=.16;
 } else if(k==7) {
  rough=.3;metal=.52;
 } else if(k==3){
  base*=.76+.26*b.r;
  rough=.92;
 } else if(up && world.y<1.4 && world.y>-.74 && abs(world.x)<10.) {
  float film=wet*smoothstep(.466,.639,c.r*.61+b.a*.26+a.r*.13);
  float stripe=(k==11)?1.:0.;
  if(k!=11)base*=.68+.43*a.a;
  base*=mix(.93,.43,film);
  vec3 wave=vec3(a.g-.5,0.,a.b-.5);
  NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*wave*mix(.28,.058,film));
  float fres=pow(max(.0,1.-abs(view.y)),2.);
  rough=mix(.73,.28,film);
  metal=mix(.09,.41,film);
  // Reflected arch silhouette from the local ray's intersection with either truss plane.
  vec3 r=reflect(-view,normalize(vec3(0.,1.,0.)+wave*.047));
  float dist=((r.x>0.?8.37:-8.37)-world.x)/(r.x+.0001);
  vec2 beam=world.zy+r.zy*dist;
  float z=beam.x;
  float h=16.84-.0171*z*z;
  float arch=(1.-smoothstep(.37,.64,abs(beam.y-h)))*(1.-smoothstep(32.,33.,abs(z)))*step(.0,dist);
  float spec=pow(max(.0,dot(r,sun)),38.);
  glow+=vec3(1.,.466,.14)*spec*(.22+film*1.6)*(.91-.7*daytime);
  glow+=vec3(.47,.047,.012)*arch*film*fres;
  glow+=vec3(1.,.54,.16)*bake.g*(1.-daytime)*(.06+film*.19);
  glow+=base*stripe*.18;
 }
 ALBEDO=base*ao;
 EMISSION=glow*ao;
 ROUGHNESS=rough;
 METALLIC=metal;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.665));
#endif
}
