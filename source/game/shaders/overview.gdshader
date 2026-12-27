shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D detail : repeat_enable,filter_linear_mipmap;
uniform sampler2D leafmask: repeat_enable,filter_linear_mipmap;
uniform sampler2D shore : repeat_disable,filter_linear_mipmap;
uniform sampler2D depth_sun: repeat_disable,filter_linear;
#include "res://shaders/roam_vegetation.gdshaderinc"
#include "res://shaders/hours.gdshaderinc"
varying vec3 normal_object;
varying vec3 p;
varying vec4 color_code;
void vertex(){
 p=VERTEX;
 color_code=CUSTOM0;
 normal_object=(CUSTOM1.xyz*255.-127.)/127.;
}
void fragment(){
 vec3 normal=normalize(normal_object);
 int group=int(round(color_code.a*255.));
 vec3 diff=CAMERA_POSITION_WORLD-p;
 float distance_to_point=length(diff);
 if((group==6||group==7)&&distance_to_point<105.)discard;
 vec3 eye=diff/distance_to_point;
 vec3 light=normalize(vec3(-1.08,1.,.73));
 vec2 suv=(p.xz+normal.xz*.12+(p.y+14.+.41)*vec2(1.08,-.73))/2304.+.5;
 vec3 pixel=texture(depth_sun,suv).rgb;
 float z=dot(pixel.xy,vec2(256.,1.))*255./280.;
 float shadow=1.-smoothstep(.23,.98,z-p.y-14.);
 float up=clamp(normal.y,.0,1.);
 float col_a=texture(depth_sun,p.xz/2304.+.5).b;
 float ao=1.-col_a*.54;
 float nl=max(.0,dot(light,normal));
 vec3 diffuse=vec3(.23,.301,.392)*(.72+.36*up)+vec3(1.1,.839,.523)*nl*shadow;
 vec3 base=color_code.rgb*color_code.rgb;
 vec2 uv=abs(normal.y)>.61?p.xz:abs(normal.x)>abs(normal.z)?p.zy:p.xy;
 vec4 grain=texture(detail,uv*.044);
 vec4 pat=texture(detail,p.xz*.00738);
 base*=.88+.24*grain.g;
 float near_detail=1.-smoothstep(360.,850.,distance_to_point);
 vec3 emit=vec3(.0);
 if(group==6) {
  base=foliage_material(base,uv,p,distance_to_point,grain,pat);
  diffuse+=vec3(.053,.093,.029);
 } else if(group==7) {
  base*=.54+.71*texture(detail,uv*vec2(3.7,.32)).a;
 } else if(group==1) {
  vec3 ref=reflect(-eye,normal);
  float v=clamp(dot(ref,light),0.,1.);
  base*=.53;
  emit=vec3(.093,.146,.18)*(.28+ref.y*.51+.35*pat.r);
  emit+=vec3(1.,.72,.46)*(pow(v,82.)*.95+pow(v,8.)*.19)*shadow;
 }else if(group==2) {
  base*=.78+.32*grain.r;
 }else if(group==3){
  float n=pat.r*.54+grain.a*.34+pat.b*.12;
  base=mix(base,base*vec3(1.32,1.04,.83),smoothstep(.45,.68,n))*(.7+n*.48);
  if(p.y>48. && normal.y>.44)base*=.74+.46*grain.g;
  diffuse+=vec3(.061,.074,.014)*up;
 }else if(group==4) {
  vec2 sc=vec2(.059,.287);
  vec4 ripple=texture(detail,p.xz*sc+TIME*vec2(.007,.031));
  vec4 secondary=texture(detail,p.zx*sc*1.38-TIME*vec2(.005,.016));
  vec3 n=normalize(vec3((ripple.a-.5)*.134,1.,(secondary.r-.5)*.127));
  vec3 ref=reflect(-eye,n);
  ref.y=max(.017,ref.y);
  float spec=pow(max(.0,dot(ref,light)),71.);
  float fres=pow(max(.0,1.-abs(eye.y)),3.);
  vec3 sky=mix(vec3(.57,.681,.74),vec3(.111,.333,.68),smoothstep(.03,.74,ref.y));
  vec3 lake=mix(vec3(.019,.126,.133),sky,.09+.51*fres);
  if(p.x>-263. && p.x<58. && p.z>-309. && p.z<130. && distance_to_point<287.){
   vec4 mirrored=vec4(0.);
   for(int i=0;i<27;i++) {
    float travel=2.+float(i)*.9+float(i*i)*.35;
    vec3 pt=p+ref*travel;
    vec2 grid=(pt.xz+vec2(375.,385.))*(1./512.);
    if (any(greaterThan(grid,vec2(.996))) || any(lessThan(grid,vec2(.004))))break;
    vec4 bank=textureLod(shore,grid,min(1.46,.2+travel*.006));
    float dh=bank.a*85.-pt.y;
    if(dh>.64 && pt.y>p.y+.16) {
     mirrored=vec4(bank.rgb*bank.rgb,(1.-smoothstep(152.,242.,travel))*smoothstep(.43,2.48,dh));
     break;
    }
   }
   lake=mix(lake,mirrored.rgb*vec3(.34,.58,.68)+vec3(.021,.046,.059),mirrored.a*(.49+.32*fres));
  }
  base=vec3(.0);
  emit=lake+vec3(.87,.61,.38)*spec*1.13;
 }else if(group==5){
  float v=max(.0,dot(reflect(-eye,normal),light));
  emit=vec3(.97,.61,.25)*pow(v,41.)*shadow*.78;
 }else{
  base*=.974+.053*grain.a;
  if(abs(normal.y)<.05)base*=.97+.047*fract(p.y*.28);
 }
 if (distance_to_point<58.) {
  vec4 micro=texture(detail,uv*.77);
  vec4 fine=texture(detail,uv*2.73);
  float closeup=1.-smoothstep(17.,58.,distance_to_point);
  base*=1.+closeup*(.19*(micro.b-.5)+.24*(fine.g-.5)+.16*(micro.a-.5));
 }
 // Ginkgo lane. The carpet follows the local tangent of the original asphalt strip.
 if(p.y>15.844 && p.y<16.08 && p.z>66.67 && p.z<177.4 && normal.y>.72 && distance_to_point<117.){
  float crosswalk=p.x-.110354*p.z+111.841;
  if(abs(crosswalk)<6.7) {
   vec2 s=vec2(crosswalk,p.z+.11*p.x);
   vec3 leaves=texture(leafmask,s*.25).rgb;
   vec3 more=texture(leafmask,s.yx*.238+vec2(.361,.847)).rgb;
   float dapple=texture(detail,s*vec2(.087,.061)).a;
   float sweep=sin(s.y*.763+2.4*grain.a);
   float rain=clamp(.43+.43*dapple+.31*sweep*.5+.4*(smoothstep(1.54,2.82,abs(crosswalk))-.5),.23,1.);
   float lane=1.-smoothstep(2.74,3.23,abs(crosswalk));
   float fade=smoothstep(66.7,71.,p.z)*(1.-smoothstep(172.5,177.4,p.z));
   float litter=(leaves.r+more.r*(1.-leaves.r)*.88)*rain*fade*(.25+.75*lane)*(1.-smoothstep(48.,116.,distance_to_point));
   vec3 blade=mix(vec3(.562,.227,.021),vec3(.987,.721,.081),clamp(leaves.b+.45*more.b,.0,1.))*(.5+.44*leaves.g+.3*more.g);
   base=mix(base,blade,litter*.85);
   emit+=litter*blade*.029;
  }
 }
 float orange=twilight.x;
 float evening=twilight.y;
 float shift=orange+evening;
 vec3 golden=normalize(vec3(-.57,.159,-.78));
 float gold_facing=max(.0,dot(normal,golden));
 vec3 red=vec3(.137,.166,.262)*(.79+.29*up)
   +vec3(1.96,.686,.216)*gold_facing*mix(.14,1.,shadow);
 vec3 cool=vec3(.054,.087,.156)*(.79+.38*up)
   +vec3(.072,.12,.219)*max(.0,dot(normal,normalize(vec3(.387,.431,-.88))))*(.32+.68*shadow);
 diffuse=diffuse*(1.-shift)+red*orange+cool*evening;
 if(shift>.00001){
  vec3 lights=path_light(p)*(.52*orange+evening);
  emit*=vec3(1.-shift)+vec3(1.04,.577,.42)*orange+vec3(.117,.219,.39)*evening;
  if(group==1){
   float refl=max(.0,dot(reflect(-eye,normal),golden));
   emit+=vec3(1.,.35,.076)*pow(refl,35.)*orange;
   emit+=after_dark(p,normal,eye,distance_to_point)*(.384*orange+.952*evening);
  }else if(group==4){
   vec3 mirror=reflect(-eye,normalize(vec3((grain.r-.5)*.28,1.,(grain.g-.5)*.17)));
   emit+=vec3(1.23,.578,.26)*pow(max(.0,dot(mirror,golden)),64.)*orange;
   emit+=lights*vec3(.32,.39,.52);
  }else{
   diffuse+=lights*(.37+.866*up);
   if(group==2){
    float sheen=pow(max(.0,dot(reflect(-eye,normal),golden)),56.);
    emit+=orange*vec3(.437,.182,.059)*sheen*shadow;
    emit+=lights*(.071+.12*pat.g)*(.46+.74*grain.r);
   }
  }
 }
 if(distance_to_point<24. && hand_lamp+discharge>.00001){
  float shaft=handlight(p,INV_VIEW_MATRIX[2].xyz,eye,distance_to_point);
  diffuse+=vec3(.88,.94,1.14)*shaft*(.4+.6*max(.0,dot(eye,normal)));
 }
 vec3 c=base*diffuse*ao+emit;
 float altitude=smoothstep(85.,460.,CAMERA_POSITION_WORLD.y);
 float fog_depth=max(0.,distance_to_point-100.-altitude*720.);
 float haze=1.-exp(-fog_depth*mix(.00055,.00027,altitude)*(1.+.92*shift));
 float skyhot=pow(max(.0,dot(-eye,light)),4.);
 vec3 horizon=mix(vec3(.42,.58,.714),vec3(.86,.69,.48),skyhot);
 float facing=max(.0,dot(-eye,golden));
 vec3 night_color=mix(vec3(.024,.056,.106),vec3(.115,.101,.18),pow(max(0.,dot(-eye,normalize(vec3(.32,.3,-.896)))),7.));
 horizon=horizon*(1.-shift)+mix(vec3(.347,.278,.305),vec3(.928,.424,.166),pow(facing,5.))*orange+night_color*evening;
 c=mix(c,horizon,haze);
 c+=vec3(.426,.189,.075)*orange*pow(facing,9.)*(.9-exp(-.033*distance_to_point)*.9);
 c=mix(c,horizon,smoothstep(1510.+altitude*640.,2430.+altitude*840.,distance_to_point));
 ALBEDO=c;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
