shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform sampler2D pattern:repeat_enable, filter_linear_mipmap;
uniform sampler2D light_map:repeat_disable, filter_linear_mipmap;
uniform float daytime=0.;
uniform float mirror_y=0.;
varying vec3 p;
varying vec3 norm;
varying vec4 code;
void vertex(){
 p=VERTEX;
 norm=NORMAL;
 code=CUSTOM0;
}
void fragment(){
 if(CAMERA_VISIBLE_LAYERS==8u && p.y<mirror_y+.05)discard;
 vec3 n=normalize(norm);
 vec3 an=abs(n);
 vec2 proj=an.y>.675?p.xz:(an.x>an.z?p.zy:p.xy);
 vec4 grain=texture(pattern,proj*.42);
 vec4 pat=texture(pattern,proj*.085);
 vec4 fine=texture(pattern,proj*2.37);
 vec3 lmp=texture(light_map,p.xz/vec2(128.,192.)+.5).rgb;
 int kind=int(round(code.a*255.));
 vec3 base=code.rgb*code.rgb;
 float interior=(1.-smoothstep(-5.7,-3.88,p.z))*(1.-smoothstep(13.,17.,abs(p.x)))*smoothstep(4.2,4.87,p.y);
 float sun=daytime;
 float night=1.-sun;
 vec3 eye=normalize(CAMERA_POSITION_WORLD-p);
 vec3 ref=reflect(-eye,n);
 float fres=pow(1.-clamp(abs(dot(eye,n)),0.,1.),4.);
 float ao=1.-lmp.r*(.66-.46*smoothstep(.04,2.9,p.y-(lmp.b*7.142857-1.)));
 float rough=.68;
 float metal=.0;
 float grit=.135*(pat.b-.5)+.149*(grain.g-.5)+.19*(fine.a-.5);
 vec3 glow=vec3(0.);
 base*=(1.+grit)*mix(.75,.61,interior);
 if(kind==2) {
  rough=.16;
  metal=.54;
  vec3 sky=mix(vec3(.14,.211,.32),vec3(.59,.735,.85),smoothstep(.055,.76,ref.y));
  sky*=.74+.41*pat.g;
  glow=sky*(.036+sun*.35)*(.48+.67*fres);
  glow+=night*vec3(.028,.043,.076)*smoothstep(.12,.79,ref.y);
  base=mix(base,vec3(.027,.057,.08),.41);
 }else if(kind==4 || kind==5) {
  glow=base*(kind==5?vec3(4.5,4.,2.53):vec3(.84,.8,.75))*(.073+night*.86);
  rough=.22;
  base*=.456;
 }else if(kind==7){
  rough=.33;metal=.67;
 }else if(kind==8){
  vec2 tile=proj*vec2(4.,11.);
  tile.x+=mod(floor(tile.y),2.)*.5;
  vec2 border=abs(fract(tile)-.5);
  base*=1.-.182*smoothstep(.429,.5,max(border.x,border.y))*(1.-smoothstep(15.,41.,length(p-CAMERA_POSITION_WORLD)));
 }else if(kind==3){
  base*=vec3(.78,.96,.78)*(.63+.68*grain.a);rough=.94;
 }else if(kind==13) {
  float paper=.92+.08*sin(59.*p.y)+.083*grain.a;
  glow=vec3(1.,.482,.152)*paper*(2.35+night*1.16);
  base*=.11;rough=.46;
 }else if(kind==14) {
  glow=vec3(1.,.811,.563)*(.49+night*.95);
  base*=.32;
 }else if(kind==15) {
  float vein=texture(pattern,proj*vec2(.253,5.3)).r;
  base=mix(base,vec3(.23,.098,.039),.23)*(.69+.45*vein+.19*grain.g);
  rough=.354;
 }else if(kind==16){
  float corner=smoothstep(.12,.159,fract(p.y*2.374));
  base*=.68+.36*corner;
  rough=.38;
 }else if(kind==17){
  glow=mix(vec3(.052,.103,.187),vec3(.187,.384,.632),sun)*(.82+.36*pat.r);
  rough=.113;metal=.29;
 }else if(kind==18){
  rough=.22;metal=.56;
  glow=vec3(.53,.296,.102)*(.15+.6*night);
 }
 float light_level=lmp.g*(.33+night*.82);
 float ceil_glow=pow(clamp(1.-length((p.xz-vec2(0.,-20.))*vec2(.062,.058)),0.,1.),2.);
 glow+=base*interior*(vec3(.18,.103,.058)*(.74+.26*n.y)+vec3(.36,.477,.62)*(.076+sun*.49)*(.21+ceil_glow));
 glow+=base*vec3(1.,.497,.182)*light_level*(.47+.19*n.y)*(1.-smoothstep(6.2,11.7,p.y));
 glow+=base*night*vec3(.049,.078,.114)*(.5+.38*max(.0,n.z))*(1.-interior);
 if(abs(p.x)<14.3 && p.z>=-3.01 && p.z<1.71 && n.z>.1 && p.y>3.){
  float lx=abs(fract((p.x-.14)*.416)-.5);
  float pool=max(.0,1.-lx*lx*3.1);
  glow+=base*vec3(.72,.37,.187)*night*pool*smoothstep(5.,12.,p.y)*(1.-smoothstep(12.,19.,p.y))*.56;
 }
 ALBEDO=base*ao;
 METALLIC=metal;
 ROUGHNESS=rough;
 EMISSION=glow*ao;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(0.)),vec3(.665));
#endif
}
