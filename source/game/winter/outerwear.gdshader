shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pattern : filter_linear_mipmap,repeat_enable;
varying vec4 clr;
varying vec3 pos;
void vertex(){
 clr=CUSTOM0;
 pos=VERTEX;
}
void fragment(){
 int kind=int(round(255.*clr.a));
 vec3 rgb=pow(clr.rgb,vec3(2.13));
 vec2 uv=pos.xy+pos.z*vec2(.69,.45);
 vec4 tex=texture(pattern,uv*1.8);
 float nap=(tex.g-.5)*.3+(tex.b-.5)*.27;
 float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.8);
 float soft=kind==4?1.:0.;
 float hide=kind==6?1.:0.;
 float trim=kind==1?1.:0.;
 float weave=.017*sin(uv.y*1090.)*sin(uv.x*870.)*(1.-smoothstep(.001,.004,length(fwidth(uv))));
 vec3 base=rgb*(.99+nap*(.54+.25*soft)+weave);
 float sheen=pow(max(0.,abs(dot(NORMAL,normalize(vec3(.42,.51,.84))))),12.);
 vec3 glint=vec3(.84,.91,1.)*((.024*soft+.072*hide+.107*trim)*rim+(.044*hide+.14*trim)*sheen);
 ALBEDO=base*.81;
 EMISSION=base*.32+glint;
 METALLIC=.55*trim+.09*hide;
 ROUGHNESS=clamp(.59+.22*soft-.27*trim-.22*hide+nap*.38,.22,.98);
 SPECULAR=.32+.15*hide+.24*trim;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(.0)),vec3(.55));
 EMISSION=pow(max(EMISSION,vec3(.0)),vec3(.59))*.69;
#endif
}
