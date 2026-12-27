shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
varying float alpha;
void vertex(){alpha=COLOR.a;}
void fragment(){
 vec2 p=UV*2.-1.;
 float a=atan(p.y,p.x);
 float d=length(p)+.058*(sin(a*8.)+cos(a*13.));
 float body=1.-smoothstep(.31,.55,d);
 float edge=1.-smoothstep(.41,.57,abs(d-.29));
 float white=smoothstep(.33,.38,d)*(1.-smoothstep(.47,.62,d));
 ALBEDO=mix(vec3(.016,.014,.011),vec3(.21,.193,.18),white);
 ALPHA=clamp(.89*body+.63*white+.27*edge,0.,1.)*alpha;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
