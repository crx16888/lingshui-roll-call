shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap,specular_disabled;
varying vec3 hue;
varying float vein;
void vertex(){
 vec4 seed=INSTANCE_CUSTOM;
 vec3 v=VERTEX;
 float ang=seed.x*47.;
 vec3 t=mix(vec3(.85,.204,.013),vec3(1.,.67,.026),seed.g);
 if(seed.a>.5){
  float phase=TIME*(.64+seed.b*1.17)+seed.g*28.;
  float a=fract(seed.x+TIME*(.052+.064*seed.b));
  float amplitude=smoothstep(.0,.074,a)*(1.-smoothstep(.94,1.,a));
  vec3 offset=vec3(1.1*sin(phase)+.41*cos(phase*.43), (1.-a)*6.5, .72*cos(phase*.91));
  float tip=sin(phase*1.36)*1.8;
  v.yz=mat2(vec2(cos(tip),sin(tip)),vec2(-sin(tip),cos(tip)))*v.yz;
  ang+=phase*2.;
  v*=amplitude;
  v.xz=mat2(vec2(cos(ang),sin(ang)),vec2(-sin(ang),cos(ang)))*v.xz;
  v+=offset;
  t*=.83+.28*cos(tip);
 }else{
  v.xz=mat2(vec2(cos(ang),sin(ang)),vec2(-sin(ang),cos(ang)))*v.xz;
  t*=.48+seed.z*.52;
 }
 VERTEX=v;
 hue=t;
 vein=UV.x;
}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 ALBEDO=hue*(.91+.13*smoothstep(.63,.9,abs(sin(vein*29.))));
 EMISSION=hue*.117;
 ROUGHNESS=.8;
}
