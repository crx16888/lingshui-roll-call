shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,blend_add,depth_draw_never;
varying vec3 radiance;
varying float phase;
void vertex(){
 float scale=length(MODEL_MATRIX[0].xyz);
 vec3 p=(VIEW_MATRIX*MODEL_MATRIX)[3].xyz;
 radiance=COLOR.rgb;
 phase=MODEL_MATRIX[3].x;
 POSITION=PROJECTION_MATRIX*vec4(p+VERTEX*scale,1.);
}
void fragment(){
 vec2 p=UV-.5;
 float r=length(p);
 float fade=1.-smoothstep(.31,.5,r);
 float bulb=1.-smoothstep(.028,.093,r);
 float a=(.063+exp(-8.43*r)*.56+bulb*.73)*fade;
 float t=.932+.049*cos(TIME*1.352+phase);
 ALBEDO=radiance*vec3(1.62,.987,.772)*t;
 ALPHA=a;
}
