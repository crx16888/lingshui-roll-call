shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D sprig:repeat_disable,filter_linear_mipmap;
uniform sampler2D depth_sun:repeat_disable,filter_linear;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap;
#include "res://shaders/hours.gdshaderinc"
varying vec3 tint;
varying vec3 world;
varying float fraction;
varying float shade;
void vertex(){
 tint=COLOR.rgb;
 shade=CUSTOM0.r;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 fraction=VERTEX.y;
 if(UV.x>=0.){
  VERTEX.x+=.009*max(VERTEX.y,0.)*sin(TIME*1.27+world.x*.88+world.y*.81);
  VERTEX.z+=.008*max(VERTEX.y,0.)*sin(TIME*1.03+world.z*.39+world.y);
 }
}
void fragment(){
 vec3 diff=world-CAMERA_POSITION_WORLD;
 float d=length(diff);
 if(d>108.)discard;
 vec2 uv=(world.xz+(world.y+14.41)*vec2(1.08,-.73))/2304.+.5;
 vec3 pixel=texture(depth_sun,uv).rgb;
 float z=dot(pixel.xy,vec2(256.,1.))*255./280.;
 float visibility=1.-smoothstep(.21,1.8,z-world.y-14.);
 vec3 base;
 if(UV.x<0.){
  vec4 grit=texture(detail,vec2(world.x+world.z,world.y*.34)*2.3);
  base=vec3(.092,.057,.034)*(.7+.72*grit.g)*(.52+.4*visibility);
  if(world.y<17.43 && world.z>66.2 && world.z<177.8 && abs(world.x-.110354*world.z+111.841)<5.9){
   float lime=(1.-smoothstep(17.11,17.18,world.y+grit.b*.068))*smoothstep(15.96,16.07,world.y);
   base=mix(base,vec3(.543,.558,.501)*(.43+.62*grit.b)*(.55+.67*visibility),lime*.94);
  }
 }else{
  float leaf=texture(sprig,UV).r;
  if(leaf<.235)discard;
  vec4 scatter=texture(detail,world.xy*vec2(.499,.43)+world.zy*.26);
  float tone=smoothstep(.23,.731,scatter.g*.53+scatter.r*.22+.25*scatter.a);
  float lum=(.54+.38*shade+.62*leaf)*(.52+.88*tone);
  base=tint*lum*(.52+.38*fraction)*vec3(.82,.98,.86);
  base*=.39+.81*visibility;
  base*=mix(vec3(.84,.79,.61),vec3(1.43,1.014,.84),smoothstep(.23,.91,tone));
  base+=tint*vec3(.28,.13,.015)*smoothstep(.35,.75,leaf)*visibility;
  base+=vec3(.025,.052,.031)*visibility*fraction;
 }
 vec3 eye=-diff/max(.01,d);
 float glow=max(.0,dot(-eye,normalize(vec3(-.57,.159,-.78))));
 float shift=twilight.x+twilight.y;
 vec3 light=vec3(1.-shift);
 if(shift>.00001){
  vec3 bounce=path_light(world)*(.15+(1.-smoothstep(.06,1.,fraction))*.76);
  light+=(vec3(1.16,.453,.231)+vec3(1.83,.72,.14)*pow(glow,6.)*visibility*shade+bounce*.47)*twilight.x;
  light+=(vec3(.108,.16,.262)+bounce*1.46)*twilight.y;
 }
 if(d<24. && hand_lamp+discharge>.00001)light+=vec3(1.11,1.62,1.92)*handlight(world,INV_VIEW_MATRIX[2].xyz,eye,d);
 vec3 haze=mix(vec3(.415,.61,.69),vec3(.547,.24,.119),twilight.x);
 haze=mix(haze,vec3(.043,.082,.154),twilight.y);
 ALBEDO=mix(base*light,haze,.062*smoothstep(15.,114.,d));
 ALBEDO+=vec3(.426,.189,.075)*twilight.x*pow(glow,9.)*(.9-exp(-.033*d)*.9);

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
