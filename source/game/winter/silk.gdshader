shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
uniform float pulse;
varying vec3 pigment;
varying vec3 at;
void vertex(){
 pigment=CUSTOM0.rgb;
 at=VERTEX;
 float chest=smoothstep(.89,1.36,VERTEX.y);
 VERTEX.y+=chest*.0023*pulse;
 VERTEX.z-=chest*(1.-smoothstep(1.31,1.425,VERTEX.y))*.0024*pulse;
 VERTEX.x+=.0043*sin(3.3*VERTEX.y+1.82*TIME)*smoothstep(.01,.25,VERTEX.y)*(1.-smoothstep(.26,.84,VERTEX.y));
}
void fragment(){
 float skin=smoothstep(.06,.195,pigment.r-pigment.b)*smoothstep(.056,.123,pigment.r-pigment.g);
 float zone=smoothstep(1.26,1.393,at.y)*(1.-smoothstep(.057,.135,abs(at.x)));
 float exposed=max(zone,skin*(smoothstep(1.07,1.27,at.y)+.82*(1.-smoothstep(.11,.19,at.y))));
 float warm=max(exposed,.65*skin);
 vec3 fabric=pow(max(pigment,vec3(.001)),vec3(2.2));
 vec3 c=mix(fabric,vec3(.647,.353,.243)*(.44+.79*pigment.r),warm*.79);
 float link=smoothstep(1.344,1.4,at.y)*(1.-smoothstep(.051,.121,length(at.xz-vec2(0.,.018))));
 c=mix(c,vec3(.457,.240,.157),link);
 ALBEDO=c*mix(1.,.743,warm);
 EMISSION=c*(.245*warm+.031);
 ROUGHNESS=.771;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 vec3 linear=pow(c,vec3(.441));
 ALBEDO=linear*mix(.814,.478,warm);
 EMISSION=linear*mix(vec3(.27),vec3(.679,.691,.702),warm);
#endif
}
