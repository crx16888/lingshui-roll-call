shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#include "res://shaders/rain_rings.gdshaderinc"
uniform sampler2D pattern : repeat_enable,filter_linear_mipmap;
uniform sampler2D light_map : repeat_disable,filter_linear_mipmap;
uniform sampler2D facades : repeat_disable,filter_linear_mipmap;
uniform float daytime=0.;
uniform float wet=1.0;
uniform float pulse=0.;
varying vec3 world;
varying vec3 norm;
varying vec4 verts;
void vertex(){
 verts=CUSTOM0;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 n=normalize(norm);
 vec3 an=abs(n);
 bool up=an.y>.78;
 int k=int(round(verts.a*255.));
 vec3 base=verts.rgb*verts.rgb;
 vec2 proj=up?world.xz:(an.x>an.z?world.zy:world.xy);
 vec4 grain=texture(pattern,proj*.27);
 vec4 weather=texture(pattern,proj*.042);
 vec3 lmp=texture(light_map,world.xz/vec2(128.,192.)+.5).rgb;
 float ao=1.-.82*lmp.r*(1.-smoothstep(.08,3.,world.y));
 float damp=.0;
 float rough=.74;
 float metal=.0;
 float envlight=0.;
 vec3 glow=vec3(0.);
 float grit=(grain.b-.5)*.27+(grain.g-.5)*.22+(weather.a-.5)*.24;
 base*=1.+grit;
 if(k==2) {
  rough=.175;
  metal=.4;
  base+=vec3(.025,.046,.07)*(1.+n.y);
  glow=base*.085;
 } else if(k==4||k==5) {
  float line=step(.88,fract(world.y*3.67));
  float br=k==5?3.8:.84+weather.g*.15-.13*line;
  glow=base*br*(1.-daytime*.97)*(1.-pulse*step(.0,n.z));
  base*=.4;
  rough=.21;
 } else if(k==7){
  rough=.31;metal=.54;
 } else if(k==8) {
  vec2 tile=proj*vec2(3.5,10.);
  tile.x+=.5*floor(mod(tile.y,2.));
  float mortar=min(fract(tile.x)*2.,fract(tile.y));
  base*=.88+.31*smoothstep(.04,.085,mortar);
 } else if(k==3){
  base*=vec3(.71,.81,.8)*(.72+grain.a*.6);rough=.95;
 } else if(up&&world.y<1.54&&world.y>-.62){
  float film=smoothstep(.455,.64,weather.r*.58+weather.a*.27+grain.r*.15+.03);
  damp=wet*film;
  rough=mix(.67,.29+grain.b*.075,damp);
  base*=mix(.85,.24,damp);
  if(k==6){base*=.42;}
  metal=.27*damp;
  vec3 g=vec3(grain.g-.5,0.,grain.b-.5);
  vec3 rip=rain_ring(world.xz,distance(CAMERA_POSITION_WORLD,world),TIME)*damp;
  NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(g*mix(.14,.026,damp)+vec3(rip.x,0.,rip.y)*.16));
  glow+=rip.z*vec3(.137,.149,.175);
  envlight=1.;
  vec3 dir=normalize(world-CAMERA_POSITION_WORLD);
  dir.y=abs(dir.y);
  vec2 wall=vec2(dir.x>0.?57.:-57.,dir.z>0.?80.:-66.);
  vec2 travel=(wall-world.xz)/(dir.xz+vec2(.0001));
  bool end=travel.y<travel.x;
  float face_id=end?(dir.z>0.?1.:0.):(dir.x>0.?3.:2.);
  float raylen=max(.01,min(travel.x,travel.y));
  vec3 hit=world+raylen*dir;
  vec2 drift=vec2(grain.g-.5,grain.b-.5)*(.24+.019*raylen)+vec2(.04,.19)*sin(world.z*23.+TIME*1.1+grain.r*6.);
  vec2 facepos=vec2(end?hit.x:hit.z,hit.y)+drift+rip.xy*2.8;
  vec2 samplepos=vec2(facepos.x/204.8+.5,(clamp(facepos.y/38.4,.001,.998)+face_id)*.25);
  vec4 refl=textureLod(facades,samplepos,1.25+1.2*(1.-damp));
  float vis=refl.a*(1.-smoothstep(25.,38.,facepos.y))*(1.-smoothstep(82.,100.,abs(facepos.x)));
  float fres=pow(clamp(1.-dir.y,0.,1.),1.7);
  glow+=refl.rgb*refl.rgb*vis*damp*fres*1.76;
  metal*=1.-vis;
  rough+=.24*vis*damp;
  base*=1.-.51*damp*vis;

 }else{
  base*=.95+.075*sin(world.y*.75)-(1.-smoothstep(.1,2.2,world.y))*.18;
 }
 float lamp=lmp.g*(1.-daytime*.98);
 glow+=lamp*base*vec3(1.,.46,.14)*(.36+envlight*.41)*(1.-smoothstep(.0,6.,world.y));
 glow+=lamp*vec3(.76,.31,.09)*.3*damp;
 ALBEDO=base*ao;
 ROUGHNESS=rough;
 METALLIC=metal;
 EMISSION=glow*ao;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.665));
#endif
}
