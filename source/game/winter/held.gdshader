shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
uniform sampler2D weave : repeat_enable, filter_linear_mipmap;
uniform float level = 1.;
varying vec3 local;
varying vec4 cloth;

void vertex(){
 local=VERTEX;
 cloth=CUSTOM0;
 if(round(CUSTOM0.a*255.)==2.&&abs(VERTEX.y-.017)<.009){
  float wave=VERTEX.x*630.;
  VERTEX.y=.017+(VERTEX.y-.017)*(.68+.3*sin(TIME*9.28+wave)+.23*level);
 }
}

void fragment(){
 int mat=int(round(cloth.a*255.));
 vec3 c=pow(cloth.rgb,vec3(2.14));
 vec2 q=local.xy+local.z*vec2(.306,.433);
 vec3 n=normalize(NORMAL);
 float tilt=dot(VIEW,n);
 if(tilt<0.) n=-n;
 vec4 wr=texture(weave,q*7.6);
 vec4 grain=texture(weave,q*38.);
 float pores=(wr.g-.48)*.11+(grain.a-.51)*.23+(grain.r-.49)*.42;
 vec3 keylight=normalize(vec3(-.536,.924,.47));
 float diff=.5+.5*dot(n,keylight);
 float edge=pow(clamp(1.-abs(tilt),0.,1.),2.6);
 vec3 halfdir=normalize(VIEW+keylight);
 float spec=clamp(dot(n,halfdir),0.,1.);
 vec3 glint=vec3(.025)*pow(spec,22.);
 if(mat==1){
  glint=(.16*pow(spec,18.)+.46*pow(spec,118.)+.038*edge)*vec3(1.,.91,.78);
  pores*=.41;
 }else if(mat==3||mat==4){
  vec2 p=q*vec2(473.,631.);
  float thread=sin(p.y*6.28)*cos(p.x*6.28);
  float weight=1.-smoothstep(.16,.65,max(fwidth(p.x),fwidth(p.y)));
  c*=.92+thread*weight*.14;
  pores*=1.16;
  glint=vec3(.027,.044,.061)*(edge+.42*pow(spec,18.));
 }else if(mat==5){
  pores=1.9*pores+(wr.r-.51)*.34;
  glint=vec3(.034,.023,.012)*pow(spec,15.);
 }else if(mat==6){
  pores=pores*1.56+(.42-grain.g)*.31;
  glint=vec3(.228,.159,.063)*pow(spec,17.)*(grain.r+.28);
 }else if(mat==7){
  c*=.73;
  pores*=.42;
  glint=vec3(.0);
 }
 vec3 out_col=(c*(1.+pores))*(mix(vec3(.20,.27,.47),vec3(1.24,1.076,.862),diff)+edge*vec3(.258,.393,.546))+glint;
 if(mat==2) out_col=c*(1.46+level*1.45);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(out_col,vec3(0.)),vec3(.52));
#else
 ALBEDO=out_col;
#endif
}
