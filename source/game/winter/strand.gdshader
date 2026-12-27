shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
varying vec3 pigment;
varying vec3 local;
uniform mat3 drape;
uniform float sway=0.;
uniform float air=0.;
uniform float web_fill=0.;
void vertex(){
 pigment=CUSTOM0.rgb;
 local=VERTEX;
 float d=smoothstep(.02,.415,-local.y);
 VERTEX=mix(VERTEX,drape*VERTEX,smoothstep(.03,.151,-local.y));
 VERTEX.x+=d*(sway+.008*sin(TIME*1.98-local.y*7.+local.x*10.)+.013*air*sin(TIME*3.+local.y*7.5));
 VERTEX.z+=d*.006*sin(TIME*2.49+local.x*4.-local.y*5.);
}
void fragment(){
 vec3 n=NORMAL;
 float rim=pow(1.-clamp(abs(dot(n,VIEW)),.0,1.),2.35);
 float along=local.x+.009*sin(local.y*5.+local.x*22.)+.17*local.z;
 float radial=atan(local.z+.018,local.x+.0001)*.067;
 float key=mix(along,radial,smoothstep(-.02,.12,local.y));
 float strand=1.+(.125*sin(key*1024.)+.081*sin(key*1851.))*(1.-smoothstep(.001,.006,fwidth(key)));
 strand*=.98+.061*sin(key*563.+local.y*2.);

 float glint=pow(clamp(abs(dot(n,normalize(vec3(-.34,.48,.87)))),.0,1.),10.);
 vec3 col=pow(pigment,vec3(2.19))*strand;
 ALBEDO=col*.76;
 EMISSION=col*.49+vec3(.009,.0085,.0083)*glint+vec3(.008,.008,.010)*rim;
 ROUGHNESS=.77;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.57));
 EMISSION=pow(max(EMISSION,vec3(.0)),vec3(.62-.05*web_fill))*(.66+.15*web_fill);
#endif
}
