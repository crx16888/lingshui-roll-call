shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pattern : filter_linear_mipmap,repeat_enable;
uniform bool is_weapon=false;
uniform bool is_creature=false;
uniform bool leaves=false;
uniform float hit=0.;
uniform float tone=.5;
uniform float calling=.0;
uniform float fade=0.;
uniform float heat=0.;
uniform float lamp=0.;
uniform int signal_state=0;
uniform float activity=0.;
varying vec4 clr;
varying vec3 local_pos;
varying vec3 world_pos;
void vertex() {
 clr=CUSTOM0;
 if(leaves)clr.rgb*=COLOR.rgb;
 local_pos=VERTEX;
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(is_weapon) {
  vec4 vpos=MODELVIEW_MATRIX * vec4(VERTEX,1.);
  vec4 clip=PROJECTION_MATRIX*vpos;
  clip.xy*=1.53/abs(PROJECTION_MATRIX[1][1]);
  POSITION=clip;
 }else{
  POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 }
}
void fragment(){
 int mat=int(round(clr.a*255.));
 vec3 base=pow(clr.rgb,vec3(2.1));
 vec3 p=local_pos*(is_weapon?17.5:1.8);
 vec2 texcoord=p.xy+p.z*vec2(.712,.61);
 vec4 noise=texture(pattern,texcoord*.25);
 vec4 fine=texture(pattern,texcoord*1.47);
 if(fade>.001 && noise.r<fade) discard;
 float grunge=(fine.g-.5)*.26+(noise.a-.5)*.43+(noise.b-.5)*.23;
 float fresnel=pow(max(0.,1.-abs(dot(NORMAL,VIEW))),3.2);
 float rough=.57;
 float metal=.03;
 vec3 glow=vec3(0.);
 if(mat==1) {rough=.30+grunge*.32;metal=.48;base*=1.+grunge*.63;}
 if(mat==2||mat==3) {glow=base*(mat==2?2.35:3.7);rough=.19;}
 // The four radio states share geometry but have distinct lamp and oscilloscope response.
 if (signal_state>0) {
  if(mat==2||mat==3){
   float beat=sin(TIME*4.1)*.18+1.;
   bool scope=(local_pos.y>.71 && local_pos.y<1.06 && abs(local_pos.z)>.28);
   float sample_wave=sin(local_pos.x*51.+TIME*3.)*sin(local_pos.x*90.-TIME*5.);
   float level=signal_state==1?.14:(signal_state==3?.74:1.86*beat);
   if(scope) {
    float amplitude=.058+.045*sample_wave+(.083+.04*sample_wave)*activity;
    level*=.08+.96*(1.-smoothstep(amplitude-.013,amplitude+.01,abs(local_pos.y-.88)));
   }
   vec3 hue=signal_state==1?vec3(.24,.45,.56):(signal_state==2?vec3(1.,.265,.046):vec3(.026,1.,.66));
   base=hue*.09;
   glow=hue*level*(1.+activity*1.54);
  } else if (base.r>.36 && base.g<.24 && mat==0) {
   if (signal_state==1)base=vec3(.068,.081,.094);
   else if(signal_state>2)base=vec3(.017,.314,.28);
  }
 }
 if(mat==4){
  base*=.88+grunge*.8;rough=.85;
  if(is_weapon){float stitch=step(.44,fract((p.y+p.x)*104.));base*=.92+.15*stitch;}
 }
 if(mat==5){
  base*=.87+grunge;
  float injury=smoothstep(.61,.72,noise.r*.58+fine.a*.42);
  base=mix(base,vec3(.103,.016,.009),injury*.86);
  rough=.42+grunge*.38;
 }
 if(is_creature){
  float top=clamp(world_pos.y*.33+.62,.55,1.);
  base*=top;
  if(mat==4) {
   float ch=dot(base,vec3(.32,.55,.13));
   vec3 cold=mix(vec3(.73,.84,.85),vec3(.62,.74,1.11),tone);
   base=mix(base,cold*ch,smoothstep(.3,.91,tone)*.59);
   base*=.68+.72*tone;
   float stain=smoothstep(.49,.685,noise.r*.74+fine.g*.26);
   base=mix(base,base*vec3(.62,.22,.12),stain*.84);
  }
  if(mat==2||mat==3)glow*=.76+calling*4.3;
  if(mat==6)rough=.36;
  glow+=base*.145+vec3(.036,.069,.086)*fresnel;
  glow+=vec3(1.23,.31,.10)*hit;
  if(fade>.01)glow+=vec3(1.,.25,.07)*(1.-smoothstep(fade,fade+.05,noise.r));
 } else if(is_weapon) {
  float rim=pow(clamp(dot(NORMAL,normalize(vec3(-.46,1.,.27))),0.,1.),2.);
  float warm=pow(clamp(dot(NORMAL,normalize(vec3(1.,.44,-.42))),0.,1.),2.);
  glow+=base*vec3(.59,.7,.93)*(.54+rim*1.28);
  glow+=(.46+rim)*vec3(.074,.141,.213)*fresnel;
  glow+=vec3(.078,.096,.123)*rim*(mat==1?.91:.31)+vec3(.25,.095,.036)*warm*.53;
  glow+=vec3(1.,.4,.072)*heat*max(.15,-NORMAL.z+.28);
 } else {
  base*=1.+grunge;
  glow+=base*(lamp+.054);
 }
 ALBEDO=base;
 EMISSION=glow;
 METALLIC=metal;
 ROUGHNESS=clamp(rough,.12,.96);

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.665));
#endif
}
