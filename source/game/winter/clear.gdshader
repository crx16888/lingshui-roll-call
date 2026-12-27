shader_type spatial;
render_mode diffuse_burley, cull_disabled, depth_draw_never;
uniform bool night=false;
varying vec4 tone;
void vertex(){tone=COLOR;}
void fragment(){
 float f=pow(1.-clamp(abs(dot(NORMAL,VIEW)),.0,1.),2.6);
 ALBEDO=tone.rgb;
 ROUGHNESS=.3;
 EMISSION=tone.rgb*vec3(.55,.72,.95)*(.08+.29*f);
 ALPHA=min(.96,tone.a+f*.2);
}
