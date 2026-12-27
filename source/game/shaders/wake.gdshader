shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float phase = .0;
uniform vec2 hour = vec2(.0);
void fragment(){
 vec2 q=UV-.5;
 q.x-=.15;
 vec2 wobble=vec2(q.x,q.y*1.18);
 float r=length(wobble);
 float flank=abs(q.y)*1.6+q.x*.38;
 float inner=(1.-smoothstep(.018,.151,r))*.868;
 float rip=pow(.5+.5*cos(r*126.+phase-TIME*3.13),8.)*smoothstep(.065,.108,r)*(1.-smoothstep(.19,.32,r))*.102;
 float foam=pow(.5+.5*cos(flank*95.-TIME*3.3),5.)*smoothstep(-.632,-.155,q.x)*(1.-smoothstep(-.032,.068,q.x))*(1.-smoothstep(.105,.245,flank));
 float w=rip+.167*foam;
 ALBEDO=mix(vec3(.002,.01,.019),vec3(.72,.913,.98)*(vec3(1.-hour.x-hour.y)+vec3(1.,.67,.35)*hour.x+vec3(.15,.31,.43)*hour.y),min(1.,w*6.));
 ALPHA=min(.82,w+inner);

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
