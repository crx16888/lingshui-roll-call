shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float pulse=1.;
uniform float width=.127;
uniform float jitter=0.;
void vertex(){
 vec4 eye=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.);
 eye.xy+=VERTEX.xy*width;
 vec4 clip=PROJECTION_MATRIX*eye;
 clip.xy*=1.53/abs(PROJECTION_MATRIX[1][1]);
 POSITION=clip;
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float a=atan(uv.y,uv.x)+jitter;
 float r=length(uv);
 float spokes=pow(abs(sin(a*3.+sin(4.*a)*.32)),8.);
 float detail=.67+.15*sin(9.*a+31.*r)+.14*cos(a*15.-r*42.)+.035*sin(47.*a);
 float iris=(.07+.136*spokes+.098*abs(cos(a*4.)))*detail*1.34;
 float g=exp(-r*4.6)*(1.-smoothstep(.54,1.,r));
 float spark=(1.-smoothstep(.06,.37,r-iris*.73))*smoothstep(.1,.63,spokes);
 float center=1.-smoothstep(0.,.146,r-iris*.63);
 vec3 color=vec3(1.,.375,.088)*(g*1.81+spark*2.66)+vec3(1.,.756,.445)*center*6.6;
 ALBEDO=color;
 ALPHA=pulse;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.57));
#endif
}
